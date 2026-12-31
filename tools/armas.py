"""Armas, flecha e escudo da Vigília. Modelagem autoral.

Execute com Blender em background e uma pasta de saída. Medidas em studs, nos eixos
da arma no jogo: Y ao longo da lâmina, X no sentido do fio e Z na espessura. O arco
dispara para -Z.
"""
import bpy, bmesh, sys, json, random
from math import pi, sin, cos, radians
from pathlib import Path
from mathutils import Vector as V, Matrix

out = Path(sys.argv[sys.argv.index("--")+1]).resolve()
out.mkdir(parents=True, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
S = bpy.context.scene
rng = random.Random(77)
M = .28  # metros por stud

AREIA = {"Aco":(.62,.68,.74),"Ferro":(.27,.27,.29),"Ouro":(.80,.55,.22),"Couro":(.20,.10,.06),
         "Madeira":(.33,.18,.09),"Esmalte":(.04,.36,.36),"Fio":(.85,.89,.93),"Pena":(.75,.70,.60)}
info = {}
verts, faces = [], []

def loft(rings, tampa=True):
    n, i = len(rings[0]), len(verts)
    for r in rings: verts.extend(V(p) for p in r)
    for a in range(len(rings)-1):
        for j in range(n):
            k = (j+1) % n
            faces.append((i+a*n+j, i+a*n+k, i+(a+1)*n+k, i+(a+1)*n+j))
    if tampa:
        faces.append(tuple(range(i, i+n))[::-1])
        faces.append(tuple(range(i+(len(rings)-1)*n, i+len(rings)*n)))

def suave(p, passos=8):
    """Catmull-Rom pelos pontos de controle."""
    p = [V(q) for q in p]
    q = [2*p[0]-p[1]]+p+[2*p[-1]-p[-2]]
    r = []
    for i in range(1, len(q)-2):
        for s in range(passos):
            t = s/passos
            a, b, c, d = q[i-1:i+3]
            r.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    return r+[p[-1]]

def interp(lista, t):
    x = t*(len(lista)-1); i = min(int(x), len(lista)-2)
    return lista[i]+(lista[i+1]-lista[i])*(x-i)

def tubo(pontos, raios, n=12, achatar=1, normal=None, passos=8):
    """raios ao longo do percurso; achatar reduz a seção no sentido da normal."""
    c = suave(pontos, passos) if passos else [V(p) for p in pontos]
    u = V(normal) if normal else None
    rings = []
    for i, p in enumerate(c):
        t = (c[min(i+1, len(c)-1)]-c[max(i-1, 0)]).normalized()
        if u is None: u = t.orthogonal()
        u = (u-t*u.dot(t)).normalized()
        w = t.cross(u)
        r = interp(raios, i/(len(c)-1))
        rings.append([p+u*(r*achatar*cos(2*pi*j/n))+w*(r*sin(2*pi*j/n)) for j in range(n)])
    loft(rings)

def torno(perfil, centro=(0,0,0), eixo="y", n=24, oval=1):
    """perfil em (posição no eixo, raio)."""
    rings = []
    for h, r in perfil:
        ring = []
        for j in range(n):
            a = 2*pi*j/n
            x, z = r*cos(a), r*sin(a)*oval
            q = {"y": (x, h, z), "z": (x, z, h), "x": (h, x, z)}[eixo]
            ring.append(V(q)+V(centro))
        rings.append(ring)
    loft(rings)

def esfera(c, r, n=14, m=8):
    rx, ry, rz = r if isinstance(r, tuple) else (r, r, r)
    loft([[V((c[0]+rx*sin(pi*(i+.02)/(m+.04))*cos(2*pi*j/n), c[1]+ry*cos(pi*(i+.02)/(m+.04)),
              c[2]+rz*sin(pi*(i+.02)/(m+.04))*sin(2*pi*j/n))) for j in range(n)] for i in range(m+1)])

def fechar(nome, cor, angulo=38):
    global verts, faces
    me = bpy.data.meshes.new(nome)
    me.from_pydata([(M*p.x, -M*p.z, M*p.y) for p in verts], [], faces)
    verts, faces = [], []
    bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=M*.0004)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(nome, me)
    S.collection.objects.link(ob)
    bpy.context.view_layer.objects.active = ob
    ob.select_set(True)
    me = ob.data
    me.shade_smooth()
    me.set_sharp_from_angle(angle=radians(angulo))
    mt = bpy.data.materials.get(cor) or bpy.data.materials.new(cor)
    mt.diffuse_color = (*AREIA[cor], 1)
    mt.metallic = .8 if cor in ("Aco", "Ferro", "Ouro", "Fio") else 0
    mt.roughness = .35 if mt.metallic else .7
    me.materials.clear(); me.materials.append(mt)
    ob.select_set(False)
    me.calc_loop_triangles()
    c = [(min(v.co[i] for v in me.vertices)+max(v.co[i] for v in me.vertices))/2/M for i in range(3)]
    d = [(max(v.co[i] for v in me.vertices)-min(v.co[i] for v in me.vertices))/M for i in range(3)]
    info[nome] = {"centro": [round(c[0], 4), round(c[2], 4), round(-c[1], 4)],
                  "tamanho": [round(d[0], 4), round(d[2], 4), round(d[1], 4)], "tris": len(me.loop_triangles)}
    print("MALHA", nome, info[nome], flush=True)

