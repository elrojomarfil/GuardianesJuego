# El edificio de Josefa (Caps. 3 y 4) en vista isométrica

Es lo que se juega: Cris dio el OK para publicarlo el 2026-12-30. El de costado sigue entero y se abre con `?costado` en la dirección. Cómo está unido al resto del juego: "Los capítulos en vista isométrica", en el README de `src/godot-piso7/`.

La idea: solo se dibuja lo que Josefa alcanza a ver. Lo que tapa una pared o una puerta cerrada queda negro, y lo demás depende de la linterna y de la luna.

## Cómo se corre
- Desde `src/godot-piso7/`: `godot --path . iso_edificio/juego.tscn` lo abre solo, con un menú para empezar en cada parte.
- Modelos: `python3 herramientas/arte.py` y `piso.py` (los pisos 7, 6 y 5 y la escalera: `piso7.py`, `piso6.py`, `piso5.py`, `escalera.py`, `bajada.py`, `piso1.py`, `piso0.py`; lo compartido, en `edificio.py`), `gente.py`, `josefa.py`, `espe.py`, `familia.py` (los vecinos), `ramirez.py` (con `bpy`).
- Pruebas, juegan solas con teclas, mouse o dedos: `xvfb-run godot --path . --fixed-fps 60 -s iso_edificio/herramientas/probar.gd -- todo carpeta`. Casos: `titulo pieza depto pasillo sietea pelea ramirez torpes dedos todo` (`todo` es el piso 7) y `escalera seis seis_b nelida agarres torpes6 muere6 dedos6` (`seis` es el piso 6 entero). Del piso 5: `cinco1` (pasillo), `cinco2` (5 B), `cinco3` (5 A), `cinco4` (con Espe hasta el final), `espe torpes5 torpes5b dedos5`. De la bajada: `bajada` (entera), `bajada2` (desde el 2º), `bajada3` (la agarran, se muere, pierde a la rubia), `bajan torpesb dedosb`. De la planta baja y el 1º: `asc` (la pelea entera), `col` (la columna), `barra` (sin balas), `uno` (don Rubén, el .38, la llave y la salida), `llegan0 dedos0`. Los de dedos van con `--resolution 1280x576`.

## Cómo está hecho
- `scripts/ajustes.gd`: todos los números. `historia.gd`: los pasos y los lugares que se tocan. `mundo.gd`: paredes, puertas, choques. `juego.gd`: cámara y dibujo.
- **La vista** (`shaders/alcance.gdshader`): una franja de 1024 direcciones con lo lejos que llega la mirada de Josefa; `ve()` en `luz.gdshaderinc` la consulta para el piso, los cuerpos y el aire. La franja mide 4 de alto porque con 1 la placa no la deja leer.
- **El dibujo va en capas:** el color en píxeles enteros, la luz aparte y suave (nunca pixelada), el aire a media resolución, y `final.gdshader` los une.
- **La luna** (`luna_en()` en `luz.gdshaderinc`): entra derecho por cada ventana, hacia adentro del cuarto. Hay una dirección por pared (`LUNA_H`, `LUNA_V`): con una sola para todas, vista desde esta cámara, caía como una cortina pegada a la ventana (Cris, 2026-12-30). La niebla de adentro del haz está en `aire.gdshader` (`niebla` dice cuánta; en la escalera, menos) y el polvo que flota, en `motas.gd` y `mota.gdshader` (`MOTAS` por ventana). Pruebas con fotos: `luna luna2 luna3`.
- **Los pisos:** `Mundo.pone("piso7"|"piso6"|"piso5"|"escalera")` cambia de piso y guarda cómo quedó cada uno. `seis.gd` tiene los lugares y la gente del 6; `escalera.gd`, el cruce, que se saltea con un toque.
- **El piso 5** (`cinco.gd`): el agua es un rectángulo que `piso.gdshader` oscurece y mueve (`Mundo.agua`); el otro como Ramírez es otro `Ramirez` con `se_va`, que se escapa por el ducto.
- **Espe** (`espe.gd`): sigue a Josefa, se esconde en los puntos de `ESCONDITES` y los poseídos la eligen a ella si está más cerca y a la vista.
- **La bajada** (`bajada.gd`): Josefa corre sola por `_camino`; las cosas pasan en `_eventos` y las frenadas en `_frenadas()`, las dos por metros recorridos. Los tramos que quedan arriba se bajan (`_corta`) para que no tapen. `Josefa.piso` es la altura donde está parada. La ventana se repite cada piso con `cada` en `luz.gdshaderinc`.
- **La planta baja y el 1º** (`cero.gd`): `piso0.py` y `piso1.py`. Lo del ascensor es `masa.gd` (el cuerpo, que maneja todo) y tres `tentaculo.gd`; los dos heredan de `carne.gd`, sin esqueleto: la malla se arma en cada cuadro. La columna que cae corta el paso con `Mundo.estorbos`.
- **El cuadrúpedo** (`cuadrupedo.gd`): hereda de `Ramirez`; se prende de dos paredes, avisa (`tensa`) y salta adonde estaba Josefa: si se corrió, cae mal.
- **Los poseídos** (`poseido.gd`): el hombre, la mujer, doña Nélida, el gordo y la pareja del 5 B. Heredan de `IsoSPoseido` (`iso_sigilo/`): de ahí salen cómo ven, oyen, caminan y caen. Don Rubén es `encargado.gd`, la clase de antes. Sus números y sus agarres están en `ajustes.gd` (`POSEIDO`, `AGARRES`): toques, palanca a los lados o tirar para atrás.
- `planta*.png`: distancia a las paredes, alto de los muebles y distancia a todo.
- Las paredes que tapan se bajan solas (`Mundo._baja`).
- Diálogos: `datos/dialogos.json`, copiados del juego sin cambios. Sonidos y música, los del juego.

