"""Espadas para lojas e armas épicas de chefes futuros. Modelagem autoral.

Proposta visual: ainda sem ficha no Catálogo, sem loja e sem sorteio.
Execute com Blender em background e uma pasta de saída. Usa as ferramentas e os
eixos de armas.py: Y ao longo da lâmina, X no sentido do fio e Z na espessura.
"""
from pathlib import Path
_base = Path(__file__).with_name("armas.py").read_text(encoding="utf8")
exec(compile(_base.split("# Espada da Vigília")[0], "armas.py", "exec"))

# cor: (rgb, metal, aspereza, brilho próprio)
CORES = {
    "Aco": ((.62,.67,.73),1,.24,0), "Fio": ((.86,.90,.95),1,.16,0), "Ferro": ((.20,.20,.22),1,.42,0),
    "Latao": ((.72,.47,.18),1,.30,0), "Ouro": ((.90,.62,.22),1,.22,0), "Couro": ((.16,.075,.04),0,.62,0),
    "CouroVinho": ((.27,.035,.04),0,.58,0), "CouroAzul": ((.03,.07,.20),0,.58,0), "Madeira": ((.24,.12,.055),0,.6,0),
    "EsmalteAzul": ((.02,.10,.42),0,.12,0), "Carvao": ((.045,.04,.045),1,.38,0), "Brasa": ((1,.13,.005),0,.5,1.7),
    "Mare": ((.03,.27,.33),1,.22,0), "Espuma": ((.62,.92,.90),1,.16,0), "Perola": ((.90,.93,.96),.25,.12,0),
    "Runa": ((.05,.85,.70),0,.5,1.3), "Bronze": ((.50,.27,.10),1,.32,0), "Eco": ((1,.55,.04),0,.5,1.8),
}
for c, d in CORES.items(): AREIA[c] = d[0]

def folha(y0, y1, fio, dorso, espessura, n=40):
    """Lâmina de um gume; fio(t) e dorso(t) dão os contornos."""
    rings = []
    for i in range(n+1):
        t = i/n; y = y0+(y1-y0)*t
        f, d = fio(t), dorso(t)
        if f-d < .012: f = d+.012
        e = interp(espessura, t); m = f-(f-d)*.36
        rings.append([(f,y,0),(m,y,e*.85),(d+(f-d)*.18,y,e),(d,y,e*.45),(d,y,-e*.45),(d+(f-d)*.18,y,-e),(m,y,-e*.85)])
    loft(rings)

def risco(pontos, z, r):
    """Linha em relevo nas duas faces."""
    for s in (-1, 1):
        tubo([(x, y, s*(z(i/(len(pontos)-1)) if callable(z) else z)) for i, (x, y) in enumerate(pontos)],
             [r*.35, r, r, r*.8, r*.25], 6, .6, (0,0,1), 0)

def anel(y, r, a=.035, oval=.88):
    torno([(y-a,r*.86),(y-a*.6,r),(y+a*.6,r),(y+a,r*.86)], n=20, oval=oval)

# 1. Loja: Espada do ferreiro
lamina(.55, 3.55, [.23,.225,.215,.2,.18], [.064,.06,.054,.047,.04], .84); fechar("Ferreiro_Lamina", "Aco", 24)
tubo([(-.72,.52,0),(-.4,.53,0),(0,.54,0),(.4,.53,0),(.72,.52,0)], [.1,.075,.1,.075,.1], 10, .8, (0,0,1))
torno([(-.1,.03),(-.095,.16),(-.06,.235),(.06,.235),(.095,.16),(.1,.03)], (0,-.8,0), "z", 24)
torno([(-.64,.1),(-.6,.14),(-.55,.13)], n=16); fechar("Ferreiro_Ferragem", "Ferro")
cabo("Ferreiro_Cabo", -.58, .47, .12, 10)

