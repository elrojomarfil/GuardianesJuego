class_name SuMesa
extends SuEscena
## 4. El departamento de Espe. La mesa con cuatro lugares: Espe, Clara y dos hombres de traje, de espaldas. Josefa no se puede mover ni hablar, solo mirar. Nadie la mira, salvo Espe; se apaga la luz: el segundo golpe.

const LAMPARA := Vector3(17.7, 1.9, 7.3)
var mira_a := Vector2.ZERO ## la mirada, corrida por el jugador
var espe: SuCuerpo
var clara: SuCuerpo
var hombres: Array = []
var _luz: OmniLight3D
var _otras: Array = []
var _apaga := -1.0
var _paso := 0
var _tic := 0.0
var _hoja := 0.0

func arma() -> void:
	giro = 45.0; angulo = -40.0; alto = 0.72; j.encuadra(); aire(Color("06060a"), Color("5a6494"), 0.24); final("rincon", 1.5); final("filtro", Color(1.0, 0.96, 0.9)); sol(Color("8aa0e0"), 0.16, Vector3(0.5, -0.8, 0.4), false)
	_mat = ShaderMaterial.new(); _mat.shader = load("res://iso_sueno/shaders/pieza.gdshader"); var i: Image = load("res://iso_edificio/arte/capas.png").get_image(); if i.is_compressed(): i.decompress()
	i.convert(Image.FORMAT_RGBA8); var l: Array[Image] = []; for k in i.get_height() / 128: l.append(i.get_region(Rect2i(0, k * 128, 128, 128)))
	var a := Texture2DArray.new(); a.create_from_images(l); _mat.set_shader_parameter("capas", a); var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://iso_sueno/datos/mesa.json")); var o := modelo("mesa", _mat)
	for q in d.muros: if o.has(q.id): o[q.id].set_instance_shader_parameter("corta", 9.0 if _atras(q) else 0.12) # las paredes que taparían, bajas
	for n: String in o: if n.begins_with("p_") or n.ends_with("_ciudad") or n == "placardAbierto": o[n].visible = false
	_luz = luz(LAMPARA, Color("ffdcaa"), 5.6, 1.9); _otras.append(luz(Vector3(17.7, 1.2, 7.3), Color("ffb060"), 3.0, 0.7))
	espe = alguien("espe_mesa", Vector3(18.1, 0, 6.62), Vector2(0, 1), "mesa", ["mesa", "mira"]); clara = alguien("clara_mesa", Vector3(17.3, 0, 6.62), Vector2(0, 1), "sentada", ["sentada", "a_la_nena"])
	hombres = [alguien("hombre0", Vector3(17.3, 0, 8.02), Vector2(0, -1), "sentado", ["sentado", "muestra"]), alguien("hombre1", Vector3(18.1, 0, 8.02), Vector2(0, -1), "sentado", ["sentado"])]
func _atras(q: Dictionary) -> bool: return (q.eje == "h" and q.l < 6.0) or (q.eje == "v" and q.l < 15.0)
func empieza() -> void: var J: SuJosefa = j.josefa; J.malla("hoja").visible = false; J.puesta("quieto0", Vector3(19.75, 0, 7.75), Vector2(-1, -0.35).normalized()); j.despues(3.4, _uno)
func _uno() -> void: if j.titulo <= 0.0: hombres[0].anima("muestra", 1.0, 0.6); _paso = 1; j.son.toca("papel", 0.5); j.despues(3.2, _dos)
func _dos() -> void:
	if not SuAjustes.MESA_MUDA: j.dice("donde")
	j.despues(4.2, _tres)
func _tres() -> void:
	clara.anima("a_la_nena", 1.0, 0.7); _paso = 2; if not SuAjustes.MESA_MUDA: j.dice("decile")
	j.despues(4.6, _cuatro)
func _cuatro() -> void: _paso = 3; espe.anima("mira", 1.0, 1.1); espe.create_tween().tween_property(espe, "rotation:y", espe.rotation.y + 0.55, 1.1); j.despues(2.6, func(): _apaga = 0.0)
func anda() -> bool: return true
func camara() -> Vector3: var b: Basis = j.cam.basis; var c := Vector3(17.9, 0.95, 7.7) + b.x * mira_a.x - b.y * mira_a.y; return c.lerp(Vector3(18.1, 1.0, 6.9), 0.45 if _paso >= 3 else 0.0)
func avanza(dt: float) -> void:
	if j.titulo > 0.0: return
	mira_a = mira_a.lerp(j.controles.mueve * Vector2(2.3, 1.5), 1.0 - exp(-dt * 2.6)); _hoja = move_toward(_hoja, 1.0 if _paso in [1, 2] else 0.0, dt * 1.5); for q in [espe, clara] + hombres: q.avanza(dt)
	if _apaga < 0.0:
		_tic -= dt; if _tic <= 0.0: _tic = 1.0; j.son.toca("tictac", 0.5)
		if randf() < dt * 9.0: j.chispas.salta(Vector3([17.3, 18.1].pick_random(), 0.84, [7.08, 7.55].pick_random()), 1, Color("b8b0a4"), 0.35, Vector3.UP, 1.1, 1.0, -0.2)
		_luz.light_energy = 1.9 + 0.06 * sin(t * 7.0)
	else:
		_apaga += dt; var si := _apaga < 0.12 or (_apaga > 0.22 and _apaga < 0.30); _luz.light_energy = 1.9 if si else 0.0; for q in _otras: q.light_energy = 0.7 if si else 0.0
		if _apaga - dt <= 0.0: j.son.toca("apagon", 0.8)
		if not si: aire(Color.BLACK, Color("5a6494"), 0.16)
		if _apaga > 1.5: _apaga = -99.0; _quieta = true; j.son.toca("impacto", 0.9); j.corta(0.45)
## La hoja que tiene el hombre, de cerca: la casa.
func dibuja(h: SuHud) -> void:
	if _hoja <= 0.0: return
	var u := h.e; var w := 104.0 * u; var a := 76.0 * u; var p := Vector2(h.size.x * 0.17 - w / 2 + 20.0 * u, h.size.y * 0.30 - a / 2 + (1.0 - _hoja) * 24.0 * u).round(); SuDibujo.hoja(h, Rect2(p, Vector2(w, a)), 0.96 * _hoja); SuDibujo.casa(h, p + Vector2(w * 0.5, a * 0.80), w / 128.0, u, _hoja)
