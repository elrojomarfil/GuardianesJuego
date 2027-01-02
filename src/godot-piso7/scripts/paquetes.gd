class_name Paquetes
extends Control
## En la web el juego se baja por partes: con datos.wasm ya se ve la portada, y cada capítulo llega cuando hace falta. Mientras se juega
## uno, se baja el que sigue, así casi nunca hay que esperar. Las arma herramientas/reparte.py, que también anota en
## datos/paquetes.json cuánto pesa cada una. Sin ese archivo (en la compu, en las pruebas) está todo desde el principio.

signal llego(nombre: String)

const LISTA := "res://datos/paquetes.json"
const DE_COSTADO := 20 ## 21 a 27: los Caps. 1 a 7 vistos de costado, que se juegan con ?costado
const TUNUYAN_DE_COSTADO := DE_COSTADO + Tunuyan.CAPITULO ## y el Tunuyán de costado
const DE_CADA := { ## qué partes usa cada capítulo
	1: ["sonidos", "musica1", "musica2", "iso_valle", "iso_sigilo", "iso_inventario"], 2: ["sonidos", "musica2", "iso_valle", "iso_sigilo", "iso_inventario"],
	3: ["sonidos", "miedo", "ramirez", "iso_edificio", "iso_sigilo", "iso_inventario"], 4: ["sonidos", "miedo", "ramirez", "iso_edificio", "iso_sigilo", "iso_inventario"],
	5: ["sonidos", "miedo", "sonidos5", "morgue", "iso_cap5", "iso_sigilo", "iso_inventario"], 6: ["sonidos", "miedo", "sonidos6", "iso_cap6", "iso_sigilo", "iso_inventario"],
	7: ["sonidos", "miedo", "sonidos5", "sonidos6", "sonidos7", "iso_cap5", "iso_sigilo", "iso_cap6", "iso_cap7", "iso_inventario"],
	8: ["sonidos", "miedo", "sonidos5", "sonidos7", "tunuyan", "iso_cap5", "iso_sigilo", "iso_cap6", "iso_cap8", "iso_inventario"],
	9: ["sonidos", "musica9", "camino", "sonidos5", "sonidos7", "tunuyan", "iso_cap5", "iso_sigilo", "iso_nave", "iso_inventario"],
	10: ["sonidos", "sonidos5", "sonidos6", "iso_valle", "iso_edificio", "iso_cap6", "iso_sueno"],
	11: ["sonidos", "miedo", "camino", "ramirez", "sonidos5", "sonidos7", "mecatronico", "iso_cap5", "iso_cap6", "iso_nave", "iso_sigilo", "iso_nodriza", "iso_inventario"],
	Tunuyan.CAPITULO: ["sonidos", "miedo", "volar", "tunuyan", "iso", "iso_sigilo", "iso_inventario"],
	TUNUYAN_DE_COSTADO: ["sonidos", "comun", "zombies", "miedo", "camino", "cap1", "tunuyan", "cap8"],
	DE_COSTADO + 1: ["sonidos", "comun", "camino", "cap1"], DE_COSTADO + 2: ["sonidos", "comun", "camino", "cap1", "volar", "cap2"],
	DE_COSTADO + 3: ["sonidos", "comun", "zombies", "miedo", "ramirez", "josefa", "cap3"], DE_COSTADO + 4: ["sonidos", "comun", "zombies", "miedo", "ramirez", "josefa", "cap3", "cap4"],
	DE_COSTADO + 5: ["sonidos", "comun", "zombies", "miedo", "horda", "camino", "cap1", "sonidos5", "cap5"],
	DE_COSTADO + 6: ["sonidos", "comun", "zombies", "miedo", "horda", "josefa", "sonidos6", "cap6"],
	DE_COSTADO + 7: ["sonidos", "comun", "miedo", "josefa", "camino", "cap1", "sonidos5", "cap5", "sonidos6", "cap6", "sonidos7", "mecatronico", "cap7"]}
const TRABADA := 30.0 ## segundos sin que llegue nada: se pide de nuevo
const REINTENTO := 2.0

var hud: Hud
var _lista := {} ## nombre -> {"peso": bytes, "marca": para que el navegador no traiga una versión vieja}
var _estan := {}
var _bajando := {} ## nombre -> {"pide": HTTPRequest, "va": bytes, "quieta": segundos}
var _cola: Array[String] = []
var _espera_a := 0 ## el capítulo que se está esperando
var _que := Callable()
var _reintenta := 0.0
var _fallo := false
var _desde := "" ## de dónde se bajan
var _pct := -1

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS # sigue bajando con el juego en pausa
	visible = false
	if FileAccess.file_exists(LISTA):
		_lista = Datos.json(LISTA)
	if OS.has_feature("web"):
		_desde = str(JavaScriptBridge.eval("new URL('.', [...document.scripts].find(s => /index\\.js/.test(s.src)).src).href"))
	else: # para probarlas en la compu: PAQUETES=carpeta
		_desde = OS.get_environment("PAQUETES").path_join("")

