"""Estalagem da Enseada. Execute com Blender em background e uma pasta de saída.
Frente em -Y. Exporta só geometria e UV: as texturas são as da forja."""
import bpy, sys
from math import pi, sin, cos
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from kit_vila import *

UP=10.6    # piso do andar superior
TOP=18.9   # topo das paredes
RIDGE,RUN,DROP=29,13.5,11

def plaster(x1,x2,z1,z2,y,d):
    # Painéis curtos para a textura não esticar.
    n=max(1,round((x2-x1)/5.2)); m=max(1,round((z2-z1)/5.2))
    for i in range(n):
        for j in range(m):
            w,h=(x2-x1)/n,(z2-z1)/m
            box(x1+(i+.5)*w,y,z1+(j+.5)*h,w,d,h,lime)

def framed(x1,x2,z1,z2,cols,both=True):
    plaster(x1,x2,z1,z2,.2,.5)
    for y in ((-.12,.52) if both else (-.12,)):
        for x in cols: beam((x,y,z1),(x,y,z2),.48,.36)
        for z in (z1+.22,z2-.22): box((x1+x2)/2,y-.02*(1 if y<0 else -1),z,x2-x1,.42,.46,wood)

def planks(x1,x2,y1,y2,top,th=.35):
    n=round((y2-y1)/1.15); d=(y2-y1)/n
    for r in range(n):
        a=x1
        while x2-a>.1:
            b=min(x2,a+rng.uniform(5,9))
            if x2-b<2: b=x2
            box((a+b)/2,y1+(r+.5)*d,top-th/2-rng.uniform(0,.025),b-a-.03,d-.03,th,oak)
            a=b

def rail(x1,x2,y,z,h=3):
    n=max(2,round((x2-x1)/1.1))
    for i in range(n+1):
        x=x1+(x2-x1)*i/n
        big=i in (0,n)
        beam((x,y,z),(x,y,z+h+(.25 if big else 0)),.42 if big else .2,.42 if big else .2)
    box((x1+x2)/2,y,z+h,x2-x1+.2,.4,.26,oak)
    box((x1+x2)/2,y,z+.45,x2-x1,.24,.2,wood)

def barrel(x,y,r=1.4,h=3.3,z=0):
    post(x,y,[(z,r*.86),(z+h/2,r),(z+h,r*.88)],oak,10)
    for q in (.35,h-.6): post(x,y,[(z+q,r*.99),(z+q+.22,r)],iron,10)

# Telhado principal com cumeeira ao longo de X e oitão sobre a varanda.
for s in (-1,1): placed(90,0,roof,0,RIDGE,s,RUN,DROP,-18.6,18.6,8)
placed(90,0,ridgecap,RIDGE,-18.6,18.6)
for s in (-1,1): roof(0,26,s,6,6,-16.2,-2.2,5)
ridgecap(26,-16.2,-2.2)
flush("Estalagem_Telhado")

# Casca: térreo de pedra, andar em enxaimel e varanda.
box(0,0,-1.8,35,23,3,stone)
for a,b in ((-17,-2.7),(2.7,17)): placed(0,11,rubble,a,b,0,0,1.25,.95,8)
placed(0,11,rubble,-2.7,2.7,0,7.7,1.15,.95,2)
placed(180,11,rubble,-17,17,0,0,1.25,.95,8)
for a in (90,270): placed(a,17,rubble,-10.6,10.6,0,0,1.25,.95,8)
for a,d,w in ((0,11,34),(180,11,34),(90,17,22),(270,17,22)):
    placed(a,d+.1,box,0,0,10.15,w+1,1.25,.75,wood)
for x in (-14.5,-9,9,14.5): placed(0,11,beam,(x,.3,9.7),(x,-1.1,9.7),.5,.5,oak)
placed(0,11,framed,-17,-1.8,UP-.3,TOP,[-16.8,-12.6,-7.4,-2.05])
placed(0,11,framed,1.8,17,UP-.3,TOP,[2.05,7.4,12.6,16.8])
placed(0,11,framed,-1.8,1.8,17.5,TOP,[])
placed(180,11,framed,-17,17,UP-.3,TOP,[-16.8,-11,-5.6,0,5.6,11,16.8])
for a in (90,270):
    placed(a,17,framed,-11,11,UP-.3,TOP,[-10.8,-5.4,0,5.4,10.8])
    placed(a,17,gable,11,TOP-.1,RIDGE,RUN,DROP)
    placed(a,17.1,window,0,21.2,2.2,2.6)
