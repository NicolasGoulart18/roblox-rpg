"""Cabeça, cabelos, barbas e espelho da tela de aparência. Modelagem autoral.

Execute com Blender em background e uma pasta de saída. Medidas em studs, com a
cabeça de 1,2 centrada na origem, Y para cima e o rosto para -Z. Usa as ferramentas
de armas.py. A malha Cabeca leva UV frontal para os rostos de tools/rostos.py.
"""
from pathlib import Path
_base = Path(__file__).with_name("armas.py").read_text(encoding="utf8")
exec(compile(_base.split("# Espada da Vigília")[0], "armas.py", "exec"))
AREIA.update({"Cabelo": (.16,.075,.035), "Pele": (.80,.58,.43), "Vidro": (.55,.68,.74)})
P = 3.6  # quadratura da cabeça: 2 é esfera

def raio(th):
    s, c = abs(sin(radians(th))), abs(cos(radians(th)))
    return .6*(s**P+c**P)**(-1/P)
def sup(az, th, fora=0):
    """Ponto sobre a cabeça. az 0 é o rosto e 90 a direita da tela; th 0 é o topo."""
    r = raio(th)+fora; a, t = radians(az), radians(th)
    return V((r*sin(t)*sin(a), r*cos(t), -r*sin(t)*cos(a)))
def solto(az, y, r):
    a = radians(az); return V((r*sin(a), y, -r*cos(a)))

def mecha(pontos, larg, ponta=.12, chato=.42, n=6, passos=3):
    """Mecha achatada, deitada na cabeça e afinada na ponta."""
    c = suave(pontos, passos); rings = []
    for i, p in enumerate(c):
        t = (c[min(i+1, len(c)-1)]-c[max(i-1, 0)]).normalized()
        u = V((p.x, p.y*.45, p.z)); u = (u-t*u.dot(t)).normalized(); w = t.cross(u)
        k = i/(len(c)-1); r = larg*min(1, .45+k*3)*(1 if k < .55 else max(ponta, 1-((k-.55)/.45)**1.6))
        rings.append([p+u*(r*chato*cos(2*pi*j/n))+w*(r*sin(2*pi*j/n)) for j in range(n)])
    loft(rings)

def touca(borda, fora=.045, n=28, m=9, topo=0):
    """Couro cabeludo. borda(az) dá o ângulo onde o cabelo acaba."""
    rings = []
    for i in range(m+1):
        ring = []
        for j in range(n):
            az = 360*j/n; fim = borda(az); th = max(1, topo+(fim-topo)*i/m)
            ring.append(sup(az, th, fora*(1 if i < m else -.3)))
        rings.append(ring)
    loft(rings)
def dist(a): return abs((a+180) % 360-180)  # graus a partir do rosto
def linha(frente, lado, nuca):
    def f(az):
        d = dist(az)
        if d < 48: return frente
        if d < 72: return frente+(lado-frente)*(d-48)/24
        return lado+(nuca-lado)*max(0, (d-100)/80)
    return f
def j(v): return rng.uniform(-v, v)

# Cabeça com UV frontal: o rosto ocupa a frente; o resto cai no canto vazio da imagem.
loft([[sup(360*k/32, max(.8, min(179.2, 180*i/22))) for k in range(32)] for i in range(23)])
fechar("Cabeca", "Pele", 80)
me = bpy.data.objects["Cabeca"].data
uv = me.uv_layers.new(name="UVMap").data
for f in me.polygons:
    frente = f.normal.y > .25
    for li in f.loop_indices:
        q = me.vertices[me.loops[li].vertex_index].co/M
        uv[li].uv = ((.6-q.x)/1.2, (q.z+.6)/1.2) if frente else (.005, .005)

# 1. Curto: repartido de lado, mechas finas em duas camadas e nuca baixa.
touca(linha(52, 84, 112))
def camada(n, a0, a1, curva, larg, sobe=.035, **o):
    """Mechas lado a lado, uma sim e uma não mais alta, para separar os fios."""
    for k in range(n):
        a = a0+(a1-a0)*k/(n-1)+j(2.5); mecha(curva(a, sobe*(k % 2)+j(.012)), larg*rng.uniform(.85, 1.12), **o)
