"""Santuário da Vigília em ruínas: terraço redondo, arcada quebrada, fonte, pedestais e pórtico.
Execute com Blender em background e uma pasta de saída. O chão fica em z=0 e a entrada olha para -Y."""
import bpy, sys, json
from math import pi, sin, cos, radians as rad
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from kit_vila import *

PISO=1.8
def dir(a): return V((cos(rad(a)),sin(rad(a)),0))
def alto(z): return V((0,0,z))

# Terraço: três degraus e lajes em anéis, com falhas e afundamentos leves.
rng.seed(401)
fiada(22.4,25.2,-5,-2,30,3,.1); fiada(22.4,25.2,-2.02,.6,36,0,.09)
fiada(20.6,23.5,.1,1.2,34,4,.09); fiada(18.6,21.8,.7,PISO,30,1,.09)
fiada(1,18.7,.2,1.35,16,0)
r=18.65
while r>4.6:
    p=max(4.4,r-rng.uniform(2.1,2.7)); n=round(2*pi*r/3.4); g=rng.uniform(0,30)
    for i in range(n):
        a,b=g+i*360/n,g+(i+1)*360/n
        t=PISO-rng.uniform(0,.05)-(.16 if rng.random()<.07 else 0)
        setor(p,r-.05,a+8/r,b-8/r,1.2,t,stone,1,.05)
    r=p
for i in range(9):
    a=rng.uniform(0,360); u=dir(a)*rng.uniform(26.5,30); pedra(u.x,u.y,rng.uniform(.4,1),-.2)
flush("Santuario_Terraco")

# Arcada de doze colunas. Metade dos arcos já caiu.
rng.seed(402)
RAIO=17.3; TOPO=PISO+8.6
inteira={0:1,1:1,2:.55,3:1,4:1,5:1,6:.3,7:1,8:1,9:.75,10:1,11:1}   # altura que sobrou de cada coluna
arcos={11,0,3,4,7,10}                                                     # arco entre a coluna i e a seguinte
def coluna(a,parte):
    u=dir(a); t=V((-u.y,u.x,0)); c=u*RAIO
    def bloco(z0,z1,w): beam(c+alto(z0),c+alto(z1),w,w,stone,True)
    bloco(PISO-.1,PISO+.8,2.9); bloco(PISO+.8,PISO+1.25,2.45)
    z=PISO+1.25; fim=PISO+1.25+6.4*parte
    while z<fim-.05:
        q=min(fim,z+1.6); d=.03
        post(c.x+rng.uniform(-d,d),c.y+rng.uniform(-d,d),[(z,.98),(z+.09,1.06),(q-.09,1.05),(q,.97)],stone,12)
        z=q
    if parte==1:
        post(c.x,c.y,[(fim,1.08),(fim+.5,1.5)],stone,12); bloco(fim+.5,TOPO,3)
    else:
        for k in range(3): pedra(c.x+rng.uniform(-2.8,2.8),c.y+rng.uniform(-2.8,2.8),rng.uniform(.4,.8),PISO)
