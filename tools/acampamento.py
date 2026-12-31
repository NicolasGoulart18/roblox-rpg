"""Acampamento dos bandidos: paliçada, tendas, torre, fogueira, carroça e estandarte.
Execute com Blender em background e uma pasta de saída. Frente em -Y.
Madeira e pedra usam as texturas da forja. As lonas recebem cor e tecido no Studio."""
import bpy, sys, json
from math import pi, sin, cos, atan2
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from kit_vila import *

def log(a,b,r,k=wood,n=8,tip=0,wob=.05):
    # Tronco irregular entre dois pontos. Com tip, termina em ponta talhada.
    a,b=V(a),V(b)
    d=(b-a).normalized()
    u=d.cross(V((0,0,1)) if abs(d.z)<.9 else V((1,0,0))).normalized()
    v=d.cross(u).normalized()
    if u.cross(v).dot(d)<0: v=-v
    L=(b-a).length
    marks=[(0,r*1.04),(L*.35,r),(L*.7,r*.95),(L,r*.9)]
    if tip: marks.append((L+tip,r*.12))
    rings=[]
    for t,q in marks:
        c=a+d*t+u*rng.uniform(-wob,wob)+v*rng.uniform(-wob,wob)
        rings.append([c+q*rng.uniform(.93,1.05)*(cos(j*2*pi/n)*u+sin(j*2*pi/n)*v) for j in range(n)])
    solid(rings,k)

def sheet(fn,nu,nv,th=.07):
    # Pano com espessura: fn(u,v) em 0..1 devolve o ponto e a normal aproximada.
    i=len(verts); w=nv+1
    for lado in (0,1):
        for a in range(nu+1):
            for b in range(nv+1):
                p,n=fn(a/nu,b/nv)
                verts.append(tuple(V(p)-V(n).normalized()*th*lado))
    off=(nu+1)*w
    at=lambda a,b: i+a*w+b
    for a in range(nu):
        for b in range(nv):
            q=[at(a,b),at(a+1,b),at(a+1,b+1),at(a,b+1)]
            face(q,lime); face([x+off for x in q[::-1]],lime)
    borda=[at(a,0) for a in range(nu+1)]+[at(nu,b) for b in range(1,nv+1)]
    borda+=[at(a,nv) for a in range(nu-1,-1,-1)]+[at(0,b) for b in range(nv-1,0,-1)]
    for x,y in zip(borda,borda[1:]+borda[:1]): face([y,x,x+off,y+off],lime)

def rope(a,b,sag=.25,w=.09):
    a,b=V(a),V(b)
    curve([a.lerp(b,t/4)-V((0,0,sag*sin(pi*t/4))) for t in range(5)],w,lime)

# Paliçada: dois trechos de 12 studs, com alturas e folgas diferentes.
for nome,semente in (("A",1),("B",7)):
    rng.seed(semente)
    for j in range(9):
        x=-6+(j+.5)*12/9
        h=rng.uniform(10.2,12.4)
        log((x,rng.uniform(-.1,.1),-3),(x+rng.uniform(-.2,.2),rng.uniform(-.25,.25),h),rng.uniform(.62,.74),oak if j%4==1 else wood,8,1.7)
    for z in (3,8.4):
        log((-6.1,.85,z+rng.uniform(-.15,.15)),(6.1,.85,z+rng.uniform(-.15,.15)),.32,oak,7)
        for x in (-4,0,4.1): post(x,.35,[(z-.42,.98),(z+.42,.98)],lime,8)
    for x in (-4.6,4.6): log((x,4.4,-1),(x,.9,8),.3,oak,7)
    flush("Palicada_"+nome)

# Tenda: lona com caimento, fundo fechado e abas presas na frente.
rng.seed(21)
H,W,D=8.4,5.8,6.6
def perfil(u,y):
    # u de -1 a 1 entre as duas barras no chão.
    t=abs(u); v=(y+D)/(2*D)
    topo=H-.45*sin(pi*v)
    z=topo*(1-t)-(.75+.18*sin(v*3*pi))*sin(pi*t)*(1 if t>.04 else 0)
    x=u*(W+.25*cos(v*4*pi)*t)
    return x,max(.02,z)
def telha(a,b):
    u=2*a-1; y=-D+2*D*b
    x,z=perfil(u,y)
    return (x,y,z),((1 if u>0 else -1)*(.8 if abs(u)>.02 else 0),0,.6)
sheet(telha,20,14)
def fundo(a,b):
    u=1.9*a-.95
    x,z=perfil(u,D-.3)
    return (x,D-.35+.18*sin(a*5*pi)*(1-b),z*b+.02),(0,1,0)
sheet(fundo,14,6)
for s in (-1,1):
    def aba(a,b,s=s):
        u=s*(.95-.5*a)
        x,z=perfil(u,-D+.3)
        puxa=a*(1-abs(b-.42))*1.5
        return (x+s*puxa*.8,-D+.25-puxa-.2*sin(a*3*pi),z*b*.985+.03),(0,-1,0)
    if s<0: sheet(aba,8,8)
    else: sheet(lambda a,b: aba(1-a,b),8,8)