for a,xs in ((0,(-14.8,-5.2,5.2,14.8)),(180,(-13.8,13.8))):
    for x in xs:
        s=1 if x*(1 if abs(x)>9 else -1)>0 else -1
        placed(a,11,beam,(x+s*1.4,-.1,UP+.2),(x-s*1.2,-.1,TOP-.4),.36,.32)
placed(0,10.95,gable,4.6,TOP-.1,26,6,6)
placed(0,11.1,window,0,20,1.8,2.1)
# Janelas pelos dois lados da parede.
def pair(angle,dist,x,z,w,h):
    placed(angle,dist,window,x,z,w,h)
    placed(angle+180,-dist+.62 if z>UP else -dist+.95,window,-x,z,w,h)
for x in (-11.6,-6.2,7,12.4): pair(0,11.42,x,3.2,3,3.8)
for x in (-10,10): pair(0,11,x,13,2.8,3.2)
for x in (8.3,): pair(180,11.42,-x,3.2,3,3.8)
for x in (-2.8,8.3): pair(180,11,x,13,2.8,3.2)
for a in (90,270): pair(a,17,-5.5 if a==90 else 5.5,13,2.8,3.2)
pair(90,17.42,-7.6,3.2,2.6,3.6)
# Batentes, folhas abertas e soleira.
for s in (-1,1):
    box(s*2.55,-11,3.85,.5,1.4,7.7,wood)
    box(s*1.75,-11,14,.42,.9,7.1,wood)
    for j in range(3):
        beam((s*2.75,-10.35+j*.82,.15),(s*2.75,-10.35+j*.82,7.3),.24,.79,oak)
        beam((s*2.05,-11.6-j*.6,UP+.1),(s*2.05,-11.6-j*.6,17.2),.2,.58,oak)
    for z in (1.4,5.9): box(s*2.6,-9.5,z,.1,2.4,.26,iron)
box(0,-11,7.75,5.9,1.5,.6,wood)
box(0,-11,17.45,4,1,.4,wood)
# Varanda sobre a entrada.
paving(-6.4,6.4,-17,-11.5,.02,4)
box(0,-14.2,-1.65,12.8,5.4,3.05,stone)
for i in range(2): box(0,-17.4-i*.95,-.45-i*.35,9+i,1.05,.35,stone)
planks(-6.3,6.3,-16,-11.5,UP)
for x in (-5.4,-1.8,1.8,5.4): beam((x,-16,9.95),(x,-11.4,9.95),.45,.5)
for s in (-1,1):
    post(s*5.6,-15.6,[(0,.85),(.8,.72)],stone,8)
    beam((s*5.6,-15.6,.7),(s*5.6,-15.6,20.4),.72,.72,wood,True)
    beam((s*5.6,-15.6,7.2),(s*3.4,-15.6,9.6),.42,.42,oak)
    beam((s*5.6,-15.6,17.4),(s*3.7,-15.6,20.6),.42,.42,oak)
    beam((s*5.6,-15.6,20.1),(s*5.6,-11,20.1),.5,.5)
    placed(90 if s>0 else 270,5.6,rail,-15.2 if s>0 else 11.7,-11.7 if s>0 else 15.2,0,UP)
    placed(0,11.5,lantern,s*3.9,5.8)
