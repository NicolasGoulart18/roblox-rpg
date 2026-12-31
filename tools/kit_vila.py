"""Materiais e peças comuns às construções da vila. Importado pelos geradores no Blender."""
import bpy, sys, random
from math import pi, sin, cos, radians, degrees
from pathlib import Path
from mathutils import Vector as V

import numpy as np

out = Path(sys.argv[sys.argv.index("--")+1]).resolve()
out.mkdir(parents=True, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
S = bpy.context.scene
S.unit_settings.system = 'METRIC'
rng = random.Random(504)
M = .28  # metros por stud
wood, oak, slate, stone, lime, iron, brass, glass = range(8)
mat = bpy.data.materials.new("Enseada")
nodes = mat.node_tree.nodes
links = mat.node_tree.links
bs = nodes.get("Principled BSDF")

def atlas(n=512):
    # Relevo, veio longitudinal e manchas em frequências distintas por material.
    r = np.random.default_rng(504)
    y,x = np.mgrid[0:n,0:n]/n
    def noise(a,b):
        grid = r.normal(0,1,(a+1,b+1))
        u,v = x*b,y*a
        i,j = u.astype(int),v.astype(int)
        u,v = u-i,v-j
        return ((1-v)*((1-u)*grid[j,i]+u*grid[j,i+1])
                +v*((1-u)*grid[j+1,i]+u*grid[j+1,i+1]))
    maps = {k: np.ones((2*n,4*n,4),np.float32) for k in
            ["BaseColor","Normal","Roughness","Metallic"]}
    for k,c in enumerate([(82,53,37),(134,84,48),(58,74,84),(126,115,98),
                           (203,178,138),(61,59,58),(183,124,54),(252,171,64)]):
        h = .09*noise(5,5)+.05*noise(18,18)+.055*noise(85,85)+.044*noise(n,n)
        if k in (wood,oak):
            w = y+.019*noise(6,3)+.004*noise(26,7)
            h += .09*np.sin(164*w)+.085*noise(105,5)-.19*(np.sin(w*231)>.93)
        if k==slate:
            h += .1*noise(36,6)
        if k==stone:
            h += .12*noise(10,8)
        part = np.s_[k//4*n:(k//4+1)*n,k%4*n:(k%4+1)*n,:3]
        maps["BaseColor"][part] = (1+h[:,:,None])*np.array(c)/255
        dy,dx=[g*n/256 for g in np.gradient(h)]
        normal=np.stack([-dx,-dy,np.full_like(x,.55)],axis=2)
        maps["Normal"][part] = .5+.5*normal/np.linalg.norm(normal,axis=2)[:,:,None]
        maps["Metallic"][part] = .85 if k in (iron,brass) else 0
        maps["Roughness"][part] = (.48 if k>=iron else .8)+h[:,:,None]*.31
    for key,data in maps.items():
        im=bpy.data.images.new(key,4*n,2*n,alpha=False)
        im.colorspace_settings.name="Non-Color" if key!="BaseColor" else "sRGB"
        im.pixels.foreach_set(np.clip(data,0,1).ravel())
        im.filepath_raw=str(out/(key+".png"))
        im.file_format="PNG"
        im.save()
        # Prévia local em 512 × 256. Inverter a origem vertical da imagem.
        raw=data.reshape(n//2,4,n,4,4).mean(axis=(1,3))[::-1]
        (out/(key+".rgba")).write_bytes((np.clip(raw,0,1)*255).astype("uint8").tobytes())
        tex=nodes.new("ShaderNodeTexImage")
        tex.image=im
        sock=tex.outputs["Color"]
        if key=="Normal":
            conv=nodes.new("ShaderNodeNormalMap")
            conv.inputs["Strength"].default_value=.53
            links.new(sock,conv.inputs["Color"])
            sock=conv.outputs[0]
        links.new(sock,bs.inputs["Base Color" if key=="BaseColor" else key])
        im.pack()
atlas()
verts,faces,uvs=[],[],[]
def face(ids,k):
    # Projeção por face, reserva de margem para filtragem no atlas.
    a,b,c=[V(verts[i]) for i in ids[:3]]
    u=(b-a).normalized()
    v=u.cross(c-a).normalized().cross(u)
    xy=[((V(verts[i])-a).dot(u),(V(verts[i])-a).dot(v)) for i in ids]
    x,y=zip(*xy)
    w,h=max(x)-min(x),max(y)-min(y)
    assert w*h>1e-7
    # Densidade uniforme, 5 studs por célula. Faces maiores ocupam a célula inteira.
    fw,fh=min(.93,w/5),min(.93,h/5)
    ox,oy=rng.random()*(.93-fw),rng.random()*(.93-fh)
    uvs.append([((k%4+.035+ox+fw*(xx-min(x))/w)/4,
                 (k//4+.035+oy+fh*(yy-min(y))/h)/2) for xx,yy in xy])
    faces.append(ids)

def solid(rings,k):
    n=len(rings[0])
    i=len(verts)
    for ring in rings:
        verts.extend(map(tuple,ring))
    face(list(range(i,i+n))[::-1],k)
    for _ in rings[1:]:
        for j in range(n):
            a=i+j
            b=i+(j+1)%n
            face([a,a+n,b+n,b][::-1],k)
        i+=n
    face(list(range(i,i+n)),k)

def beam(a,b,w,h=None,k=wood,bevel=False):
    a,b=V(a),V(b)
    d=(b-a).normalized()
    u=d.cross(V((0,0,1)) if abs(d.z)<.96 else V((1,0,0))).normalized()*w*.5
    v=d.cross(u).normalized()*(h or w)*.5
    pts=[(-1,-1),(1,-1),(1,1),(-1,1)]
    if bevel:
        pts=[(-.76,-1),(.76,-1),(1,-.76),(1,.76),(.76,1),(-.76,1),(-1,.76),(-1,-.76)]
    solid([[p+x*u+y*v for x,y in pts] for p in (a,b)],k)

def box(x,y,z,w,d,h,k):
    beam((x-w/2,y,z),(x+w/2,y,z),d,h,k)

def panel(coords,y,depth,k):
    # Seção transversal XZ em ordem anti-horária.
    solid([[(x,b,z) for x,z in coords] for b in (y+depth/2,y-depth/2)],k)

def post(x,y,rings,k,n=10):
    solid([[(x+r*cos(j*2*pi/n),y+r*sin(j*2*pi/n),z) for j in range(n)]
           for z,r in rings],k)

def curve(points,w,k):
    for a,b in zip(points,points[1:]):
        beam(a,b,w,w,k)

def rubble(x1,x2,y,z,h,d,rows):
    # Núcleo de argamassa recuado, sem frestas entre as pedras.
    box((x1+x2)/2,y,z+rows*h/2-.03,x2-x1-.16,d-.34,rows*h-.1,stone)
    for row in range(rows):
        a=x1
        while x2-a>.12:
            b=min(x2,a+rng.uniform(1.45,3.45))
            if x2-b<.8: b=x2
            l,r=a+.012,b-.012
            t=z+(row+1)*h-.018
            f=z+row*h
            panel([(l+.12,f),(r-.1,f),(r,f+.11),(r-.06,t-.08),
                   (r-.19,t),(l+.09,t),(l,t-.14),(l,f+.13)],
                  y+rng.uniform(-.06,.06),d,stone)
            a=b

def course(x,y1,y2,z,h,d,rows):
    box(x,(y1+y2)/2,z+rows*h/2-.03,d-.24,y2-y1-.1,rows*h-.1,stone)
    for row in range(rows):
        a=y1
        while y2-a>.12:
            b=min(y2,a+rng.uniform(1.5,3.1))
            if y2-b<.8: b=y2
            beam((x+rng.uniform(-.04,.04),a+.02,z+(row+.5)*h),
                 (x+rng.uniform(-.04,.04),b-.02,z+(row+.5)*h),d,h-.03,stone,True)
            a=b

def paving(x1,x2,y1,y2,top,rows):
    # Lajes desencontradas com cantos gastos.
    dy=(y2-y1)/rows
    for row in range(rows):
        a=x1
        while x2-a>.12:
            b=min(x2,a+rng.uniform(1.8,3.6))
            if x2-b<1: b=x2
            l,r,f,t=a+.03,b-.03,y1+row*dy+.03,y1+(row+1)*dy-.03
            c=[rng.uniform(.08,.26) for _ in range(4)]
            ring=[(l+c[0],f),(r-c[1],f),(r,f+c[1]),(r,t-c[2]),
                  (r-c[2],t),(l+c[3],t),(l,t-c[3]),(l,f+c[0])]
            z=top-rng.uniform(0,.035)
            solid([[(x,y,q) for x,y in ring] for q in (top-.2,z)],stone)
            a=b

def arch(x,y,z,r,b,depth,k,n=12):
    for j in range(n):
        a=j*pi/n
        p=(j+1)*pi/n
        def pt(t,l): return (x+l*cos(t),z+l*sin(t))
        panel([pt(a,r),pt(a,r+b),pt(p,r+b),pt(p,r)],y,depth,k)

def roof(x,z,side,run,drop,front,back,rows,used=None):
    # Coyau courbe, rangs décalés et nez brisé, égout irrégulier.
    def at(t,y,dh=0):
        return V((x+side*run*t,y,z-drop*(1.48*t-.48*t*t)+dh))
    for j in range(used or rows):
        a=j/rows
        b=(j+1)/rows
        beam(at(a,(front+back)/2),at(b,(front+back)/2),back-front,.32,wood)
        for y in (front-.19,back+.19):
            beam(at(a,y),at(b,y),.42,.68,oak)
        start=front-.13
        while start<back:
            end=min(back+.13,start+(1.03 if j%2 and start==front-.13 else rng.uniform(1.65,2.33)))
            if back-end<.6: end=back+.13
            t=b+rng.uniform(.015,.034)
            pts=[(a,start),(t-.013,start),(t,start+.18),(t,end-.18),(t-.013,end),(a,end)]
            if side<0: pts.reverse()
            solid([[at(u,y,.21+d+(u-a)*.69) for u,y in pts] for d in (0,.115)],slate)
            start=end
    if used: return
    beam(at(1,front,-.19),at(1,back,-.19),.52,.58,wood)
def flush(name):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata([tuple(M*x for x in p) for p in verts],[],faces)
    assert not mesh.validate()
    mesh.update()
    uv=mesh.uv_layers.new(name="UVMap")
    for poly,tex in zip(mesh.polygons,uvs):
        for i,t in zip(poly.loop_indices,tex):
            uv.data[i].uv=t
    obj=bpy.data.objects.new(name,mesh)
    S.collection.objects.link(obj)
    mesh.materials.append(mat)
    verts.clear()
    faces.clear()
    uvs.clear()

def placed(angle, dist, fn, *args, along=0):
    # Constrói virado para -Y e leva para a face indicada (90 = +X).
    n=len(verts)
    fn(*args)
    a=radians(angle)
    for i in range(n,len(verts)):
        x,y,z=verts[i]
        x,y=x+along,y-dist
        verts[i]=(x*cos(a)-y*sin(a),x*sin(a)+y*cos(a),z)

def window(x,z,w=2.8,h=3.4):
    box(x,-.12,z+h/2,w,.3,h,glass)
    for s in (-1,1):
        box(x+s*w/2,-.32,z+h/2,.32,.5,h+.3,wood)
        box(x+s*(w/2+.72),-.34,z+h/2,1.05,.2,h,oak)
        for k in (.22,.78): box(x+s*(w/2+.72),-.47,z+h*k,1.05,.09,.16,iron)
    box(x,-.4,z-.1,w+.9,.85,.3,oak)
    box(x,-.36,z+h+.1,w+.7,.6,.34,wood)
    box(x,-.3,z+h/2,.12,.12,h,iron)
    for k in (1/3,2/3): box(x,-.3,z+h*k,w,.12,.1,iron)

def door(x,w=4,h=7):
    for j in range(5):
        box(x+(j-2)*w/5,-.25,h/2,w/5-.04,.36,h,oak)
    for s in (-1,1): box(x+s*(w/2+.25),-.38,h/2,.55,.8,h+.2,wood)
    box(x,-.4,h+.3,w+1.6,.9,.62,wood)
    for z in (1.4,5.5): box(x-.3,-.48,z,w-.9,.1,.26,iron)
    post(x+w*.33,-.55,[(3.3,.17),(3.65,.17)],brass,6)
    box(x,-1.5,-.12,w+1.8,2.6,.34,stone)
    box(x,-3.1,-.42,w+2.8,1.4,.34,stone)

def timber(w,z0,z1,cols,braces=()):
    # Reboco com esqueleto de madeira aparente.
    box(0,.2,(z0+z1)/2,w,.5,z1-z0,lime)
    for x in cols: beam((x,-.12,z0),(x,-.12,z1),.5,.42)
    for z in (z0+.25,z1-.25): box(0,-.15,z,w+.2,.5,.5,wood)
    for a,b in braces: beam((a,-.1,z0+.4),(b,-.1,z1-.4),.36,.34)

def lantern(x,z):
    beam((x,0,z+1.7),(x,-1.5,z+1.7),.2,.2,iron)
    post(x,-1.3,[(z,.1),(z+.3,.42),(z+1.1,.42),(z+1.5,.08)],glass,6)
    for k in (.25,1.1): post(x,-1.3,[(z+k,.47),(z+k+.12,.47)],iron,6)

def chimney(x,y,top):
    post(x,y,[(-3,2),(7,1.9),(9.5,1.3),(top,1.15)],stone,8)
    for z in (9.3,top-.5): post(x,y,[(z,1.45),(z+.55,1.45)],stone,8)
    post(x,y,[(top,.7),(top+.7,.55)],iron,8)

def slope(run,drop,x):
    t=abs(x)/run
    return drop*(1.48*t-.48*t*t)

def gable(half,z0,ridge,run,drop):
    # Oitão que acompanha a curva do telhado.
    xs=[half,half*.6,half*.25]
    f=lambda x: ridge-slope(run,drop,x)-.35
    pts=[(-half,z0),(half,z0)]+[(x,f(x)) for x in xs]+[(0,ridge-.4)]+[(-x,f(x)) for x in xs[::-1]]
    panel(pts,.2,.5,lime)
    beam((0,-.12,z0),(0,-.12,ridge-.6),.46,.4)
    for s in (-1,1):
        x=s*half*.55
        beam((x,-.12,z0),(x,-.12,f(x)-.2),.4,.36)
        beam((s*half*.95,-.1,z0+.2),(s*.3,-.1,z0+(ridge-z0)*.55),.34,.32)
    box(0,-.15,z0+.1,2*half+.4,.6,.6,wood)

def ridgecap(z,front,back):
    beam((0,front-.5,z+.4),(0,back+.5,z+.4),.6,.55,iron,True)

def log(a,b,r,k=wood,n=8,tip=0,wob=.05):
    # Tronco irregular entre dois pontos. Com tip, termina em ponta talhada.
    a,b=V(a),V(b)
    d=(b-a).normalized()
    u=d.cross(V((0,0,1)) if abs(d.z)<.9 else V((1,0,0))).normalized()
    v=d.cross(u).normalized()
    if u.cross(v).dot(d)<0: v=-v
    L=(b-a).length
    marks=[(0,r*1.04),(L*.35,r),(L*.7,r*.95),(L,r*.9)]
    if tip: marks.append((L+tip,r*.12))
    rings=[]
    for t,q in marks:
        c=a+d*t+u*rng.uniform(-wob,wob)+v*rng.uniform(-wob,wob)
        rings.append([c+q*rng.uniform(.93,1.05)*(cos(j*2*pi/n)*u+sin(j*2*pi/n)*v) for j in range(n)])
    solid(rings,k)

def sheet(fn,nu,nv,th=.07):
    # Pano com espessura: fn(u,v) em 0..1 devolve o ponto e a normal aproximada.
    i=len(verts); w=nv+1
    for lado in (0,1):
        for a in range(nu+1):
            for b in range(nv+1):
                p,n=fn(a/nu,b/nv)
                verts.append(tuple(V(p)-V(n).normalized()*th*lado))
    off=(nu+1)*w
    at=lambda a,b: i+a*w+b
    for a in range(nu):
        for b in range(nv):
            q=[at(a,b),at(a+1,b),at(a+1,b+1),at(a,b+1)]
            face(q,lime); face([x+off for x in q[::-1]],lime)
    borda=[at(a,0) for a in range(nu+1)]+[at(nu,b) for b in range(1,nv+1)]
    borda+=[at(a,nv) for a in range(nu-1,-1,-1)]+[at(0,b) for b in range(nv-1,0,-1)]
    for x,y in zip(borda,borda[1:]+borda[:1]): face([y,x,x+off,y+off],lime)

def rope(a,b,sag=.25,w=.09):
    a,b=V(a),V(b)
    curve([a.lerp(b,t/4)-V((0,0,sag*sin(pi*t/4))) for t in range(5)],w,lime)

def ruina(x1,x2,topo,d=2.2,h=1.15,vao=None,y=0,z0=-2.3,quebras=()):
    # Fiadas de pedra que param onde o muro desabou. vao(x,z) abre janelas.
    row=0
    while True:
        z=z0+row*h; a=x1-(.7 if row%2 else 0); algum=False
        while x2-a>.12:
            b=min(x2,a+rng.uniform(1.5,3.2))
            if x2-b<.8: b=x2
            for q in quebras:
                if a<q-.01<b: b=q
            l=max(a,x1)+.02; r=b-.02; m=(l+r)/2
            if r-l>.3 and z+h*.6<topo(m) and not (vao and vao(m,z+h/2)):
                t=z+h-.03
                box((max(a,x1)+b)/2,y,z+h/2,b-max(a,x1),d-.34,h,stone)
                e=d+rng.uniform(-.16,.16)+(.5 if z<.9 else 0)
                panel([(l+.12,z),(r-.1,z),(r,z+.12),(r-.06,t-.1),(r-.2,t),(l+.1,t),(l,t-.15),(l,z+.13)],
                      y+rng.uniform(-.09,.09),e,stone)
                algum=True
            a=b
        row+=1
        if not algum: break

def pedra(x,y,r,z=0):
    n=7; f=rng.uniform(0,pi)
    solid([[(x+q*r*rng.uniform(.8,1.15)*cos(f+k*2*pi/n),y+q*r*rng.uniform(.8,1.15)*sin(f+k*2*pi/n),z+t*r) for k in range(n)]
           for t,q in ((-.5,.9),(.15,1.05),(.6,.85),(.85,.45))],stone)

def linha(*pts):
    def f(x):
        for (a,p),(b,q) in zip(pts,pts[1:]):
            if a<=x<=b: return p+(q-p)*(x-a)/(b-a)
        return pts[0][1] if x<pts[0][0] else pts[-1][1]
    return f

def plaster(x1,x2,z1,z2,y,d):
    # Painéis curtos para a textura não esticar.
    n=max(1,round((x2-x1)/5.2)); m=max(1,round((z2-z1)/5.2))
    for i in range(n):
        for j in range(m):
            w,h=(x2-x1)/n,(z2-z1)/m
            box(x1+(i+.5)*w,y,z1+(j+.5)*h,w,d,h,lime)

def framed(x1,x2,z1,z2,cols,both=True):
    plaster(x1,x2,z1,z2,.2,.5)
    for y in ((-.12,.52) if both else (-.12,)):
        for x in cols: beam((x,y,z1),(x,y,z2),.48,.36)
        for z in (z1+.22,z2-.22): box((x1+x2)/2,y-.02*(1 if y<0 else -1),z,x2-x1,.42,.46,wood)

def planks(x1,x2,y1,y2,top,th=.35):
    n=round((y2-y1)/1.15); d=(y2-y1)/n
    for r in range(n):
        a=x1
        while x2-a>.1:
            b=min(x2,a+rng.uniform(5,9))
            if x2-b<2: b=x2
            box((a+b)/2,y1+(r+.5)*d,top-th/2-rng.uniform(0,.025),b-a-.03,d-.03,th,oak)
            a=b

def setor(r1,r2,a,b,z1,z2,k=stone,n=1,ch=0):
    # Bloco em arco entre dois raios e dois ângulos em graus, com quinas gastas.
    def anel(e,z):
        f=degrees(e/r2)
        ang=[a+f+(b-a-2*f)*i/n for i in range(n+1)]
        return [((r2-e)*cos(radians(t)),(r2-e)*sin(radians(t)),z) for t in ang]+[((r1+e)*cos(radians(t)),(r1+e)*sin(radians(t)),z) for t in ang[::-1]]
    solid([anel(e,z) for e,z in ([(ch,z1),(0,z1+ch),(0,z2-ch),(ch,z2)] if ch else [(0,z1),(0,z2)])],k)

def fiada(r1,r2,z1,z2,n,giro=0,ch=0,vao=0,k=stone,solto=0,seg=1):
    # Anel de pedras. vao é a meia largura, em graus, da abertura da porta em -90.
    passo=360/n
    for i in range(n):
        a=giro+i*passo; b=a+passo
        d=(a+passo/2+90+180)%360-180
        a,b=d-passo/2,d+passo/2     # relativo à porta
        if vao:
            if b>-vao and a<vao:
                partes=[(a,-vao),(vao,b)]
            else: partes=[(a,b)]
        else: partes=[(a,b)]
        for p,q in partes:
            if q-p<1.2: continue
            e=rng.uniform(-solto,solto)
            setor(r1,r2+e,p-90+.12,q-90-.12,z1,z2-.03,k,seg,ch)
