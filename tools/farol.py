"""Farol da Vigília: torre de pedra com escada em caracol, varanda e câmara do fogo.
Execute com Blender em background e uma pasta de saída. O chão fica em z=0 e a porta olha para -Y."""
import bpy, sys, json
from math import pi, sin, cos, radians as rad, asin, degrees
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from kit_vila import *

DENTRO=7.6; ALTO=52; PASSO=20; PRIMEIRO=-65   # raio interno, piso da câmara, graus por degrau, ângulo do primeiro
def fora(z): return 11.7-2.3*max(0,min(1,z/46))**.8

def setor(r1,r2,a,b,z1,z2,k=stone,n=1,ch=0):
    # Bloco em arco entre dois raios e dois ângulos em graus, com quinas gastas.
    def anel(e,z):
        f=degrees(e/r2)
        ang=[a+f+(b-a-2*f)*i/n for i in range(n+1)]
        return [((r2-e)*cos(rad(t)),(r2-e)*sin(rad(t)),z) for t in ang]+[((r1+e)*cos(rad(t)),(r1+e)*sin(rad(t)),z) for t in ang[::-1]]
    solid([anel(e,z) for e,z in ([(ch,z1),(0,z1+ch),(0,z2-ch),(ch,z2)] if ch else [(0,z1),(0,z2)])],k)

def fiada(r1,r2,z1,z2,n,giro=0,ch=0,vao=0,k=stone,solto=0,seg=1):
    # Anel de pedras. vao é a meia largura, em graus, da abertura da porta em -90.
    passo=360/n
    for i in range(n):
        a=giro+i*passo; b=a+passo
        d=(a+passo/2+90+180)%360-180
        a,b=d-passo/2,d+passo/2     # relativo à porta
        if vao:
            if b>-vao and a<vao:
                partes=[(a,-vao),(vao,b)]
            else: partes=[(a,b)]
        else: partes=[(a,b)]
        for p,q in partes:
            if q-p<1.2: continue
            e=rng.uniform(-solto,solto)
            setor(r1,r2+e,p-90+.12,q-90-.12,z1,z2-.03,k,seg,ch)

def meia_porta(z):
    # Meia largura do vão, em studs, na altura z.
    if z<6.5: return 3.1
    h=3.45**2-(z-6.5)**2
    return h**.5 if h>0 else 0

# Fuste: fiadas grandes de pedra, embasamento e cintas.
rng.seed(301)
z=-7; fila=0
while z<50.4:
    r=fora(z)+(.75 if z<1 else 0)
    m=meia_porta(z+1)
    fiada(r-1.5,r,z,z+2,18,10 if fila%2 else 0,.13,degrees(asin(m/r)) if m and z>-1 else 0,solto=.11)
    z+=2; fila+=1
for c in (18.2,34.2): fiada(fora(c)-1,fora(c)+.42,c,c+.8,18,5,.12)
flush("Farol_Fuste")

# Porta, janelas estreitas e a parede de dentro com a escada.
rng.seed(302)
for s in (-1,1):
    for j in range(5): box(s*3.05+rng.uniform(-.04,.04),-9.9,j*1.32+.64,1.5+(.3 if j%2 else 0),5.4,1.29,stone)
arch(0,-9.9,6.5,2.3,1.5,5.5,stone,9)
box(0,-10.2,.02,4.8,5.6,.3,stone); box(0,-13.9,-.25,6,2.2,.6,stone)
# Folha da porta aberta para fora.
for j in range(4):
    p=V((2.35,-12.7,0))+V((cos(rad(-62)),sin(rad(-62)),0))*(j*1.08+.5)
    beam((p.x,p.y,.3),(p.x,p.y,(7.6,8.3,8.1,7.1)[j]),1.05,.3,oak)
for h in (1.7,6): beam((2.35,-12.9,h),(2.35+4.2*cos(rad(-62)),-12.9+4.2*sin(rad(-62)),h),.42,.5,iron)
z=0; fila=0
while z<50.5:
    m=meia_porta(z+1.3)
    t=min(z+2.6,50.9)
    fiada(DENTRO,DENTRO+.55,z,t,12,15 if fila%2 else 0,0,degrees(asin(min(m,2.9)/8)) if m else 0)
    fiada(DENTRO+.5,fora(z+2.6)-1.2 if fora(z+2.6)-1.2>DENTRO+.7 else DENTRO+.7,z,t,12,7,0,degrees(asin(min(m,3)/9)) if m else 0)
    z+=2.6; fila+=1