fim = lambda a: 100+max(0, (dist(a)-100)/80)*18
camada(21, 74, 286, lambda a, s: [sup(a+j(4), 30, .06+s), sup(a+j(3), 62, .085+s), sup(a+j(5), fim(a)+j(8), .02+s*.6)], .10, chato=.6, ponta=.06)
camada(17, 60, 300, lambda a, s: [sup(a, 6, .05), sup(a+6, 30, .12+s), sup(a+10+j(5), 60, .13+s), sup(a+9+j(8), 84+j(7), .09+s)], .115, chato=.6, ponta=.06)
camada(14, -74, 62, lambda a, s: [sup(-26+j(6), 8, .07), sup(-26+(a+26)*.5, 28, .17+s), sup(a+(5 if a > -26 else -4), 50, .14+s), sup(a+(13 if a > -26 else -9), 63+j(5)+(14 if abs(a) > 55 else 0), .06)], .10, chato=.6, ponta=.06)
fechar("Cabelo_Curto", "Cabelo", 55)

# 2. Bagunçado: mechas compridas e finas, jogadas para os lados, com pontas soltas.
touca(linha(50, 88, 116), .06)
for n, th, cai, fora in ((22, 66, 46, .10), (20, 44, 48, .15), (17, 24, 46, .19), (13, 8, 40, .22)):
    for k in range(n):
        a = 360*k/n+j(11)+th; d = dist(a); vira = j(26)
        if th > 50 and d < 50: continue
        ate = th+cai+j(9)
        if d < 52: ate = min(ate, 66+j(7))
        mecha([sup(a, max(3, th-14), .05), sup(a+vira*.35, th+cai*.35, fora+j(.02)), sup(a+vira*.8, th+cai*.75, fora+j(.03)), sup(a+vira*1.15, ate, fora+rng.uniform(-.03, .09))],
              rng.uniform(.075, .115), .04, .62, 5)
fechar("Cabelo_Baguncado", "Cabelo", 55)

# 3. Comprido: repartido no meio, camadas que caem pelos ombros.
touca(linha(46, 96, 120))
# As pontas de trás se afastam para cair por cima da capa do traje, que começa em z = 0,71.
def capa(a, y): return (.13+max(0, -.5-y)*.26)*max(0, min(1, (dist(a)-112)/30))
def queda(a, s, y, abre=.0):
    o = j(5); m = (-.42+y)/2; return [sup(a, 10, .05), sup(a, 44, .10+s), sup(a, 82, .095+s), solto(a+o*.4, -.42, .69+s+capa(a, -.42)), solto(a-o*.5, m, .71+s+abre+capa(a, m)), solto(a+o, y, .68+s*.5+abre+capa(a, y))]
camada(19, 88, 272, lambda a, s: queda(a, s, -1.38+j(.14), .03), .125, .045, chato=.55, ponta=.06, passos=2)
camada(13, 104, 256, lambda a, s: queda(a, .055+s, -.98+j(.16), .02), .115, .04, chato=.55, ponta=.06, passos=2)
for lado in (-1, 1):
    for k in range(8):
        a = lado*(24+k*9.5); s = .035*(k % 2)
        mecha([sup(lado*4, 6+k*4, .06), sup(a*.62, 30+k, .14+s), sup(a*1.04, 62, .12+s), solto(a*1.22, -.24, .69+s), solto(a*1.20+lado*j(4), -.72-k*.05+j(.08), .69+s)], .095, .07, .55, passos=2)
fechar("Cabelo_Comprido", "Cabelo", 55)

# 4. Rabo de cavalo: puxado para trás, com a mecha presa no alto.
touca(linha(48, 84, 112), .05)
no = V((0, .50, .66))
for k in range(22):
    a = -165+330*k/21; d = dist(a); ini = 48 if d < 50 else 48+36*min(1, (d-50)/24)+28*max(0, (d-100)/80)
    meio = sup(a*1.0+(180-d)*.38*(1 if a >= 0 else -1), max(24, ini*.62), .09)
    mecha([sup(a, ini-3, .02), sup(a, ini*.86, .07), meio, no+V((j(.06), j(.06), -.03))], .105, .5, .45)
