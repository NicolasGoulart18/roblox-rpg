"""Quebra-mar da enseada: escada na encosta, calçada de pedra, ponta redonda, rochas e vara de pesca.
Execute com Blender em background e uma pasta de saída. O mar fica em z=0 e o molhe avança para -Y."""
import bpy, sys, json
from math import pi, sin, cos, radians as rad
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from kit_vila import *

TOPO=4            # altura da calçada sobre o mar
PONTA=-51         # centro da ponta redonda
VAOS=(-90,-10,-170) # onde ficam as varas, em graus
def longe(a,b): return abs((a-b+180)%360-180)
def mover(i0,dy):
    for i in range(i0,len(verts)):
        x,y,z=verts[i]; verts[i]=(x,y+dy,z)

# Corpo: miolo, muros laterais, calçada e murada do lado do mar aberto.
rng.seed(501)
box(0,-21,-2.7,8.2,44,12.6,stone)
for x in (-4.3,4.3): course(x,-43.5,.6,-2.6,1.3,1.7,5)
paving(-3.7,3.7,-43.5,.6,TOPO+.02,19)
for a,b in ((-41,-25),(-20,-3)): course(4.45,a,b,TOPO-.05,.85,1.25,2)
for a,b in ((-39,-34),(-14,-9)): course(-4.5,a,b,TOPO-.05,.8,1.1,1)
i0=len(verts)
post(0,0,[(-9,9.2),(TOPO-.35,8.9)],stone,20)
for j in range(5): fiada(7.6,9.7-.03*j,-2.6+1.3*j,-1.33+1.3*j,20,9*(j%2),.09)
r=8.0
while r>1.9:
    p=max(1.6,r-rng.uniform(1.9,2.3)); n=max(6,round(2*pi*r/3.1)); g=rng.uniform(0,30)
    for i in range(n): setor(p,r-.05,g+i*360/n+7/r,g+(i+1)*360/n-7/r,TOPO-.6,TOPO+.02-rng.uniform(0,.05),stone,1,.05)
    r=p
for i in range(18):
    a=i*20+10
    if longe(a,90)<40 or any(longe(a,v)<14 for v in VAOS): continue
    setor(8.2,9.75,a-9.6,a+9.6,TOPO-.05,TOPO+1.15+rng.uniform(-.08,.08),stone,2,.1)
mover(i0,PONTA)
flush("Molhe_Corpo")

# Escada de dezesseis degraus, com muretas que acompanham a descida.
rng.seed(502)
for i in range(16):
    y=.62+1.25*i; z=TOPO+i+1
    for x1,x2 in ((-3.6,rng.uniform(-.9,.9)),):
        for a,b in ((x1,x2),(x2,3.6)): beam((a+.03,y+.1,z-1.1),(b-.03,y+.1,z-1.1),1.5,2.2-rng.uniform(0,.05),stone,True)
for s in (-1,1):
    for i in range(8):
        y=1.2+2.5*i; z=TOPO+2*i+1.6
        beam((4.4*s+rng.uniform(-.05,.05),y-1.2,z-.6),(4.4*s,y+1.22,z-.6),1.5,3.6,stone,True)
    box(4.4*s,.0,TOPO+1.4,1.9,1.9,3.4,stone); box(4.4*s,.0,TOPO+3.3,2.2,2.2,.45,stone)
paving(-3.6,3.6,20.6,25,TOPO+16.02,2)
flush("Molhe_Escada")

# Rochas soltas que quebram a onda.
rng.seed(503)
for s in (-1,1):
    y=-1.5
    while y>-43:
        for f in (0,1):
            r=rng.uniform(1.2,2.2)-(.2*f); pedra(s*(5.7+f*2.1+rng.uniform(-.3,.5)),y+rng.uniform(-.8,.8),r,rng.uniform(-1.3,.2)-f*1.1)
        y-=rng.uniform(2,3)
