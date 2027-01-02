extends Node
## El Cap. 5 en vista isométrica, del campamento Gambarte a la salida del hospital. Lo abre scripts/juego.gd (con `adentro`), que le da con qué llega Tomero y recibe con qué se va; sola (iso_cap5/juego.tscn) tiene un menú para probar cada parte. Arma el lugar, mueve la cámara de a píxeles enteros, reparte los pedidos del jugador y lleva la historia.

signal guardo(estado: Dictionary) ## llegó a algo: es el momento de guardar la partida
signal paso(capitulo: int) ## terminó ese capítulo y el que sigue empieza acá mismo, sin corte
signal termino(lleva: Dictionary) ## terminó: con qué se va
signal listo ## ya está todo armado y se puede ver

var adentro := false ## la abrió el juego: sin menú, y al terminar avisa
var trae := {} ## capitulo, musica, lo de la partida, y "sigue": lo de guardo, para seguir desde ahí
var pausado := false
var _por_guardar := false
var _aviso := false
var mundo: Iso5Mundo
var tomero: Iso5Tomero
var perro: Iso5Perro
var rumbo := Vector2.RIGHT ## para dónde viene yendo
var lejos := false ## la cámara de lejos, para mostrar el hospital
var poseidos: Array[Iso5Poseido] = []
var chispas: Iso5Chispas
var son: Iso5Sonidos
var hud: Iso5Hud
var controles: Iso5Controles
var cam: Camera3D
var vp: SubViewport
var final: ShaderMaterial
var dialogos: Dictionary
var foco := Vector3.ZERO
var escala := 2.0
var titulo := 1.0
var acaba := 0.0
var mira_lejos := 6.0
var apuntando := false ## con los dedos: la palanca lleva la mira
var _arranco := false
var _hechos := {}
var _tiempos: Array = []
var _tiembla := 0.0
var _dolor := 0.0
var _negro := 1.0
var _muerto := 0.0
var _fogon: OmniLight3D
var _fogon_t := 0.0
var _techo := [0.0, 0.0]
var _guarda := {}
var _lento := 0.0
var _cuadros := 0
var _mide := 0.0
var _rect: ColorRect
var con_perro := false ## el perro aparece en el Cap. 7 (iso_cap7, iso_cap8): acá está dormido
var parte := "" ## dónde está: calle u hospital
var ciudad: Iso5Mundo ## la calle en la que está, o la última
var calles := {} ## cada calle: su mundo y su dibujo final
var lluvia: Iso5Lluvia
var hospi: Iso5Adentro
var historias := {}
var cam_luz: Camera3D
var vl: SubViewport ## adentro: la luz, más fina que el dibujo, para que nunca se vea pixelada
var va: SubViewport ## adentro: el aire
var final_dentro: ShaderMaterial
var mat_aire: ShaderMaterial
var _chispa_fuera: Material
var _destellos: Array = []
var _fina := 2.0
var miedo := 0.0

## El menú: desde dónde se puede probar
const DESDE := [["EL CAMPAMENTO", 30], ["LOS DEL AUTO", 31], ["LA COSTANERA", 40], ["EL CHOQUE", 6], ["LA PLAZOLETA", 0], ["LA CUADRA DE LA GALERÍA", 1], ["LA PLAZOLETA DE LA ESCUELA", 2], ["LA ESQUINA DEL HOSPITAL", 3], ["LA ENTRADA DEL HOSPITAL", 4], ["ADENTRO DEL HOSPITAL", 10], ["EL SUBSUELO", 11], ["LA MORGUE", 12], ["CLARA", 13], ["LA DESPEDIDA", 5], ["GUARDADO: LA VUELTA", 7], ["GUARDADO: GARIBALDI", 20], ["GUARDADO: LA HORDA", 21]]
const PARTES := ["calle", "hospital", "garibaldi", "gambarte", "costanera"] ## las decenas de cada punto de partida
var elegido := 0
var historia: Iso5Historia
var _callar: Array = []
var _fundido := Callable()
var _fundiendo := false
var _muertos := {}
## Se va a negro, hace eso y vuelve.
func funde(que: Callable) -> void: _fundido = que; _fundiendo = true
## Cuando terminen de hablar.
func al_callar(que: Callable) -> void: _callar.append(que)
func fin() -> void: acaba = 0.01
## Las entradas del menú: si durmió en el campamento, primero la de seguir desde ahí.
func menu() -> Array: return ([["SEGUIR DESDE LA CAMA", -1]] if _cama_hay else []) + DESDE
func opciones() -> Array: var s := Vector2(get_tree().root.size); var e: float = hud.e; var n := ceili(menu().size() / 2.0); return range(menu().size()).map(func(i): return Rect2(s.x / 2 + (-152 if i < n else 4) * e, s.y * (0.5 if n < 7 else 0.44) + (i % n) * 19 * e, 148 * e, 17 * e))
func empieza_en(cual: int) -> void: _pasa_a(PARTES[cual / 10]); _guarda = historia.desde(cual % 10); _guarda.parte = parte; _empieza()
const CAMA := "user://iso-cama.cfg"
var _cama_hay := false
func guarda_en_la_cama() -> bool:
	if adentro: _por_guardar = false; guardo.emit(estado()); return (trae.cama as Callable).call()
	var c := ConfigFile.new(); c.set_value("cama", "guarda", _guarda); _cama_hay = c.save(CAMA) == OK; return _cama_hay
func _de_la_cama() -> void:
	var c := ConfigFile.new(); _sigue_de(c.get_value("cama", "guarda") if c.load(CAMA) == OK else null)