flush("Tenda_Lona")
for y in (-D+.45,D-.75):
    for s in (-1,1):
        x,_=perfil(s*.99,y)
        log((x,y,-.6),(-s*.75,y,H+1.15),.2,oak,7)
log((0,-D-.9,H-.15),(0,D+.7,H-.15),.21,oak,7,0,.02)
for s in (-1,1):
    for y in (-D,-D/3,D/3,D):
        log((s*(W+1.9),y*1.1,-.5),(s*(W+2.3),y*1.1,1),.12,wood,6)
        rope((s*(W-2),y,3),(s*(W+2.2),y*1.1,.75),.1)
flush("Tenda_Madeira")

# Torre de vigia, com escada nos fundos e cobertura de lona.
rng.seed(33)
P=13
for sx in (-1,1):
    for sy in (-1,1):
        log((sx*5.2,sy*5.2,-3),(sx*4,sy*4,21.2),.46,wood,8)
for z0,z1 in ((.8,6.2),(6.6,12)):
    for s in (-1,1):
        e=lambda z: 5.2-1.2*(z+3)/24.2
        log((-e(z0),s*e(z0),z0),(e(z1),s*e(z1),z1),.24,oak,6)
        log((e(z0),s*(e(z0)+.35),z0),(-e(z1),s*(e(z1)+.35),z1),.24,oak,6)
        log((s*e(z0),-e(z0),z0),(s*e(z1),e(z1),z1),.24,oak,6)
        log((s*(e(z0)+.35),e(z0),z0),(s*(e(z1)+.35),-e(z1),z1),.24,oak,6)
for s in (-1,1): log((-5.7,s*4.1,P-.55),(5.7,s*4.1,P-.55),.36,wood,8)
for j in range(10):
    y=-5.1+(j+.5)*10.2/10
    if j>=8:
        for s in (-1,1): box(s*3.4,y,P,3.6,.96,.3,oak)
    else: box(rng.uniform(-.2,.2),y,P,10.6,.96,.3,oak)
for lado in range(4):
    a=lado*pi/2
    def g(x,y): return (x*cos(a)-y*sin(a),x*sin(a)+y*cos(a))
    for j in range(8):
        x=-4.2+j*1.2
        if lado==2 and abs(x)<1.7: continue
        q=g(x,-4.75)
        log((*q,P),(*q,P+rng.uniform(3.2,3.9)),.34,oak if j%3 else wood,6,.5)
    if lado!=2: log((*g(-4.9,-4.4),P+2.3),(*g(4.9,-4.4),P+2.3),.22,wood,6)
for s in (-1,1): log((s*1.1,8.2,-1),(s*1.1,4.9,P+2.6),.22,oak,7)
for j in range(11):
    z=.6+j*1.2; y=8.2-3.3*(z+1)/(P+3.6)
    log((-1.35,y,z),(1.35,y,z),.14,wood,6,0,.02)
log((0,-5.6,24.2),(0,5.6,24.2),.24,oak,7)
for s in (-1,1):
    log((0,s*4.1,20),(0,s*4.1,24.3),.26,oak,7)
    log((-4.6,s*4.1,20.4),(4.6,s*4.1,20.4),.26,oak,7)
flush("Torre_Madeira")
def cobertura(a,b):
    u=2*a-1; y=-6.2+12.4*b
    t=abs(u)
    return (u*6.1,y,25.5-5.1*t-.55*sin(pi*t)-.35*sin(pi*b)*(1-t)-.3*t*abs(sin(b*4*pi))),((1 if u>0 else -1)*(.6 if t>.02 else 0),0,.8)
sheet(cobertura,14,12)
flush("Torre_Lona")

# Fogueira com caldeirão e troncos para sentar.
rng.seed(45)
for j in range(12):
    a=j*2*pi/12
    x,y=2.5*cos(a),2.5*sin(a)
    r=rng.uniform(.55,.75)
    solid([[(x+q*r*rng.uniform(.88,1.1)*cos(a+k*pi/4),y+q*r*rng.uniform(.88,1.1)*sin(a+k*pi/4),z) for k in range(8)]
           for z,q in ((-.3,.95),(.25,1.05),(.65,.8),(.85,.4))],stone)
for j in range(7):
    a=j*2*pi/7
    log((1.7*cos(a),1.7*sin(a),.1),(-.25*cos(a),-.25*sin(a),1.7),.22,wood if j%2 else iron,7)
for j in range(3):
    a=j*2*pi/3+.5
    log((3.1*cos(a),3.1*sin(a),-.3),(-.3*cos(a),-.3*sin(a),7.2),.16,oak,7)