for i in range(30):
    a=i*12+rng.uniform(-4,4)
    if longe(a,90)<30: continue
    for f in (0,1):
        d=10.6+f*2.3+rng.uniform(-.3,.5); baixo=any(longe(a,v)<16 for v in VAOS)
        pedra(d*cos(rad(a)),PONTA+d*sin(rad(a)),rng.uniform(1.2,2.1),(-2.6 if baixo else rng.uniform(-1.4,.1))-f)
flush("Molhe_Rochas")

# Madeira e ferro: lampião da ponta, cabeços, caixotes, barris, varal de peixe e balde.
rng.seed(504)
for z0,z1,w in ((-.1,.6,2.6),(.6,1.5,1.9)): box(0,PONTA,TOPO+(z0+z1)/2,w,w,z1-z0,stone)
log((0,PONTA,TOPO+1.3),(0,PONTA,TOPO+10.6),.42,wood,10,0,.02)
beam((0,PONTA,TOPO+9.6),(0,PONTA-2.4,TOPO+9.6),.34); beam((0,PONTA,TOPO+8.1),(0,PONTA-1.5,TOPO+9.5),.26)
beam((0,PONTA-2.1,TOPO+9.5),(0,PONTA-2.1,TOPO+8.7),.1,.1,iron)
for z,r in ((8.6,.75),(6.95,.62)): post(0,PONTA-2.1,[(TOPO+z,r),(TOPO+z+.16,r*(.45 if z>8 else 1))],iron,8)
for k in range(4):
    a=k*pi/2+pi/4; beam((.5*cos(a),PONTA-2.1+.5*sin(a),TOPO+7),(.5*cos(a),PONTA-2.1+.5*sin(a),TOPO+8.65),.1,.1,iron)
for y in (-6,-17,-30):
    log((-4.4,y,TOPO-1),(-4.4,y,TOPO+2.1),.46,wood,9,0,.03); post(-4.4,y,[(TOPO+1.3,.53),(TOPO+1.55,.53)],iron,10)
for a,b in ((-6,-17),(-17,-30)): rope((-4.4,a,TOPO+1.75),(-4.4,b,TOPO+1.75),1,.16)
def caixote(x,y,w,h,g,z=TOPO):
    c,s=cos(g),sin(g)
    def p(a,b,q): return (x+a*c-b*s,y+a*s+b*c,z+q)
    beam(p(-w/2+.08,0,h/2),p(w/2-.08,0,h/2),w-.16,h-.12,oak)
    for a in (-1,1):
        for b in (-1,1): beam(p(a*w/2,b*w/2,0),p(a*w/2,b*w/2,h),.2)
        for q in (.12,h-.12): beam(p(-w/2,a*w/2,q),p(w/2,a*w/2,q),.17); beam(p(a*w/2,-w/2,q),p(a*w/2,w/2,q),.17)
caixote(2.5,-27,1.9,1.7,.2); caixote(2.6,-29.3,1.7,1.6,-.15); caixote(2.5,-28.1,1.4,1.3,.5,TOPO+1.72)
def barril(x,y):
    post(x,y,[(TOPO,.72),(TOPO+.6,.88),(TOPO+1.2,.93),(TOPO+1.8,.88),(TOPO+2.4,.72)],oak,12)
    for z in (.35,1,1.5,2.05): post(x,y,[(TOPO+z,.93 if 1<=z<=1.5 else .88),(TOPO+z+.14,.95 if 1<=z<=1.5 else .88)],iron,12)
barril(2.7,-11.6); barril(2.2,-13.4)
# Varal com peixes secando, encostado na murada.
for y in (-32,-38): log((2.9,y,TOPO),(2.9,y,TOPO+4.6),.16,wood,7)
beam((2.9,-31.6,TOPO+4.4),(2.9,-38.4,TOPO+4.4),.17)
for i in range(7):
    y=-32.7-.77*i; z=TOPO+4.25
    solid([[(2.9+w*.35*q,y+w*p,z-h) for p,q in ((-1,0),(0,-1),(1,0),(0,1))] for h,w in ((0,.05),(.3,.2),(.8,.3),(1.3,.16),(1.45,.07),(1.75,.26))],slate)