func _sigue_de(g: Variant) -> void:
	if not g is Dictionary or not g.get("parte") in PARTES or not g.has_all(["pos", "va", "hechos", "muertos", "cartuchos", "balas"]): empieza_en(30); return
	if adentro and (g.parte == "garibaldi" or g.parte == "calle" and g.va == 30 and g.hechos.has("c5ClaraAnda")): _al_final(g); return
	if not con_perro: for q in ["perro", "nombre", "confianza"]: g.hechos.erase(q) # de cuando aparecía acá
	_pasa_a(g.parte); _guarda = g; _empieza()
## Una partida guardada en la vuelta con Clara, cuando el capítulo seguía hasta su casa: vuelve a la puerta del hospital, con lo que tenía.
func _al_final(g: Dictionary) -> void:
	_pasa_a("calle"); _guarda = historia.desde(5); _guarda.parte = parte; for q in g.hechos: if not q in ["c5Volvio", "c5ClaraAnda", "perro", "nombre", "confianza"]: _guarda.hechos[q] = g.hechos[q]
	for q in ["cartuchos", "balas"]: _guarda[q] = g[q]
	_empieza()
## Sigue en otro lugar, con lo que tiene encima.
func a_otra_parte(cual: int) -> void:
	var T := tomero; var h := _hechos.duplicate(true); var l := [T.vida, T.cargada, T.cartuchos, T.balas, T.con_fal]; _pasa_a(PARTES[cual / 10]); _guarda = historia.desde(cual % 10); _guarda.parte = parte; h.merge(_guarda.hechos); _guarda.hechos = h; _guarda.cartuchos = l[2]; _guarda.balas = l[3]; _empieza(); T.vida = l[0]; T.cargada = l[1]; T.con_fal = l[4]; _por_guardar = true
## Cambia de lugar: la calle o el hospital por dentro, cada uno con su dibujo, su luz y su historia.
func _pasa_a(cual: String) -> void:
	if parte == cual: return
	if historia: historia.sale()
	parte = cual; var dentro := cual == "hospital"; if dentro and hospi == null: _arma_hospital()
	if not dentro and not calles.has(cual): _arma_calle(cual)
	if not dentro: ciudad = calles[cual].mundo
	for q in calles: calles[q].mundo.visible = q == cual
	mundo = hospi if dentro else ciudad; if hospi: hospi.prende(dentro)
	Iso5Cuerpo._mat.shader = load(Iso5Adentro.SH % "cuerpo" if dentro else "res://iso_cap5/shaders/cuerpo.gdshader"); chispas.mundo = mundo; chispas.material_override = hospi.get_meta("chispa") if dentro else null
	final = final_dentro if dentro else calles[cual].final; _rect.material = final; cam.environment.background_color = Color.BLACK if dentro else Color("2a2620"); cam.cull_mask = 1 if dentro else 0xFFFFF; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; _ralo = -1
	if vl: for v in [vl, va]: v.render_target_update_mode = SubViewport.UPDATE_ALWAYS if dentro else SubViewport.UPDATE_DISABLED
	perro.activo = con_perro and not dentro and not cual in ["gambarte", "costanera"]; perro.visible = perro.activo; if cam.projection != Camera3D.PROJECTION_ORTHOGONAL: _camara_de_siempre()
	historia = historias[cual]; historia.entra()
## Una calle: el mapa, el modelo y los dibujos con ese nombre, y su historia.
func _arma_calle(cual: String) -> void:
	var f := ShaderMaterial.new(); f.shader = load("res://iso_cap5/shaders/final.gdshader"); var m := Iso5Mundo.new(); m.suf = "" if cual == "calle" else "-" + cual; m.ambiente = cam.environment; m.final = f; vp.add_child(m); m.arma(cam.basis); calles[cual] = {"mundo": m, "final": f}
	var t := vp.get_texture(); var q := {"chico": t, "chicos": t, "sol": load("res://iso_cap5/arte/sol%s.png" % m.suf), "der": cam.basis.x, "arr": cam.basis.y, "mira": -cam.basis.z, "asol": Iso5Ajustes.ASOL.normalized(), "ppm": Iso5Ajustes.PPM}; for k in q: f.set_shader_parameter(k, q[k])
	if historias.has(cual): return
	mundo = m; historias[cual] = {"garibaldi": Iso5HistoriaVuelta, "gambarte": Iso5HistoriaCampamento, "costanera": Iso5HistoriaViaje}[cual].new(); add_child(historias[cual]); historias[cual].arma(self)
func _arma_hospital() -> void:
	cam.rotation_degrees = Vector3(Iso5Ajustes.ANGULO, Iso5Ajustes.GIRO, 0) # si viene de la vuelta por el estadio, la cámara está torcida, y la luz de adentro se arma con el ángulo de siempre
	hospi = Iso5Adentro.new(); hospi.ambiente = cam.environment; vp.add_child(hospi); hospi.arma(cam.basis); hospi.todos.append(Iso5Cuerpo._mat); hospi.set_meta("chispa", hospi.material("chispa")); mat_aire = hospi.material("aire")
	vl = SubViewport.new(); va = SubViewport.new(); va.disable_3d = true; for v in [vl, va]: v.msaa_3d = Viewport.MSAA_DISABLED; v.positional_shadow_atlas_size = 0; add_child(v)
	vl.world_3d = vp.find_world_3d(); cam_luz = Camera3D.new(); cam_luz.projection = Camera3D.PROJECTION_ORTHOGONAL; cam_luz.near = 1.0; cam_luz.far = 80.0; cam_luz.rotation_degrees = cam.rotation_degrees; cam_luz.cull_mask = 2; var a := Environment.new(); a.background_mode = Environment.BG_COLOR; a.background_color = Color.BLACK; cam_luz.environment = a; vl.add_child(cam_luz)
	var r := ColorRect.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.material = mat_aire; va.add_child(r); final_dentro = ShaderMaterial.new(); final_dentro.shader = load(Iso5Adentro.SH % "final")
	for m in [final_dentro, mat_aire]: m.set_shader_parameter("chico", vp.get_texture()); m.set_shader_parameter("clara", vl.get_texture())
	final_dentro.set_shader_parameter("aire", va.get_texture()); mat_aire.set_shader_parameter("der", cam.basis.x); mat_aire.set_shader_parameter("arr", cam.basis.y); mat_aire.set_shader_parameter("mira", -cam.basis.z); mat_aire.set_shader_parameter("pasos", 12); hospi.reparte(); historias.hospital = Iso5HistoriaHospital.new(); add_child(historias.hospital); historias.hospital.arma(self)