torno([(.60,.10),(.63,.15),(.72,.15),(.75,.10)], (0,.50,0), "z", 14)
for k in range(8):
    a = 2*pi*k/8; dx, dy = .09*cos(a), .07*sin(a)
    mecha([no+V((dx*.5, dy*.5, .04)), V((dx*1.6, .60+dy, .95)), V((dx*2, .15+dy, 1.16)), V((dx*1.9, -.42, 1.12+dy)), V((dx*.9, -.98+j(.08), 1.05))], .125, .08, .6)
for lado in (-1, 1): mecha([sup(lado*40, 46, .05), sup(lado*56, 66, .11), solto(lado*62, -.12, .67), solto(lado*58, -.42, .66)], .055, .1)
fechar("Cabelo_Rabo", "Cabelo", 55)

def tranca(c, r0, r1, gomos):
    """Três fios que se cruzam ao longo da curva."""
    c = suave(c, 10); L = len(c)-1
    for f in range(3):
        pts = []
        for i in range(gomos*4+1):
            k = i/(gomos*4); x = k*L; q = c[min(int(x), L-1)].lerp(c[min(int(x)+1, L)], x-int(x)) if x < L else c[L]
            t = (c[min(int(x)+1, L)]-c[max(int(x)-1, 0)]).normalized(); u = V((1,0,0)); u = (u-t*u.dot(t)).normalized(); w = t.cross(u)
            r = r0+(r1-r0)*k; fase = 2*pi*(i/4*.667+f/3)
            pts.append(q+u*(r*sin(fase))+w*(r*.55*sin(2*fase)))
        tubo(pts, [r0*.72, r0*.78, r1*.75], 6, .8, None, 0)

# 5. Trança: risca no meio, trança grossa nas costas.
touca(linha(46, 92, 116), .05)
for lado in (-1, 1):
    for k in range(9):
        a = lado*(14+k*18); ini = 44 if abs(a) < 50 else 44+44*min(1, (abs(a)-50)/24)
        mecha([sup(lado*4, 6+k*3, .05), sup(a*.8+lado*6, max(20, ini*.55), .12), sup(lado*(118+k*4), 66+k*3, .11), V((lado*.07, -.30, .70))], .135, .4, .42)
tranca([(0,-.22,.66), (0,-.62,.95), (0,-1.15,1.09), (0,-1.75,1.17)], .15, .085, 6)
torno([(-1.82,.05),(-1.80,.10),(-1.70,.10),(-1.68,.05)], (0,0,1.17), "y", 12)
mecha([(0,-1.78,1.17), (.01,-1.92,1.19), (0,-2.08,1.17)], .095, .08, .8)
fechar("Cabelo_Tranca", "Cabelo", 55)

# 6. Coque baixo com franja de lado.
touca(linha(48, 86, 112), .05)
for k in range(18):
    a = -160+320*k/17; d = dist(a); ini = 48 if d < 50 else 48+38*min(1, (d-50)/24)+24*max(0, (d-100)/80)
    mecha([sup(a, ini-3, .02), sup(a, ini*.84, .07), sup(a+(180-d)*.42*(1 if a >= 0 else -1), max(34, ini*.8), .09), V((j(.1), .06+j(.08), .66))], .125, .5, .45)
for k in range(9):
    f = 2*pi*k/9; ce = V((0,.06,.84)); r = .27
    mecha([ce+V((r*.35*cos(f), r*.35*sin(f), .18)), ce+V((r*.95*cos(f+.5), r*.95*sin(f+.5), .10)), ce+V((r*1.02*cos(f+1.1), r*1.02*sin(f+1.1), -.05)), ce+V((r*.6*cos(f+1.6), r*.6*sin(f+1.6), -.18))], .135, .5, .6)
esfera((0,.06,.84), (.23,.23,.19))
for a0, a1, r in ((20,-18,.13), (26,-36,.13), (30,-52,.11), (34,50,.10), (34,64,.09)):
    mecha([sup(a0, 20, .07), sup((a0+a1)/2, 40, .16), sup(a1, 60, .11), sup(a1*1.12, 74, .05)], r, .08)
fechar("Cabelo_Coque", "Cabelo", 55)