box(0,-15.6,9.75,12.2,.62,.8,wood)
box(0,-15.6,20.6,11.8,.55,.6,wood)
rail(-5.3,5.3,-15.6,UP)
# Letreiro da frente. O nome entra no Studio.
box(0,-16.05,9.55,9.4,.26,1.7,oak)
for z in (8.75,10.35): box(0,-16.15,z,9.7,.3,.2,iron)
# A retirar na próxima exportação: sino pendurado no canto da fachada.
beam((11.8,-11,9.2),(11.8,-15.2,9.2),.36,.36)
beam((11.8,-11.3,6.6),(11.8,-14,9),.3,.3,oak)
beam((11.8,-14.6,8),(11.8,-14.6,9.2),.14,.14,iron)
post(11.8,-14.6,[(5.3,1.35),(5.55,1.22),(6.1,.95),(7.2,.75),(7.75,.5),(8,.18)],brass,12)
curve([(11.75,-15.98,5.35),(11.95,-15.83,5.75),(11.7,-15.62,6.1),(11.9,-15.5,6.6)],.13,iron)
beam((11.8,-14.6,5),(11.8,-14.6,5.6),.35,.35,iron)
# Bancos e barris da fachada.
for x in (-10.4,):
    box(x,-13.2,1.6,6,1.5,.3,oak)
    for s in (-1,1): box(x+s*2.3,-13.2,.6,.35,1.2,1.8,wood)
for x,y in ((15,-13.2),(15.4,-16),(-16,-13)): barrel(x,y,1.35,3.1,-.35)
flush("Estalagem_Casca")

# Estrutura interna: pisos, vigas, escada e divisórias.
planks(-16.5,16.5,-10.5,10.5,.03,.3)
planks(-16.5,16.5,-10.5,6.8,UP)
planks(-16.5,-11,6.8,10.5,UP)
planks(3,16.5,6.8,10.5,UP)
for x in (-12,-8,-4,0,4,8,12): beam((x,-10.6,9.85),(x,6.7,9.85),.5,.75)
for x in (5.5,9.5,13.5): beam((x,6.7,9.85),(x,10.6,9.85),.5,.75)
box(0,6.85,9.85,33,.7,.95,wood)
box(0,-1,9.45,33,.7,.7,wood)
for x in (-3.6,3.6):
    post(x,-1,[(0,.75),(.6,.6)],stone,8)
    beam((x,-1,.5),(x,-1,9.2),.68,.68,wood,True)
    for s in (-1,1): beam((x,-1,7),(x+s*2,-1,9.1),.38,.38,oak)
STEP=UP/14
for i in range(14):
    box(2.5-i,8.9,(i+1)*STEP-.14,1.14,3.3,.28,oak)
    box(2.95-i,8.9,(i+.5)*STEP-.1,.12,3.2,STEP,wood)
for y in (7.2,10.45): beam((3.1,y,-.1),(-11,y,UP-.35),.3,.8)
for i in range(0,14,2): beam((2.5-i,7.2,(i+1)*STEP),(2.5-i,7.2,(i+1)*STEP+2.7),.2,.2)
beam((2.9,7.2,3.1),(-11,7.2,UP+2.9),.34,.28,oak)
beam((3,7.2,0),(3,7.2,3.5),.5,.5)
rail(-10.9,3,6.85,UP)
placed(90,3,rail,6.9,10.4,0,UP)
def partition(x1,x2,z1=UP,z2=TOP-.4,cols=()):
    framed(x1,x2,z1,z2,cols)
for a,b in ((-16.5,-4),(4,16.5)): placed(0,-2,partition,a,b,UP,TOP-.4,[a+.25,(a+b)/2,b-.25])
for s in (-1,1):
    x=s*4
    placed(90,x-.2,partition,-10.5,-5,UP,TOP-.4,[-10.25,-5.2])
    placed(90,x-.2,partition,-1.4,2,UP,TOP-.4,[-1.2,1.75])
    placed(90,x-.2,partition,-5,-1.4,17.4,TOP-.4,[])
    for j in range(3): box(x+s*(.55+j*.95),-5.15,UP+3.4,.92,.22,6.7,oak)
    # Tesouras aparentes do telhado.
for x in (-10.3,10.3,-3.9,3.9):
    beam((x,-11,TOP),(x,11,TOP),.55,.65)
    beam((x,0,TOP),(x,0,RIDGE-.6),.5,.5)
    for s in (-1,1): beam((x,s*5.4,TOP),(x,0,TOP+5.5),.42,.42,oak)
