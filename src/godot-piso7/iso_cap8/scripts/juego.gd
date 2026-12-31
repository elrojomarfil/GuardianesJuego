extends "res://iso_sigilo/scripts/sigilo.gd"
## Cap. 8, "Ocho días", en vista isométrica: la casa de Lorenzo Barcala, las tres salidas, la caminata y el campamento. Lo abre scripts/juego.gd (con `adentro`); sola (iso_cap8/juego.tscn) tiene un menú para probar cada parte.
## Usa el juego del Cap. 5 entero (Tomero, el perro, los poseídos, la cámara) con otras calles y otra historia. En la calle se juega con el sigilo y los zombies con peso de iso_sigilo/.

## El menú: nombre, lugar y punto de partida de esa historia.
const PUNTOS := [["DÍA 1: LA CASA", "barrio", 10], ["DÍA 2: LA FILA", "barrio", 21], ["DÍA 5: NADIE", "barrio", 51], ["NOCHE 7: LOS DRONES", "barrio", 71], ["NOCHE 7: LA CENA", "barrio", 72], ["DÍA 8: LA LISTA", "barrio", 80], ["DE SOMBRA EN SOMBRA", "garibaldi", 0], ["EL CAMPAMENTO", "gambarte", 0]]
const HISTORIA := {"barrio": "refugio", "garibaldi": "camino", "gambarte": "reencuentro"}
const GUARDADO := "user://iso-cap8.cfg"

func _init() -> void: con_perro = true
func _crea(que: String) -> Node: return Iso8Hud.new() if que == "hud" else super._crea(que)
## En las tres salidas y por Garibaldi. En la casa y en el campamento no hay zombies.
func hay_sigilo() -> bool: return historia is Iso8Refugio and historia.afuera() or historia is Iso8Camino
## De día se ve de lejos, salvo a la sombra; la luz de un dron lo deja a la vista de todos.
func _mide_luz() -> void:
	super._mide_luz(); var k: float = Iso8Ajustes.SE_VE.get(historia.hora, 0.0); if Iso8Ajustes.a_cubierto(mundo, tomero.pos, false): k *= Iso8Ajustes.A_LA_SOMBRA
	if historia.drones().any(func(d): return d.activo and d.foco.distance_to(tomero.pos) < Iso8Ajustes.DRON_RADIO): k = 1.0
	luz_de_tomero = clampf(maxf(luz_de_tomero, k), 0.0, 1.0)
## Con el joystick, LB es el perro; si lleva la botella, es la botella.
func boton(b: String) -> void: super.boton("botella" if b == "perro" and controles.palanca and tomero.botellas > 0 and hay_sigilo() else b)
func menu() -> Array: return ([["SEGUIR", -1]] if _cama_hay else []) + range(PUNTOS.size()).map(func(i): return [PUNTOS[i][0], i])
func empieza_en(cual: int) -> void: _pasa_a(PUNTOS[cual][1]); _guarda = historia.desde(PUNTOS[cual][2]); _guarda.parte = parte; _empieza()
func _de_la_cama() -> void:
	var c := ConfigFile.new(); var g: Variant = c.get_value("cama", "guarda") if c.load(GUARDADO) == OK else null
	if not g is Dictionary or not HISTORIA.has(g.get("parte", "")) or not g.has_all(["pos", "va", "hechos", "muertos", "cartuchos", "balas"]): empieza_en(0); return
	_pasa_a(g.parte); _guarda = g; _empieza()
func guarda(va: int) -> void:
	super.guarda(va); if adentro: return
	var c := ConfigFile.new(); c.set_value("cama", "guarda", _guarda); _cama_hay = c.save(GUARDADO) == OK
## Sigue en otro lugar, con lo que tiene encima.
func sigue_en(lugar: String, desde: int) -> void:
	var T := tomero; var h := _hechos.duplicate(true); var l := [T.vida, T.cargada, T.cartuchos, T.balas, T.con_fal]; _pasa_a(lugar); _guarda = historia.desde(desde); _guarda.parte = parte; h.merge(_guarda.hechos); _guarda.hechos = h; _guarda.cartuchos = l[2]; _guarda.balas = l[3]; _empieza(); T.vida = l[0]; T.cargada = l[1]; T.con_fal = l[4]; guarda(historia.va)
func _pasa_a(cual: String) -> void:
	if parte == cual: return
	if historia: historia.sale()
	parte = cual; if not calles.has(cual): _arma_calle(cual)
	ciudad = calles[cual].mundo; for q in calles: calles[q].mundo.visible = q == cual
	mundo = ciudad; chispas.mundo = mundo; final = calles[cual].final; _rect.material = final; _ralo = -1; if cam.projection != Camera3D.PROJECTION_ORTHOGONAL: _camara_de_siempre()
	perro.activo = true; perro.visible = true; historia = historias[cual]; historia.entra(); limpia()
func _arma_calle(cual: String) -> void:
	var f := ShaderMaterial.new(); f.shader = load("res://iso_cap5/shaders/final.gdshader"); var m: Iso5Mundo = Iso8Mundo.new() if cual == "barrio" else Iso5Mundo.new(); m.suf = "-" + cual; m.ambiente = cam.environment; m.final = f; vp.add_child(m); m.arma(cam.basis); calles[cual] = {"mundo": m, "final": f}
	var t := vp.get_texture(); var q := {"chico": t, "chicos": t, "der": cam.basis.x, "arr": cam.basis.y, "mira": -cam.basis.z, "asol": Iso5Ajustes.ASOL.normalized(), "ppm": Iso5Ajustes.PPM}; q.sol = load("res://%s/arte/sol%s.png" % ["iso_cap8" if cual == "barrio" else "iso_cap5", m.suf]); for k in q: f.set_shader_parameter(k, q[k])
	mundo = m; historias[cual] = load("res://iso_cap8/scripts/%s.gd" % HISTORIA[cual]).new(); add_child(historias[cual]); historias[cual].arma(self)
