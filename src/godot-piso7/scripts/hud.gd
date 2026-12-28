class_name Hud
extends Control
## Corazones, vidas, pila, arma, textos, la interfaz de las piezas y los controles táctiles. Todo en los 216 px de alto del juego.

signal toco ## cualquier toque o tecla
signal cambia_arma
signal llama_al_perro

const LETRA := preload("res://arte/letra.fnt")
const BLOQUE := preload("res://fuentes/anton.woff2")
const PIZARRA := preload("res://arte/pizarra.png")
const CREMA := Color8(255, 224, 138)
## La tarjeta de la primera vez con la pistola: la misma del juego de siempre.
const TUTORIALES := {"pistola": ["PISTOLA Y LINTERNA",
	["Mantené ACCIÓN apretado para apuntar: la linterna alumbra hacia donde apuntás.", "Mové la palanca en media luna para subir o bajar el arma.", "Soltá ACCIÓN para disparar. A la cabeza es lo más seguro.", "ARMA guarda la pistola y volvés a los puños (con la linterna en la mano).", "EMPUJAR te lo saca de adelante. Con la palanca para el otro lado, das un paso atrás. Si te agarra, forcejeá hasta zafarte."],
	["Mantené X para apuntar: la linterna alumbra hacia donde apuntás.", "▲ y ▼ suben y bajan el arma.", "Soltá X para disparar. A la cabeza es lo más seguro.", "Q guarda la pistola y volvés a los puños (con la linterna en la mano).", "C lo empuja. Con la flecha para el otro lado, das un paso atrás. Si te agarra, forcejeá hasta zafarte."]],
	"escopeta": ["ESCOPETA DEL ABUELO",
		["Mantené ACCIÓN apretado para apuntar.", "Mové la palanca en media luna: arriba sube el caño, abajo lo baja.", "Soltá ACCIÓN para disparar.", "Agachado o cuerpo a tierra también se apunta. ARMA vuelve a los puños.", "EMPUJAR te lo saca de adelante. Si te agarra, forcejeá hasta zafarte."],
		["Mantené X para apuntar.", "▲ y ▼ suben y bajan el caño.", "Soltá X para disparar.", "Agachado o cuerpo a tierra también se apunta. Q vuelve a los puños.", "C lo empuja. Si te agarra, forcejeá hasta zafarte."]],
	"fal": ["FAL",
		["Un toque de ACCIÓN es un tiro. Mantenelo apretado y sale una ráfaga; la palanca mueve el caño.", "Llega mucho más lejos y casi siempre alcanza con un tiro.", "Hay pocas balas, la ráfaga las gasta en un segundo, y el ruido trae más poseídos.", "ARMA cambia entre los puños, la escopeta y el FAL."],
		["Un toque de X es un tiro. Mantenela apretada y sale una ráfaga; ▲ y ▼ mueven el caño.", "Llega mucho más lejos y casi siempre alcanza con un tiro.", "Hay pocas balas, la ráfaga las gasta en un segundo, y el ruido trae más poseídos.", "Q cambia entre los puños, la escopeta y el FAL."]],
	"pelea": ["VAN A RODEARTE",
		["Cuando uno levanta los brazos, las piñas ya no lo frenan: EMPUJAR.", "Si lo empujás contra otro, caen los dos.", "Al que cayó, PISAR antes de que se levante.", "Un ! avisa que te atacan de atrás. La palanca elige a qué lado vas."],
		["Cuando uno levanta los brazos, las piñas ya no lo frenan: C lo empuja.", "Si lo empujás contra otro, caen los dos.", "Al que cayó, pisalo con X antes de que se levante.", "Un ! avisa que te atacan de atrás. ◀ y ▶ eligen a qué lado vas."]],
	"manejo": ["LA CAMIONETA",
		["Palanca arriba y abajo: cambiás de carril.", "Palanca adelante y atrás: acelerás y frenás.", "TIRAR: el Tomero dispara al que tengan adelante. El soldado cuida el otro carril.", "Se los puede atropellar, pero cada golpe la rompe un poco más. Las cajas la arreglan."],
		["▲ y ▼: cambiás de carril.", "▶ y ◀: acelerás y frenás.", "Z o X: el Tomero dispara al que tengan adelante. El soldado cuida el otro carril.", "Se los puede atropellar, pero cada golpe la rompe un poco más. Las cajas la arreglan."]],
	"cabalgata": ["A CABALLO",
		["Cuanto más llevás la palanca, más corre: paso, trote y galope. Para el otro lado frena y pega la vuelta.", "Arriba y abajo: a lo ancho del camino.", "BAJAR te deja donde quieras. Después, SILBAR lo llama.", "Al galope te los llevás puestos, pero se oye de lejos."],
		["▶ y ◀: galopa. Con Shift va al paso. Para el otro lado frena y pega la vuelta.", "▲ y ▼: a lo ancho del camino. Espacio salta. Z o X: la escopeta.", "Q te baja donde quieras. Después, F le silba y viene.", "Al galope te los llevás puestos, pero se oye de lejos."]],
	"tarde": ["ANTES DE QUE OSCUREZCA",
		["Afuera hay tablas, leña, agua envasada y comida. Se lleva una cosa por vez.", "Las tablas se clavan en las ventanas o se dejan en la puerta. La leña es la luz de la noche.", "ACCIÓN suelta lo que llevás. Con las manos ocupadas no se pelea.", "No alcanza el tiempo para todo."],
		["Afuera hay tablas, leña, agua envasada y comida. Se lleva una cosa por vez.", "Las tablas se clavan en las ventanas o se dejan en la puerta. La leña es la luz de la noche.", "Z suelta lo que llevás. Con las manos ocupadas no se pelea.", "No alcanza el tiempo para todo."]],
	"compuerta": ["COMPUERTA",
		["Parate frente al volante y tocá ACCIÓN.", "Cada toque es media vuelta: con 3 toques se abre.", "El agua corre por la acequia hasta la compuerta siguiente. Abrilas en orden."],
		["Parate frente al volante y tocá Z.", "Cada toque es media vuelta: con 3 toques se abre.", "El agua corre por la acequia hasta la compuerta siguiente. Abrilas en orden."]]}

var partida: Partida
var quien := "JOSEFA" ## quien se maneja: de quién es un renglón sin nombre
var ajustes: Ajustes
var pieza: Pieza
var menu: Menu
var mochila := Mochila.new()
var cartel := "" ## lo que se puede usar ahí (▲ PUERTA)
var cartel_x := 0.0
var aviso := ""
var aviso_t := 0.0
var aviso_fijo := false ## se queda hasta el próximo aviso
var escena := false ## una escena que se mira y se puede saltear: la escalera
var titulo := true
var jefe := -1.0
var jefe_nombre := "RAMÍREZ"
var jefe_nota := ""
var espe: Espe
var perro_aguante := 3 ## cómo está el perro
var al_perro := "" ## lo que se le puede pedir al perro (perro.gd, orden()); vacío, nada
var susto := Vector2.INF ## dónde va el "!" de Espe
var apunta := false ## en la bajada, la palanca y ACCIÓN andan como siempre
var apuntando := false ## y se ven cuando hay a qué tirarle
var barra := {} ## lo que se juega en la bajada (ver bajada.gd)
var opciones: Array = [] ## un menú corto en medio del juego: [texto, qué hace]
var _opcion := 0
var vuelo := {} ## lo que se muestra volando (ver vuelo.gd)
var limpio := false ## una escena que se maneja sin corazones ni controles: la avioneta en la pista
var rumbo := {} ## ¿ADÓNDE VAS?: qué hacer con lo que se elija (-1 al sur, 1 al norte)
var _rumbo := 0
var capitulo_t := -1.0 ## hace cuánto está el título del capítulo
var _capitulo := []
var muestra_fps := false ## para medir en cada teléfono
var tactil := DisplayServer.is_touchscreen_available()
var _dialogo: Array = []
var _al_terminar := Callable()
var _letras := 0.0
var cada_linea := 0.0 ## lo mínimo que queda cada renglón: en plena pelea, los toques no se saltean lo que dicen
var _linea_t := 0.0
var _dedo_palanca := -1
var _dedo_accion := -1
var _palanca := Vector2.ZERO
var _salto := false
var _baja := false ## bajarse del caballo
var _empuja := false
var pelea := false ## con un enemigo cerca aparece EMPUJAR
var atras := false ## la palanca va para el otro lado: el botón es un paso atrás
var pide := "" ## lo que se le grita mientras la tienen
var grita_y := 92.0 ## a qué altura va
var forcejeo := "" ## la tienen agarrada: "toques", "lados" o "tiron", lo que hay que hacer para zafarse
var tira := 1 ## con "tiron", para qué lado hay que tirar
var puede := "" ## lo que hace ACCIÓN ahora: REMATAR
var marca_x := 0.0
var _accion_toco := false
var _toque := Vector2(-1, -1)
var _atras := false
const ESPE_CERCA := preload("res://arte/espe-placard.png")
var de_cerca := false ## Espe en el placard
var mapa := false ## el mapa del Valle de Uco, abierto
var pizarra := false ## la pizarra de Hernán, de cerca
var _tarjeta: Array = []
var vueltas := -1 ## cuántas medias vueltas lleva el volante, o -1
var _tutorial := false
var _pausa := false
var _tutorial_t := 0.0
var _t := 0.0

