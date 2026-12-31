"""Forja da Enseada. Execute com Blender em background e uma pasta de saída."""
import bpy, sys, json
from math import pi, sin, cos
from pathlib import Path
from mathutils import Vector as V
sys.path.insert(0, str(Path(__file__).parent))
from kit_vila import *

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
