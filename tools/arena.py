"""Arena do chefe dos bandidos: ruína circular de pedra, portal, trono, braseiro, piso e portão.
Execute com Blender em background e uma pasta de saída. Frente em -Y (lado de dentro da arena).
Madeira, pedra e ferro usam as texturas da forja. A pele do trono recebe tecido e cor no Studio."""
import bpy, sys, json
from math import pi, sin, cos
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from kit_vila import *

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

# Muros de 13 studs entre os contrafortes: alto, desabado e com janela.
rng.seed(101)
ruina(-6.5,6.5,linha((-6.5,12.2),(-3,12.6),(-1,10.4),(2,9.8),(4,11.6),(6.5,11.2)))
for x in (-5.4,-3.3): box(x,0,12.7,1.5,2.2,1.5,stone)
flush("Muro_Alto")
rng.seed(102)
ruina(-6.5,6.5,linha((-6.5,9.4),(-4.6,8),(-3,4.6),(-.5,2.6),(2.4,2.2),(4.4,5),(6.5,7.4)))
for x,y,r in ((-1.8,-2.1,.95),(.4,-2.5,.7),(1.7,-1.8,1.15),(3.3,-2.3,.6),(-.4,2.2,1.2),(2.2,2.6,.9),(.6,0,.8)):
    pedra(x,y,r,.3 if y else 2.6)
flush("Muro_Caido")
rng.seed(103)
ruina(-6.5,6.5,linha((-6.5,11),(-3.5,13.2),(3,13.4),(4.6,11),(6.5,9.6)),vao=lambda x,z: abs(x)<2.4 and 4.6<z<10.3,quebras=(-2.4,2.4))
arch(0,0,8.4,1.9,1.05,2.7,stone,9)
for s in (-1,1): box(s*2.4,0,6.4,1,2.7,4,stone)
box(0,-.1,4.4,6,3,.6,stone)
flush("Muro_Janela")

# Contraforte. No mapa ele pode ficar mais fundo para variar a altura.
rng.seed(104)
for j in range(12):
    z=-3+j*1.35
    w=(3.7 if j<4 else 3.1)+rng.uniform(-.12,.12)
    beam((rng.uniform(-.07,.07),rng.uniform(-.07,.07),z),(0,0,z+1.32),w,w+.2,stone,True)
box(0,0,13.45,4,4.1,.6,stone)
beam((0,0,13.7),(.1,0,14.7),2.8,2.9,stone,True)
flush("Contraforte")

# Portal de entrada, com vão livre de 11 studs.
rng.seed(105)
for s in (-1,1):
    for j in range(10):
        z=-3+j*1.3
        w=(4 if j<4 else 3.4)
        beam((s*7.3+rng.uniform(-.06,.06),0,z),(s*7.3,0,z+1.27),w,w+.3,stone,True)
    box(s*7.3,0,10.2,4.3,4.4,.7,stone)
arch(0,0,10.4,5.55,1.7,3.3,stone,13)
ruina(-9,9,linha((-9,15.2),(-6,18.4),(-2,19.4),(2,19),(4.5,17),(9,13.4)),2.5,1.15,lambda x,z: (x*x+(z-10.4)**2)**.5<7.1,z0=10.6)
beam((0,-1.9,16.1),(0,1.9,16.1),1.9,2.3,stone,True)
# Troféus de guerra: escudos de madeira sobre lanças cruzadas.
for s in (-1,1):
    x=s*7.3
    for q in (-1,1): log((x-q*1.9,-2.15,3.6),(x+q*1.9,-2.3,9.4),.13,oak,6,.8,.02)
    panel([(x+1.7*cos(k*pi/8),6.7+1.7*sin(k*pi/8)) for k in range(16)],-2.55,.26,oak)
    panel([(x+.48*cos(k*pi/5),6.7+.48*sin(k*pi/5)) for k in range(10)],-2.75,.3,iron)
    for z in (5.8,7.6): box(x,-2.72,z,2.7,.1,.24,iron)
flush("Portal")

# Trono do chefe sobre um estrado de pedra.
rng.seed(106)
for w,d,z,h in ((17,10,.0,1.5),(13,7,.75,1.5)):
    y=5-d/2
    for j in range(int(d/1.65)):
        a=-w/2
        while w/2-a>.1:
            b=min(w/2,a+rng.uniform(1.9,3.4))
            if w/2-b<1: b=w/2
            yy=y-d/2+(j+.5)*d/int(d/1.65)
            box((a+b)/2,yy,z,b-a-.04,d/int(d/1.65)-.04,h+rng.uniform(-.04,.04),stone)
            a=b