var _haz_pizarra := _haz()

static func _haz() -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.08, 0.2, 0.34, 1.0])
	g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0.35), Color(0, 0, 0, 0.92), Color(0, 0, 0, 1)])
	var h := GradientTexture2D.new()
	h.gradient = g
	h.width = 256
	h.height = 256
	h.fill = GradientTexture2D.FILL_RADIAL
	h.fill_from = Vector2(0.5, 0.5)
	h.fill_to = Vector2(1.0, 0.5)
	return h

func _ready() -> void:
	mochila.hud = self
	mochila.set_anchors_preset(Control.PRESET_FULL_RECT)
	mochila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mochila.show_behind_parent = true
	add_child(mochila)

func _palanca_c() -> Vector2: return Vector2(46, size.y - 44)
func _accion_c() -> Vector2: return Vector2(size.x - 34, size.y - 36)
func _salto_c() -> Vector2: return Vector2(size.x - 78, size.y - 28)
func _arma_c() -> Vector2: return Vector2(size.x - 40, size.y - 82)
func _perro_c() -> Vector2: return Vector2(size.x - 40, size.y - 118)
func _empuja_c() -> Vector2: return Vector2(size.x - 86, size.y - 68)
func _bandolera_c() -> Rect2: return Rect2(4, 27.0 + _renglones() * 10.0, 66, 18) if _lleva_bolso() else Rect2()
func _es_tomero() -> bool: return quien == "TOMERO"
## Cuántos van con el que se maneja: cada uno ocupa un renglón bajo los corazones.
func _renglones() -> int: return int(espe.esta()) + int(partida.perro and _es_tomero())
func _lleva_bolso() -> bool: return partida.mochila or not _es_tomero()
func _tiene_arma() -> bool: return partida.escopeta if _es_tomero() else partida.arma()

func hablando() -> bool:
	return not _dialogo.is_empty()

## Hay algo abierto que deja el juego esperando.
func tapado() -> bool:
	return mochila.abierta or _tutorial or _pausa or pizarra or mapa or foto or nombra.is_valid()

## Quién está hablando, o nadie.
func habla() -> String:
	return _dialogo[0].who if hablando() and _letras < (_dialogo[0].text as String).length() else ""

## Corta el diálogo: pasó algo.
func callar() -> void:
	_dialogo = []
	_al_terminar = Callable()

func decir(clave: String, al_terminar := Callable()) -> void:
	_dialogo = (Datos.textos[clave] as Array).map(func(r: Variant) -> Dictionary: return {"who": quien, "text": r} if r is String else r)
	if partida and partida.nombre_perro != "": # algunos lo nombran
		_dialogo = _dialogo.map(func(r: Dictionary) -> Dictionary: return r.merged({"text": String(r.text).replace("{perro}", partida.nombre_perro)}, true))
	if (_dialogo[0].who as String).begins_with("RADIO"):
		mochila.sonido.toca("radio")
	_al_terminar = al_terminar
	_letras = 0.0
	_linea_t = 0.0
	cada_linea = 0.0

func decir_texto(s: String) -> void:
	decir_varios([s])

func decir_varios(l: Array) -> void:
	_dialogo = l.map(func(s: String) -> Dictionary: return {"who": quien, "text": s})
	_al_terminar = Callable()
	_letras = 0.0

## Un menú corto: elige una opción y la hace.
func elegir(l: Array) -> void:
	opciones = l
	_opcion = 0
	soltar()

func _elige(i: int) -> void:
	var f: Callable = opciones[i][1]
	opciones = []
	soltar()
	f.call()

func _caja_opciones() -> Rect2:
	var w := 60.0
	for o: Array in opciones:
		w = maxf(w, mide(o[0]) + 26.0)
	return Rect2(roundf(size.x / 2.0 - w / 2.0), 84, w, opciones.size() * 18.0 + 6.0)

## El título de un capítulo, sobre negro. Se va solo o tocando, y después sigue la historia.
func capitulo(n: int, nombre: String, sigue: Callable, en_negro := true) -> void:
	soltar()
	_capitulo = [n, nombre, sigue, en_negro]
	capitulo_t = 0.0

func _pasa_capitulo(dt: float) -> void:
	if capitulo_t < 0.0:
		return
	capitulo_t += dt
	if capitulo_t > 5.4:
		capitulo_t = -1.0
		(_capitulo[2] as Callable).call()

func avisar(s: String, fijo := false) -> void:
	aviso = s
	aviso_t = 0.0
	aviso_fijo = fijo

func tutorial(cual := "pistola") -> void:
	_tarjeta = TUTORIALES[cual]
	_tutorial = true
	_tutorial_t = 0.0

func pausar() -> void:
	if titulo or hablando() or tapado():
		return
	soltar()
	_pausa = true
	AudioServer.set_bus_mute(0, true)

## Suelta los dedos: al cambiar de pantalla no tiene que quedar nada apretado.
func soltar() -> void:
	_dedo_palanca = -1
	_dedo_accion = -1
	_palanca = Vector2.ZERO
	_salto = false
	_empuja = false
	_accion_toco = false
	_toque = Vector2(-1, -1)

func _avanza() -> void:
	if not hablando() or _linea_t < cada_linea:
		return
	if _letras < (_dialogo[0].text as String).length():
		_letras = 999.0
		return
	_dialogo.pop_front()
	_letras = 0.0
	_linea_t = 0.0
	if _dialogo.is_empty():
		cada_linea = 0.0
	if _dialogo.is_empty() and _al_terminar.is_valid():
		var f := _al_terminar
		_al_terminar = Callable()
		f.call()

## Lo que está abierto se queda con el toque o la tecla. Devuelve si lo usó.
func _atiende(p: Vector2, tecla: int) -> bool:
	if titulo:
		return true
	if _pausa:
		_pausa = false
		AudioServer.set_bus_mute(0, false)
		return true
	if capitulo_t >= 0.0:
		if capitulo_t > 1.2:
			capitulo_t = maxf(capitulo_t, 4.6)
		return true
	if hablando():
		_avanza()
		return true
	if not opciones.is_empty():
		var c := _caja_opciones()
		if p.x >= 0.0:
			if c.has_point(p):
				_elige(clampi(int((p.y - c.position.y - 3.0) / 18.0), 0, opciones.size() - 1))
		elif tecla in [KEY_UP, KEY_W, KEY_DOWN, KEY_S]:
			_opcion = posmod(_opcion + (1 if tecla in [KEY_DOWN, KEY_S] else -1), opciones.size())
		elif tecla in [KEY_Z, KEY_X, KEY_ENTER, KEY_SPACE]:
			_elige(_opcion)
		return true
	if not rumbo.is_empty():
		if p.x >= 0.0:
			_va_para(-1 if p.x < size.x / 2.0 else 1)
		elif tecla in [KEY_LEFT, KEY_A, KEY_RIGHT, KEY_D]:
			_rumbo = -1 if tecla in [KEY_LEFT, KEY_A] else 1
			mochila.sonido.toca("elige")
		elif tecla in [KEY_Z, KEY_X, KEY_ENTER, KEY_SPACE] and _rumbo != 0:
			_va_para(_rumbo)
		return true
	if nombra.is_valid():
		if p.x >= 0.0:
			_toca_nombre(p)
		return true
	if foto:
		if _foto_t > 0.8:
			foto = false
			soltar()
			_al_cerrar.call()
		return true
	if mapa:
		mapa = false
		soltar()
		return true
	if pizarra:
		pizarra = false
		soltar()
		return true
	if _tutorial:
		if _tutorial_t > 0.6:
			_tutorial = false
			soltar()
		return true
	if mochila.abierta:
		if p.x >= 0.0:
			mochila.toque(p)
		elif tecla in [KEY_UP, KEY_W, KEY_LEFT]:
			mochila.mover(-1)
		elif tecla in [KEY_DOWN, KEY_S, KEY_RIGHT]:
			mochila.mover(1)
		elif tecla in [KEY_Z, KEY_ENTER, KEY_SPACE]:
			mochila.usar()
		else:
			mochila.cerrar()
		return true
	return false

func _va_para(lado: int) -> void:
	var f: Callable = rumbo.hace
	rumbo = {}
	soltar()
	f.call(lado)