## La cinemática de Ramírez
Pedido de Cris del 01/01/2027: Josefa sale de la pieza del 7 A, caen gotas verdes del techo, mira y está él. A Josefa se la ve siempre de espaldas (corrección suya), con la piel más clara, la cola alta, larga y lisa, y sin aros (pedido del 02/01/2027; solo acá, la del juego no cambia).
- `scripts/cinematica.gd` y `video/ramirez.ogv` (sin sonido). Tapa todo y el juego queda quieto. El siseo y el grito son `mutado-sisea` y `mutado-grune`, los del juego; `mutado-grune` es el que grabó Cris. La música es la que ya sonaba.
- La pasa `_presenta()` en `historia.gd`, una vez por partida; dos toques la saltean. Al volver, él se tira del techo (`se_tira` en `ramirez.gd`). Si se pierde y se reintenta, sale del baño como antes. "La puerta del baño... está abierta." se lee arriba del video.
- Se hizo en Blender (Cycles) con los códigos de `/mnt/project-files/guardianes/cinematica-ramirez/codigo/` (`pelir.py` los planos, `armar.py` el acabado).
- Prueba: `cine`. En las demás pruebas no se pasa.

## El sigilo
Pedido de Cris del 31/12/2026. Hay en los pisos 6 y 5 (`hay_sigilo()` en `juego.gd`); con Ramírez, el otro como él, el cuadrúpedo, lo del ascensor y don Rubén, no.
- C, B del joystick o AGACHAR: Josefa se agacha, tapa la linterna con la mano (`TAPA`) y hace menos ruido, también en el agua del 5. Por eso curarse es solo con H (o la cruceta para abajo). Corriendo, apuntando o con un golpe se para.
- Por la espalda de uno que no la vio, MATAR (E); en el teléfono TIRAR pasa a ser ATACAR. Lo que le preguntan a `juego.gd` las clases de `iso_sigilo/` está junto, en "el sigilo".
- La luz de la linterna la delata; la verde del ascensor, la luna y los tiros, también. El ojo de arriba a la izquierda es el de los otros capítulos.
- A la que come en el 5 B se le llega por atrás, agachada; cuando cae, el marido se levanta. Doña Nélida se da vuelta siempre: es el susto.
- Espe se agacha con ella y no la delata.
- En qué anda cada uno: `HACEN` en `seis.gd` y `cinco.gd`. La sangre y los conos de la primera vez: `piso.gd` y `shaders/charco.gdshader`, que respetan lo que Josefa ve.
- Pruebas: `sigilo6 sigilo5 sigilo_espe quieta dedos_sigilo`. Capítulos solos, para mandar: `herramientas/exportar_sola.sh`. `bajada2` falla desde antes: espera un final que ya no está ahí.

## Qué se encontró
- La pelea parada contra Ramírez no se podía ganar: cada golpe cortaba la recarga y había que empezarla de nuevo. Ahora sigue desde donde quedó.
- De cerca, el haz pasa por arriba de Ramírez y no se lo distinguía; los cuerpos se alumbran por la dirección de la linterna, no por la altura.
- Peso: 38 MB, 32 son del motor. Falta medir la fluidez en un teléfono real.
- En GDScript, un `elif` después de un `if x: ...; if y: ...` de una sola línea se cuelga del `if` de adentro: así Espe no se escondía. Y lo que sigue a `func(): return x; ...` en el mismo renglón no se ejecuta.
