"""Casa do Pescador aberta, com cômodo mobiliado. Execute com Blender em background e uma pasta de saída.
Frente em -Y. O telhado continua sendo o CasaA_Telhado de tools/vila.py. Exporta só geometria e UV."""
import bpy, sys, json
from math import pi
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from kit_vila import *

TETO=11
# Casca: a mesma fachada da casa fechada, com vão de porta em x -5,1 a -0,9.
box(0,0,-2.2,17.4,19.4,3.7,stone)
for a,b in ((-8,-5.2),(-.8,8)): placed(0,9,rubble,a,b,0,0,1.1,.95,3)
placed(180,9,rubble,-8,8,0,0,1.1,.95,3)
for a in (90,270): placed(a,8,rubble,-9,9,0,0,1.1,.95,3)
placed(0,9,framed,-8,-5.2,3.2,11.8,[-7.8])
placed(0,9,framed,-.8,8,3.2,11.8,[1.6,6.8,7.8])
placed(0,9,framed,-5.2,-.8,7.6,11.8,[])
placed(180,9,framed,-8,8,3.2,11.8,[-7.8,-3,3,7.8])
for a in (90,270): placed(a,8,framed,-9,9,3.2,11.8,[-8.8,-1,1,8.8])
def par(angle,dist,x,z,w=2.8,h=3.4):
    placed(angle,dist,window,x,z,w,h)
    placed(angle+180,-dist+.62,window,-x,z,w,h)
par(0,9,4.2,4.8); par(90,8,-4,5); par(270,8,-4,5); par(270,8,4.2,5)
for s in (-1,1): box(-3+s*2.3,-9,3.8,.5,1.35,7.6,wood)
box(-3,-9,7.65,5.6,1.45,.6,wood)
box(-3,-10.5,-.12,5.8,2.6,.34,stone); box(-3,-12.1,-.42,6.8,1.4,.34,stone)
# Folha da porta aberta para dentro, encostada na parede da frente à esquerda.
for j in range(5): beam((-5.35,-8.2+j*.82,.15),(-5.35,-8.2+j*.82,7.3),.24,.79,oak)
for z in (1.4,5.9): box(-5.2,-6.6,z,.1,3.6,.26,iron)
placed(0,9.3,lantern,-6.5,6.4)
for a in (0,180): placed(a,9,gable,8,11.8,20.5,10.6,9.8)
placed(0,9.1,window,0,13.2,2,2.4)
chimney(9.1,3.4,23)
flush("CasaAberta_Casca")

# Piso, forro, vigas, divisória do quarto e lareira.
planks(-7.6,7.6,-8.7,8.7,.03,.3)
planks(-7.7,7.7,-8.8,8.8,TETO+.5,.35)
for y in (-6,-2,2,6): beam((-7.7,y,TETO-.15),(7.7,y,TETO-.15),.5,.7)
placed(0,-.2,framed,-7.6,-2.2,0,TETO-.4,[-5,-2.4])
beam((-2.1,0,0),(-2.1,0,TETO-.4),.6,.9,wood,True)
def lareira():
    for a,b in ((-2.6,-1.3),(1.3,2.6)): rubble(a,b,-1.1,0,.95,2.2,4)
    box(0,-.2,2,2.9,.4,4,iron)
    arch(0,-1.1,2.5,1.3,.8,2.1,stone,9)
    box(0,-1.25,4.3,5.8,2.8,.5,oak)
    for j in range(5):
        z=4.55+j*1.28; w=2.3-j*.22
        panel([(-w,z),(w,z),(w-.22,z+1.3),(-w+.22,z+1.3)],-1.05,2,stone)
    box(0,-1.6,.12,6,3.6,.28,stone)
    for s in (-1,1): beam((-1,-1.1+s*.3,.55),(1,-1-s*.25,.65),.42,.42)
    beam((-.8,-1.05,1),(.85,-1.2,.95),.4,.4)
    beam((0,-1.1,2.2),(0,-1.1,3.6),.09,.09,iron)
    post(0,-1.1,[(1.35,.4),(1.6,.62),(2.1,.66),(2.25,.55)],iron,8)
    for x in (-1.9,2): post(x,-1.9,[(4.55,.24),(5.1,.3),(5.35,.17)],brass if x>0 else lime,6)
placed(270,-7.45,lareira,along=-3.4)
flush("CasaAberta_Interior")

# Móveis: mesa, bancos, prateleira, cama e barris.
def vela(x,y,z):
    post(x,y,[(z,.36),(z+.1,.36)],iron,6); post(x,y,[(z+.1,.16),(z+.75,.14)],lime,6)
    post(x,y,[(z+.75,.1),(z+1.05,.03)],glass,5)
for j in range(3): box(3.8,-5.6+j*1,2.85,5,.97,.26,oak)
for s in (-1,1): beam((3.8+s*1.9,-4.6,0),(3.8+s*1.9,-4.6,2.75),.42,1.7)
box(3.8,-4.6,1.2,3.6,.26,.28,wood)
vela(3.6,-4.6,2.98)
post(2.4,-5.1,[(2.98,.5),(3.12,.62)],oak,8); post(5.1,-4.1,[(2.98,.26),(3.6,.3)],brass,6)
beam((4.7,-5.3,3.12),(5.7,-5.2,3.12),.5,.36,lime,True)
for y in (-2.3,):
    box(3.8,y,1.6,4.4,1.1,.26,oak)
    for t in (-1,1): box(3.8+t*1.7,y,.75,.3,.9,1.5,wood)
