"""Caminho da primeira missão: ponte oeste de pedra, arco em ruína, coluna caída e placa.
Execute com Blender em background e uma pasta de saída. A ponte corre no eixo X, com o piso em z=0."""
import bpy, sys, json
from math import pi, sin, cos
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from kit_vila import *

R=15; NASCE=-17.4   # raio do arco e altura em que ele nasce
def no_vao(x,z,f=0): return (z<=NASCE and abs(x)<R+f) or (z>NASCE and x*x+(z-NASCE)**2<(R+f)**2)

# Abóbada, tímpanos e pés da ponte.
rng.seed(201)
for y,d in ((-4.9,4.9),(0,4.9),(4.9,4.9)): arch(0,y,NASCE,R,1.5,d-.05,stone,20)
for s in (-1,1):
    # Aduelas salientes na face, com chave no topo.
    for j in range(25):
        a,b=j*pi/25+.004,(j+1)*pi/25-.004
        g=2.1 if j==12 else 1.55+rng.uniform(-.1,.16)
        r=R-.12
        panel([(r*cos(a),NASCE+r*sin(a)),((r+g)*cos(a),NASCE+(r+g)*sin(a)),((r+g)*cos(b),NASCE+(r+g)*sin(b)),(r*cos(b),NASCE+r*sin(b))],
              s*(7.55+(.18 if j==12 else rng.uniform(-.04,.04))),.95,stone)
    ruina(-24,24,lambda x:-.3,1.3,1.15,lambda x,z:no_vao(x,z,1.1),s*7.1,-24)
for s in (-1,1):
    for j in range(6):
        z=-26.4+j*1.5
        box(s*(R+1.9+rng.uniform(-.06,.06)),0,z+.74,4.2-j*.06,17.2-j*.1,1.46,stone)
flush("Ponte_Arco")

# Piso de lajes, meio-fio, muretas gastas e pilares.
rng.seed(202)
box(0,0,-.72,75.6,14,1.05,stone)
paving(-38,38,-6.5,6.5,.02,7)
alturas={-1:linha((-36,2.6),(-9,2.6),(-7.4,1.4),(-4,.7),(-1.2,1),(.6,2.6),(36,2.6)),
         1:linha((-36,2.6),(12,2.6),(13.4,1.9),(15.6,1.5),(17.5,2.6),(36,2.6))}
for s in (-1,1):
    topo=alturas[s]
    ruina(-36,36,topo,1.25,.86,None,s*7.15,-.1)
    a=-35.8
    while a<35.6:
        b=min(35.8,a+rng.uniform(2,3.3))
        if min(topo(a),topo((a+b)/2),topo(b))>=2.6:
            beam((a+.03,s*7.15+rng.uniform(-.05,.05),2.72),(b-.03,s*7.15+rng.uniform(-.05,.05),2.72),1.75,.42,stone,True)
        a=b
    for x in (-36.4,-20,20,36.4):
        for j in range(4):
            w=2.15+rng.uniform(-.05,.05)
            beam((x,s*7.15,-.9+j*1.12),(x+rng.uniform(-.03,.03),s*7.15,.2+j*1.12),w,w,stone,True)
        box(x,s*7.15,3.78,2.6,2.6,.42,stone)
        beam((x,s*7.15,3.95),(x,s*7.15,4.6),1.7,1.7,stone,True)
    # Hastes dos lampiões das pontas.
    for x in (-36.4,36.4):
        post(x,s*7.15,[(4.5,.34),(4.75,.2),(7.6,.16),(7.75,.3)],iron,8)
        for z in (7.8,9.15): post(x,s*7.15,[(z,.56),(z+.16,.56)],iron,6)
        for k in range(4):
            c,q=.42*cos(k*pi/2+pi/4),.42*sin(k*pi/2+pi/4)
            beam((x+c,s*7.15+q,7.9),(x+c,s*7.15+q,9.2),.09,.09,iron)
        post(x,s*7.15,[(9.3,.68),(9.95,.12),(10.3,.07)],iron,6)
flush("Ponte_Piso")

