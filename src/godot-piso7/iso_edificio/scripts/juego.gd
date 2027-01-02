extends Node
## El edificio de Josefa, Caps. 3 y 4, en vista isométrica. Lo abre scripts/juego.gd (con `adentro`), que le da con qué llega y recibe con qué se va; sola (iso_edificio/juego.tscn) tiene un menú para probar cada parte. Arma el lugar, mueve la cámara de a píxeles enteros, dibuja la luz aparte, reparte los pedidos del jugador y lleva la partida.

signal guardo(estado: Dictionary) ## llegó a algo: es el momento de guardar la partida
signal paso(capitulo: int) ## terminó ese capítulo y el que sigue empieza acá mismo, sin corte
signal termino(lleva: Dictionary) ## terminó: con qué se va
signal listo ## ya está todo armado y se puede ver

var adentro := false ## la abrió el juego: sin menú, y al terminar avisa
var trae := {} ## capitulo, musica, lo de la partida, y "sigue": lo de guardo, para seguir desde ahí
var pausado := false
var _por_guardar := false
var _aviso := false
var mundo: IsoEMundo
var josefa: IsoEJosefa
var ramirez: IsoERamirez
var espe: IsoEEspe
var historia: IsoEHistoria
var escalera: IsoEEscalera
var bajada: IsoEBajada
var enemigos: Array = [] ## los del piso donde está
var chispas: IsoEChispas
var son: IsoESonidos
var hud: IsoEHud
var controles: IsoEControles
var cam: Camera3D
var cam_luz: Camera3D
var vp: SubViewport ## el dibujo: chico, de píxeles enteros
var vl: SubViewport ## la luz: más fina, para que nunca se vea pixelada
var va: SubViewport ## el aire
var final: ShaderMaterial
var mat_aire: ShaderMaterial
var dialogos: Dictionary
var foco := Vector3.ZERO
var escala := 2.0
var titulo := 1.0
var acaba := 0.0
var mira_lejos := 5.0
var apuntando := false ## con los dedos: la palanca lleva la mira
var nervios := 0.0 ## la linterna titila
var guia: Variant = null
var mirada: Variant = null ## algo que la cámara tiene que mostrar
var murio_en := Vector2(17, 6)
var vista := 0
var elegido := 0
var _lejos := 2.0
var _paso_zoom := 0.0
var _arranco := false
var _hechos := {}
var _tiempos: Array = []
var _callar: Array = []
var _tiembla := 0.0
var _dolor := 0.0
var _negro := 1.0
var _muerto := 0.0
var _guarda := {}
var _destellos: Array = []
var _fina := 2.0
var _lento := 0
var _cuadros := 0
var _mide := 0.0
var _medida := Vector2.ZERO
const GUSTOS := "user://iso.cfg"
const DESDE := [["DESDE EL PRINCIPIO", 0], ["CON LA LINTERNA", 1], ["EL PASILLO", 2], ["EL 7 A", 3], ["RAMÍREZ", 4], ["EL PISO 6", 5], ["DOÑA NÉLIDA", 6], ["EL PISO 5", 7], ["CON ESPE", 8], ["LA BAJADA", 9], ["PLANTA BAJA", 10], ["EL PRIMERO", 11]]
const DEL_3 := 7 ## los primeros siete son del Cap. 3