func _input(e: InputEvent) -> void:
	if menu and menu.abierto:
		return
	if e is InputEventScreenTouch:
		var p: Vector2 = e.position
		if e.pressed:
			if not _atiende(p, 0):
				_toca_juego(p, e.index)
			toco.emit()
		else:
			if e.index == _dedo_palanca:
				_dedo_palanca = -1
				_palanca = Vector2.ZERO
			if e.index == _dedo_accion:
				_dedo_accion = -1
	elif e is InputEventScreenDrag and e.index == _dedo_palanca:
		_mueve_palanca(e.position)
	elif e is InputEventMouseButton and e.pressed and not tactil: # en la compu también se puede tocar con el mouse
		if not _atiende(e.position, 0):
			if pieza.abierta() or escena:
				_toque = e.position
			elif _bandolera_c().has_point(e.position) and vuelo.is_empty():
				mochila.abrir()
		toco.emit()
	elif e is InputEventKey and e.pressed and nombra.is_valid():
		_escribe(e)
	elif e is InputEventKey and e.pressed and not e.echo:
		var k: Key = e.physical_keycode
		if not _atiende(Vector2(-1, -1), k):
			if k in [KEY_Z, KEY_X, KEY_ENTER] or (pieza.abierta() and k in [KEY_SPACE, KEY_E]):
				if pieza.abierta() and k == KEY_X:
					_atras = true
				else:
					_accion_toco = true
			elif k == KEY_C:
				_empuja = true
			elif k in [KEY_UP, KEY_W, KEY_SPACE, KEY_E] and not (vuelo.has("salta") and k in [KEY_UP, KEY_W]): # a caballo, arriba es para el fondo
				_salto = true
			elif k == KEY_BACKSPACE or (k == KEY_ESCAPE and pieza.abierta()):
				_atras = true
			elif k in [KEY_P, KEY_ESCAPE]:
				pausar()
			elif k == KEY_Q:
				if vuelo.has("baja"):
					_baja = true
				else:
					cambia_arma.emit()
			elif k == KEY_F and al_perro != "" and vuelo.is_empty():
				llama_al_perro.emit()
			elif k == KEY_I and _lleva_bolso() and vuelo.is_empty():
				mochila.abrir()
		toco.emit()

func _toca_juego(p: Vector2, dedo: int) -> void:
	if escena and apunta:
		if p.x > size.x * 0.55:
			_dedo_accion = dedo
			_accion_toco = true
		else:
			_dedo_palanca = dedo
			_mueve_palanca(p)
	elif pieza.abierta() or escena:
		_toque = p
	elif not vuelo.is_empty():
		if vuelo.has("salta") and p.distance_to(_salto_c()) < 21.0:
			_salto = true
		elif vuelo.get("baja", false) and p.distance_to(_arma_c()) < 19.0:
			_baja = true
		elif p.x > size.x * 0.55:
			_dedo_accion = dedo
			_accion_toco = true
		else:
			_dedo_palanca = dedo
			_mueve_palanca(p)
	elif _bandolera_c().has_point(p):
		mochila.abrir()
	elif _tiene_arma() and p.distance_to(_arma_c()) < 17.0:
		cambia_arma.emit()
	elif al_perro != "" and p.distance_to(_perro_c()) < 18.0:
		llama_al_perro.emit()
	elif pelea and p.distance_to(_empuja_c()) < 22.0:
		_empuja = true
	elif p.distance_to(_accion_c()) < 32.0:
		_dedo_accion = dedo
		_accion_toco = true
	elif p.distance_to(_salto_c()) < 22.0:
		_salto = true
	elif p.x < size.x * 0.45 and p.y > 50.0:
		_dedo_palanca = dedo
		_mueve_palanca(p)

func _mueve_palanca(p: Vector2) -> void:
	_palanca = ((p - _palanca_c()) / 25.0).limit_length(1.0)

## Lo que quiere hacer el jugador en este cuadro.
func entrada() -> Dictionary:
	var k := func(a: Key, b: Key) -> float: return 1.0 if Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b) else 0.0
	var tecla := Vector2((k.call(KEY_RIGHT, KEY_D) - k.call(KEY_LEFT, KEY_A)) * 0.7, k.call(KEY_DOWN, KEY_S) - k.call(KEY_UP, KEY_W))
	var r := {"palanca": _palanca if _dedo_palanca >= 0 else tecla, "accion": _dedo_accion >= 0 or k.call(KEY_X, KEY_Z) > 0.0, "accion_toco": _accion_toco, "salto": _salto, "baja": _baja, "empuja": _empuja,
		"corre": Input.is_physical_key_pressed(KEY_SHIFT), "toque": _toque, "atras": _atras}
	_salto = false
	_baja = false
	_empuja = false
	_accion_toco = false
	_atras = false
	_toque = Vector2(-1, -1)
	return r

func _process(dt: float) -> void:
	_t += dt
	aviso_t += dt
	_tutorial_t += dt
	_foto_t += dt
	_letras += dt * 48.0
	_linea_t += dt
	_pasa_capitulo(dt)
	queue_redraw()

# ---------- la foto y el nombre del perro ----------

const LARGO_NOMBRE := 10
const TECLAS := ["ABCDEFGHI", "JKLMNÑOPQ", "RSTUVWXYZ"]
const TECLA := Vector2(21, 18)
var foto := false ## la que muestra Clara
var nombra := Callable() ## la tarjeta para ponerle nombre al perro: qué hacer con lo que se escriba
var _nombre := ""
var _foto_t := 0.0
var _foto_de: Texture2D
var _libro := {} ## la página abierta en vez de la foto: {who: la cita, text: lo que dice}
var _al_cerrar := Callable()

func mostrar_foto(al_cerrar: Callable, cual := "foto-espe") -> void:
	_foto_de = load("res://arte/%s.png" % cual)
	_libro = {}
	foto = true
	_foto_t = 0.0
	_al_cerrar = al_cerrar

## Un libro abierto en una cita de los diálogos. al_cerrar: lo que sigue.
func mostrar_libro(clave: String, al_cerrar: Callable) -> void:
	mostrar_foto(al_cerrar)
	_libro = (Datos.textos[clave] as Array)[0]

func nombrar(que: Callable) -> void:
	soltar()
	_nombre = ""
	nombra = que

func _termina_nombre() -> void:
	var f := nombra
	var n := _nombre.strip_edges()
	nombra = Callable()
	mochila.sonido.toca("elige")
	soltar()
	f.call(n if n != "" else "Perro")

func _pone_letra(l: String) -> void:
	if l == " " and (_nombre == "" or _nombre.ends_with(" ")) or _nombre.length() >= LARGO_NOMBRE:
		return
	_nombre += l.to_upper() if _nombre == "" or _nombre.ends_with(" ") else l.to_lower()
	mochila.sonido.toca("clic")

func _escribe(e: InputEventKey) -> void:
	if e.keycode in [KEY_ENTER, KEY_KP_ENTER]:
		if not e.echo:
			_termina_nombre()
	elif e.keycode == KEY_BACKSPACE:
		_nombre = _nombre.left(-1)
	elif e.unicode > 0 and String.chr(e.unicode).to_upper() in "ABCDEFGHIJKLMNÑOPQRSTUVWXYZÁÉÍÓÚÜ ":
		_pone_letra(String.chr(e.unicode))

func _caja_nombre() -> Rect2:
	return Rect2(roundf(size.x / 2.0 - 104.0), 30, 208, 146)

## Las teclas de la tarjeta: [recuadro, lo que dice, lo que hace].
func _teclas() -> Array:
	var c := _caja_nombre()
	var o := c.position + Vector2(9.5, 58)
	var l := []
	for f in TECLAS.size():
		for i in (TECLAS[f] as String).length():
			var s: String = TECLAS[f][i]
			l.append([Rect2(o + Vector2(i, f) * TECLA, TECLA - Vector2(2, 2)), s, _pone_letra.bind(s)])
	var y := o.y + 3.0 * TECLA.y + 4.0
	l.append([Rect2(o.x, y, 58, 20), "BORRAR", func() -> void: _nombre = _nombre.left(-1)])
	l.append([Rect2(o.x + 62.0, y, 62, 20), "ESPACIO", _pone_letra.bind(" ")])
	l.append([Rect2(o.x + 128.0, y, 59, 20), "LISTO", _termina_nombre])
	return l

func _toca_nombre(p: Vector2) -> void:
	for t: Array in _teclas():
		if (t[0] as Rect2).grow(1.0).has_point(p):
			(t[2] as Callable).call()
			return

func _dibuja_nombre() -> void:
	var c := _caja_nombre()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.45))
	ventana(self, c)
	_centrado("¿CÓMO SE LLAMA?", c.position.y + 7, CREMA)
	draw_rect(Rect2(size.x / 2.0 - 60, c.position.y + 43, 120, 1), Color8(110, 120, 160))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(2, 2))
	draw_string(LETRA, Vector2(roundf((size.x / 2.0 - mide(_nombre if _nombre != "" else "Perro")) / 2.0), roundf((c.position.y + 22.0) / 2.0) + 9), _nombre if _nombre != "" else "Perro", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.WHITE if _nombre != "" else Color8(92, 100, 124))
	draw_set_transform(Vector2.ZERO)
	if fmod(_t, 0.9) < 0.5 and _nombre.length() < LARGO_NOMBRE:
		draw_rect(Rect2(roundf(size.x / 2.0 + mide(_nombre)) + 2, c.position.y + 24, 2, 16) if _nombre != "" else Rect2(size.x / 2.0 - mide("Perro") - 5, c.position.y + 24, 2, 16), CREMA)
	for t: Array in _teclas():
		var q: Rect2 = t[0]
		draw_rect(q, Color8(30, 36, 56) if t[1] != "LISTO" else Color8(74, 58, 34))
		draw_rect(Rect2(q.position.x, q.end.y - 1, q.size.x, 1), Color8(62, 70, 98))
		_texto(t[1], q.position.x + (q.size.x - mide(t[1])) / 2.0, q.position.y + (q.size.y - 14.0) / 2.0, Color8(230, 234, 244) if t[1] != "LISTO" else CREMA)