# Arco solto de uma casa de guarda antiga, com vão de 7 studs.
rng.seed(203)
for s in (-1,1):
    for j in range(8):
        z=-3+j*1.32
        w=3.3 if j<4 else 2.8
        beam((s*5+rng.uniform(-.08,.08),0,z),(s*5,rng.uniform(-.05,.05),z+1.29),w,w-.3,stone,True)
    box(s*5,0,7.7,3.5,3.3,.55,stone)
arch(0,0,7.95,3.5,1.35,2.5,stone,11)
ruina(-6.6,6.6,linha((-6.6,14.6),(-4.4,14.9),(-1.5,13.6),(1,13.9),(3,12),(6.6,9.6)),2.1,1.05,lambda x,z:(x*x+(z-7.95)**2)**.5<4.75,z0=8)
flush("Ruina_Arco")

# Coluna tombada em tambores e pedras soltas.
rng.seed(204)
for x,y,z,c,giro in ((0,0,1.15,3.6,.05),(4.2,.5,1.12,3.2,.2),(8.2,1.7,1.1,2.7,.46)):
    d=V((cos(giro),sin(giro),0)); u=V((-sin(giro),cos(giro),0)); n=12
    solid([[V((x,y,z))+d*t+q*1.25*(cos(k*2*pi/n)*u+sin(k*2*pi/n)*V((0,0,1))) for k in range(n)]
           for t,q in ((0,.88),(.16,1),(c-.16,.97),(c,.85))],stone)
box(-2.1,-.1,.75,2.6,3.3,1.9,stone)
for x,y,r in ((-4.6,1.6,1),(2.2,-2.3,.85),(5.6,-1.6,.6),(10.9,3.4,.95),(9.7,-.7,.5),(-.4,2.4,.7)): pedra(x,y,r,.1)
flush("Ruina_Coluna")

# Placa de caminho com três tábuas.
rng.seed(205)
log((0,0,-2),(.12,0,8.2),.34,oak,8,.5)
for z,s,c,giro in ((7,1,4.5,.1),(5.65,-1,4.2,-.06),(4.3,1,3.9,-.03)):
    a,b=-.8*s,(c-.9)*s
    pts=[(a,z-.5),(b,z-.52),(b+.75*s,z),(b,z+.5),(a,z+.52)]
    if s<0: pts.reverse()
    panel(pts,-.44,.24,wood)
    for x in (-.18,.22): post(x,-.52,[(z-.06,.09),(z+.06,.09)],iron,6)
for x,y,r in ((.9,.3,.65),(-.75,.5,.55),(.1,-.8,.5)): pedra(x,y,r,0)
flush("Placa")

medidas={}
for o in S.collection.objects:
    o.data.calc_loop_triangles()
    t=len(o.data.loop_triangles)
    assert t<=20000,(o.name,t)
    medidas[o.name]={"c":[round(sum(v[i] for v in o.bound_box)/8/M,3) for i in range(3)],"d":[round(d/M,3) for d in o.dimensions]}
    print("MALHA",o.name,t,medidas[o.name],flush=True)
(out/"caminho.json").write_text(json.dumps(medidas))
bpy.context.preferences.filepaths.save_version=0
bpy.ops.export_scene.gltf(filepath=str(out/"Caminho.glb"),export_format='GLB',export_materials='NONE')

if "--render" in sys.argv:
    o=S.collection.objects
    for n,p in (("Ruina_Arco",(0,40,0)),("Ruina_Coluna",(16,38,0)),("Placa",(-16,38,0))): o[n].location=[c*M for c in p]
    bpy.ops.object.light_add(type='SUN',rotation=(.8,.25,.6)); bpy.context.object.data.energy=3.5
    w=bpy.data.worlds.new("Ceu"); S.world=w; w.node_tree.nodes["Background"].inputs[0].default_value=(.45,.58,.75,1)
    S.render.resolution_x,S.render.resolution_y=1300,700
    for n,p,q,l in (("ponte",(34,-52,6),(0,0,-6),28),("piso",(-46,-3,7),(0,0,0),26),("ruina",(6,14,8),(2,40,5),26)):
        bpy.ops.object.camera_add(location=[c*M for c in p]); c=bpy.context.object
        c.rotation_euler=(V([x*M for x in q])-c.location).to_track_quat('-Z','Y').to_euler(); c.data.lens=l
        S.camera=c; S.render.filepath=str(out/(n+".png")); bpy.ops.render.render(write_still=True)