func _ready() -> void:
	dialogos = JSON.parse_string(FileAccess.get_file_as_string("res://iso_edificio/datos/dialogos.json")); vp = _vista(false); vp.own_world_3d = true; vl = _vista(false); vl.world_3d = vp.find_world_3d(); va = _vista(true)
	cam = _camara_en(vp, 1); cam_luz = _camara_en(vl, 2); mundo = IsoEMundo.new(); vp.add_child(mundo); mundo.arma(); IsoECuerpo.mat = mundo.material("cuerpo"); mat_aire = mundo.material("aire")
	var r := ColorRect.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.material = mat_aire; va.add_child(r); chispas = IsoEChispas.new(); chispas.mundo = mundo; vp.add_child(chispas); var mo := IsoEMotas.new(); mo.mundo = mundo; vp.add_child(mo); son = IsoESonidos.new(); add_child(son)
	var c := CanvasLayer.new(); add_child(c); final = ShaderMaterial.new(); final.shader = load("res://iso_edificio/shaders/final.gdshader"); var f := ColorRect.new(); f.set_anchors_preset(Control.PRESET_FULL_RECT); f.mouse_filter = Control.MOUSE_FILTER_IGNORE; f.material = final; c.add_child(f)
	final.set_shader_parameter("chico", vp.get_texture()); final.set_shader_parameter("clara", vl.get_texture()); final.set_shader_parameter("aire", va.get_texture()); mat_aire.set_shader_parameter("chico", vp.get_texture()); mat_aire.set_shader_parameter("clara", vl.get_texture()); mat_aire.set_shader_parameter("der", cam.basis.x); mat_aire.set_shader_parameter("arr", cam.basis.y); mat_aire.set_shader_parameter("mira", -cam.basis.z)
	josefa = IsoEJosefa.new(); josefa.j = self; vp.add_child(josefa); josefa.arma_(); ramirez = IsoERamirez.new(); ramirez.j = self; vp.add_child(ramirez); ramirez.arma_(); espe = IsoEEspe.new(); espe.j = self; vp.add_child(espe); espe.arma_(); mundo.reparte()
	controles = IsoEControles.new(); controles.j = self; c.add_child(controles); hud = IsoEHud.new(); hud.j = self; c.add_child(hud); historia = IsoEHistoria.new(); add_child(historia); escalera = IsoEEscalera.new(); escalera.j = self; add_child(escalera); bajada = IsoEBajada.new(); add_child(bajada); bajada.arma(self); historia.arma(self); _suelo = IsoEPiso.new(); vp.add_child(_suelo); _suelo.arma(self); mundo.reparte()
	var g := ConfigFile.new(); if g.load(GUSTOS) == OK: vista = clampi(int(g.get_value("camara", "vista", 0)), 0, 2)
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; Input.emulate_touch_from_mouse = false; Input.emulate_mouse_from_touch = false # el resto del juego va estirado; esta dibuja a la medida de la pantalla (scripts/juego.gd lo deja como estaba)
	if adentro: titulo = 0.0; _entra()
	else: empieza_en(0)
	(func(): listo.emit()).call_deferred()

# ---------- lo que va y viene con el resto del juego ----------
func _entra() -> void:
	son.con_musica(trae.get("musica", true)); var s: Dictionary = trae.get("sigue", {}); var g: Variant = str_to_var(s.guarda) if s.has("guarda") else null
	if g is Dictionary and g.has_all(["paso", "pos", "tiene", "dichos"]): _guarda = g; _empieza()
	else:
		_guarda = historia.desde(int(s.get("desde", DEL_3 if int(trae.get("capitulo", 3)) == 4 else 0))); _guarda.tiene.merge(s.get("tiene", {}), true); for q in s.get("lleva", {}): _guarda[q] = maxi(int(_guarda.get(q, 0)), int(s.lleva[q]))
		_empieza()
		if _guarda.paso == "pieza": hud.capitulo("CAPÍTULO 3", ["MIEDO A LA", "OSCURIDAD"])
	guardo.emit(estado())
func lleva() -> Dictionary: var J := josefa; return {"vida": J.vida, "linterna": J.linterna, "bateria": J.bateria * 300.0, "pilas": J.pilas, "botiquines": J.botiquin, "pistola": J.pistola, "armada": J.pistola, "balas": J.cargada + J.balas, "revolver": J.revolver, "con_revolver": J.con_revolver, "balas38": J.tambor + J.balas38, "barreta": historia.tiene.has("barreta"), "llaves": historia.tiene.has("llaves"), "espe": historia.tiene.has("espe"), "hecho": {"rubiaSalvada": historia.tiene.has("rubia")}}
## Lo que hace falta para seguir desde el último lugar seguro, en algo que se pueda escribir en JSON.
func estado() -> Dictionary: var en: String = _guarda.get("donde", "") if _guarda.get("donde", "") else "piso7"; return {"capitulo": 3 if _guarda.paso in ["pieza", "apagon", "depto", "pasillo", "toca", "7a", "bano", "pelea", "muerto", "seis"] else 4, "donde": {"piso7": "PISO 7", "piso6": "PISO 6", "piso5": "PISO 5", "bajada": "LA ESCALERA", "piso1": "PISO 1"}.get(en, "PLANTA BAJA"), "guarda": var_to_str(_guarda)}
func pausar() -> void: if titulo <= 0.0 and _muerto <= 0.0 and acaba <= 0.0 and not hud.hablando(): _pausa(true)
func _pausa(si: bool) -> void: pausado = si; controles.nada(); AudioServer.set_bus_mute(0, si)
func _vista(plana: bool) -> SubViewport: var v := SubViewport.new(); v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; v.msaa_3d = Viewport.MSAA_DISABLED; v.positional_shadow_atlas_size = 0; v.disable_3d = plana; add_child(v); return v
func _camara_en(v: SubViewport, capa: int) -> Camera3D: var k := Camera3D.new(); k.projection = Camera3D.PROJECTION_ORTHOGONAL; k.near = 1.0; k.far = 80.0; k.rotation_degrees = Vector3(IsoEAjustes.ANGULO, IsoEAjustes.GIRO, 0); k.cull_mask = capa; var a := Environment.new(); a.background_mode = Environment.BG_COLOR; a.background_color = Color.BLACK; k.environment = a; v.add_child(k); return k