def cabo(nome, y0, y1, r, voltas):
    # Couro enrolado: cordões em relevo e leve barriga no centro.
    n = voltas*4
    torno([(y0+(y1-y0)*i/n, (r+.022*sin(pi*i/n))*(1+(.0 if i % 4 else -.13)+(.03 if i % 4 == 2 else 0)))
           for i in range(n+1)], oval=.86, n=18)
    fechar(nome, "Couro", 60)

def lamina(y0, y1, largura, espessura, ponta, sulco=.62, n=30):
    """Dois gumes, bisel e canal central que some antes da ponta."""
    rings = []
    for i in range(n+1):
        t = i/n
        y = y0+(y1-y0)*t
        w = interp(largura, t)
        if t > ponta: w *= max(.012, 1-((t-ponta)/(1-ponta))**1.9)
        e = interp(espessura, t)*(1 if t < ponta else max(.12, 1-(t-ponta)/(1-ponta)*.85))
        f = .46 if t < sulco else .46+.5*min(1, (t-sulco)/.09)
        meia = [(1, 0), (.52, .92), (.25, 1), (.15, f), (-.15, f), (-.25, 1), (-.52, .92)]
        rings.append([(x*w, y, z*e) for x, z in meia]+[(-x*w, y, -z*e) for x, z in meia])
    loft(rings)

# Espada da Vigília
lamina(.6, 3.72, [.235, .225, .215, .2, .185], [.066, .062, .055, .048, .04], .84)
fechar("Espada_Lamina", "Aco", 24)
tubo([(-.74,.74,0),(-.5,.63,0),(-.2,.585,0),(0,.58,0),(.2,.585,0),(.5,.63,0),(.74,.74,0)], [.075,.07,.085,.105,.085,.07,.075], 14, .82, (0,0,1))
for s in (-1, 1):
    esfera((s*.755,.755,0), (.105,.105,.095))
    torno([(-.03,.06),(-.02,.092),(.02,.092),(.03,.06)], (s*.42,.612,0), "x", 14)
esfera((0,.6,0), (.19,.155,.135))
torno([(-.125,.02),(-.12,.13),(-.1,.17),(-.075,.235),(-.03,.262),(.03,.262),(.075,.235),(.1,.17),(.12,.13),(.125,.02)], (0,-.83,0), "z", 28)
torno([(-.66,.1),(-.62,.14),(-.57,.14),(-.54,.11)], n=18, oval=.9)
fechar("Espada_Ferragem", "Ouro")
cabo("Espada_Cabo", -.6, .5, .128, 11)
for s in (-1, 1): esfera((0,-.83,s*.118), (.098,.098,.035))
esfera((0,.6,0), (.095,.085,.152))
fechar("Espada_Joia", "Esmalte")