# Piso e o pilar do meio, em tambores.
for r1,r2,n in ((1.4,4.4,9),(4.4,7.7,14)): fiada(r1,r2,-.6,.16,n,rng.uniform(0,20),.06)
z=-.5
while z<53.4:
    r=1.55+rng.uniform(-.03,.03)
    post(0,0,[(z,r-.09),(z+.09,r),(min(z+2.9,53.4),r),(min(z+3,53.5),r-.09)],stone,12); z+=3
for k in range(ALTO):
    a=PRIMEIRO+PASSO*k
    if k<3: setor(1.45,DENTRO+.1,a-10,a+11.5,-.3,k+1,stone,2)
    else: setor(1.45,DENTRO+.1,a-10,a+11.5,k-.15,k+1,stone,2)
# Seteiras dos dois lados da parede.
for a,h in ((20,12),(150,22),(-60,28),(80,40),(-150,44)):
    for r,s in ((fora(h+1),1),(DENTRO,-1)):
        u=V((cos(rad(a)),sin(rad(a)),0)); t=V((-u.y,u.x,0)); c=u*(r+.12*s)
        beam(c+V((0,0,h)),c+V((0,0,h+3.6)),1,.3,glass)
        for q in (-1,1): beam(c+t*.78*q+V((0,0,h-.3)),c+t*.78*q+V((0,0,h+3.9)),.6,.75,stone,True)
        for g in (h-.4,h+3.9): beam(c-t*1.25+V((0,0,g)),c+t*1.25+V((0,0,g)),.95,.6,stone,True)
        beam(c+V((0,0,h))+u*.14*s,c+V((0,0,h+3.6))+u*.14*s,.13,.13,iron)
flush("Farol_Dentro")

# Varanda sobre mísulas, piso da câmara, pilares e braseiro.
rng.seed(303)
for i in range(18):
    a=i*20+10; u=V((cos(rad(a)),sin(rad(a)),0))
    for r,h in ((10.3,47.3),(11.1,48.5),(12,49.7)): beam(u*8.4+V((0,0,h+.6)),u*r+V((0,0,h+.6)),1.3,1.16,stone,True)
fiada(7.7,10.2,50.9,ALTO,18,3,.06); fiada(10.2,12.7,50.9,ALTO,24,0,.08)
for a in range(245,425,20):
    for r1,r2 in ((1.45,4.6),(4.6,7.72)): setor(r1,r2,a+.1,min(425,a+20)-.1,50.9,ALTO,stone,1,.05)
fiada(11.6,12.5,ALTO,ALTO+2.3,24,7,.1,solto=.05); fiada(11.4,12.75,ALTO+2.3,ALTO+2.75,18,4,.09)
for i in range(8):
    a=22.5+45*i; u=V((cos(rad(a)),sin(rad(a)),0))
    for j in range(5): beam(u*8.1+V((0,0,ALTO+j*1.5)),u*8.1+V((0,0,ALTO+j*1.5+1.47)),1.75+rng.uniform(-.06,.06),1.75,stone,True)
    for h,w in ((ALTO,2.2),(ALTO+7.5,2.3)): beam(u*8.1+V((0,0,h)),u*8.1+V((0,0,h+.6)),w,w,stone,True)
    # Mãos-francesas que fecham o vão em arco.
    t=V((-u.y,u.x,0))
    for q in (-1,1): beam(u*8.05+t*.7*q+V((0,0,ALTO+6)),u*7.95+t*2.5*q+V((0,0,ALTO+8.2)),.5,.6,oak)
fiada(7.2,9.1,ALTO+8.1,ALTO+9.5,16,0,.1)
# Grade nos vãos que dão para o poço da escada.
for g in (90,135,180,225):
    p=[V((8.1*cos(rad(g+s)),8.1*sin(rad(g+s)),0)) for s in (-17,17)]
    for h in (1.2,2.9): beam(p[0]+V((0,0,ALTO+h)),p[1]+V((0,0,ALTO+h)),.16,.16,iron)
    for j in range(1,8):
        q=p[0].lerp(p[1],j/8); beam(q+V((0,0,ALTO)),q+V((0,0,ALTO+3)),.12,.12,iron)
post(0,0,[(53.4,1.9),(53.7,2),(54,1.6)],stone,12)
n=16
aro=[(54,.9),(54.5,1.7),(55.6,2.35),(55.85,2.35),(55.6,2.1),(54.9,1.5)]
post(0,0,aro,iron,n)
for i in range(8):
    a=i*45+10; beam((2.1*cos(rad(a)),2.1*sin(rad(a)),55.3),(2.35*cos(rad(a)),2.35*sin(rad(a)),56.5),.2,.2,iron)