# ---------- la partida ----------
func opciones() -> Array: var s := Vector2(get_tree().root.size); var e: float = hud.e; return range(DESDE.size()).map(func(i): return Rect2(s.x / 2 + (-154 if i < DEL_3 else 6) * e, s.y * 0.5 + ((i if i < DEL_3 else i - DEL_3) * 19 - 34) * e, 148 * e, 17 * e)) # el Cap. 3 a la izquierda y el 4 a la derecha
func empieza_en(cual: int) -> void: _guarda = historia.desde(cual); _empieza()
func _empieza() -> void:
	_tiempos.clear(); _callar.clear(); _destellos.clear(); hud._dice = []; hud._cartel_t = 0.0; hud._ayuda_t = 0.0; apuntando = false; acaba = 0.0; guia = null; mirada = null; nervios = 0.0; var g := _guarda; var J := josefa; _hechos = g.dichos.duplicate()
	J.pos = g.pos; J.mira = (g.mira as Vector2).normalized(); J.v = Vector2.ZERO; J.agachado = false; J.vida = g.vida; J.linterna = g.linterna; J.bateria = g.bateria; J.pilas = g.pilas; J.pistola = g.pistola; J.cargada = g.cargada; J.balas = g.balas; J.botiquin = g.botiquin; J.barreta = g.tiene.has("barreta"); escalera.fase = 0; hud.pizarra = false; hud.cuadro = ""; hud._cap_t = 99.0; espe.quien = null; espe.vida = g.get("espe", IsoEAjustes.E_VIDA); J.estado = "libre"; J.agachado = false; J.ahora = ""; J._agarra = null; J.position = Vector3(J.pos.x, 0, J.pos.y)
	J.revolver = g.get("revolver", false); J.con_revolver = g.get("con_revolver", false); J.tambor = g.get("tambor", 0); J.balas38 = g.get("balas38", 0); mundo.estorbos = []; historia.acomoda(g.paso, g.tiene, g.get("seis", []), g.get("cinco", []), g.get("cero", []), g.get("donde", "")); espe.venir(); quienes(); mundo.olvida(); mundo.ahi = ""; mundo.baja_ya(J.pos); mundo.baja_ya(J.pos); if g.paso == "bajada": bajada.entra(g.get("bajada", {}))
	_muerto = 0.0; _negro = 1.0; foco = J.position + Vector3(0, 0.8, 0); _mide_pantalla()
## Quiénes hay en este piso. Los de los otros no se mueven ni se dibujan.
func quienes() -> void:
	var en7 := mundo.ahora == "piso7"; enemigos = [ramirez] if en7 else historia.seis.gente if mundo.ahora == "piso6" else historia.cinco.quienes() if mundo.ahora == "piso5" else [bajada.bicho] if mundo.ahora == "bajada" else historia.cero.quienes() if mundo.ahora in ["piso0", "piso1"] else []; ramirez.visible = en7 and ramirez.estado != "fuera"; for z in historia.seis.gente: z.visible = mundo.ahora == "piso6"
	for z in historia.cinco.gente: z.visible = mundo.ahora == "piso5"
	historia.cero.muestra(); if _suelo: _suelo.limpia()
func guarda(paso: String) -> void:
	var J := josefa; if ramirez.estado in ["muere", "cadaver"]: murio_en = ramirez.pos
	_guarda = {"seis": historia.seis.foto(), "cinco": historia.cinco.foto(), "cero": historia.cero.foto(), "donde": mundo.ahora, "revolver": J.revolver, "con_revolver": J.con_revolver, "tambor": J.tambor, "balas38": J.balas38, "espe": maxi(espe.vida, 2) if espe.esta() else IsoEAjustes.E_VIDA, "paso": paso, "pos": J.pos, "mira": J.mira, "tiene": historia.tiene.duplicate(), "dichos": _hechos.duplicate(), "vida": maxi(J.vida, 4), "linterna": J.linterna, "bateria": maxf(J.bateria, 0.4), "pilas": J.pilas, "pistola": J.pistola, "cargada": J.cargada, "balas": J.balas, "botiquin": J.botiquin}; _por_guardar = true
func perdio(que := "") -> void: if _muerto <= 0.0: _muerto = 0.01; if que: hud.cartel(que)
## Un paso, seco o en el agua.
func pisa(p: Vector2, corre: bool, vol := 1.0) -> void:
	if not mundo.moja(p): son.toca("paso-corre" if corre else "paso-camina", (0.42 if corre else 0.3) * vol, p); return
	son.toca("chapoteo", (0.7 if corre else 0.3) * vol, p); chispas.salta(Vector3(p.x, 0.04, p.y), 9 if corre else 3, Color(0.62, 0.74, 0.84, 0.015), 1.7 if corre else 0.9, Vector3.UP * 0.8, 0.45, 1.2)
