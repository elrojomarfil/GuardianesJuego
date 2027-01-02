extends Node
## El Cap. 6, "Mateo 27:52-53", en vista isométrica, de España 1224 a la salida de la basílica (el Cap. 7 sigue de costado). Lo abre scripts/juego.gd (con `adentro`), que le da con qué llega Josefa y recibe con qué se va; sola (iso_cap6/juego.tscn) tiene un menú para probar cada parte. Arma el lugar, mueve la cámara de a píxeles enteros, reparte los pedidos del jugador y lleva la historia.

signal guardo(estado: Dictionary) ## llegó a algo: es el momento de guardar la partida
signal paso(capitulo: int) ## terminó ese capítulo y el que sigue empieza acá mismo, sin corte
signal termino(lleva: Dictionary) ## terminó: con qué se va
signal listo ## ya está todo armado y se puede ver

var adentro := false ## la abrió el juego: sin menú, y al terminar avisa
var trae := {} ## capitulo, musica, lo de la partida, y "sigue": lo de guardo, para seguir desde ahí
var pausado := false
var _por_guardar := false
var _aviso := false
var con_rubia := true ## la vecina del 2º: está si Josefa la salvó en el Cap. 4
var mundo: Iso6Mundo
var josefa: Iso6Josefa
var rumbo := Vector2.RIGHT ## para dónde viene yendo
var lejos := false ## la cámara de lejos, para mostrar la iglesia
var poseidos: Array[Iso6Poseido] = []
var chispas: Iso6Chispas
var son: Iso6Sonidos
var hud: Iso6Hud
var controles: Iso6Controles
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
var parte := "" ## dónde está: una calle o la basílica
var ciudad: Iso6Mundo ## la calle en la que está, o la última
var calles := {} ## cada calle: su mundo y su dibujo final
var lluvia: Iso6Lluvia
var igl: Iso6Adentro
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
const DESDE := [["DESDE EL PRINCIPIO", 0], ["LA PLAZA SAN MARTÍN", 12], ["DE LA PLAZA A LA IGLESIA", 11], ["LA BASÍLICA", 20], ["LAS TRES PREGUNTAS", 21], ["LA PUERTA", 22], ["LA HORDA", 23], ["LA CAMPANA", 24], ["LA SALIDA", 13]]
const PARTES := ["espana", "espana", "basilica"] ## las decenas de cada punto de partida
var elegido := 0
var historia: Iso6Historia
var _callar: Array = []
var _fundido := Callable()
var _fundiendo := false
var _muertos := {}
## Se va a negro, hace eso y vuelve.
func funde(que: Callable) -> void: _fundido = que; _fundiendo = true
## Cuando terminen de hablar.
func al_callar(que: Callable) -> void: _callar.append(que)
func fin() -> void: acaba = 0.01
func opciones() -> Array: var s := Vector2(get_tree().root.size); var e: float = hud.e; var n := 5; return range(DESDE.size()).map(func(i): return Rect2(s.x / 2 + (-152 if i < n else 4) * e, s.y * 0.5 + (i % n) * 19 * e, 148 * e, 17 * e))
func empieza_en(cual: int) -> void: _pasa_a(PARTES[cual / 10]); _guarda = historia.desde(cual % 20); _guarda.parte = parte; _empieza()
## Sigue en otro lugar, con lo que tiene encima.
func a_otra_parte(cual: int) -> void:
	var l := _lleva(); var h := _hechos.duplicate(true); _pasa_a(PARTES[cual / 10]); _guarda = historia.desde(cual % 20); _guarda.parte = parte; h.merge(_guarda.hechos); _guarda.hechos = h; _guarda.lleva = l; _empieza(); _por_guardar = true
const COSAS := ["vida", "pistola", "con_revolver", "cargada", "balas", "tambor", "balas38", "botiquin"]
func _lleva() -> Dictionary:
	var l := {}; for k in COSAS: l[k] = josefa.get(k)
	return l
## Cambia de lugar: la calle o la basílica por dentro, cada uno con su dibujo, su luz y su historia.
func _pasa_a(cual: String) -> void:
	if parte == cual: return
	if historia: historia.sale()
	parte = cual; var dentro := cual == "basilica"; if dentro and igl == null: _arma_iglesia()
	if not dentro and not calles.has(cual): _arma_calle(cual)
	if not dentro: ciudad = calles[cual].mundo
	for q in calles: calles[q].mundo.visible = q == cual
	mundo = igl if dentro else ciudad; if igl: igl.prende(dentro)
	Iso6Cuerpo._mat.shader = load(Iso6Adentro.SH % "cuerpo" if dentro else "res://iso_cap6/shaders/cuerpo.gdshader"); chispas.mundo = mundo; chispas.material_override = igl.get_meta("chispa") if dentro else null
	final = final_dentro if dentro else calles[cual].final; _rect.material = final; cam.environment.background_color = Color.BLACK if dentro else Color("2a2620"); cam.cull_mask = 1 if dentro else 0xFFFFF; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; _ralo = -1
	if vl: for v in [vl, va]: v.render_target_update_mode = SubViewport.UPDATE_ALWAYS if dentro else SubViewport.UPDATE_DISABLED
	historia = historias[cual]; historia.entra()