for i in range(12): coluna(-75+30*i,inteira[i])
def arcada(a,muro):
    # Constrói o arco no plano XZ e gira até o meio do vão. -90 é a entrada.
    i0=len(verts)
    n=13; ra=3.35
    for j in range(n):
        p,q=j*pi/n+.006,(j+1)*pi/n-.006; g=1.55 if j==n//2 else 1.2
        panel([(ra*cos(p),TOPO+ra*sin(p)),((ra+g)*cos(p),TOPO+(ra+g)*sin(p)),((ra+g)*cos(q),TOPO+(ra+g)*sin(q)),(ra*cos(q),TOPO+ra*sin(q))],0,2.1 if j==n//2 else 1.9,stone)
    ruina(-5.2,5.2,muro,1.6,1.05,lambda x,z:x*x+(z-TOPO)**2<(ra+.95)**2,z0=TOPO)
    d=17.3*cos(rad(15)); g=rad(a+90)
    for k in range(i0,len(verts)):
        x,y,z=verts[k]; y-=d
        verts[k]=(x*cos(g)-y*sin(g),x*sin(g)+y*cos(g),z)
cai=lambda s,h=0:linha((-5.2,TOPO+(5.9 if s<0 else 1.6)+h),(-1,TOPO+5.6+h),(1,TOPO+5.6+h),(5.2,TOPO+(5.9 if s>0 else 1.6)+h))
cheio=linha((-5.2,TOPO+6.4),(5.2,TOPO+6.4))
for i in arcos:
    a=-60+30*i if i<11 else -90
    antes,depois=(i-1)%12 in arcos,(i+1)%12 in arcos
    arcada(a,cheio if antes and depois or i==11 else cai(1 if depois else -1))
# Pedaços da arcada caídos do lado de fora e de dentro.
for a,r0 in ((8,21.8),(12,13.6),(105,20.6),(182,22.5),(196,14.5)):
    u=dir(a)*r0; g=rng.uniform(0,pi)
    d=V((cos(g),sin(g),0)); beam(u-d*1.1+alto(PISO+.5),u+d*1.1+alto(PISO+.62),1.5,1.2,stone,True)
flush("Santuario_Arcada")

# Fonte com a pedra da vigília, pedestais, bancos e piras.
rng.seed(403)
fiada(3.5,4.5,PISO-.1,PISO+1.5,14,0,.09); fiada(3.3,4.75,PISO+1.5,PISO+1.95,12,9,.1)
post(0,0,[(PISO-.1,3.55),(PISO+.25,3.55)],stone,14)
def quad(z,w): return [(-w,-w*.8,z),(-w*.8,-w,z),(w*.8,-w,z),(w,-w*.8,z),(w,w*.8,z),(w*.8,w,z),(-w*.8,w,z),(-w,w*.8,z)]
solid([quad(PISO,1.75),quad(PISO+2.6,1.65)],stone); solid([quad(PISO+2.6,1.9),quad(PISO+3.05,1.9)],stone)
for z0,z1,w0,w1 in ((3.05,6.2,1.35,1.22),(6.2,9.2,1.22,1.08),(9.2,11.6,1.08,.9)): solid([quad(PISO+z0+.02,w0),quad(PISO+z1-.02,w1)],stone)
solid([quad(PISO+11.6,1.2),quad(PISO+12.1,1.2)],stone); solid([quad(PISO+12.1,.95),quad(PISO+14.6,.06)],stone)
for k in range(4):
    a=k*90; u=dir(a); t=V((-u.y,u.x,0))
    # Losango da Vigília em latão e a bica logo abaixo.
    z=PISO+7.6; f=u*1.26
    pts=[f+alto(z-1.5),f+t*.72+alto(z),f+alto(z+1.5),f-t*.72+alto(z)]
    for p,q in zip(pts,pts[1:]+pts[:1]): beam(p,q,.2,.22,brass)
    beam(f+alto(z-.75),f+alto(z+.75),.17,.2,brass)
    beam(u*1.3+alto(PISO+3.5),u*2.35+alto(PISO+3.3),.8,.4,stone,True)
for a in (30,90,150):
    u=dir(a); c=u*11.6; t=V((-u.y,u.x,0))
    for z0,z1,w in ((0,.55,3.4),(.55,3.1,2.4),(3.1,3.55,3)): beam(c+alto(PISO+z0),c+alto(PISO+z1),w,w*.86,stone,True)
    f=c-u*1.22
    pts=[f+alto(PISO+1),f+t*.42+alto(PISO+1.85),f+alto(PISO+2.7),f-t*.42+alto(PISO+1.85)]
    for p,q in zip(pts,pts[1:]+pts[:1]): beam(p,q,.13,.14,brass)
for a in (-150,-30,180,0):
    setor(12.6,14.2,a-9,a+9,PISO+1.15,PISO+1.65,stone,3,.07)
    for b in (-6.5,6.5): setor(12.8,14,a+b-1.7,a+b+1.7,PISO-.02,PISO+1.16,stone,1,.05)
for a in (-103.5,-76.5):
    c=dir(a)*27.4
    for z0,z1,w in ((-1.5,.7,2.8),(.7,3.2,1.9),(3.2,3.7,2.5)): beam(c+alto(z0),c+alto(z1),w,w,stone,True)
    post(c.x,c.y,[(3.7,.5),(4,.95),(4.7,1.35),(4.9,1.35),(4.7,1.15),(4.2,.8)],iron,12)
    for i in range(5): log(tuple(c+dir(i*72)*.85+alto(4.45)),tuple(c-dir(i*72+20)*.2+alto(5.4)),.15,wood,6,.2)
flush("Santuario_Fonte")

# Pórtico do caminho: dois pilares largos e um arco; um dos lados perdeu o alto.
rng.seed(404)
for s in (-1,1):
    x=6.1*s
    for j in range(8):
        w=3.6 if j<2 else 3
        beam((x+rng.uniform(-.05,.05),0,-3+j*1.35),(x,rng.uniform(-.05,.05),-3+j*1.35+1.32),w,w-.3,stone,True)
    box(x,0,8,3.5,3.3,.55,stone)
arch(0,0,8.25,4.45,1.45,2.6,stone,13)
ruina(-7.6,7.6,linha((-7.6,15.8),(-2,15.8),(1.5,14.6),(4,12.8),(7.6,10.4)),2.2,1.1,lambda x,z:x*x+(z-8.25)**2<5.75**2,z0=8.3)
for x in (-7,-3.4): box(x,0,16.4,1.7,2.4,1.3,stone)
for x,y,r in ((8.8,1.2,.9),(7.5,-2.6,.7),(9.6,-.9,.5),(-8.6,1.5,.6)): pedra(x,y,r,-.1)
flush("Santuario_Portico")

medidas={}
for o in S.collection.objects:
    o.data.calc_loop_triangles(); t=len(o.data.loop_triangles)
    assert t<=20000,(o.name,t)
    medidas[o.name]={"c":[round(sum(v[i] for v in o.bound_box)/8/M,3) for i in range(3)],"d":[round(d/M,3) for d in o.dimensions]}
    print("MALHA",o.name,t,medidas[o.name],flush=True)
(out/"santuario.json").write_text(json.dumps(medidas))
bpy.context.preferences.filepaths.save_version=0
bpy.ops.export_scene.gltf(filepath=str(out/"Santuario.glb"),export_format='GLB',export_materials='NONE')

if "--render" in sys.argv:
    S.collection.objects["Santuario_Portico"].location=(0,-42*M,0)
    bpy.ops.object.light_add(type='SUN',rotation=(.8,.25,.6)); bpy.context.object.data.energy=3.2
    w=bpy.data.worlds.new("Ceu"); S.world=w; w.node_tree.nodes["Background"].inputs[0].default_value=(.45,.58,.75,1)
    S.render.resolution_x,S.render.resolution_y=1100,760
    for n,p,q,l in (("entrada",(9,-66,13),(0,-10,5),30),("alto",(30,-36,30),(0,0,3),28),("dentro",(2,-13,8.5),(0,6,6),20)):
        bpy.ops.object.camera_add(location=[c*M for c in p]); c=bpy.context.object
        c.rotation_euler=(V([x*M for x in q])-c.location).to_track_quat('-Z','Y').to_euler(); c.data.lens=l; c.data.clip_start=.02
        S.camera=c; S.render.filepath=str(out/(n+".png")); bpy.ops.render.render(write_still=True)