## Espe, en el papel que saca Clara.
func _dibuja_foto() -> void:
	var a := minf(1.0, _foto_t * 2.0)
	var f := _foto_de
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.72 * a))
	if not _libro.is_empty():
		_dibuja_libro(a)
		_sigue_la_foto()
		return
	var m := f.get_size() * (2.0 if f.get_height() * 2.0 < size.y else 1.0)
	draw_texture_rect(f, Rect2(((size - m) / 2.0 + Vector2(0, 6.0 * (1.0 - a))).floor(), m), false, Color(1, 1, 1, a))
	_sigue_la_foto()

func _sigue_la_foto() -> void:
	if _foto_t > 0.8 and sin(_t * 4.0) > -0.3:
		var s := "tocá para seguir" if tactil else "Z para seguir"
		_texto(s, size.x - mide(s) - 8, size.y - 14, Color8(127, 147, 168))

## El libro abierto: a la izquierda la página de antes, a la derecha la cita, subrayada con lapicera.
func _dibuja_libro(a: float) -> void:
	var hoja := Vector2(152, 178)
	var medio := Vector2(roundf(size.x / 2.0), roundf((size.y - hoja.y) / 2.0 - 2.0 + 6.0 * (1.0 - a)))
	var papel := Color8(226, 212, 176)
	var gris := Color(0.45, 0.39, 0.32, 0.55 * a)
	draw_rect(Rect2(medio - Vector2(hoja.x + 5, 4), Vector2(hoja.x * 2.0 + 10, hoja.y + 8)), Color(Color8(70, 26, 26), a)) # la tapa
	for lado: int in [-1, 1]:
		var x := medio.x - hoja.x if lado < 0 else medio.x
		draw_rect(Rect2(x, medio.y, hoja.x, hoja.y), Color(papel, a))
		for i in 4: # el doblez y el canto de las hojas
			draw_rect(Rect2(medio.x - (i + 1) * 3 if lado < 0 else medio.x + i * 3, medio.y, 3, hoja.y), Color(0.25, 0.16, 0.08, (0.34 - i * 0.08) * a))
		draw_rect(Rect2(x if lado < 0 else x + hoja.x - 2, medio.y, 2, hoja.y), Color(Color8(196, 178, 138), a))
	for i in 14: # la página anterior, sin leerse
		draw_rect(Rect2(medio.x - hoja.x + 14, medio.y + 16 + i * 11, 118 - (i * 37) % 23 - (48 if i in [4, 9] else 0), 1), gris)
	var x0 := medio.x + 18
	var y := medio.y + 14
	_seco(_libro.who, Vector2(x0, y), Color(Color8(140, 32, 30), a))
	y += 17
	for f in _partir(_libro.text, hoja.x - 30.0):
		_seco(f, Vector2(x0, y), Color(Color8(40, 28, 24), a))
		draw_rect(Rect2(x0, y + 11, mide(f), 1), Color(Color8(40, 70, 170), 0.8 * a))
		y += 13
	while y < medio.y + hoja.y - 12:
		draw_rect(Rect2(x0, y + 6, 112 - int(y * 7.0) % 19, 1), gris)
		y += 11

# ---------- dibujo ----------

func mide(s: String) -> float:
	return LETRA.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x

func texto(donde: CanvasItem, s: String, x: float, y: float, c := Color.WHITE) -> void:
	donde.draw_string(LETRA, Vector2(roundf(x) + 1, roundf(y) + 10), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0, 0, 0, c.a * 0.8))
	donde.draw_string(LETRA, Vector2(roundf(x), roundf(y) + 9), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, c)

func ventana(donde: CanvasItem, r: Rect2) -> void:
	donde.draw_rect(r, Color(0.02, 0.03, 0.07, 0.92))
	donde.draw_rect(Rect2(r.position, Vector2(r.size.x, 1)), Color8(110, 120, 160))
	donde.draw_rect(Rect2(r.position.x, r.end.y - 1, r.size.x, 1), Color8(50, 56, 80))

func _texto(s: String, x: float, y: float, c := Color.WHITE) -> void:
	texto(self, s, x, y, c)

func _centrado(s: String, y: float, c: Color) -> void:
	_texto(s, (size.x - mide(s)) / 2.0, y, c)

func _partir(s: String, ancho: float) -> PackedStringArray:
	var filas := PackedStringArray()
	var f := ""
	for p in s.split(" "):
		var q := p if f == "" else f + " " + p
		if mide(q) > ancho:
			filas.append(f)
			f = p
		else:
			f = q
	filas.append(f)
	return filas

func _corazon(x: float, y: float, c: Color) -> void:
	for f: Array in [[1, 0, 2, 1], [4, 0, 2, 1], [0, 1, 7, 2], [1, 3, 5, 1], [2, 4, 3, 1], [3, 5, 1, 1]]:
		draw_rect(Rect2(x + f[0], y + f[1], f[2], f[3]), c)

func _draw() -> void:
	if menu and menu.abierto:
		return
	if titulo:
		_centrado("PISO 7", 74, Color8(226, 48, 48))
		if fmod(_t, 1.2) < 0.8:
			_centrado("tocá para empezar" if tactil else "tocá una tecla para empezar", 100, Color8(255, 225, 180))
		return
	if capitulo_t >= 0.0:
		_dibuja_capitulo()
		return
	if escena:
		if barra.has("ayuda"):
			_centrado("apuntale con la palanca y dispará" if tactil else "flechas: apuntar · Z: disparar", 26, CREMA)
		elif not barra.is_empty():
			_dibuja_barra()
		if apuntando and tactil:
			_dibuja_palanca_y_accion()
		if en_bajada:
			_dibuja_vida()
			_dibuja_aviso()
			return
		if not hablando() and sin(_t * 4.0) > -0.3:
			var s := "tocá para seguir" if tactil else "Z para seguir"
			_texto(s, size.x - mide(s) - 8, size.y - 14, Color8(100, 118, 138))
		return
	if pizarra:
		_dibuja_pizarra()
	elif de_cerca:
		_dibuja_espe_de_cerca()
	elif pieza.abierta():
		_dibuja_pieza()
	elif not vuelo.is_empty():
		_dibuja_vuelo()
	elif not rumbo.is_empty() and not hablando():
		_dibuja_rumbo()
	elif not mochila.abierta and not limpio and negro < NEGRO:
		_dibuja_estado()
		if not opciones.is_empty() and not hablando():
			_dibuja_opciones()
	_dibuja_aviso()
	if mapa:
		_dibuja_mapa()
	if foto:
		_dibuja_foto()
	if nombra.is_valid():
		_dibuja_nombre()
	if _tutorial and not hablando() and not mapa:
		_dibuja_tutorial()
	if _pausa:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.6))
		_centrado("PAUSA", 92, CREMA)
		_centrado("tocá para seguir" if tactil else "tocá una tecla para seguir", 110, Color8(200, 212, 228))
	elif hablando():
		_dibuja_dialogo()
	elif con_controles() and negro < NEGRO:
		_dibuja_controles() if vuelo.is_empty() else _dibuja_mandos()

func _dibuja_aviso() -> void:
	if aviso != "" and (aviso_fijo or aviso_t < 3.5):
		var a := minf(1.0, aviso_t * 3.0) if aviso_fijo else minf(minf(1.0, aviso_t * 3.0), (3.5 - aviso_t) * 2.0)
		draw_rect(Rect2(0, 50, size.x, 16), Color(0, 0, 0, 0.45 * a))
		_centrado(aviso, 53, Color(0.9, 0.94, 1.0, a))

## Si se ven la palanca y los botones.
func con_controles() -> bool:
	return tactil and capitulo_t < 0.0 and not escena and not hablando() and not tapado() and not pieza.abierta() and not limpio and rumbo.is_empty()

## Saca lo que haya quedado de la escena anterior.
func limpiar() -> void:
	limpio = false
	rumbo = {}
	_rumbo = 0
	vuelo = {}
	barra = {}
	apunta = false
	apuntando = false
	jefe = -1.0
	cartel = ""
	puede = ""

const NEGRO := 0.6 ## con la pantalla más negra que esto no se dibujan los corazones ni los botones: aparecen con la escena
var negro := 0.0 ## cuánto tapa el fundido, de 0 a 1
var en_bajada := false ## la escalera larga: se ven los corazones y no se puede saltear

func _dibuja_vida() -> void:
	for i in ajustes.vida:
		_corazon(8 + i * 9, 8, Color8(224, 74, 74) if i < partida.vida else Color8(58, 42, 42))