# Lareira na parede oeste e chaminé.
def fireplace():
    for a,b in ((-3.7,-2),(2,3.7)): rubble(a,b,-1.5,0,1,3,5)
    box(0,-.25,2.6,4.2,.4,5.2,iron)
    arch(0,-1.5,3.6,1.95,1,2.9,stone,9)
    box(0,-1.7,5.55,8,3.7,.7,oak)
    for j in range(4):
        z=5.9+j; w=3.3-j*.45
        panel([(-w,z),(w,z),(w-.45,z+1.02),(-w+.45,z+1.02)],-1.5,2.8,stone)
    box(0,-2.2,.14,8.4,5,.32,stone)
    box(0,-1.5,.36,3,1.7,.14,glass)
    for s in (-1,1): beam((-1.5,-1.6+s*.4,.7),(1.4,-1.5-s*.35,.85),.55,.55)
    beam((-1.1,-1.5,1.25),(1.2,-1.7,1.2),.5,.5)
    for x in (-2.6,0,2.4): post(x,-2.4,[(5.9,.28),(6.5,.34),(6.8,.2)],brass if x else iron,6)
placed(90,-16.3,fireplace,along=-1)
post(-14.8,-1,[(z,1.7-(z-10)*.013) for z in (9.8,14,18,22,26,30,33.2)],stone,8)
for z in (28.4,32.8): post(-14.8,-1,[(z,1.75),(z+.6,1.75)],stone,8)
post(-14.8,-1,[(33.4,1),(34.2,.8)],iron,8)
flush("Estalagem_Interior")

# Móveis.
def table(x,y,bench=True):
    for j in range(3): box(x,y+(j-1)*1.05,3,5.6,1.02,.26,oak)
    for s in (-1,1):
        beam((x+s*2.1,y,0),(x+s*2.1,y,2.9),.45,1.8)
        box(x,y+s*2.7,1.65,5.2,1.1,.26,oak)
        for t in (-1,1): box(x+t*2,y+s*2.7,.75,.32,.9,1.55,wood)
    box(x,y,1.3,4,.28,.3,wood)
    for i in range(4):
        px,py=x-1.9+i*1.25,y+(-.8 if i%2 else .85)
        post(px,py,[(3.13,.25),(3.75,.29)],iron if i%2 else brass,6)
    post(x,y,[(3.13,.4),(3.25,.4)],iron,6)
    post(x,y,[(3.25,.17),(3.95,.15)],lime,6)
    post(x,y,[(3.95,.1),(4.25,.03)],glass,5)
for x,y in ((-8,-7),(-8,3.2),(9.8,-7.3)): table(x,y)
# Balcão, prateleiras e tonéis.
for j in range(5): box(8.2,-1.6+j*1.75,1.6,1.5,1.7,3.1,wood)
for j in range(2): box(8,-.1+j*4.4,3.32,2.4,4.45,.3,oak)
for y in (-2.45,1.9,6.2): box(7.35,y,1.6,.3,.35,3.2,oak)
for y in (-.8,1.6,4):
    post(5.6,y,[(0,.55),(.15,.55)],iron,8)
    post(5.6,y,[(0,.18),(2.1,.18)],wood,6)
    post(5.6,y,[(2.05,.75),(2.35,.75)],oak,8)
for z in (3.6,5.4,7.2):
    box(15.75,2.6,z,1.3,6.4,.22,oak)
    for i in range(8):
        k=(brass,iron,glass,lime)[(i+int(z))%4]
        post(15.7,-.1+i*.78,[(z+.1,.22),(z+.65,.24),(z+.95,.1)],k,6)
