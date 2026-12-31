"""Casas e poço da vila. Execute com Blender em background e uma pasta de saída.
Exporta só geometria e UV: as texturas são as da forja, já enviadas ao Roblox."""
import bpy, sys
from math import pi, sin, cos, radians
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from kit_vila import *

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