func _dibuja_capitulo() -> void:
	var a := minf(clampf(capitulo_t / 1.2, 0.0, 1.0), clampf((5.4 - capitulo_t) / 0.8, 0.0, 1.0))
	if _capitulo[3]:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, clampf((5.4 - capitulo_t) / 0.8, 0.0, 1.0)))
	var tic := fmod(capitulo_t, 4.0) # titila como un cartel
	if capitulo_t > 1.6 and (tic > 3.68 and tic < 3.72 or tic > 3.8 and tic < 3.84):
		a *= 0.6
	var filas := (_capitulo[1] as String).split("\n")
	var y := size.y / 2.0 - filas.size() * 19.0 + 4.0
	_bloque("TUNUYÁN" if _capitulo[0] == Tunuyan.CAPITULO else "CAP. %d" % _capitulo[0], y - 10.0, 15, Color(0.82, 0.08, 0.11, a), 5.0 + 12.0 * maxf(0.0, 1.0 - capitulo_t))
	for f in filas:
		_bloque(f, y + 32.0, roundi(41.0 * (1.0 + 0.15 * pow(maxf(0.0, 1.0 - capitulo_t / 1.6), 3.0))), Color(0.89, 0.09, 0.12, a), 0.0)
		y += 38.0

## Letra de bloque roja, centrada, con su sombra y su resplandor. y: el pie de la letra. aire: cuánto se separan las letras.
func _bloque(s: String, y: float, alto: int, c: Color, aire: float) -> void:
	var w := BLOQUE.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, alto).x + aire * (s.length() - 1)
	for paso: Array in [[Vector2(0, 0), Color(1, 0, 0, 0.1 * c.a), 9], [Vector2(0, 2), Color(0.17, 0, 0.01, c.a), 0], [Vector2.ZERO, c, 0]]:
		var x := (size.x - w) / 2.0
		for i in s.length():
			var p := Vector2(x, y) + (paso[0] as Vector2)
			if paso[2]:
				draw_string_outline(BLOQUE, p, s[i], HORIZONTAL_ALIGNMENT_LEFT, -1, alto, paso[2], paso[1])
			else:
				draw_string(BLOQUE, p, s[i], HORIZONTAL_ALIGNMENT_LEFT, -1, alto, paso[1])
			x += BLOQUE.get_string_size(s.substr(0, i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, alto).x - BLOQUE.get_string_size(s.substr(0, i), HORIZONTAL_ALIGNMENT_LEFT, -1, alto).x + aire

## Un texto al doble, centrado, en los renglones que hagan falta.
func _grande(s: String, y: float, c: Color) -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(2, 2))
	for f in _partir(s, size.x / 2.0 - 40.0):
		draw_string(LETRA, Vector2(roundf((size.x / 2.0 - mide(f)) / 2.0), roundf(y / 2.0) + 9), f, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, c)
		y += 26.0
	draw_set_transform(Vector2.ZERO)

func _dibuja_opciones() -> void:
	var c := _caja_opciones()
	ventana(self, c)
	for i in opciones.size():
		var esta := i == _opcion and not tactil
		_texto(opciones[i][0], c.position.x + 14, c.position.y + 5 + i * 18, CREMA if esta else Color8(200, 212, 228))
		if esta:
			draw_rect(Rect2(c.position.x + 6, c.position.y + 10 + i * 18, 3, 3), CREMA)

## La barra de fuerza de la bajada, y abajo el tiempo.
func _dibuja_barra() -> void:
	var b := barra
	var w := 120.0
	var x := roundf((size.x - w) / 2.0)
	var y := size.y - 34.0
	ventana(self, Rect2(x - 6, y - 14, w + 12, 28))
	_centrado(b.texto, y - 12, Color8(255, 138, 128) if b.mal else CREMA)
	draw_rect(Rect2(x, y, w, 6), Color8(26, 30, 38))
	draw_rect(Rect2(x + 1, y + 1, w - 2, 4), Color8(42, 58, 46))
	draw_rect(Rect2(x + 1, y + 1, floorf((w - 2) * b.lleno), 4), Color8(56, 208, 112))
	draw_rect(Rect2(x, y + 9, w, 3), Color8(26, 30, 38))
	draw_rect(Rect2(x + 1, y + 10, floorf((w - 2) * b.tiempo), 1), Color8(232, 232, 232) if b.tiempo > 0.35 else Color8(255, 80, 80))
	if fmod(_t, 0.33) < 0.17:
		_texto("tocá" if tactil else "Z", x + w + 10, y - 3, CREMA)

func _dibuja_estado() -> void:
	var p := partida
	_dibuja_vida()
	var abajo := 0.0
	if espe.esta(): # los que acompañan van de su lado
		abajo = 10.0
		_texto(espe.nombre, 8, 15, Color8(190, 214, 170))
		for i in ajustes.e_vida:
			_corazon(8 + mide(espe.nombre) + 6 + i * 9, 18, Color8(150, 200, 90) if i < espe.vida else Color8(46, 52, 38))
	if p.perro and _es_tomero():
		var como: String = {0: "RENGO", 1: "LASTIMADO"}.get(perro_aguante, "")
		_texto(p.nombre_perro.to_upper(), 8, 15 + abajo, Color8(214, 176, 138) if como == "" else Color8(226, 110, 84))
		var va := 8.0 + mide(p.nombre_perro.to_upper()) + 7.0
		if como != "":
			_texto(como, va, 15 + abajo, Color8(150, 96, 84))
		elif al_perro != "" and not tactil:
			_texto("F " + al_perro, va, 15 + abajo, Color8(127, 147, 168))
		abajo += 10.0
	if susto != Vector2.INF:
		_texto("!", susto.x - 1, susto.y - 10, CREMA)
	susto = Vector2.INF
	draw_set_transform(Vector2(0, abajo))
	_dibuja_arma()
	draw_set_transform(Vector2.ZERO)
	_dibuja_resto()

func _dibuja_arma() -> void:
	var p := partida
	if _es_tomero():
		var en_mano := p.escopeta and p.con_escopeta and not p.bidon
		var fusil := p.fal and p.con_fal
		en_mano = en_mano or fusil
		_texto("BIDÓN · 20 L" if p.bidon else "FAL · %d" % p.balas_fal if fusil else ("RECORTADA · %d" if p.recortada else "ESCOPETA · %d") % p.cartuchos if en_mano else ("PUÑOS · recortada %d" if p.recortada else "PUÑOS · escopeta %d") % p.cartuchos if p.escopeta else "PUÑOS", 8, 15, Color8(255, 216, 144) if en_mano else Color8(184, 196, 208))
		if p.mochila:
			_bolso("MOCHILA")
		return
	var puno := "BARRETA" if p.barreta else "PUÑOS"
	_texto("REVÓLVER · %d" % p.balas38 if p.armada and p.revolver and (p.con_revolver or not p.pistola) else "PISTOLA · %d" % p.balas if p.armada and p.pistola else "%s · pistola %d" % [puno, p.balas] if p.pistola else "%s · revólver %d" % [puno, p.balas38] if p.revolver else puno, 8, 15, Color8(255, 216, 144) if p.armada else Color8(184, 196, 208))
	_bolso("BANDOLERA")

func _bolso(nombre: String) -> void:
	draw_rect(Rect2(8, 31, 9, 9), Color8(123, 86, 52))
	draw_rect(Rect2(8, 31, 9, 3), Color8(85, 57, 31))
	draw_rect(Rect2(11, 36, 3, 1), Color8(190, 150, 96))
	_texto(nombre, 21, 28, Color8(184, 196, 208))

var entradas: Array = [] ## lo que hay que aguantar en la basílica: [cómo se llama, cuánto aguanta de 0 a 1, si le están dando, para qué lado queda]

func _dibuja_entradas() -> void:
	var y := 5.0
	for q: Array in entradas:
		var b := size.x - 62.0
		var rota: bool = q[1] <= 0.0
		var c := Color8(120, 70, 66) if rota else Color8(255, 150, 120) if q[2] and sin(_t * 14.0) > 0.0 else Color8(214, 202, 184)
		_texto(q[0], b - mide(q[0]) - 6.0, y - 5.0, c)
		draw_rect(Rect2(b - 1, y - 1, 48, 5), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(b, y, 46, 3), Color8(52, 38, 30))
		draw_rect(Rect2(b, y, floorf(46 * q[1]), 3), Color8(206, 150, 84) if q[1] > 0.35 else Color8(224, 80, 58))
		if q[3] != 0: # no se la ve: para qué lado está
			for i in 3:
				draw_rect(Rect2(b + 51 + (i if q[3] < 0 else 2 - i), y + 1 - i, 1, 1 + i * 2), c)
		y += 11.0