func fin() -> void: acaba = 0.01

# ---------- la pantalla ----------
func _mide_pantalla() -> void:
	var s := Vector2(get_tree().root.size); _medida = s; var dedos := controles.dedos; _lejos = maxf(1.0, roundf(s.y / (IsoEAjustes.ALTO_CELU if dedos else IsoEAjustes.ALTO))); var n := mini(int(_paso_zoom), 1); escala = lerpf(_escala_de(n), _escala_de(n + 1), smoothstep(0.0, 1.0, _paso_zoom - n))
	var t := Vector2i((s / _escala_de(int(_paso_zoom))).ceil()) + Vector2i(4, 4); t += t % 2 # mientras se mueve se dibuja lo de más lejos, y recién al llegar se achica
	if vp.size != t: vp.size = t
	var l := Vector2i(Vector2(t) * minf(_fina, escala)); if vl.size != l: vl.size = l
	var a := Vector2i(Vector2(t) * 0.5); if va.size != a: va.size = a
	cam.size = t.y / IsoEAjustes.PPM; cam_luz.size = cam.size; hud.e = maxf(1.0, roundf(s.y / (290.0 if dedos else 330.0))); final.set_shader_parameter("pantalla", s); final.set_shader_parameter("tam", Vector2(t)); final.set_shader_parameter("escala", escala); mat_aire.set_shader_parameter("tam", Vector2(t)); mat_aire.set_shader_parameter("metros", Vector2(t) / IsoEAjustes.PPM)
func _escala_de(n: int) -> float: return maxf(_lejos + n, roundf(_lejos * IsoEAjustes.VISTAS[n]))
func acerca(n: int) -> void:
	n = clampi(n, 0, 2); if n == vista: return
	vista = n; son.toca("elige", 0.25); var c := ConfigFile.new(); c.set_value("camara", "vista", vista); c.save(GUSTOS)
func _zoom(dt: float) -> void: var x := move_toward(_paso_zoom, 0.0 if titulo > 0.0 or acaba > 0.0 else float(mini(vista, 1) if josefa.apunta else vista), dt / IsoEAjustes.ACERCA); if x != _paso_zoom: _paso_zoom = x; _mide_pantalla()
func en_pantalla(p: Vector3) -> Vector2: var d := p - foco; return get_tree().root.size / 2.0 + Vector2(d.dot(cam.basis.x), -d.dot(cam.basis.y)) * IsoEAjustes.PPM * escala
func al_suelo(d: Vector2) -> Vector2: var x := Vector2(cam.basis.x.x, cam.basis.x.z); var f := Vector2(-cam.basis.z.x, -cam.basis.z.z).normalized(); return (x * d.x + f * (-d.y / sin(deg_to_rad(-IsoEAjustes.ANGULO)))).normalized() * d.length()

# ---------- lo que pasa ----------
func despues(s: float, que: Callable) -> void: _tiempos.append([s, que])
func al_callar(que: Callable) -> void: _callar.append(que)
func sacude(f: float) -> void: _tiembla = maxf(_tiembla, f)
func duele() -> void: _dolor = 0.55; sacude(2.0)
func destello(p: Vector3, c: Color, r: float, cuanto: float) -> void: _destellos.append([p, c, r, cuanto, cuanto])
func fogonazo(p: Vector3) -> void: destello(p, Color(2.6, 1.9, 1.0), 6.5, 0.09)
func traza(a: Vector3, b: Vector3) -> void: var n := int(a.distance_to(b) / 0.9); for i in range(1, n): chispas.salta(a.lerp(b, float(i) / n), 1, Color("ffe9b0"), 0.05, Vector3.UP, 0.05, 1.1, 0.0)
func ruido(p: Vector2, r: float) -> void:
	for z in enemigos:
		if z is IsoEPoseido: z.oye(p, r, 1.0 if r > 20.0 else IsoEAjustes.PASO_OYE)
		else: z.oye(p, r)

# ---------- el sigilo (lo que preguntan las clases de iso_sigilo/) ----------
var tomero: IsoEJosefa: ## allá el que se esconde siempre se llama así
	get: return josefa
var poseidos: Array: ## los de este piso, sin don Rubén ni los otros
	get: return enemigos.filter(func(z): return z is IsoEPoseido)