# Sabre do saqueador: um gume, contrafio e fio gasto
rings = []
n = 34
dentes = {rng.randrange(7, 27): rng.uniform(.025, .05) for _ in range(5)}
for i in range(n+1):
    t = i/n
    y = .56+2.95*t
    curva = -.16*sin(t*pi*.55)+.42*t*t
    fio = curva+interp([.17,.18,.2,.25,.30,.27], t)
    dorso = curva-interp([.17,.16,.15,.14,.13,.10], t)
    if t > .8:
        f = (t-.8)/.2
        fio -= (.27+.10)*.55*f**2.3
        dorso += (.27+.10)*.42*f**1.15
    fio -= dentes.get(i, 0)
    e = .062-.03*t
    m = fio-(fio-dorso)*.42
    rings.append([(fio,y,0),(m,y,e*.86),(dorso+.03,y,e),(dorso,y,e*.5),(dorso,y,-e*.5),(dorso+.03,y,-e),(m,y,-e*.86)])
loft(rings)
fechar("Sabre_Lamina", "Ferro", 24)
tubo([(-.46,.40,0),(-.36,.56,0),(0,.56,0),(.34,.55,0),(.56,.36,0),(.6,0,0),(.52,-.38,0),(.26,-.66,0),(.02,-.72,0)], [.085,.075,.12,.09,.07,.065,.065,.06,.075], 12, .8, (0,0,1))
esfera((-.48,.37,0), .1)
esfera((0,.55,0), (.23,.09,.21))
torno([(-.93,.03),(-.9,.12),(-.82,.17),(-.72,.17),(-.64,.12),(-.58,.13)], n=18)
fechar("Sabre_Ferragem", "Ferro")

# Adaga em folha
lamina(.56, 2.1, [.16,.15,.185,.2,.15], [.06,.056,.05,.045,.04], .62, .4, 24)
fechar("Adaga_Lamina", "Aco", 24)
tubo([(-.46,.46,0),(-.3,.54,0),(0,.54,0),(.3,.54,0),(.46,.46,0)], [.07,.065,.1,.065,.07], 12, .85, (0,0,1))
for s in (-1, 1): esfera((s*.475,.44,0), .085)
torno([(-.86,.03),(-.84,.12),(-.77,.18),(-.68,.18),(-.62,.12),(-.56,.125)], n=20, oval=.85)
fechar("Adaga_Ferragem", "Ouro")
cabo("Adaga_Cabo", -.58, .47, .12, 10)

# Machado barbado
tubo([(.05,-1.75,0),(-.03,-1.2,0),(-.02,-.4,0),(0,.4,0),(.03,1.3,0),(0,2.1,0),(0,2.62,0)], [.15,.115,.112,.108,.108,.112,.1], 14, .8, (0,0,1))
fechar("Machado_Haste", "Madeira", 50)

def cabeca(u0, u1, n=12, m=18):
    """Cunha da cabeça: afina e abre em leque até o gume curvo."""
    def lado(u, v, s):
        cima = interp([2.38,2.33,2.36,2.5,2.72,2.92], u)
        baixo = interp([1.82,1.84,1.76,1.55,1.27,1.07], u)
        c, h = (cima+baixo)/2, (cima-baixo)/2
        x = .1+1.0*u+.2*u*u*(1-v*v)
        e = interp([.2,.125,.095,.07,.045,.003], u)*(1-.12*v*v)
        return V((x, c+h*v, s*e))
    i = len(verts)
    q = m+1
    for a in range(n+1):
        u = u0+(u1-u0)*a/n
        verts.extend(lado(u, -1+2*b/m, 1) for b in range(q))
        verts.extend(lado(u, -1+2*b/m, -1) for b in range(q))
    for a in range(n):
        p, r = i+a*2*q, i+(a+1)*2*q
        for b in range(m):
            faces.append((p+b, r+b, r+b+1, p+b+1))
            faces.append((p+q+b, p+q+b+1, r+q+b+1, r+q+b))
        faces.append((p, p+q, r+q, r)); faces.append((p+m, r+m, r+q+m, p+q+m))
    for a in (0, n):
        p = i+a*2*q
        for b in range(m): faces.append((p+b, p+b+1, p+q+b+1, p+q+b))

cabeca(0, .86)
torno([(1.72,.17),(1.76,.235),(1.86,.245),(2.1,.215),(2.34,.245),(2.44,.235),(2.48,.17)], n=20, oval=.95)
loft([[(x,2.1+h*sy,d*sz) for sy, sz in ((-1,-.7),(-.7,-1),(.7,-1),(1,-.7),(1,.7),(.7,1),(-.7,1),(-1,.7))]
      for x, h, d in ((-.12,.2,.17),(-.36,.15,.12),(-.46,.21,.16),(-.58,.2,.15),(-.61,.16,.12))])