## Un resplandor que dura un instante, adentro.
func destello(p: Vector3, c: Color, r: float, cuanto: float) -> void: if parte == "hospital": _destellos.append([p, c, r, cuanto, cuanto])
func _luz(dt: float) -> void:
	var W := hospi; var l := []; var todo := Rect2(Vector2.ZERO, Iso5Adentro.TAM)
	for q in _destellos.duplicate():
		q[3] -= dt; if q[3] <= 0.0: _destellos.erase(q); continue
		l.append([q[0], q[2], q[1] * (q[3] / q[4]) * 1.4, todo])
	l.append_array(historia.luces()); l.append_array(W.alumbran(tomero.pos)); var p := PackedVector4Array(); var c := PackedVector4Array(); var r := PackedVector4Array(); p.resize(8); c.resize(8); r.resize(8)
	for i in mini(8, l.size()): var q: Array = l[i]; p[i] = Vector4(q[0].x, q[0].y, q[0].z, q[1]); c[i] = Vector4(q[2].r, q[2].g, q[2].b, 0); r[i] = Vector4(q[3].position.x, q[3].position.y, q[3].end.x, q[3].end.y)
	W.pon("luz_p", p); W.pon("luz_c", c); W.pon("luz_r", r); W.pon("noche", historia.noche()); W.mat_memoria.set_shader_parameter("todo", 1.0); miedo = move_toward(miedo, historia.miedo(), dt * 0.6); final.set_shader_parameter("miedo", miedo)
	var s: Array = historia.sombras(); W.pon("cuerpos", PackedVector4Array([Vector4(tomero.pos.x, tomero.pos.y, 0.21, 1.6)] + s.slice(0, 2) + [Vector4.ZERO, Vector4.ZERO].slice(mini(2, s.size()))))
## Con qué clase se hace cada cosa: iso_sigilo/ pone las suyas.
func _crea(que: String) -> Node:
	return {"historia": Iso5Historia, "tomero": Iso5Tomero, "controles": Iso5Controles, "hud": Iso5Hud, "perro": Iso5Perro, "poseido": Iso5Poseido}[que].new()
func _ready() -> void:
	dialogos = JSON.parse_string(FileAccess.get_file_as_string("res://iso_cap5/datos/dialogos.json")); dialogos.tuPromesa = JSON.parse_string(FileAccess.get_file_as_string("res://datos/dialogos-tunuyan.json")).tuPromesa; Iso5Cuerpo._mat = null
	vp = SubViewport.new(); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_DISABLED; vp.positional_shadow_atlas_size = 0; add_child(vp)
	cam = Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.near = 1.0; cam.far = 90.0; cam.rotation_degrees = Vector3(Iso5Ajustes.ANGULO, Iso5Ajustes.GIRO, 0); vp.add_child(cam)
	var a := Environment.new(); a.background_mode = Environment.BG_COLOR; a.background_color = Color("2a2620"); a.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; a.tonemap_mode = Environment.TONE_MAPPER_LINEAR; cam.environment = a
	historias.calle = _crea("historia"); _arma_calle("calle"); ciudad = calles.calle.mundo; mundo = ciudad; final = calles.calle.final; lluvia = Iso5Lluvia.new(); vp.add_child(lluvia)
	chispas = Iso5Chispas.new(); chispas.mundo = mundo; vp.add_child(chispas); _fogon = OmniLight3D.new(); _fogon.light_color = Color("ffc878"); _fogon.omni_range = 6.5; _fogon.light_energy = 0.0; vp.add_child(_fogon)
	son = Iso5Sonidos.new(); add_child(son)
	var c := CanvasLayer.new(); add_child(c); _rect = ColorRect.new(); _rect.set_anchors_preset(Control.PRESET_FULL_RECT); _rect.mouse_filter = Control.MOUSE_FILTER_IGNORE; _rect.material = final; c.add_child(_rect)
	tomero = _crea("tomero"); tomero.j = self; vp.add_child(tomero); tomero.carga("tomero", Iso5Tomero.REPITEN); tomero.arma = tomero.mallas.filter(func(m): return String(m.name).begins_with("escopeta"))[0]; tomero.fal = tomero.mallas.filter(func(m): return String(m.name).begins_with("fal"))[0]
	controles = _crea("controles"); controles.j = self; c.add_child(controles); hud = _crea("hud"); hud.j = self; c.add_child(hud)
	perro = _crea("perro"); vp.add_child(perro); perro.pone(self); add_child(historias.calle); historias.calle.arma(self); for m in tomero.mallas: m.set_instance_shader_parameter("propio", 1.0)
	var g := ConfigFile.new(); if g.load(GUSTOS) == OK: vista = clampi(int(g.get_value("camara", "vista", 0)), 0, 2)
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; Input.emulate_touch_from_mouse = false; Input.emulate_mouse_from_touch = false # el resto del juego va estirado; esta dibuja a la medida de la pantalla (scripts/juego.gd lo deja como estaba)
	if adentro: titulo = 0.0; _entra()
	else: _cama_hay = FileAccess.file_exists(CAMA); empieza_en(0)
	ciudad._siembra(tomero.pos, 60); _mide_pantalla(); (func(): listo.emit()).call_deferred()