beam((0,0,4.2),(0,0,6.8),.09,.09,iron)
post(0,0,[(2.5,.6),(2.75,1.05),(3.4,1.25),(4,1.12),(4.15,1.2)],iron,12)
for x,y,a,L in ((-5.2,.6,1.45,5.2),(1.2,-5.4,.12,5),(4.7,2.9,2.2,4.4)):
    c,s=cos(a)*L/2,sin(a)*L/2
    log((x-c,y-s,.62),(x+c,y+s,.62),.72,oak,9)
flush("Fogueira")

# Carroça da carga roubada. Comprimento em X, varais para +X.
rng.seed(58)
for j in range(5): box(0,-2+j,2.75,9,.95,.28,oak)
for s in (-1,1):
    box(0,s*2.45,2.5,9.4,.34,.5,wood)
    for x in (-4.2,-1.4,1.4,4.2): beam((x,s*2.62,2.4),(x,s*2.95,5),.3,.3)
    for z in (3.5,4.45): box(0,s*(2.62+.12*(z-2.4)),z,9.2,.2,.7,oak)
    log((4.4,s*1.7,2.4),(11.2,s*1.35,.45),.2,wood,7)
for z in (3.5,4.45): box(4.45,0,z,.2,5.1,.7,oak)
box(-.4,0,2,.6,7,.5,wood)
for s in (-1,1):
    y=s*3.45; R=2.1; cx=-.4
    for j in range(14):
        a,b=j*2*pi/14,(j+1)*2*pi/14
        pt=lambda t,l: (cx+l*cos(t),2.05+l*sin(t))
        panel([pt(a,R-.42),pt(a,R),pt(b,R),pt(b,R-.42)],y,.42,wood)
        panel([pt(a,R),pt(a,R+.09),pt(b,R+.09),pt(b,R)],y,.46,iron)
    for j in range(8):
        a=j*pi/4+.2
        beam((cx,y,2.05),(cx+(R-.3)*cos(a),y,2.05+(R-.3)*sin(a)),.22,.2,oak)
    beam((cx,y-.42,2.05),(cx,y+.42,2.05),.72,.72,wood,True)
flush("Carroca")

# Estandarte rasgado.
rng.seed(63)
log((0,0,-2),(0,0,12.6),.2,oak,7,.9)
log((-2.1,-.24,11.4),(2.1,-.24,11.4),.13,wood,6)
flush("Estandarte_Madeira")
rasgo=[rng.uniform(-.9,.35) for _ in range(9)]
def pano(a,b):
    return (-1.75+3.5*a,-.42-.22*sin(b*2.4*pi+a*2)*b,11.3-(6.6+rasgo[round(a*8)]*1.1)*b),(0,-1,0)
sheet(pano,8,10,.05)
flush("Estandarte_Lona")

medidas={}
for o in S.collection.objects:
    if o.name.endswith("Lona"):
        for p in o.data.polygons: p.use_smooth=True
    o.data.calc_loop_triangles()
    t=len(o.data.loop_triangles)
    assert t<=20000
    medidas[o.name]={"c":[round(sum(v[i] for v in o.bound_box)/8/M,3) for i in range(3)],"d":[round(d/M,3) for d in o.dimensions]}
    print("MALHA",o.name,t,medidas[o.name],flush=True)
(out/"acampamento.json").write_text(json.dumps(medidas))
bpy.context.preferences.filepaths.save_version=0
bpy.ops.export_scene.gltf(filepath=str(out/"Acampamento.glb"),export_format='GLB',export_materials='NONE')

if "--render" in sys.argv:
    lona=bpy.data.materials.new("Lona")
    lona.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value=(.42,.33,.2,1)
    lugar={"Palicada_A":(-32,8),"Palicada_B":(-20,8),"Tenda":(-26,-10),"Torre":(-4,4),"Fogueira":(-8,-14),"Carroca":(12,-10),"Estandarte":(16,6)}
    for o in S.collection.objects:
        if o.name.endswith("Lona"): o.data.materials.clear(); o.data.materials.append(lona)
        x,y=next(v for k,v in lugar.items() if o.name.startswith(k))
        o.location=(x*M,y*M,0)
    bpy.ops.mesh.primitive_plane_add(size=80,location=(0,0,0))
    chao=bpy.data.materials.new("Chao"); chao.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value=(.1,.15,.06,1)
    bpy.context.object.data.materials.append(chao)
    bpy.ops.object.light_add(type='SUN',rotation=(.8,.2,.6)); bpy.context.object.data.energy=3.5
    w=bpy.data.worlds.new("Ceu"); S.world=w; w.node_tree.nodes["Background"].inputs[0].default_value=(.45,.58,.75,1)
    bpy.ops.object.camera_add(location=(2*M,-62*M,26*M)); c=bpy.context.object
    c.rotation_euler=(V((-7*M,0,5*M))-c.location).to_track_quat('-Z','Y').to_euler(); c.data.lens=40
    S.camera=c; S.render.resolution_x,S.render.resolution_y=1400,700
    S.render.filepath=str(out/"vista.png"); bpy.ops.render.render(write_still=True)