for i in range(7):
    a=i*51; log((1.5*cos(rad(a)),1.5*sin(rad(a)),55.1),(-.3*cos(rad(a+20)),-.3*sin(rad(a+20)),56.7),.24,wood,7,.2)
flush("Farol_Galeria")

# Telhado cônico de ardósia, com beiral aberto, e catavento de peixe.
rng.seed(304)
def cone(t): return 10.9*(1-t)**1.0*(1+.12*(1-t)**6), ALTO+9.2+13*(t**.93)
post(0,0,[(cone(t)[1],max(.12,cone(t)[0]-.25)) for t in [i/12 for i in range(13)]],wood,24)
for i in range(12):
    u=V((cos(rad(i*30)),sin(rad(i*30)),0)); beam(u*1+V((0,0,ALTO+9.1)),u*11+V((0,0,ALTO+9.1)),.5,.6,oak)
linhas=15
for j in range(linhas):
    t0,t1=j/linhas,min(.985,(j+1.25)/linhas)
    (ra,za),(rb,zb)=cone(t0),cone(t1)
    m=max(6,round(2*pi*ra/2.1)); giro=rng.uniform(0,60)
    for i in range(m):
        a,b=giro+i*360/m+.35,giro+(i+1)*360/m-.35
        d=rng.uniform(-.09,.09)
        def quad(h): return [((r+h)*cos(rad(q)),(r+h)*sin(rad(q)),zz+h*.6) for r,zz,q in ((ra+.12,za-.1+d,a),(ra+.12,za-.1-d,b),(rb,zb,b),(rb,zb,a))]
        solid([quad(.02),quad(.24)],slate)
topo=ALTO+22.2
post(0,0,[(topo-.8,.75),(topo-.3,.5),(topo,.22),(topo+.5,.42),(topo+.9,.42),(topo+1.2,.13),(topo+4.6,.07)],iron,10)
beam((-1.5,0,topo+2.6),(1.5,0,topo+2.6),.1,.1,iron)
panel([(-1.7,topo+3.5),(-.9,topo+3),(.6,topo+2.95),(1.5,topo+3.5),(.6,topo+4.1),(-.9,topo+4)],0,.14,brass)
panel([(-2.7,topo+2.9),(-1.6,topo+3.4),(-1.6,topo+3.6),(-2.7,topo+4.2),(-2.35,topo+3.55)],0,.12,brass)
flush("Farol_Telhado")

medidas={}
for o in S.collection.objects:
    o.data.calc_loop_triangles(); t=len(o.data.loop_triangles)
    assert t<=20000,(o.name,t)
    medidas[o.name]={"c":[round(sum(v[i] for v in o.bound_box)/8/M,3) for i in range(3)],"d":[round(d/M,3) for d in o.dimensions]}
    print("MALHA",o.name,t,medidas[o.name],flush=True)
(out/"farol.json").write_text(json.dumps(medidas))
bpy.context.preferences.filepaths.save_version=0
bpy.ops.export_scene.gltf(filepath=str(out/"Farol.glb"),export_format='GLB',export_materials='NONE')

if "--render" in sys.argv:
    bpy.ops.object.light_add(type='SUN',rotation=(.8,.25,.6)); bpy.context.object.data.energy=3.2
    for h in (6,20,34,46):
        bpy.ops.object.light_add(type='POINT',location=(4*M,-3*M,h*M)); bpy.context.object.data.energy=12
    w=bpy.data.worlds.new("Ceu"); S.world=w; w.node_tree.nodes["Background"].inputs[0].default_value=(.45,.58,.75,1)
    S.render.resolution_x,S.render.resolution_y=800,900
    for n,p,q,l in (("torre",(38,-88,26),(0,0,36),30),("porta",(7,-30,8),(0,-8,6),30),("escada",(-5.5,-4.5,6),(5,3,9),16),("camara",(-3,-6.5,58),(1,5,54.5),16),("alto",(22,-34,64),(0,0,58),30)):
        bpy.ops.object.camera_add(location=[c*M for c in p]); c=bpy.context.object
        c.rotation_euler=(V([x*M for x in q])-c.location).to_track_quat('-Z','Y').to_euler(); c.data.lens=l; c.data.clip_start=.02
        S.camera=c; S.render.filepath=str(out/(n+".png")); bpy.ops.render.render(write_still=True)