# ---------- lo que va y viene con el resto del juego ----------
func _entra() -> void:
	son.con_musica(trae.get("musica", true)); var s: Dictionary = trae.get("sigue", {})
	if s.has("guarda"): _sigue_de(str_to_var(s.guarda))
	else: # el principio del capítulo, o el lugar que le toca a una partida guardada de costado
		var k := int(s.get("desde", 30)); _pasa_a(PARTES[k / 10]); _guarda = historia.desde(k % 10); _guarda.parte = parte; _guarda.hechos.merge(s.get("hechos", {}), true); for q in ["va", "cartuchos", "balas"]: if s.has(q): _guarda[q] = int(s[q]) if q == "va" else maxi(_guarda[q], int(s[q]))
		for q in s.get("sin", []): _guarda.hechos.erase(q)
		if s.has("lugar"): _guarda.pos = mundo.saca(mundo.lugar2(s.lugar) + Vector2(-1.6, 0.6), 0.35)
		_empieza()
	guardo.emit(estado())
func lleva() -> Dictionary: var H := _hechos; return {"vida": tomero.vida, "escopeta": true, "mochila": true, "cartuchos": tomero.cartuchos + tomero.cargada, "fal": not (parte == "gambarte" and historia.va < 9), "con_fal": tomero.con_fal, "balas_fal": tomero.balas, "recortada": false, "perro": H.has("perro"), "nombre_perro": str(H.get("nombre", "")), "confianza": float(H.get("confianza", 0.2)), "clara": parte == "garibaldi" or historia.va >= 30}
## Lo que hace falta para seguir desde el último lugar seguro, en algo que se pueda escribir en JSON.
func estado() -> Dictionary: return {"capitulo": 5, "donde": {"calle": "LA CALLE", "hospital": "HOSPITAL", "garibaldi": "GARIBALDI", "gambarte": "CAMPAMENTO", "costanera": "LA CAMIONETA"}[_guarda.parte], "guarda": var_to_str(_guarda)}
func pausar() -> void: if titulo <= 0.0 and _muerto <= 0.0 and acaba <= 0.0 and not hud.hablando(): _pausa(true)
func _pausa(si: bool) -> void: pausado = si; controles.nada(); AudioServer.set_bus_mute(0, si)

func _empieza() -> void:
	_pasa_a(_guarda.parte); _destellos.clear()
	for z in poseidos: z.queue_free()
	poseidos.clear(); _tiempos.clear(); _callar.clear(); hud._dice = []; hud._cartel_t = 0.0; hud._ayuda_t = 0.0; hud.foto_que = Callable(); hud.jefe = -1.0; hud.nombra = Callable(); hud.elige = []; _fundiendo = false; apuntando = false; acaba = 0.0; lejos = false; _hechos = _guarda.hechos.duplicate(true); _muertos = _guarda.muertos.duplicate()
	tomero.pos = _guarda.pos; tomero.position = Vector3(tomero.pos.x, mundo.piso(tomero.pos.x, tomero.pos.y), tomero.pos.y); tomero.vida = Iso5Ajustes.VIDAS; tomero.cargada = 2; tomero.cartuchos = maxi(_guarda.cartuchos, 10); tomero.balas = maxi(_guarda.balas, 12); tomero.con_fal = false; tomero.estado = "libre"; tomero.torcido = 0.0; tomero._agarra = null; tomero._rafaga = 0; tomero.ahora = ""; rumbo = Vector2.RIGHT; tomero.mira = rumbo
	_muerto = 0.0; _negro = 1.0; historia.acomoda(_guarda.va); foco = tomero.position + Vector3(0, 0.8, 0); _mide_pantalla()
func guarda(va: int) -> void: _guarda = {"parte": parte, "pos": tomero.pos, "va": va, "hechos": _hechos.duplicate(true), "muertos": _muertos.duplicate(), "cartuchos": tomero.cartuchos, "balas": tomero.balas}; _por_guardar = true
func nuevo(tipo: String, p: Vector2, grupo: String, cual: Variant = null) -> Iso5Poseido:
	var z: Iso5Poseido = _crea("poseido"); vp.add_child(z); z.pone(self, tipo, mundo.saca(p, 0.32), grupo); poseidos.append(z); if cual != null: z.set_meta("cual", cual)
	return z

var _medida := Vector2.ZERO
func _mide_pantalla() -> void:
	var s := Vector2(get_tree().root.size); var dedos := controles.dedos; _medida = s; _base = maxf(1.0, roundf(s.y / (Iso5Ajustes.ALTO_DENTRO if parte == "hospital" else Iso5Ajustes.ALTO_CELU if dedos else Iso5Ajustes.ALTO))); var n := mini(int(_paso_zoom), 1); escala = lerpf(_escala_de(n), _escala_de(n + 1), smoothstep(0.0, 1.0, _paso_zoom - n)); if lejos: escala = maxf(1.0, floorf(_base / 2.0))
	var ancha: bool = historia.ancha() and titulo <= 0.0; if ancha: escala = maxf(1.0, roundf(_base / 1.6))
	cam.far = 190.0 if lejos else 90.0; for o in ciudad.lejanos: o.visible = lejos
	ciudad.sol.directional_shadow_max_distance = 170.0 if lejos else 105.0 if ancha else 78.0
	var t := Vector2i((s / (escala if lejos or ancha else _escala_de(int(_paso_zoom)))).ceil()) + Vector2i(4, 4); t += t % 2 # mientras se acerca se dibuja lo de más lejos, y recién al llegar se achica
	if vp.size != t: vp.size = t
	if parte == "hospital":
		var l := Vector2i(Vector2(t) * minf(_fina, escala)); if vl.size != l: vl.size = l
		var a := Vector2i(Vector2(t) * 0.5); if va.size != a: va.size = a
		cam_luz.size = t.y / Iso5Ajustes.PPM; mat_aire.set_shader_parameter("tam", Vector2(t)); mat_aire.set_shader_parameter("metros", Vector2(t) / Iso5Ajustes.PPM)
	cam.size = t.y / Iso5Ajustes.PPM; hud.e = maxf(1.0, roundf(s.y / (290.0 if dedos else 330.0))); final.set_shader_parameter("pantalla", s); final.set_shader_parameter("tam", Vector2(t)); final.set_shader_parameter("escala", escala)

