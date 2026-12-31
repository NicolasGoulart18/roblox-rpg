"""Forja da Enseada. Execute com Blender em background e uma pasta de saída."""
import bpy, sys, math, random, json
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

roof(-4,21.1,-1,12,11.8,-12,11,10)
roof(-4,21.1,1,15,11.8,-12,11,11)
roof(9,14.7,-1,5.6,6,-13,-5,5)
roof(9,14.7,1,6.7,6,-13,10,6)
# Fecha o encontro com a água principal, sem descer para a oficina.
roof(9,14.7,-1,5.6,6,-5,10,5,2)
for x,z,y,end in [(-4,21.5,-12.6,11.4),(9,15.02,-13.6,10.4)]:
    beam((x,y,z),(x,end,z),.72,.64,iron,True)
    for s in [-1,1]:
        curve([(x,y,z),(x+.54*s,y-.32,z+.82),(x+.43*s,y-.54,z+1.53)],.22,brass)
flush("Ardosia")

box(0,0,-1.79,27,20,3.42,stone)
paving(-13.5,13.5,-10,10,.05,10)
for i in range(3):
    w=(8+i*.44)/3
    for j in (-1,0,1): box(-1+j*w,-10.45-i*.82,-.3-i*.22,w-.04,1,.4,stone)
rubble(-13,13,9.46,0,1,.95,10)
for side in [-13,13]:
    course(side,-9.5,9.5,0,.85,.86,3)
    for y in [-9,-1,8.9]:
        beam((side,y,.3),(side,y,10.5),.84,.84,wood,True)
    beam((side,-10,10),(side,10,10),1,.78)
    for z in [3.2,5.4,7.6]:
        beam((side,1,z),(side,9,z),.36,.39)
for y in [-9,0,9]:
    box(-3,y,10.1,21,.73,.76,wood)
    for s in [-1,1]:
        end=-4+s*9.1
        beam((end,y,9.6),(-4,y,19.8),.5,.5)
        curve([(end,y,5.4),(end-s*.42,y,7.38),(end-s*1.4,y,8.8),
               (end-s*2.7,y,9.58),(end-s*4.45,y,10)],.61,oak)
for y in [-9.17,9.17]:
    panel([(-13.5,10),(9.2,10),(6.6,11.3),(1,15.5),(-4,20.9),(-8,15.6)],y,.34,lime)
    for x,height in [(-4,20.8),(-7,16.2),(-1,17.3),(-10,13),(2,14.2)]:
        beam((x,y-.33,10),(x,y-.33,height),.42,.42)
    for s in [-1,1]:
        beam((-4,y-.39,10),(-4+s*5.7,y-.39,14.02),.33,.36)
for x in [-13,5,13]:
    post(x,-9,[(0,1.1),(1.35,.95),(1.65,1.1),(1.96,.79)],stone,8)
    beam((x,-9,1.86),(x,-9,10.45),.97,.97,wood,True)
    for z in [2.2,6.1,9.7]: box(x,-9,z,1.08,1.12,.27,iron)
# Oitão traseiro da ala de têmpera.
panel([(6.7,10),(13.4,10),(11.4,11.45),(9,14.3),(6.7,11.4)],9.17,.34,lime)
for x,top in [(9,14.2),(11.3,11.4)]:
    beam((x,9.5,10),(x,9.5,top),.42,.42)
# Insígnia com aro em bronze e dois martelos.
for j in range(16):
    a=j*pi/8
    b=a+pi/8
    beam((-4+1.88*cos(a),-9.9,14.75+1.88*sin(a)),
         (-4+1.88*cos(b),-9.9,14.75+1.88*sin(b)),.23,.22,brass)
for s in [-1,1]:
    beam((-4-s*.95,-10,13.7),(-4+s*.97,-10,15.77),.23,.21,iron)
    beam((-4+s*.47,-10,16.21),(-4+s*1.4,-10,15.36),.42,.41,iron)
# Ala de têmpera com janela saliente e treliça de chumbo.
rubble(4.7,13.5,-9.2,0,.85,1.16,4)
box(9,-9.22,6.65,8,.69,6.54,lime)
panel([(4.45,9.6),(13.6,9.6),(11.4,11.6),(9,14.4)],-9.3,.46,lime)
panel([(4.65,9.48),(13.52,9.48),(9,14.45)],-11.68,.47,lime)
box(9,-11.77,9.48,9,.71,.51,wood)
for x in [6.8,9,11.2]:
    beam((x,-12,9.35),(x,-12,14.48-abs(x-9)*1.23),.34,.32)
for x in [5.33,12.72]:
    beam((x,-9.41,6.64),(x,-11.86,9.48),.44,.41,oak)
box(9,-9.9,9.65,9.84,.63,.64,wood)
for x in [6.9,9,11.1]:
    beam((x,-9.65,9.9),(x,-9.65,14.35-abs(x-9)),.39,.39)
for z in [3.26,8.57]: box(9,-10,z,8.8,1.7,.46,oak)
for x in [6,8,10,12]:
    beam((x,-10.5,3.24),(x,-10.5,8.42),.3,.31,wood)
for x in [7,9,11]:
    box(x,-10.29,5.94,1.97,.19,4.7,glass)
    for j in range(4):
        for s in [-1,1]:
            beam((x-.92*s,-10.46,3.55+1.19*j),(x+.92*s,-10.46,4.74+1.19*j),.073,.075,iron)
for x in [5.44,12.56]:
    box(x,-10.19,5.98,.95,.55,4.89,wood)
    for z in [4,7.9]: box(x,-10.53,z,1.12,.16,.21,iron)
for x in [6,12]:
    beam((x,-9.69,1.64),(x,-10.87,3.15),.42,.42,wood)