# 7. Guerreiro: lados raspados, faixa alta trançada até a nuca.
touca(linha(54, 82, 110), .012)
for k in range(9):
    th = k/8; zc = sup(0 if k < 4 else 180, 44-th*88 if k < 4 else (th*88-44), 0) if k != 4 else V((0,.6,0))
for lado in (-1, 0, 1):
    for k in range(3):
        mecha([V((lado*.16, .46-k*.0, -.50+k*.26)), V((lado*.20, .76, -.36+k*.28)), V((lado*.17, .80, -.04+k*.28)), V((lado*.10, .68, .28+k*.20))], .16, .25, .55)
tranca([(0,.70,-.36), (0,.84,.0), (0,.72,.42), (0,.30,.76), (0,-.25,.86), (0,-.85,.99)], .15, .075, 9)
mecha([(0,-.84,.99), (0,-.98,1.01), (0,-1.14,1.0)], .085, .08, .8)
fechar("Cabelo_Guerreiro", "Cabelo", 55)

# 8. Cacheado: molas curtas que caem da cabeça em todas as direções.
touca(linha(46, 92, 116), .09)
def mola(a, th, comp, r):
    d = dist(a); g = rng.uniform(0, 6.28); pts = []
    for i in range(13):
        k = i/12; t2 = th+comp*k; ce = sup(a+8*k, min(t2, 96), .12+.05*sin(pi*k))
        if t2 > 96: ce = V((ce.x, ce.y-(t2-96)*.0115, ce.z))
        u = V((ce.x, ce.y*.4, ce.z)).normalized(); w = V((0,1,0)).cross(u).normalized(); x = u.cross(w)
        pts.append(ce+(u*cos(g+k*13)+w*sin(g+k*13))*r)
    tubo(pts, [.05,.08,.085,.08,.03], 4, 1, None, 1)
for n, th, comp in ((20, 74, 46), (17, 48, 44), (13, 26, 42), (8, 8, 38)):
    for k in range(n):
        a = 360*k/n+j(6)+th*1.7; d = dist(a)
        if th > 60 and d < 62: continue
        mola(a, th, comp*(.55 if d < 50 else 1)+j(4), .068)
fechar("Cabelo_Cacheado", "Cabelo", 60)

# Barbas
def face(x, y, fora=.03):
    """Ponto na frente do rosto, na altura y."""
    a = min(1, abs(x)/.6); z = -.6*(max(0, 1-a**2))**.5
    k = (1-min(.98, abs(y)/.6)**P)**(1/P); return V((x*k, y, z*k))*(1+fora/.6)
def bigode(larg=.28, grosso=.075, cai=.11):
    for l in (-1, 1): mecha([face(l*.015, -.17, .05), face(l*larg*.5, -.175, .075), face(l*larg, -.17-cai, .05), face(l*larg*1.12, -.19-cai*1.5, .03)], grosso, .1, .6)
bigode(); fechar("Barba_Bigode", "Cabelo", 55)
bigode(.22, .06, .13)
for x in (-.13, -.065, 0, .065, .13): mecha([face(x, -.34, .02), face(x, -.44, .06), V((x*.8, -.60, -.56)), V((x*.35, -.80+abs(x)*.8, -.53))], .07, .1, .6)
fechar("Barba_Cavanhaque", "Cabelo", 55)
def cheia(comp):
    for k in range(15):
        a = -84+168*k/14; d = abs(a)/84; y0 = -.30+.34*d**2.2; f = solto(a, 0, .6)
        mecha([V((f.x*1.02, y0, f.z*1.02)), V((f.x*1.10, y0-.16, f.z*1.10)), V((f.x*.98, -.56, f.z*1.03)), V((f.x*.70, -.66-comp*(1-d**1.6), f.z*.86-.02))], .115, .12, .55)
    for k in range(9):
        a = -48+96*k/8; d = abs(a)/48; f = solto(a, 0, .6)
        mecha([V((f.x*1.05, -.33+.06*d, f.z*1.05)), V((f.x*1.10, -.50, f.z*1.13)), V((f.x*.72, -.68-comp*.6*(1-d), f.z*1.02)), V((f.x*.35, -.74-comp*(1-d*.8), f.z*.92))], .11, .1, .55)