B=1.5
for s in (-1,1):
    for y in (-.6,3.2): log((s*2.3,y,B-.2),(s*2.35,y,B+(4.4 if y<0 else 9.8)),.46,oak,8,.0 if y<0 else 1.5)
    log((s*2.35,-1.2,B+4.2),(s*2.35,3.4,B+4.5),.42,wood,8)
    log((s*2.3,-.6,B+1.7),(s*2.3,3.2,B+1.7),.28,wood,7)
for y in (-.6,3.2): log((-2.5,y,B+2.2),(2.5,y,B+2.2),.34,wood,7)
for j in range(5): box(0,-.75+j*.92,B+2.65,4.7,.88,.34,oak)
for j in range(5): box((j-2)*.92,3.15,B+5.9-.0,.86,.36,6.4+(1.5-abs(j-2)*.7),oak)
for z in (4.6,8.3): box(0,2.9,B+z,5,.2,.4,iron)
# Leque de estacas atrás do encosto.
for j in range(7):
    a=(j-3)*.27
    log((sin(a)*1.2,3.9,B+3),(sin(a)*(10.4-abs(j-3)*.5),4.1,B+cos(a)*(11.6-abs(j-3)*.4)),.24,oak if j%2 else wood,7,1.2)
panel([(1.35*cos(k*pi/8),B+10+1.35*sin(k*pi/8)) for k in range(16)],3.1,.3,iron)
panel([(.95*cos(k*pi/8),B+10+.95*sin(k*pi/8)) for k in range(16)],2.95,.3,oak)
panel([(.35*cos(k*pi/5),B+10+.35*sin(k*pi/5)) for k in range(10)],2.8,.3,iron)
flush("Trono_Base")
def pele(a,b):
    # Desce do encosto, cobre o assento e cai na frente.
    u=(2*a-1); t=b*3
    larg=1.95+.28*sin(b*17)+.18*sin(b*31)
    if t<1.2: p=(u*larg,2.72-.12*cos(u*2),B+8-(t/1.2)*4.95)
    elif t<2.2: p=(u*larg,2.7-(t-1.2)*3.95,B+2.98+.1*cos(u*3))
    else: p=(u*larg*.92,-1.27-.12*cos(u*4),B+2.95-(t-2.2)*2.6*(1-.25*abs(sin(a*4*pi))))
    return p,(0,-1,.6)
sheet(pele,12,24,.14)
flush("Trono_Pele")

# Braseiro de ferro com carvão.
rng.seed(107)
for j in range(3):
    a=j*2*pi/3+pi/2
    beam((1.75*cos(a),1.75*sin(a),-.3),(1.05*cos(a),1.05*sin(a),3.6),.24,.24,iron)
    beam((1.05*cos(a),1.05*sin(a),3.5),(1.75*cos(a),1.75*sin(a),5.1),.22,.22,iron)
for z in (1.3,): 
    for j in range(12):
        a,b=j*pi/6,(j+1)*pi/6
        beam((1.42*cos(a),1.42*sin(a),z),(1.42*cos(b),1.42*sin(b),z),.14,.14,iron)
post(0,0,[(3,.5),(3.25,1.1),(3.9,1.6),(4.45,1.75),(4.6,1.85)],iron,14)
for j in range(9):
    a=j*2.4; r=.42*j**.5
    pedra(r*cos(a),r*sin(a),.38,4.6)
flush("Braseiro")

# Piso: disco de lajes gastas no centro e uma borda externa falhada.
rng.seed(108)
def laje(r1,r2,a,b,top):
    g=.05
    p=[(r1+g,a+g/r1),(r2-g,a+g/r2),(r2-g,(a+b)/2),(r2-g,b-g/r2),(r1+g,b-g/r1),(r1+g,(a+b)/2)]
    ring=[(r*cos(t),r*sin(t)) for r,t in p]
    cx=sum(x for x,_ in ring)/6; cy=sum(y for _,y in ring)/6
    solid([[(cx+(x-cx)*q,cy+(y-cy)*q,z) for x,y in ring] for z,q in ((top-.8,1),(top-.07,1),(top,.95))],stone)
post(0,0,[(-.6,2.6),(.13,2.6),(.22,2.45)],stone,16)
r=2.75
for k,w in enumerate((2.1,2.3,1.5,2.4,2.4,2.2,1.6)):
    n=max(8,round(2*pi*(r+w/2)/(2.9 if w>2 else 2.1))); f=rng.uniform(0,1)
    for j in range(n):
        if rng.random()<(0,.02,.03,.07,.12,.22,.1)[k]: continue
        laje(r,r+w,(j+f)*2*pi/n,(j+f+1)*2*pi/n,.16+rng.uniform(-.07,.05))
    r+=w
flush("Piso_Centro")