var luz_de_tomero := 1.0 ## cuánta luz le da a Josefa, de 0 a 1
var _suelo: IsoEPiso
var _luz_t := 0.0
func hay_sigilo() -> bool: return mundo.ahora in ["piso5", "piso6"] and historia.cinco.ramirez.estado == "fuera" and poseidos.any(func(z): return z.vivo())
func se_puede_agachar() -> bool: return escalera.fase == 0 and not bajada.activa()
func puede_ahorcar() -> bool: return hay_sigilo() and not historia.quieta() and josefa.de_espaldas() != null
func presa(z: IsoSPoseido) -> Node3D: return espe if z is IsoEPoseido and espe.expuesta(z) and z.pos.distance_to(espe.pos) < z.pos.distance_to(josefa.pos) - (0.0 if z.blanco == espe else 0.5) and mundo.corta(z.pos, espe.pos, 1.0) >= 0.99 else josefa
func va_a_mirar(z: IsoSPoseido) -> bool: return poseidos.filter(func(q): return q != z and q.vivo() and q.estado == "duda" and q._busca.distance_to(z._busca) < 4.0).size() < IsoSAjustes.VAN
func suena(_p: Vector2) -> bool: return false
func golpearon(_p: Vector2) -> void: pass
func murio(z: IsoEPoseido) -> void:
	z.murio.emit(); despues(1.2, func() -> void: if is_instance_valid(z) and z.visible: _suelo.charco(z.pos))
func como_se_hace() -> String:
	if controles.dedos: return "AGACHADA TAPÁS LA LINTERNA Y HACÉS MENOS RUIDO. SI NO TE VIO, ACERCATE POR LA ESPALDA: TIRAR PASA A SER ATACAR"
	return "%s: AGACHARTE. TAPÁS LA LINTERNA Y HACÉS MENOS RUIDO. SI NO TE VIO, ACERCATE POR LA ESPALDA Y MATALO CON %s" % (["B", "A"] if controles.palanca else ["C", "E"])
func _mide_luz(dt: float) -> void:
	_luz_t -= dt; if _luz_t > 0.0: return
	_luz_t = IsoSAjustes.LUZ_CADA; var o := josefa.pos; var l := IsoEAjustes.LUZ_NADA + (IsoEAjustes.LUZ_TAPADA if josefa.tapa() else IsoEAjustes.LUZ_LINTERNA) * (1.0 if josefa.linterna else 0.0) + IsoEAjustes.LUZ_LUNA * mundo.luna(o)
	for q in historia.luces(): if (q[3] as Rect2).has_point(o): l += (q[2] as Color).get_luminance() * IsoEAjustes.LUZ_CHICA * pow(maxf(0.0, 1.0 - Vector2(q[0].x, q[0].z).distance_to(o) / q[1]), 2.0)
	for q in _destellos: if Vector2(q[0].x, q[0].z).distance_to(o) < q[2] * 0.7: l += 0.8
	luz_de_tomero = clampf(l, 0.0, 1.0)
## Al que le apuntaría: el más cercano que se vea, dentro de un ángulo.
func a_tiro(d: Vector2, abre: float) -> Node3D:
	var m: Node3D = null; var l := 1e9
	for z in enemigos:
		if not z.tirable() or z.arriba() or z.has_method("dormida") and z.dormida() or z is IsoECarne and not z.conviene(): continue
		var a: Vector2 = z.pos - josefa.pos; var k := a.length() * (1.0 + absf(angle_difference(d.angle(), a.angle()))); if absf(angle_difference(d.angle(), a.angle())) < abre and k < l and se_ve(z.pos): l = k; m = z
	return m
func dice(k: String, una := true) -> void: if not (una and _hechos.has(k)): _hechos[k] = true; hud.decir(dialogos[k])
func se_ve(p: Vector2) -> bool: return mundo.corta(josefa.pos, p, 2.3) > 0.95

## Un toque o una tecla cualquiera: pasa el título, el diálogo o el final. Devuelve si se usó.
func toco(donde := Vector2(-1, -1)) -> bool:
	if pausado: _pausa(false); return true
	if historia.cine.tapa(): historia.cine.toca(); return true
	if titulo > 0.0:
		if _arranco or _negro > 0.6: return true
		var o := opciones(); if donde.x >= 0.0: elegido = -1; for i in o.size(): if o[i].grow(3).has_point(donde): elegido = i
		if elegido < 0: elegido = 0; return true
		_arranco = true; son.toca("elige", 0.6); return true
	if acaba > 0.0 and not adentro: if acaba > 0.98: titulo = 1.0; _arranco = false; elegido = 0; empieza_en(0)
	if acaba > 0.0 or titulo > 0.0: return true
	if escalera.fase == 2: escalera.saltea(); return true
	if hud.pizarra and not hud.hablando(): hud.pizarra = false; return true
	if donde.x >= 0.0 and josefa.linterna and hud.caja_pila().has_point(donde): boton("pilas"); return true
	if donde.x >= 0.0 and josefa.revolver and hud.caja_arma().merge(hud.caja_revolver()).has_point(donde): boton("arma" if hud.caja_revolver().has_point(donde) != josefa.con_revolver else "cambia"); return true
	if donde.x >= 0.0 and josefa.pistola and hud.caja_arma().has_point(donde): boton("cambia"); return true
	if hud.hablando() and (donde.x < 0.0 or Rect2(hud.size * Vector2(0.24, 0.6), hud.size * Vector2(0.48, 0.4)).has_point(donde)): hud.sigue(); return true
	return false