## La lupa. Quieta, la escala es siempre un número entero: el dibujo no se deforma, solo se ven menos cosas y más grandes.
var vista := 0 ## la que eligió: 0 la de siempre, 1 cerca, 2 más cerca
var _paso_zoom := 0.0 ## por dónde va la cámara, de 0 a 2
var _apunto := 0.0 ## cuánto falta para volver a cerrar después de apuntar
var _base := 2.0
var _ralo := -1
const GUSTOS := "user://iso.cfg"
func _escala_de(n: int) -> float: return maxf(_base + n, roundf(_base * Iso5Ajustes.VISTAS[n]))
func acerca(n: int) -> void:
	n = clampi(n, 0, 2); if n == vista: return
	vista = n; son.toca("elige", 0.25); var c := ConfigFile.new(); c.set_value("camara", "vista", vista); c.save(GUSTOS)
func _zoom(dt: float) -> void:
	_apunto -= dt; if tomero.apunta: _apunto = 0.9 # de lo más cerca, para apuntar se abre un paso
	var meta := 2 if historia.de_cerca and historia.mira_a != null else 0 if historia.mira_a != null or titulo > 0.0 or acaba > 0.0 else mini(vista, 1) if _apunto > 0.0 else vista
	var va := move_toward(_paso_zoom, meta, dt / Iso5Ajustes.ACERCA); if va != _paso_zoom: _paso_zoom = va; _mide_pantalla()

# ---------- de la pantalla al suelo ----------
func en_pantalla(p: Vector3) -> Vector2: var d := p - foco; return get_tree().root.size / 2.0 + Vector2(d.dot(cam.basis.x), -d.dot(cam.basis.y)) * Iso5Ajustes.PPM * escala
## Una dirección de la pantalla, en el suelo: arriba es para el fondo, y las diagonales van adonde se ven.
func al_suelo(d: Vector2) -> Vector2:
	var x := Vector2(cam.basis.x.x, cam.basis.x.z); var f := Vector2(-cam.basis.z.x, -cam.basis.z.z).normalized(); return (x * d.x + f * (-d.y / sin(deg_to_rad(-Iso5Ajustes.ANGULO)))).normalized() * d.length()

# ---------- lo que pasa ----------
func despues(s: float, que: Callable) -> void: _tiempos.append([s, que])
## Un salto de la cámara a donde tiene que mirar, sin deslizarse: en el momento del choque.
func mira_golpe() -> void: if historia.mira_a != null: foco = foco.lerp(historia.mira_a, 0.7)
func sacude(f: float) -> void: _tiembla = maxf(_tiembla, f)
func duele() -> void: _dolor = 0.55; sacude(2.0)
## La línea de una bala.
func traza(a: Vector3, b: Vector3) -> void: var n := int(a.distance_to(b) / 1.1); for i in range(1, n): chispas.salta(a.lerp(b, float(i) / n), 1, Color("ffe9b0"), 0.05, Vector3.UP, 0.05, 1.2, 0.0)
func amigos() -> Array: return historia.amigos.filter(func(q): return q.sigue)
## A quién va cada uno: al que tenga más cerca, con ventaja para Tomero.
func presa(z: Iso5Poseido) -> Node3D:
	var m: Node3D = tomero; var d := z.pos.distance_to(tomero.pos) - 2.5
	if not z.estado in ["quieto", "duda"]: for q in amigos(): var l: float = z.pos.distance_to(q.pos); if l < d: d = l; m = q
	return m
func fogonazo(p: Vector3) -> void: _fogon.position = p; _fogon_t = 0.09; destello(p, Color(2.6, 1.9, 1.0), 7.5, 0.09)
func ruido(p: Vector2, r: float, dt: float) -> void:
	for z in poseidos: z.oye(p, r, dt)
func perdio() -> void: _muerto = 0.01; _hechos.perdio = true
func murio(z: Iso5Poseido) -> void: if z.has_meta("cual"): _muertos[z.get_meta("cual")] = true
func dice(k: String, una := true) -> void: if not (una and _hechos.has(k)): _hechos[k] = true; hud.decir(dialogos[k].map(func(q): return {"who": q.who, "text": String(q.text).replace("{perro}", str(_hechos.get("nombre", "Perro")))}))