# 2. Loja: Alfanje do porto
fio = lambda t: .16+.05*t+.27*max(0, t-.35)**1.1-(0 if t < .8 else .372*((t-.8)/.2)**2.1)
dorso = lambda t: -.17+.03*sin(pi*t)+(0 if t < .72 else .17*((t-.72)/.28)**1.4)
folha(.55, 3.35, fio, dorso, [.068,.062,.055,.045,.03]); fechar("Alfanje_Lamina", "Aco", 24)
risco([(-.08,.8),(-.075,1.4),(-.06,2),(-.03,2.5)], .066, .022)
tubo([(-.5,.68,0),(-.4,.54,0),(0,.52,0),(.36,.52,0),(.56,.3,0),(.58,-.1,0),(.46,-.5,0),(.12,-.72,0)], [.1,.075,.12,.1,.085,.075,.07,.07], 12, .75, (0,0,1))
esfera((-.51,.71,0), .11)
torno([(-.92,.03),(-.88,.13),(-.8,.18),(-.7,.17),(-.62,.12),(-.56,.13)], n=20)
fechar("Alfanje_Ferragem", "Latao")
cabo("Alfanje_Cabo", -.58, .46, .125, 9); bpy.data.objects["Alfanje_Cabo"].data.materials[0] = bpy.data.materials.new("CouroVinho")

# 3. Loja: Espada longa do cavaleiro
lamina(.75, 4.65, [.25,.225,.21,.195,.17], [.075,.066,.058,.05,.04], .86, .55, 36); fechar("Cavaleiro_Lamina", "Fio", 24)
tubo([(-.98,.98,0),(-.86,.86,0),(-.5,.68,0),(0,.62,0),(.5,.68,0),(.86,.86,0),(.98,.98,0)], [.03,.12,.075,.12,.075,.12,.03], 14, .75, (0,0,1))
esfera((0,.66,0), (.23,.2,.14))
torno([(-.13,.03),(-.12,.15),(-.08,.27),(.08,.27),(.12,.15),(.13,.03)], (0,-1.12,0), "z", 28)
anel(-.84, .16); anel(-.13, .165); anel(.5, .16)
risco([(0,.86),(0,1.4),(0,2),(0,2.7)], .06, .028)
fechar("Cavaleiro_Ferragem", "Ouro")
cabo("Cavaleiro_Cabo", -.86, .55, .125, 14); bpy.data.objects["Cavaleiro_Cabo"].data.materials[0] = bpy.data.materials.new("CouroAzul")
for s in (-1, 1): esfera((0,-1.12,s*.11), (.13,.13,.05)); esfera((0,.66,s*.1), (.105,.105,.07))
fechar("Cavaleiro_Joia", "EsmalteAzul")

# 4. Épica: Montante das brasas. Ferro queimado, rachado por dentro.
farpa = {5:.1, 6:.16, 7:.05, 14:.08, 15:.13, 16:.04, 24:.07, 25:.11}
rings = []; n = 40
for i in range(n+1):
    t = i/n; y = .78+4.55*t
    w = interp([.34,.40,.36,.39,.37,.31], t)+farpa.get(i, 0)
    if t > .82: w *= max(.02, 1-((t-.82)/.18)**1.5)
    e = interp([.12,.11,.10,.085,.05], t)
    rings.append([(x*w,y,z*e) for x, z in [(1,0),(.62,.8),(.3,1),(-.3,1),(-.62,.8)]]+[(-x*w,y,-z*e) for x, z in [(1,0),(.62,.8),(.3,1),(-.3,1),(-.62,.8)]])
