<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Caps. 1 y 2 en vista isométrica (muestra)

**Pregunta:** ¿el valle del Tomero (Cap. 1) y el viaje en avioneta (Cap. 2) se pueden jugar en la vista isométrica de Tunuyán sin perder la historia ni el lugar?

**Estado:** Cap. 1 jugable de punta a punta (2026-12-30). El Cap. 2 está en obra. El juego publicado no cambia.

## Probarlo
- `godot --path . ` abre el menú. Web: `GODOT=godot sh herramientas/exportar_web.sh`, queda en `salida/web/`.
- Pruebas que juegan solas, con teclas y dedos: `godot --path . --fixed-fps 60 -s herramientas/probar.gd -- caso carpeta` (casos: uno, ente, agarres, vidas, dedos, agua).
- Fotos: `herramientas/foto.gd`.

## Cómo se arma
1. `herramientas/arte.py` (texturas) y `campo.py` (el valle, en Blender: `modelos/campo.glb`, `datos/mapa.json`), después `sol.py` (lo que alumbra la luna; usa el mapa).
2. `ente_iso.py`: el Ente publicado (`src/godot-piso7/herramientas/ente.py`) dado vuelta y con menos caras, en `datos/ente.bin` (gzip). `gente.py`: Tomero y los poseídos.
3. `arte/vistas/`: cuadros sacados del juego publicado con `vistas.gd` (cordillera, portal, nave y cabina).
4. Textos: copia de `src/godot-piso7/datos/textos.json`, sin cambios.

## El lugar
El camino, el canal y la pista siguen los del Aeroclub Tupungato en OpenStreetMap (pista de 1024 m, canal paralelo a unos 65 m), con el mapa girado unos 15,6 grados para que el canal corra derecho. El largo del callejón (210 m) sale del nivel publicado a 26 píxeles por metro. Las casas son del juego: en el mapa no están.
Mapa: © OpenStreetMap contributors.

## Propuestas nuestras, sin confirmar
Las casas se caminan desde arriba (antes en primera persona); seis corazones y tres vidas; rastros en el piso que avisan los ataques del Ente (rojo: agacharse o salir; verde: barre el piso); trompadas hasta agarrar la escopeta; tres medias vueltas por compuerta tocando el botón; el ojo del Ente saca 4,5 y se cierra 2,3 s.