## Una calle: el mapa, el modelo y los dibujos con ese nombre, y su historia.
func _arma_calle(cual: String) -> void:
	var f := ShaderMaterial.new(); f.shader = load("res://iso_cap6/shaders/final.gdshader"); var m := Iso6Mundo.new(); m.suf = "-" + cual; m.ambiente = cam.environment; m.final = f; vp.add_child(m); m.arma(cam.basis); calles[cual] = {"mundo": m, "final": f}
	var t := vp.get_texture(); var q := {"chico": t, "chicos": t, "sol": load("res://iso_cap6/arte/sol%s.png" % m.suf), "der": cam.basis.x, "arr": cam.basis.y, "mira": -cam.basis.z, "asol": Iso6Ajustes.ASOL.normalized(), "ppm": Iso6Ajustes.PPM}; for k in q: f.set_shader_parameter(k, q[k])
	if historias.has(cual): return
	mundo = m; historias[cual] = Iso6HistoriaEspana.new(); add_child(historias[cual]); historias[cual].arma(self)
func _arma_iglesia() -> void:
	igl = Iso6Adentro.new(); igl.ambiente = cam.environment; vp.add_child(igl); igl.arma(cam.basis); igl.todos.append(Iso6Cuerpo._mat); igl.set_meta("chispa", igl.material("chispa")); mat_aire = igl.material("aire")
	vl = SubViewport.new(); va = SubViewport.new(); va.disable_3d = true; for v in [vl, va]: v.msaa_3d = Viewport.MSAA_DISABLED; v.positional_shadow_atlas_size = 0; add_child(v)
	vl.world_3d = vp.find_world_3d(); cam_luz = Camera3D.new(); cam_luz.projection = Camera3D.PROJECTION_ORTHOGONAL; cam_luz.near = 1.0; cam_luz.far = 80.0; cam_luz.rotation_degrees = cam.rotation_degrees; cam_luz.cull_mask = 2; var a := Environment.new(); a.background_mode = Environment.BG_COLOR; a.background_color = Color.BLACK; cam_luz.environment = a; vl.add_child(cam_luz)
	var r := ColorRect.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.material = mat_aire; va.add_child(r); final_dentro = ShaderMaterial.new(); final_dentro.shader = load(Iso6Adentro.SH % "final")
	for m in [final_dentro, mat_aire]: m.set_shader_parameter("chico", vp.get_texture()); m.set_shader_parameter("clara", vl.get_texture())
	final_dentro.set_shader_parameter("aire", va.get_texture()); mat_aire.set_shader_parameter("der", cam.basis.x); mat_aire.set_shader_parameter("arr", cam.basis.y); mat_aire.set_shader_parameter("mira", -cam.basis.z); mat_aire.set_shader_parameter("pasos", 12); igl.reparte(); mundo = igl; historias.basilica = Iso6HistoriaBasilica.new(); add_child(historias.basilica); historias.basilica.arma(self)
## Un resplandor que dura un instante, adentro.
func destello(p: Vector3, c: Color, r: float, cuanto: float) -> void: if parte == "basilica": _destellos.append([p, c, r, cuanto, cuanto])
func _luz(dt: float) -> void:
	var W := igl; var l := []; var todo := Rect2(Vector2.ZERO, Iso6Adentro.TAM)
	for q in _destellos.duplicate():
		q[3] -= dt; if q[3] <= 0.0: _destellos.erase(q); continue
		l.append([q[0], q[2], q[1] * (q[3] / q[4]) * 1.4, todo])
	l.append_array(historia.luces()); l.append_array(W.alumbran(josefa.pos)); var p := PackedVector4Array(); var c := PackedVector4Array(); var r := PackedVector4Array(); p.resize(8); c.resize(8); r.resize(8)
	for i in mini(8, l.size()): var q: Array = l[i]; p[i] = Vector4(q[0].x, q[0].y, q[0].z, q[1]); c[i] = Vector4(q[2].r, q[2].g, q[2].b, 0); r[i] = Vector4(q[3].position.x, q[3].position.y, q[3].end.x, q[3].end.y)
	W.pon("luz_p", p); W.pon("luz_c", c); W.pon("luz_r", r); W.pon("noche", historia.noche()); var h: Dictionary = historia.hora(); for k in h: W.pon(k, h[k])
	W.mat_memoria.set_shader_parameter("todo", 1.0); miedo = move_toward(miedo, historia.miedo(), dt * 0.6); final.set_shader_parameter("miedo", miedo)
	var s: Array = historia.sombras(); W.pon("cuerpos", PackedVector4Array([Vector4(josefa.pos.x, josefa.pos.y, 0.21, 1.6)] + s.slice(0, 2) + [Vector4.ZERO, Vector4.ZERO].slice(mini(2, s.size()))))
