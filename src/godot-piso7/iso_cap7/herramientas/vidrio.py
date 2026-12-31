"""El auto por dentro, Espe de atrás y el sol que dibuja. Dibujado a mano con código, de a píxeles: python3 herramientas/vidrio.py, desde iso_cap7. Deja arte/auto-adentro.png, arte/espe-de-atras.png, arte/sol-trazo.png y datos/sol-trazo.json."""
import json, math
from PIL import Image, ImageDraw
W, H = 240, 135
# --- el auto: el marco de la puerta de atrás
a = Image.new('RGBA', (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(a); O = (15, 14, 20, 255); M = (27, 25, 33, 255); L = (42, 38, 46, 255)
V = [(26, 96), (34, 24), (42, 15), (198, 15), (214, 26), (226, 96)] # el hueco del vidrio
d.rectangle((0, 0, W, H), fill=M); d.polygon([(x + (3 if x > 120 else -3), y + (3 if y > 60 else -3)) for x, y in V], fill=O); d.polygon(V, fill=(0, 0, 0, 0)); d.line([(26, 97), (226, 97)], fill=L, width=2)
d.rectangle((0, 100, W, H), fill=(22, 20, 27, 255)); d.line([(0, 106), (W, 106)], fill=(34, 31, 40, 255)); d.rectangle((150, 112, 196, 118), fill=(33, 30, 38, 255)); d.rectangle((150, 112, 196, 113), fill=(50, 46, 54, 255)); d.ellipse((206, 110, 218, 122), fill=(35, 32, 40, 255)); d.line((212, 116, 222, 112), fill=(60, 56, 62, 255), width=2)
d.rectangle((0, 0, W, 6), fill=(18, 17, 23, 255)); d.line([(58, 7), (96, 7)], fill=(50, 46, 54, 255), width=2)
d.polygon([(0, 135), (0, 52), (12, 46), (20, 56), (22, 135)], fill=(20, 18, 25, 255)); a.save('arte/auto-adentro.png')
# --- Espe, de espaldas: el pelo, la vincha roja y el vestido verde
e = Image.new('RGBA', (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(e); P = [(40, 26, 24), (58, 37, 31), (80, 51, 40)]
d.polygon([(38, 135), (44, 117), (58, 110), (82, 110), (95, 118), (99, 135)], fill=(34, 74, 52, 255)); d.polygon([(82, 110), (95, 118), (99, 135), (90, 135), (86, 119)], fill=(58, 108, 74, 255))
d.ellipse((48, 66, 92, 114), fill=P[0] + (255,)); d.ellipse((52, 67, 91, 106), fill=P[1] + (255,)); d.polygon([(47, 92), (92, 90), (95, 124), (88, 130), (52, 130), (44, 122)], fill=P[0] + (255,))
for x in range(50, 94, 4): d.line([(x, 92), (x + (x - 70) // 12, 126)], fill=P[1] + (255,), width=1)
for x in range(80, 93, 3): d.line([(x, 76 + (x - 80)), (x + 2, 122)], fill=P[2] + (255,), width=1)
d.arc((49, 70, 92, 104), 188, 352, fill=(150, 30, 34, 255), width=5); d.arc((50, 71, 92, 104), 290, 350, fill=(206, 62, 56, 255), width=2); d.ellipse((89, 87, 95, 97), fill=(168, 122, 98, 255)); e.save('arte/espe-de-atras.png')
# --- el sol: un redondel, los rayos y una carita apenas
C = (142, 55); R = 15; tr = []
def seg(p): tr.extend(p); tr.append((-1, -1))
seg([(C[0] + R * math.cos(t / 60 * math.tau - 1.4) * (1 + .05 * math.sin(t / 9)), C[1] + R * math.sin(t / 60 * math.tau - 1.4)) for t in range(63)])
for k in range(8):
    g = k / 8 * math.tau - 1.2; w = .1 * math.sin(k * 5); seg([(C[0] + (R + 4 + q) * math.cos(g + w * q / 9), C[1] + (R + 4 + q) * math.sin(g + w * q / 9)) for q in range(0, 9 + k % 3)])
seg([(C[0] - 5, C[1] - 4 + q * .5) for q in range(4)]); seg([(C[0] + 5, C[1] - 4 + q * .5) for q in range(4)]); seg([(C[0] - 6 + q, C[1] + 4 + 3 * math.sin(q / 12 * math.pi)) for q in range(13)])
s = Image.new('RGBA', (W, H), (0, 0, 0, 0)); px = s.load(); n = len(tr); u = None; dedo = []
for i, p in enumerate(tr):
    if p[0] < 0: dedo.append(u); continue
    u = p; dedo.append(p)
    for y in range(-2, 3):
        for x in range(-2, 3):
            if x * x + y * y <= 3.5:
                q = (round(p[0]) + x, round(p[1]) + y)
                if px[q][3] == 0: px[q] = (min(254, int(i / n * 255)), 0, 0, 255)
s.save('arte/sol-trazo.png'); json.dump([[round(x), round(y)] for x, y in dedo], open('datos/sol-trazo.json', 'w'))