func _dibuja_resto() -> void:
	_dibuja_entradas()
	var p := partida
	var x := 8.0 + ajustes.vida * 9.0 + 4.0
	_texto("×%d" % maxi(0, p.vidas), x, 5, Color8(200, 184, 184))
	if p.linterna:
		_pila(x + 20.0, 8.0)
	if jefe >= 0.0:
		var b := size.x - 94.0
		_texto(jefe_nombre, b - mide(jefe_nombre) - 5, 5, Color8(191, 255, 208) if jefe_nota == "" else Color8(154, 170, 160))
		draw_rect(Rect2(b - 1, 9, 86, 6), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(b, 10, 84, 4), Color8(29, 58, 40))
		draw_rect(Rect2(b, 10, floorf(84 * jefe), 4), Color8(125, 255, 154) if jefe_nota == "" else Color8(95, 138, 108))
		if jefe_nota != "":
			_texto(jefe_nota, b + 84 - mide(jefe_nota), 15, Color8(192, 208, 196))
	elif muestra_fps:
		var f := "%d fps" % Engine.get_frames_per_second()
		_texto(f, size.x - mide(f) - 8, 5, Color(0.6, 0.66, 0.8, 0.6))
	if puede != "":
		var q := puede if tactil else puede + " (X)"
		_texto(q, marca_x - mide(q) / 2.0, 134, Color(1, 0.88, 0.7, 0.7 + 0.3 * sin(_t * 5.0)))
	if vueltas >= 0:
		for i in ajustes.volante_vueltas:
			draw_rect(Rect2(marca_x - 8 + i * 6, 122, 4, 4), CREMA if i < vueltas else Color8(58, 66, 84))
	vueltas = -1
	if forcejeo != "":
		var lados := forcejeo != "toques"
		var q := pide + ("" if tactil or lados else " (X)")
		var c := Color(1, 0.88, 0.7, 0.75 + 0.25 * sin(_t * 9.0))
		_texto(q, clampf(marca_x - mide(q) / 2.0, 14.0, size.x - mide(q) - 14.0), grita_y, c)
		if lados and not tactil:
			_de_lado(clampf(marca_x, 80.0, size.x - 80.0), grita_y + 5.0, mide(q) / 2.0 + 8.0)
	if cartel != "" and not hablando():
		var c := Color(1, 0.88, 0.7, 0.7 + 0.3 * sin(_t * 5.0))
		_flecha(cartel_x - mide(cartel) / 2.0 - 5.0, 109.0, c)
		_texto(cartel, cartel_x - mide(cartel) / 2.0 + 4.0, 105, c)

func _pila(x: float, y: float) -> void:
	var f := clampf(partida.bateria / ajustes.bateria, 0.0, 1.0)
	draw_rect(Rect2(x, y, 14, 6), Color8(138, 138, 144))
	draw_rect(Rect2(x + 14, y + 2, 2, 2), Color8(138, 138, 144))
	draw_rect(Rect2(x + 1, y + 1, 12, 4), Color8(22, 22, 26))
	draw_rect(Rect2(x + 1, y + 1, maxf(1.0, roundf(12 * f)), 4), CREMA if f >= ajustes.bateria_baja else Color8(224, 90, 58) if sin(_t * 8.0) > 0.0 else Color8(106, 42, 26))
	if partida.pilas > 0:
		_texto("+%d" % partida.pilas, x + 19, 5, Color8(200, 184, 144))

func _flecha(x: float, y: float, c: Color) -> void:
	for i in 3:
		draw_rect(Rect2(x - i, y + i, 1 + i * 2, 1), c)

## Dos flechas que se prenden una vez cada una: la palanca (o las flechas) de un lado al otro.
func _de_lado(x: float, y: float, r: float) -> void:
	var va := 1 if fmod(_t, 0.36) < 0.18 else -1
	if forcejeo == "tiron":
		va = tira if va > 0 else 0
	for s: int in [-1, 1]:
		if forcejeo == "tiron" and s != tira:
			continue
		for i in 5:
			draw_rect(Rect2(x + s * (r + 4.0 - i), y - i, 1, 1 + i * 2), Color(1, 0.88, 0.7, 0.95 if s == va else 0.25))

func _dibuja_pieza() -> void:
	if pieza.cual == "cabina":
		_dibuja_cabina()
		if pieza.cabina.alineando:
			return
	_texto(Pieza.TITULO[pieza.cual], 8, 5, Color8(200, 212, 228))
	if hablando():
		return
	var l := pieza.cosas()
	var i := mini(pieza.elegida, l.size() - 1)
	var fuera: bool = l[i][0] == Pieza.SALIR
	var s := pieza.recuadro(l.size() - 1, size.x)
	ventana(self, s)
	_texto("◀ SALIR" if LETRA.has_char("◀".unicode_at(0)) else "SALIR", s.position.x + 7, s.position.y + 4, CREMA if fuera else Color8(184, 196, 208))
	if not fuera:
		var r := pieza.recuadro(i, size.x)
		var c := Color(1, 0.9, 0.67, 0.6 + 0.4 * sin(_t * 6.0))
		for q: Array in [[r.position, 1, 1], [Vector2(r.end.x, r.position.y), -1, 1], [Vector2(r.position.x, r.end.y), 1, -1], [r.end, -1, -1]]:
			var o := (q[0] as Vector2).round()
			draw_rect(Rect2(o + Vector2(-4 if q[1] < 0 else 0, -1 if q[2] < 0 else 0), Vector2(4, 1)), c)
			draw_rect(Rect2(o + Vector2(-1 if q[1] < 0 else 0, -4 if q[2] < 0 else 0), Vector2(1, 4)), c)
		var w := mide(l[i][1]) + 8.0
		var p := Vector2(clampf(r.get_center().x - w / 2.0, 4.0, size.x - w - 4.0), r.position.y - 16.0 if r.position.y > 34.0 else minf(r.end.y + 3.0, Datos.ALTO - 16.0))
		ventana(self, Rect2(p, Vector2(w, 13)))
		_texto(l[i][1], p.x + 4, p.y, CREMA)
	if not pieza.menu.is_empty():
		var c := pieza.menu_caja(size.x)
		ventana(self, c)
		for j in pieza.menu.size():
			_texto(pieza.menu[j][0], c.position.x + 14, c.position.y + 4 + j * 16, CREMA if j == pieza.menu_i else Color8(200, 212, 228))
			if j == pieza.menu_i:
				draw_rect(Rect2(c.position.x + 6, c.position.y + 9 + j * 16, 3, 3), CREMA)
	elif tactil:
		_texto("tocá un objeto", size.x - mide("tocá un objeto") - 8, 5, Color8(127, 147, 168))
	else:
		_texto("flechas y Z, o el mouse", size.x - mide("flechas y Z, o el mouse") - 8, 5, Color8(127, 147, 168))

## Espe adentro del placard, en la oscuridad, con la linterna en ella.
func _dibuja_espe_de_cerca() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color.BLACK)
	var m := ESPE_CERCA.get_size() * 2.0
	var x := floorf((size.x - m.x) / 2.0)
	draw_texture_rect(ESPE_CERCA, Rect2(Vector2(x, 0), m), false)
	for i in 28: # los bordes se pierden en lo oscuro
		var c := Color(0, 0, 0, 1.0 - i / 28.0)
		draw_rect(Rect2(x + i, 0, 1, m.y), c)
		draw_rect(Rect2(x + m.x - 1 - i, 0, 1, m.y), c)
	var l := Vector2(size.x / 2.0 - 14.0 + sin(_t * 0.6) * 5.0, 88.0 + sin(_t * 0.8) * 3.0)
	draw_texture_rect(_haz_pizarra, Rect2(l - Vector2.ONE * size.x, Vector2.ONE * size.x * 2.0), false)

## La pizarra llena la pantalla y la linterna la recorre sola, despacio.
func _dibuja_pizarra() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color.BLACK)
	draw_texture(PIZARRA, ((size - PIZARRA.get_size()) / 2.0).floor(), Color(1.0, 0.93, 0.82))
	var c := Vector2(size.x / 2.0 + sin(_t * 0.7) * 14.0, 96.0 + sin(_t * 0.9) * 6.0)
	draw_texture_rect(_haz_pizarra, Rect2(c - Vector2.ONE * size.x, Vector2.ONE * size.x * 2.0), false)
	if not hablando() and sin(_t * 4.0) > -0.3:
		var s := "tocá para volver" if tactil else "Z o X para volver"
		_texto(s, size.x - mide(s) - 8, size.y - 14, Color8(127, 147, 168))