var _acc := {}
func accion_texto() -> String: return _acc.t if _acc and josefa.estado == "libre" and not hud.hablando() else ""
func otra_accion() -> String: return _acc.otra[0] if accion_texto() and _acc.get("otra", []) and (not _acc.has("otra_si") or _acc.otra_si.call()) else ""
func accion_donde() -> Vector3: return _acc.p if _acc else Vector3.ZERO
func boton(b: String) -> void:
	if b == "lupa": acerca((vista + 1) % 3); return
	if titulo > 0.0 or _muerto > 0.0 or acaba > 0.0 or historia.quieta(): return
	if bajada.estado == "rubia": bajada.tira(); return
	if josefa.estado == "agarrada": josefa.forcejea(1.0 if josefa.como.pide == "toques" else 0.3); return
	if b in ["golpe", "ataca"] and puede_ahorcar(): josefa.ahorca(); return
	match b:
		"agacha": josefa.agacha()
		"tira": if josefa.pistola: _tira()
		"golpe": if josefa.pistola: josefa.golpea()
		"salta": if josefa.pistola: josefa.empuja()
		"cambia": josefa.recarga()
		"arma": josefa.cambia_arma()
		"pilas": josefa.cambia_pila()
		"cura": josefa.cura()
		"accion": if _acc and accion_texto(): _acc.f.call()
		"accion2": if otra_accion(): _acc.otra[1].call()
		"mudo": AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))
## TIRAR sin haber apuntado: a Ramírez, si lo tiene adelante, con la mira abierta.
func _tira() -> void:
	if not josefa.apunta:
		var z := a_tiro(josefa.mira, 1.1); if z: josefa.mira = (z.pos - josefa.pos).normalized()
		josefa.abre = 6.0
	josefa.dispara()
func primera_mira() -> Vector2:
	var d := josefa.mira; var z := a_tiro(d, PI) if josefa.pistola else null; if z: d = (z.pos - josefa.pos).normalized()
	return Vector2(Vector3(d.x, 0, d.y).dot(cam.basis.x), -Vector3(d.x, 0, d.y).dot(cam.basis.y)).normalized()
var alza := 1.0 ## a qué altura va la mira
func _apunta() -> Vector2:
	alza = 1.0
	var a := al_suelo(controles.apunta).normalized(); mira_lejos = 5.0; var R := a_tiro(a, 0.32) if josefa.pistola else null
	if not controles.dedos and not controles.palanca and not apuntando: # el mouse: al punto del suelo, a la altura del pecho
		if bajada.suya() and bajada.bicho.tirable() and controles.raton.distance_to(en_pantalla(bajada.bicho.position + Vector3(0, 0.2, 0))) < 18.0 * escala: var c := bajada.bicho.pos - josefa.pos; mira_lejos = c.length(); return c.normalized() if mira_lejos > 0.2 else a # prendido de la pared: se le apunta a él, no al suelo
		var ce: IsoECarne = null; var cl := 22.0 * escala
		for z in enemigos: if z is IsoECarne and z.tirable() and z.conviene(): var l := controles.raton.distance_to(en_pantalla(z.blanco())); if l < cl: cl = l; ce = z
		if ce: var c := ce.pos - josefa.pos; mira_lejos = c.length(); alza = ce.blanco().y; return c.normalized() # lo que está en el aire: se le apunta donde se lo ve
		var m := (controles.raton - get_tree().root.size / 2.0) / (IsoEAjustes.PPM * escala); var p := foco + cam.basis.x * m.x - cam.basis.y * m.y; p += -cam.basis.z * ((p.y - 1.0 - josefa.piso) / cam.basis.z.y); var d := Vector2(p.x, p.z) - josefa.pos; mira_lejos = clampf(d.length(), 1.2, 9.0); return d.normalized() if d.length() > 0.2 else a
	if R is IsoECarne: alza = R.blanco().y
	if R: var d: Vector2 = R.pos - josefa.pos; mira_lejos = d.length(); return d.normalized() # se arrima al que tiene cerca de la mira
	return a