## Un toque o una tecla cualquiera: pasa el título, el diálogo o el final. Devuelve si se usó.
func toco(donde := Vector2(-1, -1)) -> bool:
	if pausado: _pausa(false); return true
	if historia.en_cine() and historia.en_cine().tapa(): historia.en_cine().toca(); return true
	if titulo > 0.0:
		if _arranco or _negro > 0.6: return true
		var o := opciones(); if donde.x >= 0.0: elegido = -1; for i in o.size(): if o[i].grow(3).has_point(donde): elegido = i
		if elegido < 0: elegido = 0; return true
		_arranco = true; son.toca("elige", 0.6); return true
	if acaba > 0.0 and not adentro: if acaba > 0.98: titulo = 1.0; _arranco = false; elegido = 0; empieza_en(0); son.musica("", 0.0)
	if acaba > 0.0 or titulo > 0.0: return true
	if hud.foto_que.is_valid(): hud.guarda_foto(); return true
	if hud.nombra.is_valid(): hud.toca_nombre(donde); return true
	if hud.elige: hud.toca_eleccion(donde); return true
	if historia.saltea(): return true
	if donde.x >= 0.0 and hud.caja_arma().has_point(donde): boton("cambia"); return true
	if hud.hablando() and (donde.x < 0.0 or Rect2(hud.size * Vector2(0.28, 0.55), hud.size * Vector2(0.44, 0.4)).has_point(donde)): hud.sigue(); return true
	return false

func _accion() -> Array:
	var m := []; var d := 1e9
	for l in historia.lugares(): var e := Vector2(l[0].x, l[0].z).distance_to(tomero.pos); if e < l[1] and e < d: d = e; m = l
	return m
func accion_texto() -> String: var a := _accion(); return a[2] if a and tomero.estado == "libre" else ""
func accion_donde() -> Vector3: var a := _accion(); return a[0] if a else Vector3.ZERO

func boton(b: String) -> void:
	if b == "lupa": acerca((vista + 1) % 3); return
	if titulo <= 0.0 and not _fundiendo and historia.maneja():
		if b in ["tira", "golpe", "accion", "salta"]: historia.tira()
		return
	if titulo > 0.0 or _muerto > 0.0 or _fundiendo or historia.quieta(): return
	if b == "perro": perro.manda(); return
	if tomero.estado == "agarrado": tomero.forcejea(); return
	if historia.segura() and not b in ["accion", "mudo"]: return
	match b:
		"tira":
			if tomero.apunta: tomero.dispara()
			else: _tira_rapido()
		"golpe": tomero.golpea()
		"salta": tomero.empuja()
		"agacha": tomero.agachado = not tomero.agachado
		"cambia": tomero.cambia()
		"accion": var a := _accion(); if a: a[3].call()
		"mudo": AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))
## TIRAR sin haber apuntado: al que tenga más cerca de adonde mira, con la mira abierta.
func _tira_rapido() -> void:
	var m: Iso5Poseido = null; var d := tomero.alcance() * 0.8
	for z in poseidos:
		if not z.vivo() or z.caido(): continue
		var l := z.pos.distance_to(tomero.pos); if l < d and absf(angle_difference(tomero.mira.angle(), (z.pos - tomero.pos).angle())) < 0.9 and mundo.corta(tomero.pos, z.pos) > 0.98: d = l; m = z
	if m: tomero.mira = (m.pos - tomero.pos).normalized()
	tomero.abre = tomero._bien() * 1.7; tomero.dispara()
## Hacia dónde queda la mira al empezar a apuntar: al más cercano que se vea, o para donde estaba mirando.
func primera_mira() -> Vector2:
	var d := tomero.mira; var z := _cercano(10.0); if z and mundo.corta(tomero.pos, z.pos) > 0.98: d = (z.pos - tomero.pos).normalized()
	return Vector2(Vector3(d.x, 0, d.y).dot(cam.basis.x), -Vector3(d.x, 0, d.y).dot(cam.basis.y)).normalized()
func _cercano(r: float) -> Iso5Poseido:
	var m: Iso5Poseido = null; for z in poseidos: if z.vivo() and z.pos.distance_to(tomero.pos) < r: r = z.pos.distance_to(tomero.pos); m = z
	return m

func _process(dt: float) -> void:
	if pausado: hud.queue_redraw(); return
	if historia.en_cine() and historia.en_cine().tapa(): return
	if adentro and _por_guardar and _muerto <= 0.0: _por_guardar = false; guardo.emit(estado())
	if adentro and acaba >= 1.0 and not _aviso: _aviso = true; termino.emit(lleva())
	dt = minf(dt, 0.05); _calidad(dt); if Vector2(get_tree().root.size) != _medida: _mide_pantalla()
	for q in _tiempos.duplicate(): q[0] -= dt; if q[0] <= 0.0: _tiempos.erase(q); if q[1].is_valid(): q[1].call()
	if titulo > 0.0:
		_negro = move_toward(_negro, 0.0, dt * 0.8)
		if _arranco: titulo -= dt * 1.4; if titulo <= 0.0: _de_la_cama() if menu()[elegido][1] < 0 else empieza_en(menu()[elegido][1])
	elif _muerto > 0.0:
		_muerto += dt; _negro = clampf((_muerto - 2.0) / 1.2, 0, 1); if _muerto > 3.6: _empieza()
	elif _fundiendo:
		_negro = move_toward(_negro, 1.0, dt * 1.3); if _negro >= 1.0 and not hud.hablando(): _fundiendo = false; _fundido.call(); _mide_pantalla(); foco = (historia.mira_a if historia.mira_a != null else Vector3(tomero.pos.x, 0.8, tomero.pos.y))
	else: _negro = move_toward(_negro, 0.0, dt * 1.2)
	if not hud.hablando() and not _callar.is_empty(): var c: Array = _callar; _callar = []; for q in c: q.call()
	controles.lee(dt); var libre := titulo <= 0.0 and _muerto <= 0.0 and acaba <= 0.0 and not _fundiendo and not historia.quieta(); var q := al_suelo(controles.mueve) if libre else Vector2.ZERO; var al := _apunta() if libre and not historia.segura() and controles.apunta != Vector2.ZERO else Vector2.ZERO
	if historia.guia != null: q = (mundo.camino(tomero.pos, historia.guia, tomero) - tomero.pos).limit_length(1.0)
	if tomero.v.length() > 0.8: rumbo = rumbo.slerp(tomero.v.normalized(), minf(1.0, dt * 1.6)) if rumbo.dot(tomero.v.normalized()) > -0.95 else tomero.v.normalized()
	tomero.mueve(q, controles.corre and not tomero.agachado and not tomero.carga_ and historia.guia == null, al, dt); tomero.avanza(dt); if titulo <= 0.0: perro.avanza(dt)
	for o in historia.amigos: o.avanza(dt)
	if not historia._quieta: for z in poseidos: z.avanza(dt)
	if lejos and not historia.pasea: _ralo = (_ralo + 1) % 3; vp.render_target_update_mode = SubViewport.UPDATE_ONCE if _ralo == 0 else SubViewport.UPDATE_DISABLED # la cámara está quieta: de lejos se dibuja uno de cada tres, que es lo que pesa
	elif _ralo >= 0: _ralo = -1; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	if titulo <= 0.0: historia.avanza(dt)
	if parte != "hospital": _pisan(); _viento(dt)
	mundo.avanza(dt, Vector2(foco.x, foco.z) if parte != "hospital" else tomero.pos); lluvia.avanza(dt, foco, historia.llueve()); chispas.avanza(dt); _historia(dt); _zoom(dt); _camara(dt, al); hud.avanza(dt); son.oye = tomero.pos