loft(rings)
fechar("Brasas_Lamina", "Carvao", 22)
z = lambda t: interp([.118,.11,.10,.088,.07], t)
risco([(0,.95),(.09,1.35),(-.07,1.75),(.08,2.2),(-.06,2.65),(.07,3.1),(-.05,3.6),(.03,4.1),(0,4.6)], z, .05)
for a, b, c in (((.09,1.35),(.2,1.52),(.27,1.8)), ((-.07,1.75),(-.18,1.95),(-.24,2.2)), ((.08,2.2),(.18,2.4),(.22,2.7)), ((-.06,2.65),(-.16,2.9),(-.2,3.2)), ((.07,3.1),(.16,3.3),(.18,3.55))):
    risco([a, b, c], .092, .034)
for s in (-1, 1): esfera((0,.6,s*.17), (.15,.15,.08))
esfera((0,-1.46,0), (.13,.16,.13))
fechar("Brasas_Fogo", "Brasa", 60)
for s in (-1, 1):
    tubo([(0,.56,0),(s*.45,.5,0),(s*.86,.62,0),(s*1.1,.98,0),(s*1.06,1.36,0)], [.2,.17,.15,.1,.012], 12, .8, (0,0,1))
    tubo([(s*.5,.52,0),(s*.66,.32,0),(s*.7,.06,0)], [.11,.075,.01], 10, .8, (0,0,1))
esfera((0,.6,0), (.3,.27,.19))
for k in range(4):
    a = pi/4+k*pi/2
    tubo([(.1*cos(a),-1.14,.1*sin(a)),(.2*cos(a),-1.32,.2*sin(a)),(.17*cos(a),-1.55,.17*sin(a)),(.05*cos(a),-1.7,.05*sin(a))], [.05,.055,.045,.015], 8)
anel(-1.13, .19); anel(-.3, .17); anel(.36, .19); fechar("Brasas_Ferragem", "Ferro", 45)
cabo("Brasas_Cabo", -1.12, .4, .14, 15); bpy.data.objects["Brasas_Cabo"].data.materials[0] = bpy.data.materials.new("CouroVinho")

# 5. Épica: Lâmina da maré. O dorso quebra em três ondas.
curva = lambda t: -.24*sin(t*pi*.62)+.52*t*t
fio = lambda t: curva(t)+interp([.17,.2,.23,.25,.24,.2], t)*(1 if t < .8 else max(0, 1-((t-.8)/.2)**2))
def onda(t):
    a = max(0, min(1, (t-.10)/.60))*3; f = a % 1 if a < 3 else 0
    return .30*f**2.2*(1 if t < .7 else 0)
dorso = lambda t: curva(t)-.16-onda(t)+(0 if t < .7 else .16*((t-.7)/.3)**1.3)
folha(.62, 4.3, fio, dorso, [.075,.07,.06,.05,.032], 72); fechar("Mare_Lamina", "Mare", 26)
def beira(t): return (fio(t)+.006, .62+3.68*t, 0)
tubo([beira(i/24*.985) for i in range(25)], [.03,.034,.034,.03,.02], 6, .8, (0,0,1), 0); fechar("Mare_Fio", "Espuma", 60)
risco([(curva(t)+.0, .62+3.68*t) for t in [i/16*.72+.05 for i in range(17)]], lambda t: interp([.075,.07,.064,.056], t), .026)
for s in (-1, 1): esfera((0,.55,s*.13), (.1,.1,.06))
fechar("Mare_Runa", "Runa", 60)
def espiral(cx, cy, r, s, volta=1.5, fase=0):
    return [(cx+s*r*(1-k/16*.86)*cos(fase+2*pi*volta*k/16), cy+r*(1-k/16*.86)*sin(fase+2*pi*volta*k/16), 0) for k in range(17)]
tubo([(0,.5,0),(.3,.42,0)]+espiral(.62,.62,.28,1,1.4,-pi/2), [.14,.1,.09,.075,.055,.03], 10, .8, (0,0,1), 3)
tubo([(0,.5,0),(-.3,.56,0)]+espiral(-.58,.36,.24,-1,1.4,pi/2), [.14,.1,.085,.07,.05,.03], 10, .8, (0,0,1), 3)
esfera((0,.55,0), (.22,.2,.15))
anel(-.7, .16)
for k in range(5):
    a = 2*pi*k/5
    tubo([(.1*cos(a),-.7,.1*sin(a)),(.2*cos(a),-.84,.2*sin(a)),(.19*cos(a),-1,.19*sin(a))], [.05,.045,.015], 8)
