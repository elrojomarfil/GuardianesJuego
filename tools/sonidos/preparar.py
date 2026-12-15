"""Prepara los efectos de sonido que mandó Cris para el juego.

Lee las grabaciones de tools/sonidos/originales/ y escribe en sonidos/ versiones cortas,
mono y normalizadas. Los pasos se arman como "tiras": cada pisada recortada y puesta a
intervalos fijos (PASO_* segundos), así el juego toca una pisada suelta en cada apoyo del pie.
Uso: python3 tools/sonidos/preparar.py   (necesita ffmpeg y numpy)
"""
import os, subprocess, numpy as np

RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ORIG = os.path.join(RAIZ, 'tools', 'sonidos', 'originales')
SAL = os.path.join(RAIZ, 'sonidos')
SR = 32000
# separación entre pisadas dentro de cada tira (el juego usa los mismos valores en CFG.sonidos)
PASO_CAMINA, PASO_CORRE = .4, .3

def leer(nombre):
    raw = subprocess.run(['ffmpeg', '-v', 'error', '-i', os.path.join(ORIG, nombre), '-ac', '1', '-ar', str(SR), '-f', 's16le', '-'], capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.int16).astype(np.float32) / 32768

def escribir(nombre, x, kbps=64):
    x = np.clip(x, -1, 1); pcm = (x * 32767).astype(np.int16).tobytes()
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 's16le', '-ar', str(SR), '-ac', '1', '-i', '-', '-b:a', f'{kbps}k', os.path.join(SAL, nombre)], input=pcm, check=True)

def env(x, hop=.005):
    h = int(SR * hop); n = len(x) // h
    return np.sqrt((x[:n * h].reshape(n, h) ** 2).mean(1)), hop

def golpes(x, rel=.3, sep=.15):
    e, hop = env(x); thr = e.max() * rel; out = []
    for i in range(1, len(e) - 1):
        if e[i] > thr and e[i] >= e[i - 1] and e[i] >= e[i + 1] and (not out or (i - out[-1]) * hop > sep): out.append(i)
    return [i * hop for i in out]

def recortar_inicio(x, rel=.02):
    i = np.argmax(np.abs(x) > np.abs(x).max() * rel); return x[max(0, i - int(SR * .005)):]

def fundido(x, fin=.3, ini=.004):
    x = x.copy(); a = int(SR * ini); b = min(len(x), int(SR * fin))
    if a: x[:a] *= np.linspace(0, 1, a)
    x[-b:] *= np.linspace(1, 0, b) ** 2; return x

def normal(x, pico=.89): return x * (pico / (np.abs(x).max() + 1e-9))

def tira(x, tiempos, largo, sep, n):
    """Recorta n pisadas (las más fuertes y distintas) y las pone cada `sep` segundos."""
    e, hop = env(x); fuerza = [e[int(t / hop)] for t in tiempos]
    elegidos = sorted(sorted(range(len(tiempos)), key=lambda i: -fuerza[i])[:n], key=lambda i: tiempos[i])
    out = np.zeros(int(SR * sep * n))
    for k, i in enumerate(elegidos):
        a = max(0, int(SR * (tiempos[i] - .015))); seg = fundido(normal(x[a:a + int(SR * largo)]), fin=largo * .5)
        out[int(SR * sep * k):int(SR * sep * k) + len(seg)] += seg
    return out

os.makedirs(SAL, exist_ok=True)
# escopeta, gritos y pasos del Ente: sin silencio al principio y a volumen parejo
escribir('escopeta.mp3', normal(fundido(recortar_inicio(leer('escopeta.mp3'))[:int(SR * 2.6)], fin=.8)), 96)
escribir('ente-grito.mp3', normal(fundido(recortar_inicio(leer('ente-grito.mp3')), fin=.6)), 80)
escribir('ente-muere.mp3', normal(fundido(recortar_inicio(leer('ente-muere.mp3')), fin=.5)), 80)
escribir('ente-pasos.mp3', normal(fundido(recortar_inicio(leer('ente-pasos.mp3')), fin=.4), .8))
# pasos de Tomero: tiras de pisadas sueltas
cam = leer('pasos-camina.mp3'); escribir('pasos-camina.mp3', tira(cam, golpes(cam), .3, PASO_CAMINA, 6))
cor = leer('pasos-corre.mp3')[:int(SR * 20)]; escribir('pasos-corre.mp3', tira(cor, golpes(cor, .45, .2), .22, PASO_CORRE, 8))
# poseídos (grabados por Cris): gruñido del viñatero (la mujer usa el mismo, más agudo), del gordo,
# mordida en el cuello y quejido al morir. Se cortan a un largo que no tape el resto y se igualan por energía (RMS),
# porque vienen grabados muy bajos y con picos distintos.
def parejo(x, rms=.16, pico=.95):
    x = x * (rms / (np.sqrt((x ** 2).mean()) + 1e-9)); m = np.abs(x).max()
    return x * (pico / m) if m > pico else x