for z in (4.2,6.1):
    box(-7,-3.4,z,1.1,3.6,.2,oak)
    for i in range(5): post(-7,-4.8+i*.7,[(z+.1,.2),(z+.55,.23),(z+.85,.1)],(brass,iron,lime)[(i+int(z))%3],6)
def barril(x,y,r,h):
    post(x,y,[(0,r*.86),(h/2,r),(h,r*.88)],oak,10)
    for q in (.3,h-.5): post(x,y,[(q,r*.99),(q+.2,r)],iron,10)
barril(6.3,-.2,1,2.5); barril(-6.6,-1.3,.85,2.1)
# Cama com a cabeceira na parede oeste.
for s in (-1,1):
    beam((-7.1,6.6+s*1.65,0),(-7.1,6.6+s*1.65,3.7),.36,.36)
    beam((-.9,6.6+s*1.65,0),(-.9,6.6+s*1.65,2.1),.36,.36)
    box(-4,6.6+s*1.65,.95,6.2,.26,.55,oak)
box(-7.1,6.6,2.4,.24,3.1,2,oak); box(-.9,6.6,1.3,.24,3.1,1.1,oak)
box(-4,6.6,1.35,6.1,3.1,.65,lime); box(-3.2,6.6,1.52,4.5,3.3,.58,slate)
beam((-6.2,5.5,1.9),(-6.2,7.7,1.9),1.25,.45,lime,True)
box(1.6,-.6,.04,4.4,3.4,.06,slate)
# Cômoda encostada na divisória, de frente para a cama. As gavetas são malhas à parte.
CX,CY=-5.2,1.15
for s in (-1,1): box(CX+s*1.75,CY,1.95,.2,1.5,3.9,wood)
box(CX,CY-.68,1.95,3.4,.14,3.8,wood)
box(CX,CY+.05,3.98,3.95,1.75,.2,oak)
for z in (.35,1.52,2.69): box(CX,CY,z,3.36,1.44,.14,wood)
vela(CX-1.2,CY,4.08)
box(CX+.8,CY,4.2,1,.75,.24,wood)
flush("CasaAberta_Moveis")

# Uma gaveta. Desliza para +Y.
box(0,.62,0,3.2,.16,.98,oak)
box(0,-.05,-.42,3,1.2,.1,wood)
for s in (-1,1): box(s*1.45,-.05,-.08,.1,1.2,.62,wood)
box(0,-.62,-.08,3,.1,.62,wood)
for s in (-1,1): beam((s*.8,.7,0),(s*.8,.86,0),.24,.24,brass,True)
flush("CasaAberta_Gaveta")

dados={"comoda":[CX,CY,[.96,2.13,3.3]]}
for o in S.collection.objects:
    o.data.calc_loop_triangles(); t=len(o.data.loop_triangles)
    c=[sum(v[i] for v in o.bound_box)/8/M for i in range(3)]
    dados[o.name]={"centro":[round(q,3) for q in c],"tam":[round(d/M,3) for d in o.dimensions],"tri":t}
    print("MALHA",o.name,dados[o.name],flush=True); assert t<=20000
(out/"casa.json").write_text(json.dumps(dados,indent=1))
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/"Casa.blend"),compress=True)
bpy.ops.export_scene.gltf(filepath=str(out/"CasaAberta.glb"),export_format='GLB',export_materials='NONE')
if "--render" in sys.argv:
    from mathutils import Vector
    g=bpy.data.objects["CasaAberta_Gaveta"]
    for i,z in enumerate(dados["comoda"][2]):
        o=g if i==0 else g.copy()
        if i: S.collection.objects.link(o)
        o.location=(CX*M,(CY+(.9 if i==2 else 0))*M,z*M)
    S.render.engine='BLENDER_EEVEE'; S.render.resolution_x,S.render.resolution_y=1100,700
    w=bpy.data.worlds.new("w"); S.world=w; w.color=(.35,.37,.42)
    for p,e in (((3,-1,8),90),((-4,4,8),70)):
        l=bpy.data.lights.new("l",'POINT'); l.energy=e*.6; l.color=(1,.8,.6); lo=bpy.data.objects.new("l",l); lo.location=Vector(p)*M; S.collection.objects.link(lo)
    s=bpy.data.lights.new("s",'SUN'); s.energy=2; so=bpy.data.objects.new("s",s); so.rotation_euler=(.8,.2,.5); S.collection.objects.link(so)
    cam=bpy.data.cameras.new("c"); co=bpy.data.objects.new("c",cam); S.collection.objects.link(co); S.camera=co
    for n,p,q,le in (("fora",(-12,-32,14),(0,0,7),32),("sala",(-6.6,-7.6,8),(5,4,3),17),("quarto",(.8,3.4,7.5),(-6.5,3,1.5),17)):
        co.location=Vector(p)*M; co.rotation_euler=(Vector(q)-Vector(p)).to_track_quat('-Z','Y').to_euler(); cam.lens=le; cam.clip_start=.02
        S.render.filepath=str(out/(n+".png")); bpy.ops.render.render(write_still=True)