fechar("Mare_Ferragem", "Espuma", 45)
esfera((0,-.93,0), .17, 18, 12); fechar("Mare_Perola", "Perola", 80)
cabo("Mare_Cabo", -.68, .42, .125, 11); bpy.data.objects["Mare_Cabo"].data.materials[0] = bpy.data.materials.new("CouroAzul")

# 6. Épica: Martelo do sino partido. A cabeça é um sino rachado que ainda ressoa.
tubo([(0,-1.9,0),(.02,-1,0),(0,0,0),(-.02,1.2,0),(0,2.2,0),(0,3.35,0)], [.125,.115,.115,.12,.12,.11], 14, .92, (0,0,1)); fechar("Sino_Haste", "Madeira", 50)
cy = 2.75
boca = [(-.42,.02),(-.42,.3),(-.36,.4),(-.2,.45),(.1,.475),(.45,.52),(.75,.60),(.95,.72),(1.08,.80),(1.15,.80),(1.15,.73),(1.0,.63),(.75,.5),(.6,.3),(.58,.02)]
torno(boca, (0,cy,0), "x", 32); fechar("Sino_Corpo", "Bronze", 32)
def casca(x, a, folga=.004):
    ex = [p for p in boca[1:9]]
    for (x0,r0),(x1,r1) in zip(ex, ex[1:]):
        if x0 <= x <= x1: r = r0+(r1-r0)*(x-x0)/max(1e-6, x1-x0); break
    else: r = .8
    return (x, cy+(r+folga)*sin(a), (r+folga)*cos(a))
for giro in (0, pi):
    tubo([casca(x, giro+a) for x, a in [(1.08,.35),(.92,.52),(.8,.33),(.62,.56),(.45,.36),(.25,.55),(.08,.42),(-.1,.52)]], [.06,.05,.05,.04,.035,.012], 6, 1, None, 0)
    tubo([casca(x, giro+a) for x, a in [(.62,.56),(.55,.8),(.4,.95),(.3,1.15)]], [.035,.03,.01], 6, 1, None, 0)
esfera((.92,cy,0), (.16,.2,.2)); fechar("Sino_Eco", "Eco", 60)
for x, r in ((-.3,.455), (.28,.525)): torno([(x-.05,r-.03),(x-.035,r+.03),(x+.035,r+.035),(x+.05,r-.02)], (0,cy,0), "x", 32)
torno([(-.62,.2),(-.56,.32),(-.44,.34),(-.40,.3)], (0,cy,0), "x", 20)
tubo([(-.55,cy,0),(-.85,cy+.02,0),(-1.15,cy-.1,0),(-1.38,cy-.34,0)], [.24,.19,.11,.012], 12, .8, (0,0,1))
torno([(3.18,.17),(3.24,.22),(3.34,.2),(3.42,.12),(3.62,.02)], n=16)
anel(2.12, .19, .07, 1); anel(1.1, .16); anel(-.35, .16); anel(-1.55, .16)
torno([(-2.12,.03),(-2.05,.15),(-1.95,.2),(-1.86,.17)], n=18); fechar("Sino_Ferragem", "Ouro", 40)
cabo("Sino_Cabo", -1.52, -.38, .14, 11)

for nome, d in info.items(): assert d["tris"] <= 6000, (nome, d["tris"])
(out/"armas_futuras.json").write_text(json.dumps(info, indent=1), encoding="utf8")
bpy.ops.export_scene.gltf(filepath=str(out/"ArmasFuturas.glb"), export_format="GLB", export_materials="NONE")