def corto(nombre, largo, fin): return fundido(recortar_inicio(leer(nombre))[:int(SR * largo)], fin=fin)
escribir('zombi-normal.mp3', parejo(corto('zombi-normal.mp3', 2.4, .6)))
escribir('zombi-gordo.mp3', parejo(corto('zombi-gordo.mp3', 2.8, .7)))
escribir('zombi-muerde.mp3', parejo(corto('zombi-muerde.mp3', 2.2, .5), .2))
escribir('zombi-moribundo.mp3', parejo(corto('zombi-moribundo.mp3', 3.0, .6), .14))
# compuerta: una vuelta del volante (suena en cada toque de ACCIÓN). Viene saturada: se baja un poco.
escribir('compuerta.mp3', normal(fundido(recortar_inicio(leer('compuerta.mp3')), fin=.35), .85))
# puerta de las casas: la grabación tiene la puerta que se abre (~0,4 s) y la que se cierra (~3,5 s); se separan
pu = leer('puerta.mp3')
escribir('puerta-abre.mp3', parejo(fundido(recortar_inicio(pu[int(SR * .3):int(SR * 1.7)]), fin=.5), .14))
escribir('puerta-cierra.mp3', parejo(fundido(recortar_inicio(pu[int(SR * 3.4):int(SR * 4.9)]), fin=.6), .14))
# papel: leer la nota de los vecinos y agarrar el mapa
escribir('papel.mp3', parejo(fundido(recortar_inicio(leer('papel.mp3')), fin=.3), .14))
# picaporte de la casa cerrada con llave
escribir('puerta-cerrada.mp3', parejo(fundido(recortar_inicio(leer('puerta-cerrada.mp3')), fin=.3), .14))
# entrar a la casa: los primeros pasos sobre el piso de madera
casa = leer('pasos-casa.mp3'); escribir('pasos-casa.mp3', normal(fundido(casa[int(SR * 1.55):int(SR * 4.3)], fin=.7), .7))
# Cap. 2: la avioneta. El arranque entero (aviso + motor que prende) y un loop del motor en vuelo:
# se toma un tramo parejo de la grabación y se cruzan las puntas para que empalme sin salto.
escribir('avioneta-arranca.mp3', normal(fundido(leer('motor aviso enciende.mp3'), fin=1.2)), 80)
v = leer('avioneta volando.mp3'); a, b, xf = int(SR * 10), int(SR * 34), int(SR * 1.5)
lazo = v[a:b].copy(); cola = v[b:b + xf]
lazo[:xf] = lazo[:xf] * np.linspace(0, 1, xf) + cola * np.linspace(1, 0, xf)
escribir('avioneta-vuela.mp3', normal(lazo, .8), 80)
# Cap. 3: la pistola 9 mm de Josefa y el monstruo Ramírez (gruñido y muerte), grabados por Cris
escribir('pistola.mp3', normal(fundido(recortar_inicio(leer('sonidopistola9mm.mp3'))[:int(SR * 1.4)], fin=.7)), 96)
escribir('mutado-grune.mp3', parejo(corto('monstruoramieezgruñido.mp3', 2.6, .6), .18), 80)
mm = leer('monstruo Ramirezmuere.mp3'); e, hop = env(mm); i0 = max(0, int(SR * hop * np.argmax(e > e.max() * .2)) - int(SR * .02))  # arranca con un clic y casi un segundo de silencio
escribir('mutado-muere.mp3', parejo(fundido(mm[i0:i0 + int(SR * 2.6)], fin=.8), .2), 80)
for f in sorted(os.listdir(SAL)): print(f, os.path.getsize(os.path.join(SAL, f)))
# Cap. 3: doña Nélida, la viejita del 6 A (Cris, "zombienelida"): suena al entrar a su departamento y sus gruñidos salen de acá
escribir('zombi-nelida.mp3', parejo(fundido(recortar_inicio(leer('zombienelida.mp3')), fin=.8), .16), 80)
# Cap. 4: el revólver .38 de don Rubén (Cris): el disparo, el ruido al sacarlo, y un casquillo que cae después de cada tiro de la pistola
escribir('revolver.mp3', normal(fundido(recortar_inicio(leer('disparorevolver.mp3')), fin=.4)), 96)
escribir('revolver-equipa.mp3', parejo(fundido(recortar_inicio(leer('cuandoequipaselrevolver.mp3')), fin=.4), .18), 80)
cq = leer('casquillocae.mp3'); escribir('casquillo.mp3', parejo(fundido(recortar_inicio(cq[int(SR * 6.6):int(SR * 7.6)]), fin=.3), .12), 80)