fechar("Machado_Cabeca", "Ferro", 30)
cabeca(.86, 1, 3)
fechar("Machado_Fio", "Fio", 30)
for y in (1.6, 1.5): torno([(y-.04,.11),(y-.025,.145),(y+.025,.145),(y+.04,.11)], (.025,0,0), n=16, oval=.85)
torno([(-1.84,.05),(-1.8,.15),(-1.68,.175),(-1.58,.165),(-1.55,.12)], (.04,0,0), n=18, oval=.9)
torno([(2.6,.03),(2.6,.14),(2.66,.13),(2.72,.03)], n=16)
fechar("Machado_Ferragem", "Ouro")
cabo("Machado_Cabo", -.62, .62, .135, 11)

# Arco recurvo. A corda e a flexão são feitas no jogo, por isso cada braço é uma malha.
torno([(-.72,.105),(-.6,.135),(-.4,.13),(0,.145),(.4,.13),(.6,.135),(.72,.105)], n=18, oval=1.25)
fechar("Arco_Punho", "Madeira", 50)
n = 24
torno([(-.47+.94*i/n, (.15+.012*sin(pi*i/n))*(1 if i % 3 else .93)) for i in range(n+1)], n=18, oval=1.22)
fechar("Arco_Couro", "Couro", 60)
eixo = [(0,.6,0),(0,1.05,-.12),(0,1.55,-.05),(0,2.05,.24),(0,2.45,.60),(0,2.72,.74),(0,2.95,.66)]
tubo(eixo, [.15,.15,.145,.13,.11,.085,.055], 14, .52, (0,0,1))
fechar("Arco_Braco", "Madeira", 50)
torno([(-.05,.1),(-.035,.16),(.035,.16),(.05,.1)], (0,.7,-.03), n=16, oval=1.05)
torno([(-.04,.1),(-.028,.155),(.028,.155),(.04,.1)], (0,1.0,-.112), n=16, oval=.75)
tubo([(0,2.66,.725),(0,2.8,.735),(0,2.95,.66),(0,3.04,.55)], [.075,.082,.07,.035], 12, .8, (0,0,1))
fechar("Arco_Ferragem", "Ouro")

# Flecha com a ponta em -Z e o encaixe na origem
tubo([(0,0,0),(0,0,-1.2),(0,0,-2.45)], [.036,.036,.034], 10, passos=2)
fechar("Flecha_Haste", "Madeira", 60)
loft([[(x*w,y*w,z) for x, y in ((1,0),(.22,.22),(0,1),(-.22,.22),(-1,0),(-.22,-.22),(0,-1),(.22,-.22))]
      for z, w in ((-2.42,.045),(-2.46,.13),(-2.56,.105),(-2.72,.055),(-2.84,.004))])
torno([(-2.46,.05),(-2.34,.05),(-2.3,.036)], eixo="z", n=10)
fechar("Flecha_Ponta", "Aco", 25)
for k in range(3):
    a = radians(90+120*k)
    u, w = V((cos(a),sin(a),0)), V((-sin(a),cos(a),0))
    p = [(.03,-.08),(.15,-.1),(.165,-.2),(.12,-.45),(.03,-.68)]
    loft([[u*r+V((0,0,z))+w*s for r, z in p] for s in (-.009,.009)])
fechar("Flecha_Penas", "Pena", 30)

# Escudo de cavaleiro, curvo, com a frente em -Z
def borda():
    # Topo levemente abaulado, laterais retas e bico.
    p = [(0,1.27),(.35,1.25),(.7,1.2),(1.0,1.1),(1.04,.75),(1.03,.35),(.97,0),(.86,-.35),(.69,-.7),(.47,-1.03),(.22,-1.32),(0,-1.52)]
    return p+[(-x,y) for x, y in p[-2:0:-1]]
curvo = lambda x, r=1: .3*(x/1.04)**2*r
def chapa(esc, z, e):
    b = borda()
    niveis = [1,.8,.6,.4,.2,.02]
    frente = [[(x*esc*k,(y+.05)*esc*k-.05,z-.09*(1-k*k)+curvo(x*esc*k)) for x, y in b] for k in niveis]
    tras = [[(x*esc*k,(y+.05)*esc*k-.05,z+e-.09*(1-k*k)+curvo(x*esc*k)) for x, y in b] for k in niveis]
    loft(frente[::-1]+tras)