func _ready() -> void:
	dialogos = JSON.parse_string(FileAccess.get_file_as_string("res://iso_cap8/datos/dialogos.json")); Iso5Cuerpo._mat = null
	vp = SubViewport.new(); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_DISABLED; vp.positional_shadow_atlas_size = 0; add_child(vp)
	cam = Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.near = 1.0; cam.far = 90.0; cam.rotation_degrees = Vector3(Iso5Ajustes.ANGULO, Iso5Ajustes.GIRO, 0); vp.add_child(cam)
	var a := Environment.new(); a.background_mode = Environment.BG_COLOR; a.background_color = Color("2a2620"); a.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; a.tonemap_mode = Environment.TONE_MAPPER_LINEAR; cam.environment = a
	lluvia = Iso5Lluvia.new(); vp.add_child(lluvia); chispas = Iso5Chispas.new(); vp.add_child(chispas); _fogon = OmniLight3D.new(); _fogon.light_color = Color("ffc878"); _fogon.omni_range = 6.5; _fogon.light_energy = 0.0; vp.add_child(_fogon)
	son = Iso5Sonidos.new(); add_child(son); var c := CanvasLayer.new(); add_child(c); _rect = ColorRect.new(); _rect.set_anchors_preset(Control.PRESET_FULL_RECT); _rect.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(_rect)
	tomero = _crea("tomero"); tomero.j = self; vp.add_child(tomero); tomero.carga("tomero", Iso5Tomero.REPITEN); tomero.arma = tomero.mallas.filter(func(m): return String(m.name).begins_with("escopeta"))[0]; tomero.fal = tomero.mallas.filter(func(m): return String(m.name).begins_with("fal"))[0]
	controles = _crea("controles"); controles.j = self; c.add_child(controles); hud = _crea("hud"); hud.j = self; c.add_child(hud); perro = _crea("perro"); vp.add_child(perro)
	_arma_calle("barrio"); ciudad = calles.barrio.mundo; mundo = ciudad; chispas.mundo = mundo; perro.pone(self); _arma_sigilo(); for m in tomero.mallas: m.set_instance_shader_parameter("propio", 1.0)
	var g := ConfigFile.new(); if g.load(GUSTOS) == OK: vista = clampi(int(g.get_value("camara", "vista", 0)), 0, 2)
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; Input.emulate_touch_from_mouse = false; Input.emulate_mouse_from_touch = false
	if adentro: titulo = 0.0; _entra()
	else: _cama_hay = FileAccess.file_exists(GUARDADO); empieza_en(0)
	ciudad._siembra(tomero.pos, 60); _mide_pantalla(); (func(): listo.emit()).call_deferred()

## Lo que va y viene con el resto del juego: el perro con su nombre, y desde dónde sigue.
func _entra() -> void:
	son.con_musica(trae.get("musica", true)); var s: Dictionary = trae.get("sigue", {}); var g: Variant = str_to_var(s.guarda) if s.has("guarda") else null
	if g is Dictionary and HISTORIA.has(g.get("parte", "")) and g.has_all(["pos", "va", "hechos", "muertos", "cartuchos", "balas"]): _pasa_a(g.parte); _guarda = g; _empieza()
	else:
		var h: Dictionary = trae.get("historia", {}); _pasa_a("barrio"); _guarda = historia.desde(10); _guarda.parte = parte; _guarda.cartuchos = clampi(int(h.get("cartuchos5", 0)), _guarda.cartuchos, 30); _guarda.balas = clampi(int(h.get("balasFal", 0)), _guarda.balas, 40)
		if h.get("perro", ""): _guarda.hechos.nombre = h.perro; _guarda.hechos.confianza = maxf(0.4, float(h.get("confianza", 0.4)))
		_empieza()
	guardo.emit(estado())
func lleva() -> Dictionary: return super().merged({"clara": true}, true)
func estado() -> Dictionary: return {"capitulo": 8, "donde": "DÍA %d" % maxi(1, int(_guarda.va) / 10) if _guarda.parte == "barrio" else {"garibaldi": "GARIBALDI", "gambarte": "CAMPAMENTO"}[_guarda.parte], "guarda": var_to_str(_guarda)}

var _techos := {}
## Cada lugar adonde se entra se abre solo cuando uno está ahí.
func _historia(dt: float) -> void:
	if acaba > 0.0: acaba = minf(1.0, acaba + dt * 0.4)
	if parte != "barrio": super._historia(0.0 if acaba > 0.0 else dt); return
	var m: Iso8Mundo = mundo; var algo := 0.0
	for k: String in Iso8Mundo.ENTRAN:
		var ya: float = _techos.get(k, -1.0); var va := move_toward(maxf(0.0, ya), 1.0 if m.en(k, tomero.pos) else 0.0, dt * 3.5); algo = maxf(algo, va); if va == ya: continue
		_techos[k] = va; for q: ShaderMaterial in m.materiales(k + "_techo"): q.set_shader_parameter("saca", va)
		m.objetos[k + "_techo"].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_techo[0] = algo

## En las escenas (la cena, la radio, el abrazo) la cámara se acerca sola, despacio; después vuelve a la vista que eligió cada uno.
func _zoom(dt: float) -> void:
	if historia.mira_a == null or titulo > 0.0 or acaba > 0.0: super._zoom(dt); return
	var va := move_toward(_paso_zoom, float(historia.get_meta("cerca", 1)), dt * 0.7); if va != _paso_zoom: _paso_zoom = va; _mide_pantalla()