cheia(.08); bigode(.26, .08, .10); fechar("Barba_Cheia", "Cabelo", 55)
cheia(.34); bigode(.30, .085, .14)
tranca([(0,-.72,-.60), (0,-1.0,-.60), (0,-1.34,-.54)], .09, .055, 4)
torno([(-1.40,.03),(-1.385,.07),(-1.32,.07),(-1.305,.03)], (0,0,-.54), "y", 10)
mecha([(0,-1.37,-.54), (0,-1.46,-.53), (0,-1.56,-.50)], .06, .08, .8); fechar("Barba_Longa", "Cabelo", 55)

# Espelho de pé: base em y = 0, vidro virado para -Z.
AREIA["Madeira"] = (.20,.10,.05)
def oval(r, h, n=36): return [(r*sin(2*pi*i/n), 4.1+h*cos(2*pi*i/n), 0) for i in range(n)]
ov = oval(1.25, 2.15); i0 = len(verts)
for p in range(36):
    a = 2*pi*p/36; c = V(ov[p]); nrm = V((sin(a)*2.15, cos(a)*1.25, 0)).normalized()
    for q in range(8):
        b = 2*pi*q/8; verts.append(c+nrm*(.17*cos(b))+V((0,0,.13*sin(b))))
for p in range(36):
    for q in range(8): faces.append((i0+p*8+q, i0+p*8+(q+1)%8, i0+((p+1)%36)*8+(q+1)%8, i0+((p+1)%36)*8+q))
for l in (-1, 1):
    torno([(.3,.13),(.45,.19),(.7,.12),(1.6,.11),(1.75,.16),(1.9,.11),(3.9,.10),(4.0,.16),(4.3,.16),(4.4,.10),(5.3,.09),(5.4,.15),(5.6,.17),(5.75,.1),(5.8,.02)], (l*1.72,0,0), "y", 12)
    tubo([(l*1.72,.45,0),(l*1.74,.42,-.5),(l*1.76,.12,-.95),(l*1.76,.1,-1.1)], [.13,.11,.09,.12], 8)
    tubo([(l*1.72,.45,0),(l*1.74,.42,.5),(l*1.76,.12,.95),(l*1.76,.1,1.1)], [.13,.11,.09,.12], 8)
tubo([(-1.72,1.15,0),(0,1.0,0),(1.72,1.15,0)], [.09,.13,.09], 8)
for s in (-1, 1): mecha([(0,6.3,-.05), (s*.25,6.62,-.08), (s*.62,6.45,-.08), (s*.72,6.15,-.06)], .14, .2, .7)
fechar("Espelho_Moldura", "Madeira", 45)
for l in (-1, 1): torno([(1.42,.05),(1.44,.13),(1.60,.13),(1.64,.05)] if l > 0 else [(-1.64,.05),(-1.60,.13),(-1.44,.13),(-1.42,.05)], (0,4.15,0), "x", 12)
esfera((0,6.42,-.12), (.15,.15,.08)); fechar("Espelho_Ferragem", "Ouro")
loft([[V((x*.94, 4.1+(y-4.1)*.95, z)) for x, y, _ in ov] for z in (.05, -.05)]); fechar("Espelho_Vidro", "Vidro")

for nome, d in info.items(): assert d["tris"] <= 7000, (nome, d["tris"])
(out/"aparencia.json").write_text(json.dumps(info, indent=1), encoding="utf8")
# Cartões que só levam as quatro imagens de rosto até o Studio, no mesmo arquivo.
cartoes = []
for i, nome in enumerate(("Sereno", "Decidido", "Gentil", "Marcado")):
    m = bpy.data.materials.new("Rosto_"+nome); m.use_nodes = True; nt = m.node_tree
    b = next(x for x in nt.nodes if x.type == "BSDF_PRINCIPLED"); im = nt.nodes.new("ShaderNodeTexImage")
    im.image = bpy.data.images.load(str(out/(nome+".png"))); nt.links.new(im.outputs[0], b.inputs["Base Color"]); nt.links.new(im.outputs[1], b.inputs["Alpha"])
    bpy.ops.mesh.primitive_plane_add(size=M, location=((6+i*1.5)*M, 0, 0), rotation=(radians(90), 0, 0))
    q = bpy.context.object; q.name = q.data.name = "Rosto_"+nome; q.data.materials.append(m); cartoes.append(q)