## Lo que levanta la ráfaga donde se está mirando: briznas y hojitas.
var _vuela_t := 0.0
func _viento(dt: float) -> void:
	_vuela_t -= dt; if _vuela_t > 0.0: return
	_vuela_t = 0.05; var p := Vector2(foco.x, foco.z) + Vector2(randf_range(-17, 17), randf_range(-15, 15)); var f := mundo.racha(p); if randf() > f * 0.45 or mundo.adentro(p.x, p.y) > 0: return
	var v := Iso5Mundo.VIENTO * randf_range(4.0, 7.0); chispas.vuela(Vector3(p.x, mundo.alto(p.x, p.y) + randf_range(0.5, 2.8), p.y), Vector3(v.x, randf_range(-0.2, 0.4), v.y), [Color("8a7c50"), Color("6a6a40"), Color("b8b4a8"), Color("8c7040")].pick_random())
var _pisaron := {} ## dónde dejó cada uno la última huella
## Los que se mueven aplastan el pasto, y el que va rápido por el pasto alto levanta briznas.
func _pisan() -> void:
	var l: Array = [[tomero, 0.45, tomero.v.length()], [perro, 0.3, perro.v]]
	for z in poseidos: if z.vivo() and z.pos.distance_to(tomero.pos) < 24.0: l.append([z, 0.4, 1.0])
	for q in l:
		var p: Vector2 = q[0].pos; var u: Vector2 = _pisaron.get(q[0], Vector2(999, 999)); var d := p - u; if d.length() < 0.2: continue
		_pisaron[q[0]] = p; if u.x > 900.0 or d.length() > 3.0: continue
		mundo.pisa(p, q[1], d); var alto := mundo.pasto_alto(p)
		if alto > 0.4 and q[2] > 2.0 and randf() < 0.55: chispas.salta(Vector3(p.x, mundo.alto(p.x, p.y) + 0.5, p.y), 2 if q[2] < 5.0 else 4, [Color("b8a45c"), Color("8a8440"), Color("d0bc70")].pick_random(), 1.5 + q[2] * 0.15, Vector3(-d.normalized().x * 0.5, 0.9, -d.normalized().y * 0.5), 0.9, 1.3, 4.0)

func _apunta() -> Vector2:
	var a := al_suelo(controles.apunta).normalized(); mira_lejos = 6.0
	if not controles.dedos and not controles.palanca and not apuntando: # el mouse: al punto del suelo, a la altura del pecho
		var m := (controles.raton - get_tree().root.size / 2.0) / (Iso5Ajustes.PPM * escala); var p := foco + cam.basis.x * m.x - cam.basis.y * m.y; var h := tomero.position.y + 1.1; p += -cam.basis.z * ((p.y - h) / cam.basis.z.y); var d := Vector2(p.x, p.z) - tomero.pos; mira_lejos = clampf(d.length(), 1.2, tomero.alcance()); return d.normalized() if d.length() > 0.2 else a
	var mejor := 0.3; var s := a # con el dedo o la palanca, se arrima al que tiene más cerca de la mira
	for z in poseidos: if z.vivo() and not z.caido(): var d := z.pos - tomero.pos; var f := absf(angle_difference(a.angle(), d.angle())); if d.length() < tomero.alcance() and f < mejor: mejor = f; s = d.normalized(); mira_lejos = d.length()
	return s

func _historia(dt: float) -> void:
	if acaba > 0.0: acaba = minf(1.0, acaba + dt * 0.4)
	if parte == "hospital" or mundo.techo() == "": _techo[0] = 0.0; return
	_techo[0] = move_toward(_techo[0], 1.0 if mundo.adentro(tomero.pos.x, tomero.pos.y) == 1 else 0.0, dt * 3.5); for m: ShaderMaterial in mundo.materiales(Iso5Mundo.TECHOS[mundo.techo()]): m.set_shader_parameter("saca", _techo[0]) # el techo se abre cuando uno entra