func _process(dt: float) -> void:
	if pausado: hud.queue_redraw(); return
	if historia.cine.tapa(): return
	if adentro and _por_guardar and _muerto <= 0.0: _por_guardar = false; guardo.emit(estado())
	if adentro and acaba >= 1.0 and not _aviso: _aviso = true; termino.emit(lleva())
	dt = minf(dt, 0.05); _calidad(dt); if Vector2(get_tree().root.size) != _medida: _mide_pantalla()
	for q in _tiempos.duplicate(): q[0] -= dt; if q[0] <= 0.0: _tiempos.erase(q); q[1].call()
	if titulo > 0.0:
		_negro = move_toward(_negro, 0.0, dt * 0.8); if _arranco: titulo -= dt * 1.4; if titulo <= 0.0: historia._presentado = false; empieza_en(DESDE[elegido][1])
	elif _muerto > 0.0:
		_muerto += dt; _negro = clampf((_muerto - 1.8) / 1.2, 0, 1); if _muerto > 3.4: _empieza(); dice("c3Reinicio", false)
	elif acaba > 0.0: acaba = minf(1.0, acaba + dt * 0.45); _negro = clampf(acaba * 1.6, 0.0, 1.0)
	elif escalera.fase > 0: escalera.avanza(dt); _negro = escalera.negro
	elif bajada.activa(): bajada.avanza(dt); _negro = bajada.negro
	else: _negro = move_toward(_negro, 0.0, dt * 0.9)
	if titulo <= 0.0 and _negro < 0.35 and historia.paso == "pieza" and not hud.titula(): dice("c3Intro")
	if not hud.hablando() and not _callar.is_empty(): var c := _callar; _callar = []; for q in c: q.call()
	controles.lee(dt); var libre := titulo <= 0.0 and _muerto <= 0.0 and acaba <= 0.0 and not historia.quieta(); var q := al_suelo(controles.mueve) if libre else Vector2.ZERO; var al := _apunta() if libre and josefa.linterna and controles.apunta != Vector2.ZERO else Vector2.ZERO
	if guia != null: q = ((guia as Vector2) - josefa.pos).limit_length(1.0)
	if bajada.suya() and _muerto <= 0.0: bajada.mueve(q, controles.corre, al, dt)
	elif escalera.fase != 2: josefa.mueve(q, controles.corre and not josefa.agachado and guia == null, al, dt)
	josefa.avanza(dt)
	for z in enemigos: z.avanza(dt)
	if escalera.fase != 2 and not bajada.suya(): espe.avanza(dt)
	if escalera.fase != 2 and not bajada.suya() and titulo <= 0.0 and acaba <= 0.0 and _muerto <= 0.0: historia.avanza(dt)
	_acc = historia.cerca() if libre else {}; if libre and puede_ahorcar(): _acc = {"p": josefa.de_espaldas().position + Vector3(0, 1.5, 0), "t": "MATAR", "f": josefa.ahorca}
	_mide_luz(dt); _suelo.avanza(dt); mundo.avanza(dt, josefa.pos); chispas.avanza(dt); _zoom(dt); _camara(dt, al); _luz(dt); hud.avanza(dt); son.oye = josefa.pos

func _camara(dt: float, al: Vector2) -> void:
	var mas := josefa.mira * 0.55; if al != Vector2.ZERO: mas = al * minf(2.6, mira_lejos * 0.45)
	if mirada != null: mas = ((mirada as Vector2) - josefa.pos) * 0.75
	var a := Vector3(josefa.pos.x + mas.x, 0.8 + josefa.position.y, josefa.pos.y + mas.y); foco = foco.lerp(a, 1.0 - exp(-dt * 4.0)); _tiembla = move_toward(_tiembla, 0.0, dt * 14.0)
	var mira_a := foco + (cam.basis.x * randf_range(-1, 1) + cam.basis.y * randf_range(-1, 1)) * _tiembla / IsoEAjustes.PPM; var x := mira_a.dot(cam.basis.x) * IsoEAjustes.PPM; var y := mira_a.dot(cam.basis.y) * IsoEAjustes.PPM; var fx := floorf(x); var fy := floorf(y); var ce := mira_a - cam.basis.x * ((x - fx) / IsoEAjustes.PPM) - cam.basis.y * ((y - fy) / IsoEAjustes.PPM)
	cam.position = ce + cam.basis.z * 40.0; cam_luz.position = cam.position; mat_aire.set_shader_parameter("centro", ce); final.set_shader_parameter("corre", Vector2(x - fx, -(y - fy))); _dolor = move_toward(_dolor, 0.14 if josefa.vida <= 2 and josefa.vida > 0 else 0.0, dt * 0.8); final.set_shader_parameter("dolor", _dolor); final.set_shader_parameter("negro", _negro)
	final.set_shader_parameter("miedo", 0.0 if not historia.oscuro else 1.0 if enemigos.any(func(z): return z.vivo()) else 0.55); mat_aire.set_shader_parameter("base", josefa.position.y)