func esta(capitulo: int) -> bool:
	return DE_CADA[capitulo].all(func(n: String) -> bool: return not _lista.has(n) or _estan.has(n))

func esperando() -> bool:
	return _que.is_valid()

## Hace algo en cuanto esté lo que usa ese capítulo: en el acto, si ya está.
func cuando_este(capitulo: int, que: Callable) -> void:
	if esta(capitulo):
		que.call()
		return
	_espera_a = capitulo
	_que = que
	_pct = -1
	visible = true
	for n: String in DE_CADA[capitulo]: # lo que se está esperando no hace cola
		_baja(n)

## Va bajando, de a una, las partes de un capítulo que todavía no hace falta.
func pide(capitulo: int) -> void:
	for n: String in DE_CADA.get(capitulo, []):
		if _lista.has(n) and not _estan.has(n) and not _bajando.has(n) and not _cola.has(n):
			_cola.append(n)

func _baja(n: String) -> void:
	_cola.erase(n)
	if not _lista.has(n) or _estan.has(n) or _bajando.has(n):
		return
	if not OS.has_feature("web"):
		_suma.call_deferred(n, _desde + n + ".wasm")
		return
	var h := HTTPRequest.new()
	h.accept_gzip = false # de eso se ocupa el navegador
	h.download_chunk_size = 4 << 20
	h.download_file = "/tmp/%s.pck" % n
	add_child(h)
	_bajando[n] = {"pide": h, "va": 0, "quieta": 0.0}
	h.request_completed.connect(func(como: int, codigo: int, _c: PackedStringArray, _b: PackedByteArray) -> void:
		var bien := como == HTTPRequest.RESULT_SUCCESS and codigo == 200 and h.get_downloaded_bytes() == int(_lista[n].peso)
		h.queue_free()
		_bajando.erase(n)
		if bien:
			_fallo = false
			_suma(n, h.download_file)
		else:
			_de_nuevo(n))
	if h.request(_desde + n + ".wasm" + ("" if _fallo else "?v=" + str(_lista[n].marca))) != OK: # si falló, sin la marca: algún servidor puede no aceptarla
		h.queue_free()
		_bajando.erase(n)
		_de_nuevo(n)

func _de_nuevo(n: String) -> void:
	_fallo = true
	_reintenta = REINTENTO
	_cola.push_front(n)

func _suma(n: String, archivo: String) -> void:
	if _estan.has(n):
		return
	if not ProjectSettings.load_resource_pack(archivo, false):
		push_error("no se pudo abrir " + archivo)
		_de_nuevo(n)
		return
	_estan[n] = true
	llego.emit(n)

func _process(dt: float) -> void:
	for n: String in _bajando.keys():
		var b: Dictionary = _bajando[n]
		var va: int = (b.pide as HTTPRequest).get_downloaded_bytes()
		b.quieta = 0.0 if va > b.va else b.quieta + minf(dt, 0.5)
		b.va = va
		if b.quieta > TRABADA:
			(b.pide as HTTPRequest).cancel_request()
			(b.pide as HTTPRequest).queue_free()
			_bajando.erase(n)
			_de_nuevo(n)
	_reintenta -= dt
	if _reintenta <= 0.0 and not _cola.is_empty():
		if esperando():
			for n: String in _cola.filter(func(q: String) -> bool: return q in DE_CADA[_espera_a]):
				_baja(n)
		elif _bajando.is_empty():
			_baja(_cola[0])
	if not esperando():
		return
	if esta(_espera_a):
		var q := _que
		_que = Callable()
		visible = false
		q.call()
	elif _cuanto() != _pct:
		_pct = _cuanto()
		queue_redraw()

## Qué parte de lo que se espera ya llegó, en porcentaje. -1: no hay conexión.
func _cuanto() -> int:
	if _fallo and _bajando.is_empty():
		return -1
	var va := 0.0
	var total := 0.0
	for n: String in DE_CADA[_espera_a]:
		if _lista.has(n):
			total += _lista[n].peso
			va += _lista[n].peso if _estan.has(n) else _bajando[n].va if _bajando.has(n) else 0.0
	return int(va / maxf(1.0, total) * 100.0)

func _draw() -> void:
	var s := "SIN CONEXIÓN · PROBANDO DE NUEVO" if _pct < 0 else "CARGANDO %d %%" % _pct
	hud.texto(self, s, (size.x - hud.mide(s)) / 2.0, size.y * 0.86, Color(0.96, 0.89, 0.8, 0.9))
