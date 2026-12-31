"""Materiais e peças comuns às construções da vila. Importado pelos geradores no Blender."""
import bpy, sys, random
from math import pi, sin, cos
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