func _ready() -> void:
	dialogos = JSON.parse_string(FileAccess.get_file_as_string("res://iso_cap6/datos/dialogos.json")); Iso6Cuerpo._mat = null
	vp = SubViewport.new(); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_DISABLED; vp.positional_shadow_atlas_size = 0; add_child(vp)
	cam = Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.near = 1.0; cam.far = 90.0; cam.rotation_degrees = Vector3(Iso6Ajustes.ANGULO, Iso6Ajustes.GIRO, 0); vp.add_child(cam)
	var a := Environment.new(); a.background_mode = Environment.BG_COLOR; a.background_color = Color("2a2620"); a.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; a.tonemap_mode = Environment.TONE_MAPPER_LINEAR; cam.environment = a
	lluvia = Iso6Lluvia.new(); vp.add_child(lluvia)
	chispas = Iso6Chispas.new(); chispas.mundo = mundo; vp.add_child(chispas); _fogon = OmniLight3D.new(); _fogon.light_color = Color("ffc878"); _fogon.omni_range = 6.5; _fogon.light_energy = 0.0; vp.add_child(_fogon)
	son = Iso6Sonidos.new(); add_child(son)
	var c := CanvasLayer.new(); add_child(c); _rect = ColorRect.new(); _rect.set_anchors_preset(Control.PRESET_FULL_RECT); _rect.mouse_filter = Control.MOUSE_FILTER_IGNORE; _rect.material = final; c.add_child(_rect)
	josefa = Iso6Josefa.new(); josefa.j = self; vp.add_child(josefa); josefa.arma_()
	controles = Iso6Controles.new(); controles.j = self; c.add_child(controles); hud = Iso6Hud.new(); hud.j = self; c.add_child(hud)
	_suelo = IsoSPiso.new(); vp.add_child(_suelo); _suelo.arma(self)
	_arma_calle("espana"); ciudad = calles.espana.mundo; mundo = ciudad; final = calles.espana.final; _rect.material = final; chispas.mundo = mundo
	var g := ConfigFile.new(); if g.load(GUSTOS) == OK: vista = clampi(int(g.get_value("camara", "vista", 0)), 0, 2)
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; Input.emulate_touch_from_mouse = false; Input.emulate_mouse_from_touch = false # el resto del juego va estirado; esta dibuja a la medida de la pantalla (scripts/juego.gd lo deja como estaba)
	if adentro: titulo = 0.0; _entra()
	else: empieza_en(0)
	ciudad._siembra(josefa.pos, 60); _mide_pantalla(); (func(): listo.emit()).call_deferred()

# ---------- lo que va y viene con el resto del juego ----------
func _entra() -> void:
	son.con_musica(trae.get("musica", true)); con_rubia = trae.get("rubia", true); var s: Dictionary = trae.get("sigue", {}); var g: Variant = str_to_var(s.guarda) if s.has("guarda") else null
	if g is Dictionary and g.get("parte") in PARTES and g.has_all(["pos", "va", "hechos", "muertos", "lleva"]): _pasa_a(g.parte); _guarda = g; _empieza()
	else:
		var k := int(s.get("desde", 0)); _pasa_a(PARTES[k / 10]); _guarda = historia.desde(k % 20); _guarda.parte = parte; _guarda.lleva.merge(trae.get("lleva", {}), true)
		if k == 13 or k == 24: _guarda.lleva.pistola = false; _guarda.lleva.con_revolver = true # se la dejó al fraile
		_empieza(); if k == 0: hud.capitulo("CAPÍTULO 6", ["MATEO", "27:52-53"])
	guardo.emit(estado())
func lleva() -> Dictionary: var J := josefa; return {"vida": J.vida, "linterna": true, "pistola": J.pistola, "armada": true, "espe": true, "revolver": true, "con_revolver": J.con_revolver, "balas": J.cargada + J.balas, "balas38": J.tambor + J.balas38, "botiquines": J.botiquin}
## Lo que hace falta para seguir desde el último lugar seguro, en algo que se pueda escribir en JSON.
func estado() -> Dictionary: return {"capitulo": 6, "donde": "LA BASÍLICA" if _guarda.parte == "basilica" else "EL CENTRO", "guarda": var_to_str(_guarda), "rubia": con_rubia}
## Durmieron en la sacristía: queda guardada aparte, para poder volver.
func guarda_en_la_cama() -> void:
	_por_guardar = false; guardo.emit(estado()); var bien: bool = trae.cama.call() if adentro else true; hud.cartel("PARTIDA GUARDADA" if bien else "ESTE NAVEGADOR NO DEJA GUARDAR")
func pausar() -> void: if titulo <= 0.0 and _muerto <= 0.0 and acaba <= 0.0 and not hud.hablando(): _pausa(true)
func _pausa(si: bool) -> void: pausado = si; controles.nada(); AudioServer.set_bus_mute(0, si)

func _empieza() -> void:
	_pasa_a(_guarda.parte); _destellos.clear()
	for z in poseidos: z.queue_free()
	poseidos.clear(); _suelo.limpia(); _luz_t = 0.0; josefa.agachado = false; _tiempos.clear(); _callar.clear(); hud._dice = []; hud.foto_que = Callable(); hud.puerta = -1.0; hud.menu = []; _fundiendo = false; apuntando = false; acaba = 0.0; lejos = false; _hechos = _guarda.hechos.duplicate(true); _muertos = _guarda.muertos.duplicate()
	josefa.pos = _guarda.pos; josefa.position = Vector3(josefa.pos.x, mundo.piso(josefa.pos.x, josefa.pos.y), josefa.pos.y); josefa.vida = Iso6Ajustes.VIDAS; for k in _guarda.lleva: josefa.set(k, _guarda.lleva[k])
	josefa.estado = "libre"; josefa.torcido = 0.0; josefa._agarra = null; josefa._luego = Callable(); josefa._intocable = 0.0; josefa.ahora = ""; rumbo = _guarda.get("mira", Vector2.RIGHT); josefa.mira = rumbo; josefa.v = Vector2.ZERO
	_muerto = 0.0; _negro = 1.0; historia.acomoda(_guarda.va); foco = josefa.position + Vector3(0, 0.8, 0); _mide_pantalla()
