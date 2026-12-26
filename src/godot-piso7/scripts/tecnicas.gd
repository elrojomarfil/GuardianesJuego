class_name Tecnicas
extends RefCounted
## Las cinco técnicas que propuso Cris (2026-12-26) en las calles del centro (Caps. 5, 6 y 7): ruido procedural, relieve, sombras suaves, reflejos y
## oclusión ambiental. Cada lugar dice si las lleva y cómo (tecnicas() en cap5.gd). Van al tamaño de píxel del dibujo, en pocos tonos y dentro de la
## paleta de la escena: lo único suave sigue siendo la luz.
## Dos niveles: "completa", para PC y consola, y "liviana", para el celu; si aun así no llega, se apagan (baja(), la llama _calidad en juego.gd).
## Para comparar: "-- tecnicas=no" (o ?tecnicas=no en la dirección), de a una "-- tecnicas=reflejo,oclusion", y "-- liviana". "tecnicas=si" las deja puestas aunque ande lento.

const TODAS := ["ruido", "relieve", "sombra", "reflejo", "oclusion"]

var j: Juego
var cuales: Array = TODAS
var liviana := false
var fijas := false ## pedidas a mano: no se bajan solas aunque el juego ande lento
var _mundo_de_antes: Shader
var _final_de_antes: Shader
var _lugar: ShaderMaterial ## el material del lugar que las lleva puestas; null, apagadas
var _agua := -1.0
var _manchas: ImageTexture

func _init(juego: Juego) -> void:
	j = juego
	for a in OS.get_cmdline_user_args():
		if a.begins_with("tecnicas="):
			_pide(a.trim_prefix("tecnicas="))
		elif a == "liviana":
			liviana = true
	if OS.has_feature("web"):
		var q: Variant = JavaScriptBridge.eval("(location.search.match(/[?&]tecnicas=([a-z,]+)/) || [])[1] || ''")
		if q:
			_pide(str(q))
	if OS.has_feature("web_android") or OS.has_feature("web_ios"):
		liviana = true

func _pide(que: String) -> void:
	cuales = [] if que == "no" else TODAS if que == "si" else Array(que.split(","))
	fijas = true

## Un nivel menos. Devuelve si había algo para bajar.
func baja() -> bool:
	if _lugar == null or fijas:
		return false
	if liviana:
		cuales = []
	else:
		liviana = true
		de_a_una()
	return true

## Cada cuadro: las prende al llegar a un lugar que las lleva y las apaga al salir. armado: el material que junta la imagen (final.gdshader).
func mira(armado: ShaderMaterial) -> void:
	var c := {} if cuales.is_empty() or j.completo or j.en_portada() or j.pieza.abierta() or not j.planta is Cap5 else (j.planta as Cap5).tecnicas()
	var m: ShaderMaterial = null if c.is_empty() else j.planta.materiales[0]
	if m != _lugar:
		_saca(armado)
		if m:
			_pone(m, armado, c)
	if m and _agua != float(c.agua):
		_agua = c.agua
		for q in [m, armado]:
			q.set_shader_parameter("uAgua", _agua)

func _saca(armado: ShaderMaterial) -> void:
	if _lugar == null:
		return
	_lugar.shader = _mundo_de_antes
	armado.shader = _final_de_antes
	_lugar = null

func _pone(m: ShaderMaterial, armado: ShaderMaterial, c: Dictionary) -> void:
	_lugar = m
	_mundo_de_antes = m.shader
	_final_de_antes = armado.shader
	_agua = -1.0
	m.shader = preload("res://shaders/mundo_tecnicas.gdshader")
	armado.shader = preload("res://shaders/final_tecnicas.gdshader")
	m.set_shader_parameter("uLuzS", load("res://arte/luz-%s-suave.png" % c.luz))
	m.set_shader_parameter("uFrente", j.ajustes.fachadas_claras)
	if _manchas == null:
		_manchas = _ruido()
	for q in [m, armado]:
		q.set_shader_parameter("uRuido", _manchas)
		q.set_shader_parameter("uDesde", c.desde)
	de_a_una()

## Pone cada una en 0 o 1 según cuales y el nivel.
func de_a_una() -> void:
	var k := func(q: String) -> float: return 1.0 if q in cuales else 0.0
	var fina := 0.0 if liviana else 1.0
	for q: ShaderMaterial in [_lugar, j._final]:
		q.set_shader_parameter("uRuidoK", k.call("ruido"))
	_lugar.set_shader_parameter("uNormal", k.call("relieve"))
	_lugar.set_shader_parameter("uFina", fina)
	_lugar.set_shader_parameter("uSuave", k.call("sombra"))
	_lugar.set_shader_parameter("uBlanda", k.call("sombra") * fina)
	j._final.set_shader_parameter("uReflejo", k.call("reflejo"))
	j._final.set_shader_parameter("uMuestras", 12 if liviana else 26)
	j._final.set_shader_parameter("uOclu", k.call("oclusion") * j.ajustes.oclusion)

## Dos ruidos en una sola textura, que empalma consigo misma. Se calcula al llegar: no se baja nada.
func _ruido() -> ImageTexture:
	var n := FastNoiseLite.new()
	n.seed = 1861
	n.fractal_octaves = 4
	n.frequency = 0.012
	var a := n.get_seamless_image(192, 192)
	n.seed = 1920
	n.frequency = 0.03
	var b := n.get_seamless_image(192, 192)
	a.convert(Image.FORMAT_RGB8)
	b.convert(Image.FORMAT_RGB8)
	var da := a.get_data()
	var db := b.get_data()
	for i in range(1, da.size(), 3):
		da[i] = db[i]
	return ImageTexture.create_from_image(Image.create_from_data(192, 192, false, Image.FORMAT_RGB8, da))
