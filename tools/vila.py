"""Casas e poço da vila. Execute com Blender em background e uma pasta de saída.
Exporta só geometria e UV: as texturas são as da forja, já enviadas ao Roblox."""
import bpy, sys
from math import pi, sin, cos
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from kit_vila import *

# Casa do Pescador: oitão para a rua, base de pedra, enxaimel e chaminé lateral.
roof(0,20.5,-1,10.6,9.8,-10.6,10.6,8)
roof(0,20.5,1,10.6,9.8,-10.6,10.6,8)
ridgecap(20.5,-10.6,10.6)
flush("CasaA_Telhado")
box(0,0,-2,17.4,19.4,4,stone)
for a,d,w in [(0,9,16),(180,9,16),(90,8,18),(270,8,18)]:
    placed(a,d,rubble,-w/2,w/2,0,0,1.1,.95,3)
placed(0,9,timber,16,3.2,11.8,[-7.8,-.2,1.6,6.8,7.8],[(-7.4,-5.8)])
placed(180,9,timber,16,3.2,11.8,[-7.8,-3,3,7.8],[(-7.4,-3.4),(7.4,3.4)])
for a in (90,270):
    placed(a,8,timber,18,3.2,11.8,[-8.8,-1,1,8.8],[(-8.4,-6.8),(8.4,6.8)])
    placed(a,8,window,-4,5)
    placed(a,8,window,4.2,5)
placed(0,9.35,door,-3)
placed(0,9,window,4.2,4.8)
placed(0,9.3,lantern,-6.5,6.4)
for a in (0,180): placed(a,9,gable,8,11.8,20.5,10.6,9.8)
placed(0,9.1,window,0,13.2,2,2.4)
chimney(9.1,3.4,23)
flush("CasaA_Corpo")

# Casa do Estaleiro: beiral para a rua, térreo de pedra, mansarda e alpendre.
# Construída com a frente em +X e girada no fim.
def turn_front():
    for i,(x,y,z) in enumerate(verts): verts[i]=(y,-x,z)
roof(0,18.5,-1,9.8,9.3,-12.4,12.4,7)
roof(0,18.5,1,9.8,9.3,-12.4,12.4,7)
ridgecap(18.5,-12.4,12.4)
def dormer():
    for s in (-1,1): roof(0,17.4,s,3.6,3.4,-7.6,-1.5,3)
    ridgecap(17.4,-7.6,-1.5)
def porch():
    for s in (-1,1): roof(0,11.4,s,4.2,2.9,-11.6,-7,3)
    ridgecap(11.4,-11.6,-7)
placed(90,0,dormer,along=-5)
placed(90,0,porch,along=3.5)
turn_front()
flush("CasaB_Telhado")
box(0,0,-2,15.2,23.2,4,stone)
for a,d,w in [(90,7,22),(270,7,22),(0,11,14),(180,11,14)]:
    placed(a,d,rubble,-w/2,w/2,0,0,1.15,1,8)
    placed(a,d-.05,box,0,-.2,9.4,w+.8,.8,.7,wood)
for a in (0,180):
    placed(a,11,gable,7,9.6,18.5,9.8,9.3)
    placed(a,11.2,window,0,3)
    placed(a,11.1,window,0,12.2,1.8,2.2)
placed(90,7.5,door,3.5)
for x in (-7.5,-2.2): placed(90,7.4,window,x,3)
for x in (-6.5,0,6.5): placed(270,7.4,window,x,3)
def dormerwall():
    panel([(-2.6,10.5),(2.6,10.5),(2.6,14.2),(0,16.9),(-2.6,14.2)],-6.6,.4,lime)
    for s in (-1,1):
        box(s*2.45,-4.2,12.8,.3,4.8,3.6,lime)
        beam((s*2.5,-6.9,10.6),(s*2.5,-6.9,14.3),.4,.4)
def porchposts():
    for s in (-1,1):
        post(s*3.3,-10.9,[(-1.5,.8),(.5,.65)],stone,8)
        beam((s*3.3,-10.9,.4),(s*3.3,-10.9,8.7),.6,.6,wood,True)
        beam((s*3.3,-10.9,8.7),(s*3.3,-7,8.7),.5,.5)
        beam((s*3.3,-10.9,6.8),(s*1.6,-10.9,8.6),.36,.36,oak)
    panel([(-3.6,8.7),(3.6,8.7),(0,11)],-10.95,.3,lime)
    box(0,-11,8.7,7.4,.55,.55,wood)
placed(90,0,dormerwall,along=-5)
placed(90,6.75,window,-5,11.4,2,2.3)
placed(90,0,porchposts,along=3.5)
placed(90,7.5,lantern,7.2,6)
chimney(-2.6,-8,22.5)
# Lenha junto à parede dos fundos.
for r in range(4):
    for j in range(7-r): beam((-10,3+(j+r/2)*.86,.45+r*.76),(-8.1,3+(j+r/2)*.86,.45+r*.76),.78,.74,oak,True)
turn_front()
flush("CasaB_Corpo")

# Poço da praça.
for s in (-1,1): roof(0,10.2,s,4.4,3.2,-3.4,3.4,4)
ridgecap(10.2,-3.4,3.4)
flush("Poco_Telhado")
for r in range(4):
    for j in range(11):
        a,b=[(j+q+(r%2)*.5)*2*pi/11 for q in (.03,.97)]
        z,h=r*.8-.8,.78
        ring=[(l*cos(t),l*sin(t)) for l,t in [(3.1,a),(3.1,b),(2.15,b),(2.15,a)]]
        solid([[(x,y,q) for x,y in ring] for q in (z,z+h)],stone)
post(0,0,[(-1,2.3),(1.1,2.3)],slate,11)
for y in (-2.6,2.6):
    beam((0,y,-.5),(0,y,9.8),.6,.6,wood,True)
    for s in (-1,1): beam((0,y,6),(s*2.6,y,7.7),.36,.36,oak)
beam((0,-3.2,6.2),(0,3.2,6.2),.7,.7,oak,True)
beam((0,0,3.6),(0,0,6.2),.1,.1,iron)
post(0,0,[(2.2,.55),(3.6,.7)],oak,10)
post(0,0,[(2.5,.62),(2.7,.64)],iron,10)
flush("Poco_Corpo")

for o in S.collection.objects:
    o.location.x={"CasaA":0,"CasaB":40,"Poco":80}[o.name.split("_")[0]]*M
    o.data.calc_loop_triangles()
    t=len(o.data.loop_triangles)
    assert t<=20000
    print("MALHA",o.name,t,[round(d/M,1) for d in o.dimensions],flush=True)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/"Vila.blend"),compress=True)
bpy.ops.export_scene.gltf(filepath=str(out/"Vila.glb"),export_format='GLB',export_materials='NONE')