box(13,-4.6,6,.55,8.93,7.36,lime)
beam((13,-9,2.9),(13,0,9.48),.53,.62)
flush("Oficina")

# Fornalha profunda e chaminé octogonal com mitra vazada.
rubble(-11,-3,4.6,0,.78,6.2,3)
for x in [-10.32,-3.68]:
    rubble(x-.81,x+.81,4.69,2.34,.8,6.1,4)
box(-7,7,5.5,7.52,1.74,6.56,iron)
arch(-7,4.47,5.54,2.57,1.14,5.98,stone,13)
post(-7,5,[(8.3,4.58),(9.48,4.2),(12,2.57),(24.8,1.97)],stone,8)
for z,r in [(9.27,4.68),(12.32,2.8),(19,2.56),(24.36,2.48),(26.42,2.76)]:
    post(-7,5,[(z,r-.31),(z+.25,r),(z+.66,r)],iron if z==19 else stone,8)
for i in range(6):
    a=pi*i/3
    post(-7+1.7*cos(a),5+1.7*sin(a),[(24.8,.45),(26.5,.45)],stone,5)
post(-7,5,[(27,2.48),(28,.44),(28.68,.21)],slate,8)
box(-7,3.93,2.37,4.77,4.5,.15,glass)
for j in range(15):
    post(-8.8+j%5*.87,2.28+j//5*.88,[(2.4,.39),(rng.uniform(2.67,3),.21)],iron,5)
# Bigorna, cepo cintado, tina e bancada.
for x,y,r,h in [(-6,-4,1.45,2.3),(-10,-4,1.68,2.41),(10,-5,1.4,3.35)]:
    post(x,y,[(0,r*.92),(h/2,r),(h,r*.94)],oak,12)
    for z in [.4,h-.52]:
        post(x,y,[(z,r),(z+.24,r)],iron,12)
panel([(-7.35,2.31),(-4.66,2.31),(-5.16,2.85),(-4.82,3.19),(-3,3.65),
       (-7.97,3.65),(-7.95,3.26),(-6.87,3.05),(-6.82,2.73)],-4,1.32,iron)
box(6,5,2.57,9,3.54,.49,oak)
for x in [2.41,9.59]:
    for y in [3.8,6.2]: beam((x,y,0),(x,y,2.46),.58,.58)
box(6,8.66,5.68,11,.56,.52,wood)
for i in range(5):
    x=2+2*i
    beam((x,8.27,4.2),(x+.25,8.27,6.5+.21*i),.18,.18,oak)
    box(x+.25,8.27,6.5+.21*i,1.45,.66,.7,iron)
    box(x,5.1,3.03,1.13,1.86,.45,iron)
for x in [-10,2.55]:
    beam((x,-9,10.05),(x,-10.49,10.05),.26,.29)
    post(x,-10,[(6.53,.08),(7,.57),(8,.57),(8.55,.08)],brass,6)
    post(x,-10,[(7.05,.6),(7.97,.6)],glass,6)
    beam((x,-10,8.5),(x,-10,10.35),.11,.11,iron)
flush("Fornalha")

def aim(o,position,target):
    o.location=V(position)*M
    o.rotation_euler=(V(target)*M-o.location).to_track_quat('-Z','Y').to_euler()

S.world=bpy.data.worlds.new("Bruma")
S.world.color=(.23,.29,.38)
S.render.engine="CYCLES"
S.cycles.samples=5
S.cycles.use_denoising=True
S.render.resolution_x=1152
S.render.resolution_y=832
S.render.resolution_percentage=100
for p,power,color,size in [((-18,-27,39),3400,(1,.79,.55),6),
                          ((20,5,27),1800,(.66,.83,1),4),
                          ((-7,1,3.7),82,(1,.23,.04),.52),
                          ((-1,-14,8),320,(1,.72,.42),3)]:
    bpy.ops.object.light_add(type='POINT' if size<1 else 'AREA')
    o=bpy.context.object
    aim(o,p,(0,0,7))
    o.data.energy=power
    o.data.color=color
    if size>=1: o.data.shape='DISK'; o.data.size=size
bpy.ops.object.camera_add()
S.camera=bpy.context.object
S.camera.data.lens=46
aim(S.camera,(34,-61,23),(0,0,12))
S.render.filepath="//vista.png"
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/'Enseada.blend'),compress=True)
fbx=str(out/"Enseada.fbx")
bpy.ops.export_scene.fbx(filepath=fbx,object_types={'MESH'},use_triangles=True,
                         axis_forward='-Z',axis_up='Y',bake_anim=False,
                         path_mode='COPY',embed_textures=True)
bpy.ops.export_scene.gltf(filepath=str(out/"Enseada.glb"),export_format='GLB',
                         use_visible=True,export_lights=False,export_cameras=False)
# Releitura independente do arquivo exportado, em metros.
if '--render' in sys.argv:
    bpy.ops.render.render(write_still=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=fbx)
result=[]
for obj in bpy.context.scene.objects:
    if obj.type!='MESH': continue
    mesh=obj.data
    mesh.calc_loop_triangles()
    assert 0<len(mesh.loop_triangles)<=20000
    vs=[tuple(obj.matrix_world @ v.co/M) for v in mesh.vertices]
    uv=mesh.uv_layers.active.data
    ts=[[(mesh.loops[i].vertex_index,*uv[i].uv) for i in t.loops] for t in mesh.loop_triangles]
    print(obj.name,len(vs),len(ts),obj.dimensions[:],flush=True)
    result.append((obj.name,vs,ts))
assert len(result)==3
(out/'roundtrip.json').write_text(json.dumps(result))