func guarda(va: int) -> void: _guarda = {"parte": parte, "pos": josefa.pos, "va": va, "hechos": _hechos.duplicate(true), "muertos": _muertos.duplicate(), "mira": josefa.mira, "lleva": _con_minimas(_lleva())}; _por_guardar = true
## Si la alcanzan vuelve entera y con algo para tirar.
func _con_minimas(l: Dictionary) -> Dictionary:
	l.vida = Iso6Ajustes.VIDAS; l.balas38 = maxi(l.balas38, Iso6Ajustes.MINIMAS38 - l.tambor); if l.pistola: l.balas = maxi(l.balas, Iso6Ajustes.MINIMAS - l.cargada)
	return l
func nuevo(tipo: String, p: Vector2, grupo: String, cual: Variant = null) -> Iso6Poseido:
	var z := Iso6Poseido.new(); vp.add_child(z); z.pone(self, tipo, mundo.saca(p, 0.32), grupo); poseidos.append(z); if cual != null: z.set_meta("cual", cual)
	return z

var _medida := Vector2.ZERO
func _mide_pantalla() -> void:
	var s := Vector2(get_tree().root.size); var dedos := controles.dedos; _medida = s; _base = maxf(1.0, roundf(s.y / (Iso6Ajustes.ALTO_DENTRO if parte == "basilica" else Iso6Ajustes.ALTO_CELU if dedos else Iso6Ajustes.ALTO))); var n := mini(int(_paso_zoom), 1); escala = lerpf(_escala_de(n), _escala_de(n + 1), smoothstep(0.0, 1.0, _paso_zoom - n)); if lejos: escala = maxf(1.0, floorf(_base / 2.0))
	cam.far = 190.0 if lejos else 90.0; for o in ciudad.lejanos: o.visible = lejos
	ciudad.sol.directional_shadow_max_distance = 170.0 if lejos else 78.0
	var t := Vector2i((s / (escala if lejos else _escala_de(int(_paso_zoom)))).ceil()) + Vector2i(4, 4); t += t % 2 # mientras se acerca se dibuja lo de más lejos, y recién al llegar se achica
	if vp.size != t: vp.size = t
	if parte == "basilica":
		var l := Vector2i(Vector2(t) * minf(_fina, escala)); if vl.size != l: vl.size = l
		var a := Vector2i(Vector2(t) * 0.5); if va.size != a: va.size = a
		cam_luz.size = t.y / Iso6Ajustes.PPM; mat_aire.set_shader_parameter("tam", Vector2(t)); mat_aire.set_shader_parameter("metros", Vector2(t) / Iso6Ajustes.PPM)
	cam.size = t.y / Iso6Ajustes.PPM; hud.e = maxf(1.0, roundf(s.y / (290.0 if dedos else 330.0))); final.set_shader_parameter("pantalla", s); final.set_shader_parameter("tam", Vector2(t)); final.set_shader_parameter("escala", escala)

## La lupa. Quieta, la escala es siempre un número entero: el dibujo no se deforma, solo se ven menos cosas y más grandes.
var vista := 0 ## la que eligió: 0 la de siempre, 1 cerca, 2 más cerca
var _paso_zoom := 0.0 ## por dónde va la cámara, de 0 a 2
var _apunto := 0.0 ## cuánto falta para volver a cerrar después de apuntar
var _base := 2.0
var _ralo := -1
const GUSTOS := "user://iso.cfg"
func _escala_de(n: int) -> float: return maxf(_base + n, roundf(_base * Iso6Ajustes.VISTAS[n]))
func acerca(n: int) -> void:
	n = clampi(n, 0, 2); if n == vista: return
	vista = n; son.toca("elige", 0.25); var c := ConfigFile.new(); c.set_value("camara", "vista", vista); c.save(GUSTOS)
func _zoom(dt: float) -> void:
	_apunto -= dt; if josefa.apunta: _apunto = 0.9 # de lo más cerca, para apuntar se abre un paso
	var meta := 0 if historia.mira_a != null or titulo > 0.0 or acaba > 0.0 else mini(vista, 1) if _apunto > 0.0 else vista
	var va := move_toward(_paso_zoom, meta, dt / Iso6Ajustes.ACERCA); if va != _paso_zoom: _paso_zoom = va; _mide_pantalla()

# ---------- de la pantalla al suelo ----------
func en_pantalla(p: Vector3) -> Vector2: var d := p - foco; return get_tree().root.size / 2.0 + Vector2(d.dot(cam.basis.x), -d.dot(cam.basis.y)) * Iso6Ajustes.PPM * escala
## Una dirección de la pantalla, en el suelo: arriba es para el fondo, y las diagonales van adonde se ven.
func al_suelo(d: Vector2) -> Vector2:
	var x := Vector2(cam.basis.x.x, cam.basis.x.z); var f := Vector2(-cam.basis.z.x, -cam.basis.z.z).normalized(); return (x * d.x + f * (-d.y / sin(deg_to_rad(-Iso6Ajustes.ANGULO)))).normalized() * d.length()