# Prancha para aprovação
for mt in bpy.data.materials:
    rgb, metal, aspero, brilho = CORES[mt.name.split(".")[0]]
    mt.use_nodes = True
    b = next(x for x in mt.node_tree.nodes if x.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Metallic"].default_value, b.inputs["Roughness"].default_value = metal, aspero
    b.inputs["Emission Color"].default_value = (*rgb, 1); b.inputs["Emission Strength"].default_value = brilho
def luz(pos, alvo, tam, forca, cor):
    d = bpy.data.lights.new("luz", "AREA"); d.size, d.energy, d.color = tam, forca, cor
    o = bpy.data.objects.new("luz", d); S.collection.objects.link(o); o.location = pos
    o.rotation_euler = (V(alvo)-V(pos)).to_track_quat("-Z", "Y").to_euler()
def liso(nome, cor, brilho=0):
    m = bpy.data.materials.new(nome); m.use_nodes = True
    b = next(x for x in m.node_tree.nodes if x.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*cor, 1); b.inputs["Roughness"].default_value = .9
    b.inputs["Emission Color"].default_value = (*cor, 1); b.inputs["Emission Strength"].default_value = brilho
    return m
w = bpy.data.worlds.new("w"); S.world = w; w.use_nodes = True
fundo = next(x for x in w.node_tree.nodes if x.type == "BACKGROUND"); fundo.inputs[0].default_value = (.30,.33,.40,1); fundo.inputs[1].default_value = .55
c = 1.8*M
bpy.ops.mesh.primitive_plane_add(size=30, location=(0,1.6,0), rotation=(radians(90),0,0)); bpy.context.object.data.materials.append(liso("parede", (.075,.058,.05)))
luz((-2.2,-2.6,2.6), (0,0,c), 1.6, 130, (1,.93,.82)); luz((2.6,-1.6,1.2), (0,0,c), 1.2, 60, (.70,.82,1)); luz((0,1.2,2.8), (0,0,c), 2.2, 45, (1,.8,.55))
letra = liso("letra", (.95,.82,.55), .9)
malhas = [o for o in S.objects if o.name in info]
def prancha(arquivo, armas):
    feitos = []
    for i, (pref, nome) in enumerate(armas):
        x = (i-(len(armas)-1)/2)*3.7*M
        for o in malhas:
            if o.name.startswith(pref+"_"):
                q = bpy.data.objects.new("q", o.data); S.collection.objects.link(q); feitos.append(q)
                q.matrix_world = Matrix.Translation((x,0,0)) @ Matrix.Rotation(radians(24),4,"Z")
        t = bpy.data.curves.new("t", "FONT"); t.body = nome; t.align_x = "CENTER"; t.size = .34*M; t.materials.append(letra)
        q = bpy.data.objects.new("t", t); S.collection.objects.link(q); feitos.append(q)
        q.location = (x,-.3,-2.66*M); q.rotation_euler = (radians(90),0,0)
    for o in malhas: o.hide_render = True
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); S.collection.objects.link(cam); feitos.append(cam)
    cam.data.type = "ORTHO"; cam.data.ortho_scale = 15*M
    cam.location = (0,-6,1.35*M); cam.rotation_euler = (radians(90),0,0); S.camera = cam
    S.render.engine = "CYCLES"; S.cycles.samples = 24; S.cycles.use_denoising = True
    S.view_settings.view_transform = "Standard"
    S.render.resolution_x, S.render.resolution_y = 1500, 860
    S.render.filepath = str(out/arquivo); bpy.ops.render.render(write_still=True)
    for o in feitos: bpy.data.objects.remove(o)
prancha("lojas.png", [("Ferreiro","Espada do ferreiro"), ("Alfanje","Alfanje do porto"), ("Cavaleiro","Espada do cavaleiro")])
prancha("epicas.png", [("Brasas","Montante das brasas"), ("Mare","Lâmina da maré"), ("Sino","Martelo do sino partido")])
