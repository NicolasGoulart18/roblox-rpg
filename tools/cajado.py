"""Cajado do mago. Modelagem autoral.

Execute com Blender em background e uma pasta de saída. Usa as ferramentas e os
eixos de armas.py: Y ao longo da haste, com a origem no centro da pega.
"""
from pathlib import Path
_base = Path(__file__).with_name("armas.py").read_text(encoding="utf8")
exec(compile(_base.split("# Espada da Vigília")[0], "armas.py", "exec"))
AREIA["Cristal"] = (.30, .55, 1)
MEIO = 3.02  # centro do cristal

def anel(y, r, a=.04):
    torno([(y-a,r*.84),(y-a*.55,r),(y+a*.55,r),(y+a,r*.84)], n=18)

# Haste: galho torcido, mais grosso perto do topo, com nós.
haste = [(.03,-2.42,0),(-.035,-1.7,.03),(.03,-1,-.02),(0,-.4,0),(0,.4,0),(-.04,1.05,.03),(.035,1.7,-.03),(0,2.2,0)]
tubo(haste, [.085,.1,.108,.112,.116,.122,.13,.165], 10)
for x, y, z, r in ((.07,-1.42,.03,.075),(-.09,1.3,.02,.08),(.08,1.82,-.02,.085)): esfera((x,y,z), (r,r*1.5,r), 10, 6)
# Três ramos abrem em espiral, abraçam o cristal e se dobram para dentro na ponta.
def ramo(fase, volta, pontos, raios):
    tubo([(r*cos(fase+volta*t), y, r*sin(fase+volta*t)) for t, y, r in pontos], raios, 9)
for k in range(3):
    ramo(2*pi*k/3, 2.3, [(0,2.02,.06),(.16,2.3,.17),(.36,2.56,.36),(.56,2.92,.47),(.76,3.34,.41),(.92,3.68,.24),(1,3.86,.30)],
         [.10,.105,.1,.085,.07,.05,.014])
    # Broto curto entre um ramo e outro.
    ramo(2*pi*k/3+1, 1.1, [(0,2.1,.08),(.4,2.34,.24),(.8,2.52,.37),(1,2.66,.46)], [.07,.06,.04,.01])
fechar("Cajado_Haste", "Madeira", 50)

cabo("Cajado_Cabo", -.62, .62, .155, 7)

# Ponteira, aros da pega e colar sob os ramos.
torno([(-2.62,.03),(-2.56,.085),(-2.4,.125),(-2.1,.118),(-2.06,.135),(-2,.135),(-1.97,.108)], n=18)
for y in (-.67, .67): anel(y, .185)
anel(2.02, .2, .055); anel(1.88, .17, .03)
for k in range(3):
    a = 2*pi*k/3+.5
    tubo([(.19*cos(a),1.96,.19*sin(a)),(.215*cos(a),1.78,.215*sin(a)),(.15*cos(a),1.58,.15*sin(a))], [.05,.045,.008], 8, .6)
fechar("Cajado_Ferragem", "Ferro", 40)

# Cristal lapidado, com três lascas menores em volta da base.
def cristal(c, r, baixo, alto, n=6, tomba=(0,0)):
    g = Matrix.Rotation(tomba[0],3,"X") @ Matrix.Rotation(tomba[1],3,"Z")
    rings = [[V(c)+g@V((q*r*cos(2*pi*(j+f)/n), y, q*r*sin(2*pi*(j+f)/n))) for j in range(n)]
             for y, q, f in ((-baixo,.06,0),(-baixo*.28,1,0),(alto*.34,.92,0),(alto,.05,0))]
    loft(rings)
cristal((0,MEIO,0), .25, .56, .68)
for k in range(3):
    a = 2*pi*k/3+2.1
    cristal((.17*cos(a),MEIO-.34,.17*sin(a)), .075, .18, .3, 5, (.5*sin(a),-.5*cos(a)))
fechar("Cajado_Cristal", "Cristal", 8)

for nome, d in info.items(): assert d["tris"] <= 6000, nome
(out/"cajado.json").write_text(json.dumps(info, indent=1), encoding="utf8")
bpy.ops.export_scene.gltf(filepath=str(out/"Cajado.glb"), export_format="GLB", export_materials="NONE")

# Prancha de conferência: inteiro e cabeça.
def vista(arquivo, tam, y):
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); S.collection.objects.link(cam)
    cam.data.type, cam.data.ortho_scale = "ORTHO", tam*M
    cam.location, cam.rotation_euler, S.camera = (0,-10,y*M), (radians(90),0,0), cam
    S.render.engine = "BLENDER_WORKBENCH"
    S.display.shading.light, S.display.shading.color_type, S.display.shading.show_cavity = "STUDIO", "MATERIAL", True
    S.render.resolution_x, S.render.resolution_y = 500, 850
    S.render.filepath = str(out/arquivo); bpy.ops.render.render(write_still=True)
vista("cajado.png", 7, .6); vista("topo.png", 2.6, 2.9)