for y in (-.7,2.6,5.9): box(15.8,y,4.4,1.2,.25,8.4,wood)
for y in (2.2,4.8): barrel(14.6,y-1,1.2,2.8)
barrel(14.8,9,1.35,3.2); barrel(11.9,9.2,1.25,3)
for x,y in ((7.6,-1),(8.3,3.4),(7.7,5.2)): post(x,y,[(3.46,.26),(4.1,.3)],brass,6)
# Lustres de ferro.
def chandelier(x,y,z,top):
    beam((x,y,z),(x,y,top),.12,.12,iron)
    n=8
    for j in range(n):
        a,b=j*2*pi/n,(j+1)*2*pi/n
        beam((x+1.6*cos(a),y+1.6*sin(a),z),(x+1.6*cos(b),y+1.6*sin(b),z),.2,.2,iron)
        if j%2==0:
            beam((x+1.6*cos(a),y+1.6*sin(a),z),(x,y,z+1.2),.1,.1,iron)
            post(x+1.6*cos(a),y+1.6*sin(a),[(z+.1,.17),(z+.65,.15)],lime,6)
            post(x+1.6*cos(a),y+1.6*sin(a),[(z+.65,.1),(z+.95,.03)],glass,5)
chandelier(-8,-2,7.6,9.6)
chandelier(4.6,-4.4,7.6,9.6)
chandelier(0,4.4,16,TOP+5)
# Quartos e canto de leitura.
def bed(x,y):
    # Cabeceira voltada para a parede da frente (-Y).
    z=UP
    for s in (-1,1):
        beam((x+s*1.8,y-3.7,z),(x+s*1.8,y-3.7,z+4),.4,.4)
        beam((x+s*1.8,y+3.7,z),(x+s*1.8,y+3.7,z+2.3),.4,.4)
        box(x+s*1.8,y,z+1,.28,7.2,.6,oak)
    box(x,y-3.7,z+2.6,3.4,.25,2.2,oak)
    box(x,y+3.7,z+1.4,3.4,.25,1.2,oak)
    box(x,y,z+1.45,3.4,7.1,.7,lime)
    box(x,y+.9,z+1.62,3.62,5.2,.62,slate)
    beam((x-1.2,y-2.7,z+2),(x+1.2,y-2.7,z+2),1.4,.5,lime,True)
def chest(x,y):
    box(x,y,UP+.8,3,1.8,1.6,oak)
    box(x,y,UP+1.8,3.1,1.9,.45,wood)
    for s in (-1,0,1): box(x+s*1.1,y,UP+1.05,.22,1.98,2.1,iron)
def nightstand(x,y):
    box(x,y,UP+1.1,1.5,1.5,2.2,oak)
    box(x,y,UP+2.25,1.8,1.8,.2,wood)
    post(x,y,[(UP+2.35,.17),(UP+2.95,.15)],lime,6)
    post(x,y,[(UP+2.95,.1),(UP+3.25,.03)],glass,5)
bed(-13.6,-6.2); bed(-6.8,-6.2); nightstand(-10.2,-9.5); chest(-9,.6)
bed(12.9,-6.2); nightstand(9.9,-9.5); chest(12.6,.6); box(8.4,-3,UP+.04,5,4,.06,slate)
box(11,6.5,UP+2.8,4.6,2.6,.25,oak)
for s in (-1,1):
    for t in (-1,1): beam((11+s*2,6.5+t*1,UP),(11+s*2,6.5+t,UP+2.7),.3,.3)
post(10,6.8,[(UP+2.9,.17),(UP+3.5,.15)],lime,6); post(10,6.8,[(UP+3.5,.1),(UP+3.8,.03)],glass,5)
box(12,6.4,UP+3.05,1.2,.9,.22,wood)
for y in (3.9,9.1):
    box(11,y,UP+1.7,1.9,1.7,.24,oak)
    for s in (-1,1):
        for t in (-1,1): beam((11+s*.75,y+t*.65,UP),(11+s*.75,y+t*.65,UP+1.6),.2,.2)
flush("Estalagem_Moveis")

for o in S.collection.objects:
    o.data.calc_loop_triangles()
    t=len(o.data.loop_triangles)
    c=[sum(v[i] for v in o.bound_box)/8/M for i in range(3)]
    print("MALHA",o.name,t,[round(d/M,1) for d in o.dimensions],[round(q,2) for q in c],flush=True)
    assert t<=20000
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/"Estalagem.blend"),compress=True)
bpy.ops.export_scene.gltf(filepath=str(out/"Estalagem.glb"),export_format='GLB',export_materials='NONE')