# Portão no fundo do acampamento, com vão livre de 9 studs.
rng.seed(109)
for s in (-1,1):
    log((s*5.3,0,-3),(s*5.2,0,15),.85,oak,9,1.6)
    log((s*6.2,.7,-3),(s*6.3,.7,11.4),.62,wood,8,1.5)
    log((s*5.2,0,8.6),(s*2.9,0,12),.3,oak,7)
log((-7,0,12.4),(7,0,12.6),.62,wood,8)
log((-6.3,-.1,14),(6.3,-.1,13.9),.4,oak,8)
for x in (-3.6,-1.8,0,1.8,3.6): log((x,-.05,13.7),(x+rng.uniform(-.2,.2),-.05,16.2),.27,oak if x else wood,7,1.1)
for s in (-1,1):
    for z in (12,14.2): post(s*5.2,0,[(z-.35,1.02),(z+.75,1.0)],lime,9)
panel([(1.9*cos(k*pi/9),12.6+1.9*sin(k*pi/9)) for k in range(18)],-.85,.3,oak)
panel([(.55*cos(k*pi/5),12.6+.55*sin(k*pi/5)) for k in range(10)],-1.05,.34,iron)
flush("Portao")

# Estacas inclinadas para dentro do vão dos muros.
rng.seed(110)
for j in range(6):
    x=-4.5+j*1.8+rng.uniform(-.3,.3)
    log((x,1.4,-1.5),(x+rng.uniform(-.5,.5),-1.7,rng.uniform(4.8,6.2)),.33,oak if j%2 else wood,7,1.2)
log((-5.4,.05,2.1),(5.4,.05,2.2),.28,wood,7)
flush("Estacas")

medidas={}
for o in S.collection.objects:
    if o.name.endswith("Pele"):
        for p in o.data.polygons: p.use_smooth=True
    o.data.calc_loop_triangles()
    t=len(o.data.loop_triangles)
    assert t<=20000
    medidas[o.name]={"c":[round(sum(v[i] for v in o.bound_box)/8/M,3) for i in range(3)],"d":[round(d/M,3) for d in o.dimensions]}
    print("MALHA",o.name,t,medidas[o.name],flush=True)
(out/"arena.json").write_text(json.dumps(medidas))
bpy.context.preferences.filepaths.save_version=0
bpy.ops.export_scene.gltf(filepath=str(out/"Arena.glb"),export_format='GLB',export_materials='NONE')

if "--render" in sys.argv:
    # Prévia com a disposição usada no mapa.
    base={o.name:o for o in list(S.collection.objects)}
    pele_m=bpy.data.materials.new("Pele"); pele_m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value=(.16,.1,.06,1)
    base["Trono_Pele"].data.materials.clear(); base["Trono_Pele"].data.materials.append(pele_m)
    def por(nome,a,r,z=0):
        # a em graus, 0 = entrada. Frente voltada para o centro.
        o=base[nome].copy(); S.collection.objects.link(o)
        t=radians(a); o.location=(r*cos(t)*M,r*sin(t)*M,z*M); o.rotation_euler=(0,0,t-pi/2)
    tipos="P A J C A J C A J A J A C A J C A J".split()
    nome={"A":"Muro_Alto","J":"Muro_Janela","C":"Muro_Caido","P":"Portal"}
    for j,t in enumerate(tipos):
        por(nome[t],j*20,40)
        if j not in (0,17): por("Contraforte",j*20+10,40.6,-(j*37%5)*.8)
        if t=="C": por("Estacas",j*20,43)
    por("Trono_Base",180,33); por("Trono_Pele",180,33)
    for a in (40,140,220,320): por("Braseiro",a,34)
    por("Portao",0,58)
    for n,o in base.items():
        if n!="Piso_Centro": o.hide_render=True
    bpy.ops.mesh.primitive_plane_add(size=120,location=(0,0,0))
    chao=bpy.data.materials.new("Chao"); chao.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value=(.16,.12,.08,1)
    bpy.context.object.data.materials.append(chao)
    bpy.ops.object.light_add(type='SUN',rotation=(.7,.3,.9)); bpy.context.object.data.energy=3.5
    w=bpy.data.worlds.new("Ceu"); S.world=w; w.node_tree.nodes["Background"].inputs[0].default_value=(.45,.58,.75,1)
    S.render.resolution_x,S.render.resolution_y=1300,700
    for n,p,q,l in (("vista",(52,-26,34),(-8,2,2),28),("trono",(-8,-6,7),(-36,0,6),30),("entrada",(74,6,8),(30,0,7),28)):
        bpy.ops.object.camera_add(location=[c*M for c in p]); c=bpy.context.object
        c.rotation_euler=(V([x*M for x in q])-c.location).to_track_quat('-Z','Y').to_euler(); c.data.lens=l
        S.camera=c; S.render.filepath=str(out/(n+".png")); bpy.ops.render.render(write_still=True)