chapa(.97, 0, .06); fechar("Escudo_Face", "Esmalte", 40)
chapa(.95, .065, .05)
for y in (.45,-.3): tubo([(-.55,y,.18),(-.3,y,.34),(0,y,.4),(.3,y,.34),(.55,y,.18)], [.09,.09,.09], 10, .35, (0,0,1))
fechar("Escudo_Costas", "Madeira", 40)
b = borda()
tubo([(x,y,curvo(x)+.02) for x, y in b+b[:1]], [.095,.095], 10, .95, passos=2)
for x, y in b[1::3]: esfera((x*.985,y*.985,curvo(x)-.085), .05, 8, 5)
fechar("Escudo_Aro", "Aco", 45)
def faixa(p, r): tubo([(x,y,curvo(x)-.075-.05*(1-(x*x+y*y)/2)) for x, y in p], [r,r], 8, .5, (0,0,1), 5)
los = [(0,.86),(.56,.1),(0,-.86),(-.56,.1)]
for i in range(4):
    a, c = V((*los[i],0)), V((*los[(i+1)%4],0))
    faixa([tuple(a.lerp(c,t)[:2]) for t in (0,.33,.67,1)], .07)
torno([(-.03,.26),(-.08,.28),(-.12,.25),(-.2,.17),(-.24,.03)], (0,.06,-.07), "z", 24)
fechar("Escudo_Emblema", "Ouro", 45)

for nome, d in info.items(): assert d["tris"] <= 6000, nome
(out/"armas.json").write_text(json.dumps(info, indent=1), encoding="utf8")
bpy.ops.export_scene.gltf(filepath=str(out/"Armas.glb"), export_format="GLB", export_materials="NONE")

# Prancha de conferência
def vista(arquivo, grupos, passo, alvo, tam, giro=(0,0,0)):
    for o in S.objects: o.hide_render = True
    copias = []
    for i, g in enumerate(grupos):
        for nome, extra in g:
            o = bpy.data.objects.new("c", bpy.data.objects[nome].data)
            S.collection.objects.link(o)
            o.matrix_world = Matrix.Translation((i*passo*M,0,0)) @ Matrix.Rotation(radians(giro[2]),4,"Z") @ Matrix.Rotation(radians(giro[0]),4,"X") @ extra
            copias.append(o)
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); S.collection.objects.link(cam)
    cam.data.type = "ORTHO"; cam.data.ortho_scale = tam*M
    cam.location = (alvo[0]*M, 10, alvo[1]*M)
    cam.rotation_euler = (radians(90),0,radians(180))
    S.camera = cam
    S.render.engine = "BLENDER_WORKBENCH"
    S.display.shading.light = "STUDIO"; S.display.shading.color_type = "MATERIAL"
    S.display.shading.show_cavity = True; S.display.shading.show_specular_highlight = True
    S.render.resolution_x, S.render.resolution_y = 1500, 850
    S.render.filepath = str(out/arquivo)
    bpy.ops.render.render(write_still=True)
    for o in copias+[cam]: bpy.data.objects.remove(o)
I = Matrix.Identity(4)
meia = Matrix.Rotation(pi,4,"Y")  # gira o braço inferior do arco em torno do disparo
g = lambda *n: [(x,I) for x in n]
arco = g("Arco_Punho","Arco_Couro","Arco_Braco","Arco_Ferragem")+[("Arco_Braco",meia),("Arco_Ferragem",meia)]
vista("armas.png", [g("Espada_Lamina","Espada_Ferragem","Espada_Cabo","Espada_Joia"), g("Sabre_Lamina","Sabre_Ferragem","Espada_Cabo"),
    g("Adaga_Lamina","Adaga_Ferragem","Adaga_Cabo"), g("Machado_Haste","Machado_Cabeca","Machado_Fio","Machado_Ferragem","Machado_Cabo"),
    g("Escudo_Face","Escudo_Costas","Escudo_Aro","Escudo_Emblema")], 2.3, (4.6,1), 12.5, (0,0,22))
vista("arco.png", [arco, g("Flecha_Haste","Flecha_Ponta","Flecha_Penas")], 3, (4.2,0), 12.5, (0,0,70))