so = next((a[5:].split(",") for a in sys.argv if a.startswith("--so=")), None) # só algumas malhas, para trocar poucas no Studio
for o in S.objects: o.select_set(not so or o.name in so)
bpy.ops.export_scene.gltf(filepath=str(out/"Aparencia.glb"), export_format="GLB", use_selection=True)
for q in cartoes: bpy.data.objects.remove(q)

if "--render" in sys.argv:
    def luz(pos, alvo, tam, forca, cor):
        d = bpy.data.lights.new("luz", "AREA"); d.size, d.energy, d.color = tam, forca, cor
        o = bpy.data.objects.new("luz", d); S.collection.objects.link(o); o.location = pos
        o.rotation_euler = (V(alvo)-V(pos)).to_track_quat("-Z", "Y").to_euler()
    for mt in bpy.data.materials:
        mt.use_nodes = True
        b = next(x for x in mt.node_tree.nodes if x.type == "BSDF_PRINCIPLED")
        b.inputs["Base Color"].default_value = mt.diffuse_color; b.inputs["Roughness"].default_value = .55
    w = bpy.data.worlds.new("w"); S.world = w; w.use_nodes = True
    next(x for x in w.node_tree.nodes if x.type == "BACKGROUND").inputs[0].default_value = (.32,.34,.38,1)
    luz((-3,-4,3), (0,0,0), 2, 260, (1,.95,.88)); luz((3,-3,1), (0,0,0), 2, 120, (.75,.85,1)); luz((0,3,3), (0,0,0), 2, 160, (1,.85,.65))
    orig = {o.name: o for o in S.objects if o.name in info}
    def com_rosto(arquivo):
        m = bpy.data.materials.new("rosto"); m.use_nodes = True; nt = m.node_tree
        b = next(x for x in nt.nodes if x.type == "BSDF_PRINCIPLED"); im = nt.nodes.new("ShaderNodeTexImage"); mx = nt.nodes.new("ShaderNodeMix")
        im.image = bpy.data.images.load(str(out/arquivo)); mx.data_type = "RGBA"; mx.inputs[6].default_value = (*AREIA["Pele"], 1)
        nt.links.new(im.outputs[0], mx.inputs[7]); nt.links.new(im.outputs[1], mx.inputs[0]); nt.links.new(mx.outputs[2], b.inputs[0]); return m
    rostos = [com_rosto(n+".png") for n in ("Sereno", "Decidido", "Gentil", "Marcado")]
    def prancha(arquivo, nomes):
        feitos = []
        for lin, ang in enumerate((-28, 150)):
            for i, nome in enumerate(nomes):
                for parte in ("Cabeca", nome):
                    q = bpy.data.objects.new("q", orig[parte].data); S.collection.objects.link(q); feitos.append(q)
                    if parte == "Cabeca": q.data = q.data.copy(); q.data.materials[0] = rostos[i % 4]
                    q.matrix_world = Matrix.Translation(((i-(len(nomes)-1)/2)*2.3*M, 0, (1.3-lin*3.3)*M)) @ Matrix.Rotation(radians(ang),4,"Z")
        for o in orig.values(): o.hide_render = True
        cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); S.collection.objects.link(cam); feitos.append(cam)
        cam.data.type = "ORTHO"; cam.data.ortho_scale = 2.3*len(nomes)*M
        cam.location = (0,-6,-.55*M); cam.rotation_euler = (radians(90),0,0); S.camera = cam
        S.render.engine = "CYCLES"; S.cycles.samples = 6; S.cycles.use_denoising = True; S.view_settings.view_transform = "Standard"
        S.render.resolution_x, S.render.resolution_y = 190*len(nomes), int(190*6.6/2.3)
        S.render.filepath = str(out/arquivo); bpy.ops.render.render(write_still=True)
        for o in feitos: bpy.data.objects.remove(o)
    prancha("cabelos.png", [n for n in info if n.startswith("Cabelo_")])
    prancha("barbas.png", [n for n in info if n.startswith("Barba_")])