# ---------- lo que pasa ----------
func despues(s: float, que: Callable) -> void: _tiempos.append([s, que])
func sacude(f: float) -> void: _tiembla = maxf(_tiembla, f)
func duele() -> void: _dolor = 0.55; sacude(2.0)
## La línea de una bala.
func traza(a: Vector3, b: Vector3) -> void: var n := int(a.distance_to(b) / 1.1); for i in range(1, n): chispas.salta(a.lerp(b, float(i) / n), 1, Color("ffe9b0"), 0.05, Vector3.UP, 0.05, 1.2, 0.0)
func amigos() -> Array: return historia.amigos.filter(func(q): return q.sigue)
## A quién va cada uno: al que tenga más cerca, con ventaja para Josefa.
func presa(z: Iso6Poseido) -> Node3D:
	var m: Node3D = josefa; var d := z.pos.distance_to(josefa.pos) - (9.0 if z.a_ella else 2.5); if parte == "basilica" and mundo.cuarto(z.pos) != mundo.cuarto(josefa.pos) and mundo.cuarto(z.pos) != "atrio": d = 1e6 # a la que ya pasó la puerta no la siguen
	if not z.manso(): for q in amigos(): var l: float = z.pos.distance_to(q.pos); if l < d: d = l; m = q
	return m
func fogonazo(p: Vector3) -> void: _fogon.position = p; _fogon_t = 0.09; destello(p, Color(2.6, 1.9, 1.0), 7.5, 0.09)
func ruido(p: Vector2, r: float, dt: float) -> void:
	for z in poseidos: z.oye(p, r, dt)
func perdio() -> void: _muerto = 0.01; _hechos.perdio = true
func murio(z: Iso6Poseido) -> void:
	if z.has_meta("cual"): _muertos[z.get_meta("cual")] = true
	if parte != "basilica": despues(1.2, func() -> void: if is_instance_valid(z) and not z.has_meta("fierro"): _suelo.charco(z.pos))

# ---------- el sigilo (lo que preguntan las clases de iso_sigilo/) ----------
var tomero: Iso6Josefa: ## allá el que se esconde siempre se llama así
	get: return josefa
var luz_de_tomero := 1.0 ## cuánta luz le da a Josefa, de 0 a 1
var _suelo: IsoSPiso ## la sangre, y lo que ve cada uno cuando aparece
var _luz_t := 0.0
var _destella := 0.0
## En la calle, mientras haya alguno cerca. En la basílica vienen todos por ella: ahí no hay a quién esconderse.
func hay_sigilo() -> bool: return se_puede_agachar() and poseidos.any(func(z): return z.vivo() and z.pos.distance_to(josefa.pos) < 34.0)
func se_puede_agachar() -> bool: return historia != null and historia.con_sigilo()
func puede_ahorcar() -> bool: return hay_sigilo() and not historia.quieta() and josefa.de_espaldas() != null
func va_a_mirar(z: IsoSPoseido) -> bool: return poseidos.filter(func(q): return q != z and q.vivo() and q.estado == "duda" and q._busca.distance_to(z._busca) < 4.0).size() < IsoSAjustes.VAN
func suena(_p: Vector2) -> bool: return false
func golpearon(_p: Vector2) -> void: pass
func como_se_hace() -> String:
	if controles.dedos: return "Agachada hacés menos ruido y les cuesta más verte. Si no te vio, acercate por la espalda: TIRAR pasa a ser ATACAR."
	return "%s: agacharte. Agachada hacés menos ruido y les cuesta más verte. Si no te vio, acercate por la espalda y matalo con %s." % (["B", "A"] if controles.palanca else ["C", "E"])
## Los faroles, los fuegos y las vidrieras; y el cielo, que se va aclarando.
func _mide_luz(dt: float) -> void:
	_destella = 1.0 if _fogon_t > 0.0 else move_toward(_destella, 0.0, dt * 2.0); _luz_t -= dt; if _luz_t > 0.0: return
	_luz_t = IsoSAjustes.LUZ_CADA; if not se_puede_agachar(): luz_de_tomero = 1.0; return
	var o := josefa.pos; var s: float = Iso6Ajustes.LUZ_NADA + Iso6Ajustes.LUZ_ALBA * historia.de_dia()
	for q in mundo.luces:
		var p := Vector2(q.pos.x, q.pos.z); var d := Vector2(p.distance_to(o), q.pos.y - 0.9).length(); if d > q.n.omni_range: continue
		var k: float = pow(1.0 - d / q.n.omni_range, 1.2) * q.base * mundo.faroles * Iso6Ajustes.LUZ_FAROL; if k > 0.04 and mundo.corta(o, o.lerp(p, 0.9), 1.0 if q.pos.y < 2.0 else 2.5) < 0.97: k *= 0.15
		s += k
	luz_de_tomero = clampf(maxf(s, _destella), 0.0, 1.0)
## Uno que ya estaba muerto cuando llegó.
func un_muerto(p: Vector2, tipo := "mujer") -> void:
	var z := nuevo(tipo, p, "caido"); z.estado = "muerto"; z.vida = 0.0; z.ap.advance(0.0); z.encara(z.mira); z._a_trapo(z._ahora_en_el_mundo(), Vector3(1.4, 0, 0.6), 0.0); for i in 150: z.trapo.avanza(1.0 / 60.0)
	z._mezcla = 0.0; z.trapo.golpes = 0; z.trapo.quieto = false; _suelo.charco(z.pos)