## El mapa del Valle de Uco dibujado a mano, con la ruta que marcaron los vecinos.
func _dibuja_mapa() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.72))
	var tinta := Color8(58, 46, 32)
	var rojo := Color8(192, 42, 42)
	var r := Rect2(roundf(size.x / 2.0 - 118), 20, 236, 168)
	var o := r.position
	draw_rect(r, Color8(205, 187, 138))
	for q: Rect2 in [Rect2(0, 0, 236, 2), Rect2(0, 166, 236, 2), Rect2(77, 0, 1, 168), Rect2(155, 0, 1, 168), Rect2(0, 84, 236, 1)]:
		draw_rect(Rect2(o + q.position, q.size), Color8(179, 159, 108))
	for i in 8: # la cordillera, al oeste
		for q: Rect2 in [Rect2(0, 4, 10, 1), Rect2(2, 2, 6, 2), Rect2(4, 0, 2, 2)]:
			draw_rect(Rect2(o + Vector2(12 + i % 2 * 8, 16 + i * 18) + q.position, q.size), Color8(140, 122, 82))
	for k in 120:
		var t := k / 120.0
		draw_rect(Rect2((o + Vector2(30 + t * 150 + sin(t * 9.0) * 6.0, 96 + sin(t * 4.0) * 10.0 + t * 30.0)).floor(), Vector2(2, 1)), Color8(79, 126, 168))
	for k in range(0, 158, 3):
		draw_rect(Rect2((o + Vector2(170 + sin(k * 0.03) * 6.0, 5 + k)).floor(), Vector2(1, 2)), Color8(122, 100, 64))
	for c: Array in [["Tupungato", 120, 30], ["Tunuyán", 150, 88], ["San Carlos", 140, 148]]:
		draw_rect(Rect2(o + Vector2(c[1] - 2, c[2] - 2), Vector2(4, 4)), tinta)
		_seco(c[0], o + Vector2(c[1] - mide(c[0]) - 5, c[2] - 5), tinta)
	for k in range(0, 70, 2):
		draw_rect(Rect2((o + Vector2(168 + sin(k * 0.05) * 5.0, 20 + k)).floor(), Vector2(2, 1)), rojo)
	draw_arc(o + Vector2(150, 88), 8, 0, TAU, 24, rojo, 1.0)
	for c: Array in [["ACÁ", 162, 90, rojo], ["VALLE DE UCO", 60, 6, tinta], ["RN 40", 178, 6, Color8(107, 90, 58)], ["río Tunuyán", 120, 128, Color8(61, 100, 136)], ["CORDILLERA", 6, 154, Color8(107, 90, 58)]]:
		_seco(c[0], o + Vector2(c[1], c[2]), c[3])
	if sin(_t * 4.0) > -0.3:
		_centrado("tocá para cerrar", r.end.y + 6, Color8(204, 255, 238))

## Lo que se mueve en el tablero de la avioneta: las agujas, las lucecitas, el GPS y, al alinearse, la barra de arriba.
func _dibuja_cabina() -> void:
	var c := pieza.cabina
	if c.j._negro > 0.3:
		return
	var rpm := 0.35 + (0.15 if c.alineando else 0.0) + sin(_t * 30.0) * 0.02 if c.motor else 0.12 if c.manivela > 0.0 else 0.0
	for q: Array in [[-78, 9, rpm, Color8(240, 240, 236)], [-41, 7, 0.2 if c.llave else 0.0, Color8(255, 176, 80)], [40, 9, 0.02, Color8(240, 240, 236)], [76, 9, 0.0, Color8(240, 240, 236)]]:
		var a := -PI * 1.25 + clampf(q[2], 0.0, 1.0) * PI * 1.5
		var p := c.en_el_tablero(q[0], 175).round()
		for i: int in q[1]:
			draw_rect(Rect2((p + Vector2(cos(a), sin(a)) * i).round(), Vector2.ONE), q[3])
	if c.llave:
		for q: Array in [[-104, 201, Color8(255, 70, 60)], [-46, 201, Color8(90, 255, 120)]]:
			var p := c.en_el_tablero(q[0], q[1]).round()
			draw_rect(Rect2(p - Vector2(2, 2), Vector2(6, 6)), Color(q[2], 0.25))
			draw_rect(Rect2(p, Vector2(2, 2)), q[2])
		var g := c.en_el_tablero(-13, 132).round()
		draw_rect(Rect2(g, Vector2(20, 11)), Color8(58, 106, 74))
		if sin(_t * 3.0) > 0.0:
			draw_rect(Rect2(g + Vector2(4, 5), Vector2(12, 1)), Color8(159, 224, 168))
	if not c.alineando or hablando():
		return
	var s := "tocá a los costados: la trompa sobre la huella" if tactil else "◀ ▶ la trompa sobre la huella"
	ventana(self, Rect2((size.x - mide(s)) / 2.0 - 6, 14, mide(s) + 12, 13))
	_centrado(s, 15, Color(1, 0.88, 0.7, 0.7 + 0.3 * sin(_t * 5.0)))
	var x := roundf(size.x / 2.0 - 60.0)
	ventana(self, Rect2(x - 6, 31, 132, 16))
	for i in 120: # verde en el medio, rojo en las puntas
		var u := absf(i - 60) / 60.0
		draw_rect(Rect2(x + i, 35, 1, 6), Color8(90, 210, 122) if u < 0.1 else Color8(184, 208, 80) if u < 0.22 else Color8(240, 192, 64) if u < 0.4 else Color8(216, 74, 58))
	var bien := absf(c.corrida) < 4.0
	var n := roundf(size.x / 2.0 + clampf(c.corrida / 40.0, -1.0, 1.0) * 60.0)
	draw_rect(Rect2(n - 2, 32, 5, 12), Color8(16, 20, 28))
	draw_rect(Rect2(n - 1, 33, 3, 10), Color8(200, 255, 208) if bien else Color8(255, 242, 192))
	draw_rect(Rect2(x, 43, roundf(120.0 * minf(1.0, c.derecha)), 1), Color8(90, 210, 122))

## El viaje: cuánto falta, el motor, la altura y lo que va pensando.
## La camioneta del Cap. 5 o el caballo de Tunuyán: por dónde va y cuánto aguanta.
func _dibuja_ruta() -> void:
	var u := vuelo
	var que: String = u.get("titulo", "CAMIONETA")
	var x := 8.0
	if u.has("vidas"): # a caballo: los corazones y los cartuchos
		_dibuja_vida()
		x += ajustes.vida * 9.0 + 6.0
	_texto(que, x, 5, Color8(200, 212, 228))
	x += 6.0 + mide(que)
	for i in int(u.de):
		var esta: bool = i < ceili(u.aguante)
		var k := Color8(240, 160, 60) if u.aguante > 4.0 else Color8(255, 80, 56) if fmod(_t, 0.4) < 0.26 else Color8(150, 50, 40)
		draw_rect(Rect2(x + i * 7, 8, 6, 7), Color8(16, 18, 26))
		draw_rect(Rect2(x + i * 7 + 1, 9, 4, 5), k if esta else Color8(46, 50, 62))
	var w := 90.0
	var a := size.x - w - 10.0
	var meta: String = u.get("meta", "HOSPITAL")
	_texto(meta, a - mide(meta) - 6, 5, CREMA)
	draw_rect(Rect2(a - 1, 9, w + 2, 5), Color8(16, 18, 26))
	draw_rect(Rect2(a, 10, w, 3), Color8(50, 56, 80))
	if u.has("lugares"): # el campo: lo que ya encontró, lo que falta y dónde está
		for q: Array in u.lugares:
			draw_rect(Rect2(a + roundf((w - 3.0) * q[0]), 10, 3, 3), CREMA if q[1] else Color8(104, 110, 136))
		var yo := a + roundf((w - 1.0) * u.va)
		draw_rect(Rect2(yo, 6, 1, 9), Color8(255, 150, 90))
		draw_rect(Rect2(yo - 1, 5, 3, 2), Color8(255, 150, 90))
	else:
		draw_rect(Rect2(a, 10, floorf(w * u.va), 3), CREMA)
	if u.dice != "" and u.seve > 0.0 and not _tutorial:
		var p := roundf((size.x - mide(u.dice)) / 2.0)
		draw_rect(Rect2(p - 6, 24, mide(u.dice) + 12, 13), Color(0.02, 0.03, 0.07, 0.78 * u.seve))
		_texto(u.dice, p, 25, Color(0.92, 0.94, 0.98, u.seve))

