"""Rostos da tela de aparência: quatro PNG com fundo transparente. Desenho autoral.

Python puro, sem bibliotecas: python tools/rostos.py <pasta>. Cada forma é uma curva
preenchida com borda suave. As medidas vão de 0 a 1 na frente da cabeça, com Y para baixo.
"""
import sys, zlib, struct
from math import hypot
from pathlib import Path
from multiprocessing import Pool
N = 512

def caneta(p, r0, r1=None, n=60):
    """Traço por uma curva de Bézier quadrática, com grossura de r0 a r1."""
    r1 = r0 if r1 is None else r1; a, b, c = p
    return [((1-t)**2*a[0]+2*t*(1-t)*b[0]+t*t*c[0], (1-t)**2*a[1]+2*t*(1-t)*b[1]+t*t*c[1], r0+(r1-r0)*t) for t in (i/n for i in range(n+1))]
def dtraco(x, y, pts):
    return min(hypot(x-px, y-py)-r for px, py, r in pts)
def doval(x, y, cx, cy, rx, ry):
    k = hypot((x-cx)/rx, (y-cy)/ry); return (k-1)*min(rx, ry)

PRETO, BRANCO, FIO = (26, 18, 16), (246, 242, 234), (48, 30, 22)
def olho(l, cy, ry, iris, rx=.060, cx=.155, puxa=0):
    """Branco, íris, pupila, brilho e pálpebra de um lado."""
    x = .5+l*cx
    return [("o", BRANCO, x, cy, rx, ry), ("c", iris, x-l*.004, cy+.006, rx*.66, min(ry*.86, rx*.80), x, cy, rx, ry),
            ("c", PRETO, x-l*.004, cy+.008, rx*.34, min(ry*.5, rx*.44), x, cy, rx, ry), ("o", (255,255,255), x-.016, cy-ry*.32, .012, .012),
            ("t", PRETO, caneta([(x-rx*1.12, cy-ry*(.15-l*puxa)), (x, cy-ry*1.95), (x+rx*1.12, cy-ry*(.15+l*puxa))], .0095))]
def sobra(l, y0, y1, r=.017, x0=.085, x1=.235, alto=.03):
    return [("t", FIO, caneta([(.5+l*x0, y0), (.5+l*(x0+x1)/2, min(y0, y1)-alto), (.5+l*x1, y1)], r, r*.45))]
def nariz(y=.60): return [("s", (110, 60, 45), caneta([(.478, y), (.5, y+.018), (.522, y)], .007))]
ROSTOS = {
    "Sereno": [*nariz(), *[q for l in (-1, 1) for q in olho(l, .485, .046, (92, 62, 38))+sobra(l, .392, .398)], ("t", (96, 42, 36), caneta([(.43, .705), (.5, .728), (.57, .705)], .0085))],
    "Decidido": [*nariz(), *[q for l in (-1, 1) for q in olho(l, .49, .034, (64, 84, 92), puxa=.25)+sobra(l, .425, .378, .022, alto=.008)], ("t", (92, 40, 34), caneta([(.425, .715), (.5, .702), (.575, .715)], .0095)), ("s", (110, 60, 45), caneta([(.47, .765), (.5, .772), (.53, .765)], .006))],
    "Gentil": [*[("v", (226, 110, 96), .5+l*.245, .605, .055, .032) for l in (-1, 1)], *nariz(), *[q for l in (-1, 1) for q in olho(l, .485, .044, (74, 92, 58))+sobra(l, .376, .386, .012)
        + [("t", PRETO, caneta([(.5+l*.208, .452-.012*k), (.5+l*.226, .444-.016*k), (.5+l*(.240-.006*k), .428-.020*k)], .005, .002)) for k in range(2)]],
        ("t", (168, 62, 62), caneta([(.425, .690), (.5, .752), (.575, .690)], .0105)), ("s", (200, 90, 84), caneta([(.47, .738), (.5, .750), (.53, .738)], .007))],
    "Marcado": [("s", (196, 104, 88), caneta([(.305, .345), (.345, .49), (.325, .655)], .013, .007)), ("s", (232, 160, 140), caneta([(.309, .36), (.349, .49), (.329, .64)], .004, .002)), *nariz(),
        *[q for l in (-1, 1) for q in olho(l, .49, .037, (98, 112, 122) if l < 0 else (78, 54, 36), puxa=.12)], *sobra(1, .412, .380, .021, alto=.012),
        ("t", FIO, caneta([(.415, .412), (.39, .396), (.368, .389)], .021, .016)), ("t", FIO, caneta([(.322, .381), (.295, .378), (.268, .384)], .014, .008)),
        ("t", (92, 40, 34), caneta([(.43, .712), (.52, .716), (.58, .694)], .009))],
}
def faixa(arg):
    nome, y0, y1 = arg; formas = []
    for f in ROSTOS[nome]:
        if f[0] in "ts": xs = [p[0] for p in f[2]]; ys = [p[1] for p in f[2]]; cx = (min(xs), max(xs), min(ys), max(ys)); m = .03
        else: cx = (f[2]-f[4], f[2]+f[4], f[3]-f[5], f[3]+f[5]); m = .05
        formas.append((f, cx[0]-m, cx[1]+m, cx[2]-m, cx[3]+m))
    linhas = b""
    for py in range(y0, y1):
        y = (py+.5)/N; ativas = [f for f in formas if f[3] <= y <= f[4]]; linha = bytearray(b"\0")
        for px in range(N):
            x = (px+.5)/N; r = g = b = a = 0.
            for f, xa, xb, _, _ in ativas:
                if not xa <= x <= xb: continue
                k = f[0]
                if k in "ts": d = dtraco(x, y, f[2])
                elif k == "c": d = max(doval(x, y, *f[2:6]), doval(x, y, *f[6:10]))
                else: d = doval(x, y, *f[2:6])
                if k == "v": c = max(0, min(1, -d/.032))*.38
                else: c = max(0, min(1, .5-d*N))*(.62 if k == "s" else 1)
                if c <= 0: continue
                na = c+a*(1-c); r, g, b = ((v*c+w*a*(1-c))/na for v, w in zip(f[1], (r, g, b))); a = na
            linha += bytes((int(r), int(g), int(b), int(a*255))) if a > 0 else b"\x60\x38\x28\0"
        linhas += linha
    return linhas
def png(nome, dados, out):
    def bloco(t, d): return struct.pack(">I", len(d))+t+d+struct.pack(">I", zlib.crc32(t+d))
    (out/f"{nome}.png").write_bytes(b"\x89PNG\r\n\x1a\n"+bloco(b"IHDR", struct.pack(">IIBBBBB", N, N, 8, 6, 0, 0, 0))+bloco(b"IDAT", zlib.compress(dados, 9))+bloco(b"IEND", b""))
if __name__ == "__main__":
    out = Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True); P = 32
    with Pool(4) as pool:
        for nome in ROSTOS: png(nome, b"".join(pool.map(faixa, [(nome, y, y+P) for y in range(0, N, P)])), out)