func dice(k: String, una := true) -> void: if not (una and _hechos.has(k)): _hechos[k] = true; hud.decir(dialogos[k])

## Un toque o una tecla cualquiera: pasa el título, el diálogo o el final. Devuelve si se usó.
func toco(donde := Vector2(-1, -1)) -> bool:
	if pausado: _pausa(false); return true
	if titulo > 0.0:
		if _arranco or _negro > 0.6: return true
		var o := opciones(); if donde.x >= 0.0: elegido = -1; for i in o.size(): if o[i].grow(3).has_point(donde): elegido = i
		if elegido < 0: elegido = 0; return true
		_arranco = true; son.toca("elige", 0.6); return true
	if acaba > 0.0 and not adentro: if acaba > 0.98: titulo = 1.0; _arranco = false; elegido = 0; empieza_en(0); son.musica("", 0.0)
	if acaba > 0.0 or titulo > 0.0: return true
	if hud.foto_que.is_valid(): hud.guarda_foto(); return true
	if hud.menu and not hud.hablando(): hud.toca_menu(donde); return true
	if donde.x >= 0.0 and hud.caja_arma().has_point(donde): boton("cambia" if josefa.pistola and (donde.y - hud.caja_arma().position.y > hud.caja_arma().size.y / 2) == josefa.con_revolver or not josefa.pistola else "arma"); return true
	if hud.hablando() and (donde.x < 0.0 or Rect2(hud.size * Vector2(0.28, 0.55), hud.size * Vector2(0.44, 0.4)).has_point(donde)): hud.sigue(); return true
	return false

func _accion() -> Array:
	if puede_ahorcar(): return [josefa.de_espaldas().position + Vector3(0, 1.5, 0), 9.0, "MATAR", josefa.ahorca]
	var m := []; var d := 1e9
	for l in historia.lugares(): var e := Vector2(l[0].x, l[0].z).distance_to(josefa.pos); if e < l[1] and e < d: d = e; m = l
	return m
func accion_texto() -> String: var a := _accion(); return a[2] if a and josefa.estado == "libre" else ""
func accion_donde() -> Vector3: var a := _accion(); return a[0] if a else Vector3.ZERO

func boton(b: String) -> void:
	if b == "lupa": acerca((vista + 1) % 3); return
	if titulo > 0.0 or _muerto > 0.0 or _fundiendo or historia.quieta(): return
	if josefa.estado == "agarrado": josefa.forcejea(); return
	if b in ["golpe", "ataca", "accion"] and puede_ahorcar(): josefa.ahorca(); return
	match b:
		"agacha": josefa.agacha()
		"tira":
			if josefa.apunta: josefa.dispara()
			else: _tira_rapido()
		"golpe": josefa.golpea()
		"salta": josefa.empuja()
		"cura": josefa.cura()
		"arma": josefa.cambia()
		"cambia": josefa.recarga()
		"accion": var a := _accion(); if a: a[3].call()
		"mudo": AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))
## TIRAR sin haber apuntado: al que tenga más cerca de adonde mira, con la mira abierta.
func _tira_rapido() -> void:
	var m: Iso6Poseido = null; var d := josefa.alcance() * 0.8
	for z in poseidos:
		if not z.vivo() or z.caido(): continue
		var l := z.pos.distance_to(josefa.pos); if l < d and absf(angle_difference(josefa.mira.angle(), (z.pos - josefa.pos).angle())) < 0.9 and mundo.corta(josefa.pos, z.pos) > 0.98: d = l; m = z
	if m: josefa.mira = (m.pos - josefa.pos).normalized()
	josefa.abre = josefa._bien() * 1.7; josefa.dispara()
## Hacia dónde queda la mira al empezar a apuntar: al más cercano que se vea, o para donde estaba mirando.
func primera_mira() -> Vector2:
	var d := josefa.mira; var z := _cercano(10.0); if z and mundo.corta(josefa.pos, z.pos) > 0.98: d = (z.pos - josefa.pos).normalized()
	return Vector2(Vector3(d.x, 0, d.y).dot(cam.basis.x), -Vector3(d.x, 0, d.y).dot(cam.basis.y)).normalized()
func _cercano(r: float) -> Iso6Poseido:
	var m: Iso6Poseido = null; for z in poseidos: if z.vivo() and z.pos.distance_to(josefa.pos) < r: r = z.pos.distance_to(josefa.pos); m = z
	return m