func _dibuja_vuelo() -> void:
	var u := vuelo
	if u.has("ruta"):
		if negro < NEGRO:
			_dibuja_ruta()
		return
	var a := 64.0
	var b := size.x - 64.0 - mide(u.destino) + 34.0
	_texto("PISTA", a - mide("PISTA") - 6, 5, Color8(200, 212, 228))
	_texto(u.destino, b + 6, 5, CREMA)
	ventana(self, Rect2(a, 5, b - a, 12))
	var w := b - a - 12.0
	draw_rect(Rect2(a + 6, 10, w, 2), Color8(50, 56, 80))
	draw_rect(Rect2(a + 6, 10, floorf(w * u.va), 2), CREMA)
	var x := roundf(a + 6 + w * u.va)
	draw_rect(Rect2(x - 3, 10, 7, 2), Color8(255, 200, 60))
	draw_rect(Rect2(x, 8, 2, 6), Color8(255, 200, 60))
	draw_rect(Rect2(x - 3, 9, 1, 2), Color8(255, 200, 60))
	var c := Vector2(roundf(size.x / 2.0 - 58), size.y - 32) if tactil else Vector2(size.x - 124, size.y - 32)
	ventana(self, Rect2(c, Vector2(116, 27)))
	_texto("MOTOR", c.x + 5, c.y + 2, Color8(200, 212, 228))
	_texto("ALTURA", c.x + 5, c.y + 13, Color8(200, 212, 228))
	var m: float = u.motor
	draw_rect(Rect2(c.x + 50, c.y + 7, 60, 5), Color8(29, 36, 54))
	draw_rect(Rect2(c.x + 50, c.y + 7, roundf(60 * m), 5), Color8(90, 210, 122) if m < 0.6 else Color8(240, 192, 64) if m < 0.8 else Color8(255, 80, 56) if fmod(_t, 0.3) < 0.2 or not u.humo else Color8(120, 40, 32))
	draw_rect(Rect2(c.x + 50, c.y + 18, 60, 5), Color8(29, 36, 54))
	draw_rect(Rect2(c.x + 50, c.y + 18, roundf(60 * u.alto), 5), Color8(150, 200, 255))
	draw_rect(Rect2(c.x + 50, c.y + 18, roundf(60 * minf(u.raya, u.alto)), 5), Color8(255, 90, 70) if not u.bajo or fmod(_t, 0.24) < 0.14 else Color8(255, 200, 180))
	if u.piensa != "":
		var filas := _partir(u.piensa, minf(300.0, size.x - 40.0))
		var y := 22.0
		for f in filas:
			var p := (size.x - mide(f)) / 2.0
			draw_rect(Rect2(p - 6, y, mide(f) + 12, 13), Color(0.02, 0.03, 0.07, 0.78 * u.seve))
			_texto(f, p, y + 1, Color(0.92, 0.94, 0.98, u.seve))
			y += 13.0
	if u.aviso != "":
		var k := Color8(255, 120, 96) if u.mal else Color8(255, 226, 160)
		k.a = 0.65 + 0.35 * sin(_t * 6.0)
		_centrado(u.aviso, 50, k)

## La palanca y las aletas, volando.
func _dibuja_mandos() -> void:
	if not vuelo.manda:
		return
	var c := Color(0.8, 0.86, 1.0, 0.3)
	draw_arc(_palanca_c(), 30, 0, TAU, 40, c, 1.5)
	draw_circle(_palanca_c() + _palanca * 25.0, 11, Color(0.8, 0.86, 1.0, 0.35))
	draw_arc(_accion_c(), 25, 0, TAU, 40, c, 1.5)
	draw_circle(_accion_c(), 24, Color(0.5, 0.8, 1.0, 0.4 if _dedo_accion >= 0 else 0.14))
	var hace: String = vuelo.get("boton", "ALETAS")
	_texto(hace, _accion_c().x - mide(hace) / 2.0, _accion_c().y - 6, Color(1, 0.95, 0.88, 0.85))
	if vuelo.has("salta"):
		draw_arc(_salto_c(), 16, 0, TAU, 30, c, 1.5)
		_flecha(_salto_c().x, _salto_c().y - 1, Color(1, 0.95, 0.88, 0.85))
	if vuelo.get("baja", false):
		draw_arc(_arma_c(), 15, 0, TAU, 30, c, 1.5)
		_texto("BAJAR", _arma_c().x - mide("BAJAR") / 2.0, _arma_c().y - 6, Color(1, 0.95, 0.88, 0.85))

## Los dos caminos: al sur por los vecinos o al norte a la Ciudad.
func _dibuja_rumbo() -> void:
	var w := minf(170.0, size.x / 2.0 - 12.0)
	_bloque("¿ADÓNDE VAS?", 40, 22, Color(0.89, 0.09, 0.12, 1.0), 1.0)
	for q: Array in [[-1, "◀ TUNUYÁN", ["Buscar a los vecinos.", "Al sur, con el mapa.", "Algo les pasó: lo sentís."]], [1, "CIUDAD DE MENDOZA ▶", ["Ver qué queda de la Ciudad.", "Al norte. El GPS no anda:", "a pura intuición."]]]:
		var x := size.x / 2.0 - w - 4.0 if q[0] < 0 else size.x / 2.0 + 4.0
		var esta: bool = q[0] == _rumbo and not tactil
		ventana(self, Rect2(x, 52, w, 60))
		if esta:
			draw_rect(Rect2(x, 52, w, 60), CREMA, false, 1.0)
		_texto(q[1], x + (w - mide(q[1])) / 2.0, 57, CREMA if esta or fmod(_t, 1.4) < 1.0 else Color8(200, 180, 120))
		for i in 3:
			_texto(q[2][i], x + (w - mide(q[2][i])) / 2.0, 73 + i * 11, Color8(200, 212, 228))
	_centrado("tocá una de las dos" if tactil else "Z para confirmar" if _rumbo else "◀ ▶ para elegir", 118, Color8(255, 225, 180))

## Letra sin sombra, como escrita en el papel.
func _seco(s: String, p: Vector2, c: Color) -> void:
	draw_string(LETRA, p.round() + Vector2(0, 9), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, c)

func _dibuja_tutorial() -> void:
	var filas: Array[String] = []
	for s: String in _tarjeta[1 if tactil else 2]:
		for f in _partir(s, 300.0):
			filas.append(f)
		filas.append("")
	var r := Rect2(size.x / 2.0 - 162, 40, 324, 28 + filas.size() * 8.6)
	ventana(self, r)
	_centrado(_tarjeta[0], r.position.y + 6, CREMA)
	var y := r.position.y + 22
	for f in filas:
		_texto(f, r.position.x + 12, y, Color8(230, 234, 244))
		y += 11.0 if f != "" else 5.0
	if _tutorial_t > 0.6 and fmod(_t, 1.0) < 0.7:
		var s := "tocá para seguir" if tactil else "tocá una tecla para seguir"
		_centrado(s, r.end.y + 4, Color8(255, 225, 180))

func _dibuja_dialogo() -> void:
	var d: Dictionary = _dialogo[0]
	var w := minf(size.x - 24.0, 330.0)
	var x := (size.x - w) / 2.0
	var filas := _partir(d.text, w - 20.0)
	var h := 22.0 + filas.size() * 11.0
	var y := size.y - h - 8.0
	ventana(self, Rect2(x, y, w, h))
	var radio: bool = (d.who as String).begins_with("RADIO")
	_texto(d.who, x + 10, y + 4, Color8(255, 176, 59) if radio else Color8(236, 150, 200))
	var n := int(_letras)
	for i in filas.size():
		_texto(filas[i].left(maxi(0, n)), x + 10, y + 15 + i * 11, Color8(255, 217, 168) if radio else Color8(230, 234, 244))
		n -= filas[i].length()

func _dibuja_palanca_y_accion() -> void:
	var c := Color(0.8, 0.86, 1.0, 0.22)
	draw_arc(_palanca_c(), 30, 0, TAU, 40, c, 1.5)
	draw_circle(_palanca_c() + _palanca * 25.0, 11, Color(0.8, 0.86, 1.0, 0.3))
	draw_arc(_accion_c(), 25, 0, TAU, 40, c, 1.5)
	if escena:
		draw_circle(_accion_c(), 24, Color(1, 0.6, 0.4, 0.28 if _dedo_accion >= 0 else 0.1))
		_texto("DISPARAR", _accion_c().x - mide("DISPARAR") / 2.0, _accion_c().y - 6, Color(1, 0.9, 0.8, 0.7))

func _dibuja_controles() -> void:
	var c := Color(0.8, 0.86, 1.0, 0.22)
	var claro := Color(1, 0.9, 0.8, 0.7)
	_dibuja_palanca_y_accion()
	draw_circle(_accion_c(), 24, Color(1, 0.6, 0.4, 0.28 if _dedo_accion >= 0 else 0.1) if puede == "" and forcejeo != "toques" else Color(1, 0.75, 0.5, 0.3 + 0.15 * sin(_t * 14.0)))
	var hace := puede if puede != "" else "ZAFATE" if forcejeo == "toques" else "ACCIÓN"
	_texto(hace, _accion_c().x - mide(hace) / 2.0, _accion_c().y - 6, claro)
	if forcejeo in ["lados", "tiron"]:
		_de_lado(_palanca_c().x, _palanca_c().y, 36.0)
	if pelea and forcejeo == "":
		var b := "ATRÁS" if atras else "EMPUJAR"
		draw_arc(_empuja_c(), 22, 0, TAU, 30, c, 1.5)
		_texto(b, _empuja_c().x - mide(b) / 2.0, _empuja_c().y - 6, claro)
	draw_arc(_salto_c(), 16, 0, TAU, 30, c, 1.5)
	_flecha(_salto_c().x, _salto_c().y - 1, Color(1, 0.9, 0.8, 0.8 if cartel != "" else 0.4))
	if al_perro != "":
		draw_arc(_perro_c(), 15, 0, TAU, 30, Color8(214, 176, 138, 110), 1.5)
		_texto(al_perro, _perro_c().x - mide(al_perro) / 2.0, _perro_c().y - 6, Color(1, 0.88, 0.74, 0.85))
	if _tiene_arma():
		draw_arc(_arma_c(), 14, 0, TAU, 30, c, 1.5)
		_texto("ARMA", _arma_c().x - mide("ARMA") / 2.0, _arma_c().y - 6, claro)
