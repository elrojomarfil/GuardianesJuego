class_name Tecnicas
extends RefCounted
## Las cinco técnicas que propuso Cris (2026-12-26), a prueba en Av. España, Cap. 6: ruido procedural, relieve, sombras suaves, reflejos y oclusión
## ambiental. Apagadas en el juego publicado: se prenden con "-- tecnicas" (o ?tecnicas en la dirección), o de a una: "-- tecnicas=reflejo,oclusion".
## Hay dos niveles: "completa", para PC y consola, y "liviana" (-- liviana), para el celu.

const TODAS := ["ruido", "relieve", "sombra", "reflejo", "oclusion"]

var j: Juego
var cuales: Array = []
var liviana := false
var _final_de_antes: Shader
var _del_lugar: ShaderMaterial
var _manchas: ImageTexture

func _init(juego: Juego) -> void:
	j = juego
	for a in OS.get_cmdline_user_args():
		if a == "tecnicas":
			cuales = TODAS
		elif a.begins_with("tecnicas="):
			cuales = a.trim_prefix("tecnicas=").split(",")
		elif a == "liviana":
			liviana = true
	if OS.has_feature("web") and bool(JavaScriptBridge.eval("/[?&]tecnicas/.test(location.search)")):
		cuales = TODAS
	if OS.has_feature("web_android") or OS.has_feature("web_ios"):
		liviana = true

func hay() -> bool:
	return not cuales.is_empty() and not j.completo

## Cada cuadro: las prende al llegar al Centro del Cap. 6 y las apaga al salir. armado: el material que junta la imagen (final.gdshader).
func mira(armado: ShaderMaterial) -> void:
	var esta := hay() and j.planta is Centro and not j.en_portada()
	if esta == (_final_de_antes != null):
		return
	if not esta:
		armado.shader = _final_de_antes
		_final_de_antes = null
		return
	_final_de_antes = armado.shader
	armado.shader = preload("res://shaders/final_tecnicas.gdshader")
	if _del_lugar == null:
		_del_lugar = j.planta.materiales[0]
		_del_lugar.shader = preload("res://shaders/mundo_tecnicas.gdshader")
		_del_lugar.set_shader_parameter("uLuzS", load("res://arte/luz-centro-suave.png"))
		_manchas = _ruido()
	for q in [_del_lugar, armado]:
		q.set_shader_parameter("uRuido", _manchas)
	de_a_una(_del_lugar, armado)

func de_a_una(m: ShaderMaterial, armado: ShaderMaterial) -> void:
	var k := func(q: String) -> float: return 1.0 if q in cuales else 0.0
	for q in [m, armado]:
		q.set_shader_parameter("uRuidoK", k.call("ruido"))
	m.set_shader_parameter("uNormal", k.call("relieve"))
	m.set_shader_parameter("uSuave", k.call("sombra"))
	m.set_shader_parameter("uBlanda", k.call("sombra") * (0.0 if liviana else 1.0))
	armado.set_shader_parameter("uReflejo", k.call("reflejo"))
	armado.set_shader_parameter("uMuestras", 12 if liviana else 26)
	armado.set_shader_parameter("uOclu", k.call("oclusion"))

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
