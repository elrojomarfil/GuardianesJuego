"""Achica lo que se baja sin que se note: los mapas de normales quedan con 32 escalones por canal (sin color donde no hay dibujo) y las luces
calculadas con 128. Se corre al final, después de preparar_arte.py y de los modelar_*.py; repetirlo no cambia nada.
   python3 herramientas/aligera.py"""
import glob, os
import numpy as np
from PIL import Image
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'arte')
for f in sorted(glob.glob(f'{D}/*-n.png') + [q for q in glob.glob(f'{D}/luz-*.png') if '-suave' not in q]):
    a = np.array(Image.open(f).convert('RGBA')); q = 2 if '/luz-' in f else 8
    b = np.minimum(255, (a.astype(int) + q // 2) // q * q).astype('u1')
    if q == 8: b[..., 3] = a[..., 3]; b[a[..., 3] == 0] = 0
    if (a != b).any(): Image.fromarray(b).save(f)