func _process(dt: float) -> void:
	if pausado: hud.queue_redraw(); return
	if adentro and _por_guardar and _muerto <= 0.0: _por_guardar = false; guardo.emit(estado())
	if adentro and acaba >= 1.0 and not _aviso: _aviso = true; termino.emit(lleva())
	dt = minf(dt, 0.05); _calidad(dt); if Vector2(get_tree().root.size) != _medida: _mide_pantalla()
	for q in _tiempos.duplicate(): q[0] -= dt; if q[0] <= 0.0: _tiempos.erase(q); if q[1].is_valid(): q[1].call()
	if titulo > 0.0:
		_negro = move_toward(_negro, 0.0, dt * 0.8)
		if _arranco: titulo -= dt * 1.4; if titulo <= 0.0: empieza_en(DESDE[elegido][1])
	elif _muerto > 0.0:
		_muerto += dt; _negro = clampf((_muerto - 2.0) / 1.2, 0, 1); if _muerto > 3.6: _empieza()
	elif _fundiendo:
		_negro = move_toward(_negro, 1.0, dt * 1.3); if _negro >= 1.0 and not hud.hablando(): _fundiendo = false; _fundido.call(); _mide_pantalla(); foco = (historia.mira_a if historia.mira_a != null else Vector3(josefa.pos.x, 0.8, josefa.pos.y))
	else: _negro = move_toward(_negro, 0.0, dt * 1.2)
	if not hud.hablando() and not _callar.is_empty(): var c: Array = _callar; _callar = []; for q in c: q.call()
	controles.lee(dt); var libre := titulo <= 0.0 and _muerto <= 0.0 and acaba <= 0.0 and not _fundiendo and not historia.quieta(); var q := al_suelo(controles.mueve) if libre else Vector2.ZERO; var al := _apunta() if libre and controles.apunta != Vector2.ZERO else Vector2.ZERO
	if historia.guia != null: q = (mundo.camino(josefa.pos, historia.guia, josefa) - josefa.pos).limit_length(1.0)
	if josefa.v.length() > 0.8: rumbo = rumbo.slerp(josefa.v.normalized(), minf(1.0, dt * 1.6)) if rumbo.dot(josefa.v.normalized()) > -0.95 else josefa.v.normalized()
	josefa.mueve(q, (controles.corre and not josefa.agachado if historia.guia == null else historia.apurada), al, dt); josefa.avanza(dt);
	for o in historia.amigos: o.avanza(dt)
	if not historia._quieta: for z in poseidos: z.avanza(dt)
	if lejos and not historia.pasea: _ralo = (_ralo + 1) % 3; vp.render_target_update_mode = SubViewport.UPDATE_ONCE if _ralo == 0 else SubViewport.UPDATE_DISABLED # la cámara está quieta: de lejos se dibuja uno de cada tres, que es lo que pesa
	elif _ralo >= 0: _ralo = -1; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	if titulo <= 0.0: historia.avanza(dt)
	_mide_luz(dt); _suelo.avanza(dt); _suelo.visible = parte != "basilica"
	if parte != "basilica": _pisan(); _viento(dt)
	mundo.avanza(dt, Vector2(foco.x, foco.z) if parte != "basilica" else josefa.pos); lluvia.avanza(dt, foco, historia.llueve()); chispas.avanza(dt); _historia(dt); _zoom(dt); _camara(dt, al); hud.avanza(dt); son.oye = josefa.pos

## Lo que levanta la ráfaga donde se está mirando: briznas y hojitas.
var _vuela_t := 0.0
func _viento(dt: float) -> void:
	_vuela_t -= dt; if _vuela_t > 0.0: return
	_vuela_t = 0.05; var p := Vector2(foco.x, foco.z) + Vector2(randf_range(-17, 17), randf_range(-15, 15)); var f := mundo.racha(p); if randf() > f * 0.45 or mundo.adentro(p.x, p.y) > 0: return
	var v := Iso6Mundo.VIENTO * randf_range(4.0, 7.0); chispas.vuela(Vector3(p.x, mundo.alto(p.x, p.y) + randf_range(0.5, 2.8), p.y), Vector3(v.x, randf_range(-0.2, 0.4), v.y), [Color("8a7c50"), Color("6a6a40"), Color("b8b4a8"), Color("8c7040")].pick_random())
var _pisaron := {} ## dónde dejó cada uno la última huella
## Los que se mueven aplastan el pasto, y el que va rápido por el pasto alto levanta briznas.
func _pisan() -> void:
	var l: Array = [[josefa, 0.45, josefa.v.length()]]
	for o in historia.amigos: if o.visible: l.append([o, 0.35, 1.0])
	for z in poseidos: if z.vivo() and z.pos.distance_to(josefa.pos) < 24.0: l.append([z, 0.4, 1.0])
	for q in l:
		var p: Vector2 = q[0].pos; var u: Vector2 = _pisaron.get(q[0], Vector2(999, 999)); var d := p - u; if d.length() < 0.2: continue
		_pisaron[q[0]] = p; if u.x > 900.0 or d.length() > 3.0: continue
		mundo.pisa(p, q[1], d); var alto := mundo.pasto_alto(p)
		if alto > 0.4 and q[2] > 2.0 and randf() < 0.55: chispas.salta(Vector3(p.x, mundo.alto(p.x, p.y) + 0.5, p.y), 2 if q[2] < 5.0 else 4, [Color("b8a45c"), Color("8a8440"), Color("d0bc70")].pick_random(), 1.5 + q[2] * 0.15, Vector3(-d.normalized().x * 0.5, 0.9, -d.normalized().y * 0.5), 0.9, 1.3, 4.0)