## Mientras una escena lleva la cámara: con perspectiva, para mostrar el lugar entero.
func _camara_de_siempre() -> void: cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.rotation_degrees = Vector3(Iso5Ajustes.ANGULO, Iso5Ajustes.GIRO, 0); cam.near = 1.0; final.set_shader_parameter("borde", 1.0); _mide_pantalla()
func _camara_suelta(q: Transform3D) -> void:
	if cam.projection == Camera3D.PROJECTION_ORTHOGONAL: cam.projection = Camera3D.PROJECTION_PERSPECTIVE; cam.fov = rad_to_deg(2.0 * atan(0.35)); cam.near = 0.5; cam.far = 260.0; ciudad.sol.directional_shadow_max_distance = 150.0
	cam.transform = q; foco = q.origin; final.set_shader_parameter("corre", Vector2.ZERO); final.set_shader_parameter("negro", _negro); final.set_shader_parameter("rayos", 0.0); final.set_shader_parameter("bruma", 0.0); final.set_shader_parameter("borde", 0.35); var nada := PackedVector4Array(); nada.resize(Iso5Mundo.FAROS); final.set_shader_parameter("faros", nada)
	for m: ShaderMaterial in mundo.recortan + [mundo.mat_hojas]: m.set_shader_parameter("jugador", Vector3(0, -200, 0))
func _camara(dt: float, al: Vector2) -> void:
	var suelta: Variant = historia.vuelo(); if suelta != null: _camara_suelta(suelta); return
	if cam.projection != Camera3D.PROJECTION_ORTHOGONAL: _camara_de_siempre(); ciudad.hora(ciudad.tarde)
	var mas := Vector2.ZERO
	if al != Vector2.ZERO: mas = mas * 0.5 + al * minf(4.2 if tomero.con_fal else lerpf(2.6, 4.2, minf(1.0, _paso_zoom)), mira_lejos * lerpf(0.4, 0.55, minf(1.0, _paso_zoom)))
	var en := Vector2(Vector3(mas.x, 0, mas.y).dot(cam.basis.x), Vector3(mas.x, 0, mas.y).dot(cam.basis.y)) * Iso5Ajustes.PPM * escala / (_medida * Vector2(0.36, 0.37)); if en.length() > 1.0: mas /= en.length() # sin que Tomero se salga de la pantalla
	var a := Vector3(tomero.pos.x + mas.x, mundo.alto(tomero.pos.x, tomero.pos.y) + 0.8, tomero.pos.y + mas.y); if historia.mira_a != null and titulo <= 0.0: a = historia.mira_a
	foco = foco.lerp(a, 1.0 - exp(-dt * (9.0 if historia.mira_a != null else 4.5))); _tiembla = move_toward(_tiembla, 0.0, dt * 14.0)
	var ve := foco + (cam.basis.x * randf_range(-1, 1) + cam.basis.y * randf_range(-1, 1)) * _tiembla / Iso5Ajustes.PPM; var x := ve.dot(cam.basis.x) * Iso5Ajustes.PPM; var y := ve.dot(cam.basis.y) * Iso5Ajustes.PPM; var fx := floorf(x); var fy := floorf(y)
	cam.position = ve - cam.basis.x * ((x - fx) / Iso5Ajustes.PPM) - cam.basis.y * ((y - fy) / Iso5Ajustes.PPM) + cam.basis.z * (90.0 if lejos else 42.0)
	final.set_shader_parameter("corre", Vector2(x - fx, -(y - fy))); final.set_shader_parameter("centro", ve); _dolor = move_toward(_dolor, 0.12 if tomero.vida <= 2 and tomero.vida > 0 else 0.0, dt * 0.8); final.set_shader_parameter("dolor", _dolor); final.set_shader_parameter("negro", _negro); final.set_shader_parameter("adentro", _techo[0]); mundo.faros(en_pantalla)
	if parte == "hospital": cam_luz.position = cam.position; mat_aire.set_shader_parameter("centro", ve - cam.basis.x * ((x - fx) / Iso5Ajustes.PPM) - cam.basis.y * ((y - fy) / Iso5Ajustes.PPM)); _luz(dt); return
	_fogon_t -= dt; _fogon.light_energy = 3.0 if _fogon_t > 0.0 else 0.0
	var pe := tomero.position + Vector3(0, 1.0, 0)
	for m: ShaderMaterial in mundo.recortan + [mundo.mat_hojas]: m.set_shader_parameter("jugador", pe if not lejos else Vector3(0, -200, 0))
	var pasa := PackedVector4Array(); pasa.resize(10); pasa[0] = Vector4(tomero.pos.x, tomero.pos.y, 0.75, 1.0); pasa[1] = Vector4(perro.pos.x, perro.pos.y, 0.6, 1.0); var i := 2
	for z in poseidos: if i < 10 and z.pos.distance_to(tomero.pos) < 13.0: pasa[i] = Vector4(z.pos.x, z.pos.y, 1.0 if not z.parado() else 0.65, 0.9); i += 1
	mundo.mat_mata.set_shader_parameter("pasa", pasa)

## Si el aparato no llega, primero se simplifica el aire y después las sombras.
func _calidad(dt: float) -> void:
	if lejos: _mide = 0.0; _cuadros = 0; return
	_mide += dt; _cuadros += 1; if _mide < 3.0: return
	var fps := _cuadros / _mide; _mide = 0.0; _cuadros = 0; if titulo > 0.0: return
	if parte == "hospital":
		if fps < 40.0: _lento += 1.0; _fina = 1.3 if _lento < 4.0 else 1.0; _mide_pantalla(); mat_aire.set_shader_parameter("pasos", 12 if _lento < 3.0 else 8)
		return
	if fps < 38.0: _lento += 1.0; if _lento == 1.0: final.set_shader_parameter("pasos", 3) 
	if fps < 30.0 and _lento >= 3.0: for l in mundo.get_children(): if l is DirectionalLight3D: l.directional_shadow_max_distance = 78.0; get_tree().root.get_viewport().positional_shadow_atlas_size = 0; RenderingServer.directional_shadow_atlas_set_size(1024, true)