# Rolos de corda e balde na ponta.
for x,y in ((-2.7,-24),(5.4,PONTA+4.6)):
    for j in range(3):
        q=[(x+(.95-.08*j)*cos(k*pi/6),y+(.95-.08*j)*sin(k*pi/6),TOPO+.14+.22*j) for k in range(13)]; curve(q,.24,lime)
post(-4.6,PONTA+3.4,[(TOPO,.5),(TOPO+1.1,.68)],oak,12); post(-4.6,PONTA+3.4,[(TOPO+.8,.68),(TOPO+.92,.69)],iron,12)
flush("Molhe_Apetrechos")

# Vara fixa: forquilha, vara curva e carretel. A origem é o pé e a ponta olha para o mar.
rng.seed(505)
log((0,0,-.1),(0,-.1,1.5),.2,wood,8); beam((0,-.1,1.35),(.34,-.18,1.95),.17); beam((0,-.1,1.35),(-.34,-.18,1.95),.17)
pts=[(0,1.6,.7),(0,-.15,1.62),(0,-2.4,2.95),(0,-4.8,4.2),(0,-7,5.1),(0,-8.6,5.45)]
for (a,b),w in zip(zip(pts,pts[1:]),(.24,.21,.17,.13,.09)): log(a,b,w/2,oak,7,0,0)
beam((-.26,.55,1.05),(.26,.55,1.05),.42,.42,iron,True); beam((.26,.55,1.05),(.5,.55,1.3),.08,.08,iron)
flush("Molhe_Vara")

medidas={}
for o in S.collection.objects:
    o.data.calc_loop_triangles(); t=len(o.data.loop_triangles)
    assert t<=20000,(o.name,t)
    medidas[o.name]={"c":[round(sum(v[i] for v in o.bound_box)/8/M,3) for i in range(3)],"d":[round(d/M,3) for d in o.dimensions]}
    print("MALHA",o.name,t,medidas[o.name],flush=True)
(out/"molhe.json").write_text(json.dumps(medidas))
bpy.context.preferences.filepaths.save_version=0
bpy.ops.export_scene.gltf(filepath=str(out/"Molhe.glb"),export_format='GLB',export_materials='NONE')

if "--render" in sys.argv:
    v=S.collection.objects["Molhe_Vara"]
    for a in VAOS:
        c=v.copy(); S.collection.objects.link(c); c.location=(8.7*cos(rad(a))*M,(PONTA+8.7*sin(rad(a)))*M,TOPO*M); c.rotation_euler=(0,0,rad(a+90))
    v.hide_render=True
    bpy.ops.mesh.primitive_plane_add(size=60,location=(0,-10,0)); m=bpy.data.materials.new("Mar"); m.diffuse_color=(.05,.2,.25,1)
    m.node_tree.nodes["Principled BSDF"].inputs[0].default_value=(.04,.16,.2,1); bpy.context.object.data.materials.append(m)
    bpy.ops.object.light_add(type='SUN',rotation=(.8,.25,.6)); bpy.context.object.data.energy=3.2
    w=bpy.data.worlds.new("Ceu"); S.world=w; w.node_tree.nodes["Background"].inputs[0].default_value=(.45,.58,.75,1)
    S.render.resolution_x,S.render.resolution_y=1100,760
    for n,p,q,l in (("lado",(-46,-62,22),(0,-24,4),30),("escada",(-9,-30,11),(1,6,10),24),("ponta",(-1,-30,11),(0,-54,4),24)):
        bpy.ops.object.camera_add(location=[c*M for c in p]); c=bpy.context.object
        c.rotation_euler=(V([x*M for x in q])-c.location).to_track_quat('-Z','Y').to_euler(); c.data.lens=l; c.data.clip_start=.02
        S.camera=c; S.render.filepath=str(out/(n+".png")); bpy.ops.render.render(write_still=True)