func _apunta() -> Vector2:
	var a := al_suelo(controles.apunta).normalized(); mira_lejos = 6.0
	if not controles.dedos and not controles.palanca and not apuntando: # el mouse: al punto del suelo, a la altura del pecho
		var m := (controles.raton - get_tree().root.size / 2.0) / (Iso6Ajustes.PPM * escala); var p := foco + cam.basis.x * m.x - cam.basis.y * m.y; var h := josefa.position.y + 1.1; p += -cam.basis.z * ((p.y - h) / cam.basis.z.y); var d := Vector2(p.x, p.z) - josefa.pos; mira_lejos = clampf(d.length(), 1.2, josefa.alcance()); return d.normalized() if d.length() > 0.2 else a
	var mejor := 0.3; var s := a # con el dedo o la palanca, se arrima al que tiene más cerca de la mira
	for z in poseidos: if z.vivo() and not z.caido(): var d := z.pos - josefa.pos; var f := absf(angle_difference(a.angle(), d.angle())); if d.length() < josefa.alcance() and f < mejor: mejor = f; s = d.normalized(); mira_lejos = d.length()
	return s

func _historia(dt: float) -> void:
	if acaba > 0.0: acaba = minf(1.0, acaba + dt * 0.4)

func _camara(dt: float, al: Vector2) -> void:
	var mas := Vector2.ZERO
	if al != Vector2.ZERO: mas = mas * 0.5 + al * minf(lerpf(2.6, 4.2, minf(1.0, _paso_zoom)), mira_lejos * lerpf(0.4, 0.55, minf(1.0, _paso_zoom)))
	var en := Vector2(Vector3(mas.x, 0, mas.y).dot(cam.basis.x), Vector3(mas.x, 0, mas.y).dot(cam.basis.y)) * Iso6Ajustes.PPM * escala / (_medida * Vector2(0.36, 0.37)); if en.length() > 1.0: mas /= en.length() # sin que Josefa se salga de la pantalla
	var a := Vector3(josefa.pos.x + mas.x, mundo.alto(josefa.pos.x, josefa.pos.y) + 0.8, josefa.pos.y + mas.y); if historia.mira_a != null and titulo <= 0.0: a = historia.mira_a
	foco = foco.lerp(a, 1.0 - exp(-dt * (9.0 if historia.mira_a != null else 4.5))); _tiembla = move_toward(_tiembla, 0.0, dt * 14.0)
	var ve := foco + (cam.basis.x * randf_range(-1, 1) + cam.basis.y * randf_range(-1, 1)) * _tiembla / Iso6Ajustes.PPM; var x := ve.dot(cam.basis.x) * Iso6Ajustes.PPM; var y := ve.dot(cam.basis.y) * Iso6Ajustes.PPM; var fx := floorf(x); var fy := floorf(y)
	cam.position = ve - cam.basis.x * ((x - fx) / Iso6Ajustes.PPM) - cam.basis.y * ((y - fy) / Iso6Ajustes.PPM) + cam.basis.z * (90.0 if lejos else 42.0)
	final.set_shader_parameter("corre", Vector2(x - fx, -(y - fy))); final.set_shader_parameter("centro", ve); _dolor = move_toward(_dolor, 0.12 if josefa.vida <= 2 and josefa.vida > 0 else 0.0, dt * 0.8); final.set_shader_parameter("dolor", _dolor); final.set_shader_parameter("negro", _negro); final.set_shader_parameter("adentro", _techo[0]); mundo.faros(en_pantalla)
	if parte == "basilica": cam_luz.position = cam.position; mat_aire.set_shader_parameter("centro", ve - cam.basis.x * ((x - fx) / Iso6Ajustes.PPM) - cam.basis.y * ((y - fy) / Iso6Ajustes.PPM)); _luz(dt); return
	_fogon_t -= dt; _fogon.light_energy = 3.0 if _fogon_t > 0.0 else 0.0
	var pe := josefa.position + Vector3(0, 1.0, 0)
	for m: ShaderMaterial in mundo.recortan + [mundo.mat_hojas]: m.set_shader_parameter("jugador", pe if not lejos else Vector3(0, -200, 0))
	var pasa := PackedVector4Array(); pasa.resize(10); pasa[0] = Vector4(josefa.pos.x, josefa.pos.y, 0.75, 1.0); var i := 1
	for z in poseidos: if i < 10 and z.pos.distance_to(josefa.pos) < 13.0: pasa[i] = Vector4(z.pos.x, z.pos.y, 1.0 if not z.parado() else 0.65, 0.9); i += 1
	mundo.mat_mata.set_shader_parameter("pasa", pasa)

## Si el aparato no llega, primero se simplifica el aire y después las sombras.
func _calidad(dt: float) -> void:
	if lejos: _mide = 0.0; _cuadros = 0; return
	_mide += dt; _cuadros += 1; if _mide < 3.0: return
	var fps := _cuadros / _mide; _mide = 0.0; _cuadros = 0; if titulo > 0.0: return
	if parte == "basilica":
		if fps < 40.0: _lento += 1.0; _fina = 1.3 if _lento < 4.0 else 1.0; _mide_pantalla(); mat_aire.set_shader_parameter("pasos", 12 if _lento < 3.0 else 8)
		return
	if fps < 38.0: _lento += 1.0; if _lento == 1.0: final.set_shader_parameter("pasos", 3) 
	if fps < 30.0 and _lento >= 3.0: for l in mundo.get_children(): if l is DirectionalLight3D: l.directional_shadow_max_distance = 78.0; get_tree().root.get_viewport().positional_shadow_atlas_size = 0; RenderingServer.directional_shadow_atlas_set_size(1024, true)