## Los dos más cercanos hacen sombra.
func _sombras() -> Array:
	var l := enemigos.filter(func(z): return z.visible and not z.arriba() and not z is IsoECuadrupedo and not z is IsoECarne); if espe.visible and escalera.fase != 2 and not bajada.suya(): l.append(espe)
	; l.sort_custom(func(a, b): return a.pos.distance_squared_to(josefa.pos) < b.pos.distance_squared_to(josefa.pos)); l = l.slice(0, 2).map(func(z): return Vector4(z.pos.x, z.pos.y, 0.36, 0.95) if z is IsoERamirez else Vector4(z.pos.x, z.pos.y, 0.15, 1.1) if z is IsoEEspe else Vector4(z.pos.x, z.pos.y, 0.22, 1.6 if z.en_el_piso() else 0.3))
	while l.size() < 2: l.append(Vector4.ZERO)
	return l
var _luz_a := Vector2.DOWN ## la linterna llega un poquito después que el cuerpo
func _luz(dt: float) -> void:
	var J := josefa; _luz_a = Vector2.from_angle(lerp_angle(_luz_a.angle(), J.mira.angle(), 1.0 - exp(-dt * 11.0))); var paso := sin(Time.get_ticks_msec() * 0.009) * 0.025 * minf(1.0, J.v.length()); var d := _luz_a.rotated(paso + (sin(Time.get_ticks_msec() * 0.03) * 0.5 if J.estado == "agarrada" else 0.0)); var h := 1.25 if J.apunta else 1.05
	if J.estado == "muerta": h = 0.12
	mundo.pon("lin_f", J.fuerza(dt)); mundo.pon("lin_p", Vector3(J.pos.x + d.x * 0.42, h + J.position.y, J.pos.y + d.y * 0.42)); mundo.pon("lin_d", Vector3(d.x, (-0.22 if J.estado != "muerta" else 0.0) + escalera.baja + bajada.baja, d.y).normalized()); mundo.pon("noche", IsoEAjustes.NOCHE * (1.9 if bajada.suya() else 1.0) if historia.oscuro else 0.34); mundo.mat_memoria.set_shader_parameter("todo", 0.0 if historia.oscuro and escalera.fase != 2 and not bajada.suya() else 1.0)
	mundo.pon("cuerpos", PackedVector4Array([Vector4(J.pos.x, J.pos.y, 0.21, 1.6 + J.position.y)] + _sombras()))
	var l := []; var todo := Rect2(Vector2.ZERO, IsoEMundo.TAM); 
	for q in _destellos.duplicate():
		q[3] -= dt; if q[3] <= 0.0: _destellos.erase(q); continue
		l.append([q[0], q[2], q[1] * (q[3] / q[4]) * 1.4, todo])
	l.append_array(historia.luces())
	if josefa.estado == "agarrada": var q := josefa.pos + josefa.mira * 0.4; l.insert(0, [Vector3(q.x, 0.9, q.y), 2.4, Color(1.0, 0.86, 0.62) * 0.75, mundo.cuartos.get(mundo.cuarto(josefa.pos), Rect2(0, 0, 21, 10))]) # el rebote de la linterna: que se vea quién la tiene
	if espe.modo == "agarrada": l.insert(0, [Vector3(espe.pos.x + 0.4, 0.9, espe.pos.y + 0.4), 2.2, Color(1.0, 0.86, 0.62) * 0.6, mundo.cuartos.get(mundo.cuarto(espe.pos), todo)]) # que se vea dónde la tienen
	var p := PackedVector4Array(); var c := PackedVector4Array(); var r := PackedVector4Array(); p.resize(8); c.resize(8); r.resize(8)
	for i in mini(8, l.size()): var q: Array = l[i]; p[i] = Vector4(q[0].x, q[0].y, q[0].z, q[1]); c[i] = Vector4(q[2].r, q[2].g, q[2].b, 0); r[i] = Vector4(q[3].position.x, q[3].position.y, q[3].end.x, q[3].end.y)
	mundo.pon("luz_p", p); mundo.pon("luz_c", c); mundo.pon("luz_r", r)

## Si el aparato no llega, primero la luz se dibuja menos fina y después el aire con menos pasos.
func _calidad(dt: float) -> void:
	_mide += dt; _cuadros += 1; if _mide < 3.0: return
	var fps := _cuadros / _mide; _mide = 0.0; _cuadros = 0; if fps > 40.0 or OS.has_feature("movie"): return
	_lento += 1
	if _lento == 2: _fina = 1.3; _mide_pantalla()
	elif _lento == 4: mat_aire.set_shader_parameter("pasos", 12); _fina = 1.0; _mide_pantalla()
