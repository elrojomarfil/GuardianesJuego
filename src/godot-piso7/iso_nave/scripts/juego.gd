extends Node
## El Cap. 9, "La nieve": la llegada a la nave. Lo abre scripts/juego.gd (con `adentro`); sola (iso_nave/juego.tscn) tiene un menú para empezar en cada parte. Arma la cordillera, mueve la cámara, reparte los pedidos del jugador y dibuja con píxeles o sin ellos.
## Usa las personas, los poseídos, las armas y los controles del Cap. 5 (iso_cap5/): acá está solo lo propio de la nieve. A pie se juega con el sigilo y los zombies de iso_sigilo/: este juego no hereda de su sigilo.gd, así que contesta él lo que le preguntan.

signal guardo(estado: Dictionary) ## llegó a algo: es el momento de guardar la partida
signal termino(lleva: Dictionary) ## terminó: con qué se va
signal listo ## ya está todo armado y se puede ver

class SinPerro extends RefCounted: # en esta misión no va, pero los controles preguntan por él
	var pos := Vector2(-999, -999)
	func orden() -> String: return ""
	func manda() -> void: pass

const DESDE := ["LA SUBIDA, AL ATARDECER", "LA SUBIDA, DE NOCHE", "HASTA ACÁ LLEGAMOS", "A PIE", "EL DRON", "EL VIENTO BLANCO", "EL FILO"]
const GUSTOS := "user://iso-nave.cfg"
var mundo: IsoNMundo
var hilux: IsoNHilux
var tomero: Iso5Tomero
var perro := SinPerro.new()
var historia: IsoNHistoria
var poseidos: Array[Iso5Poseido] = []
var chispas: Iso5Chispas
var son: IsoNSonidos
var hud: IsoNHud
var controles: IsoNControles
var cam: Camera3D
var vp: SubViewport
var final: ShaderMaterial
var dialogos: Dictionary
var rumbo := Vector2(0, -1)
var foco := Vector3.ZERO
var escala := 2.0 ## píxeles de pantalla por píxel del dibujo
var ppm := 26.0 ## píxeles del dibujo por metro
var pixeles := true ## con píxeles, como el resto del juego (lo eligió Cris); la O los saca
var titulo := 1.0
var acaba := 0.0 ## lo mira el dibujo del Cap. 5; acá el final es final_t
var final_t := 0.0
var elegido := 0
var pausado := false
var adentro := false ## la abrió el juego: sin menú, y al terminar avisa
var trae := {} ## capitulo, musica y "sigue": lo de guardo
var _llego := -1 ## hasta qué parte (DESDE) llegó: de ahí sigue la partida guardada
var _aviso := false
var apuntando := false
var mira_lejos := 6.0
var vista := 0
var _paso_zoom := 0.0
var _apunto := 0.0
var _base := 2.0
var _arranco := false
var _hechos := {}
var _tiempos: Array = []
var _callar: Array = []
var _tiembla := 0.0
var _dolor := 0.0
var _negro := 1.0
var _muerto := 0.0
var _termina := false
var _fogon: OmniLight3D
var _fogon_t := 0.0
var _rect: ColorRect
var _medida := Vector2.ZERO
var _desde := 0
var _fundido := Callable()
var _fundiendo := false
var reloj_ := 0.0 ## para lo que dicen los voluntarios
var luz_de_tomero := 1.0 ## cuánto se lo ve, de 0 a 1
var apunta_botella := false ## acá no hay botellas
var _suelo: IsoSPiso
var nevada: IsoNNevada
var _blanco := 0.0
var _ancha := 0.0
var _afloja := 1.0 ## sin píxeles, si el aparato no llega se dibuja un poco más chico
var _cuadros := 0
var _mide := 0.0
var _pie := Vector2(999, 999)
var _pie_l := 1.0

func menu() -> Array: return DESDE.map(func(s): return [s]) + [["PÍXELES: " + ("SÍ" if pixeles else "NO")]]
func opciones() -> Array: var s := Vector2(get_tree().root.size); var e: float = hud.e; return range(menu().size()).map(func(i): return Rect2(s.x / 2 + (-152 if i % 2 == 0 else 4) * e, s.y * 0.50 + (i / 2) * 19 * e, 148 * e, 17 * e))

func _ready() -> void:
	dialogos = JSON.parse_string(FileAccess.get_file_as_string("res://iso_nave/datos/dialogos.json")); var g := ConfigFile.new(); if g.load(GUSTOS) == OK: vista = clampi(int(g.get_value("camara", "vista", 0)), 0, 2); pixeles = bool(g.get_value("camara", "con_pixeles", true))
	Iso5Cuerpo._mat = ShaderMaterial.new(); Iso5Cuerpo._mat.shader = load("res://iso_nave/shaders/cuerpo.gdshader")
	vp = SubViewport.new(); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.own_world_3d = true; vp.positional_shadow_atlas_size = 2048; vp.positional_shadow_atlas_quad_0 = Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_4; vp.positional_shadow_atlas_quad_1 = Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_4; vp.positional_shadow_atlas_quad_2 = Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_4; vp.positional_shadow_atlas_quad_3 = Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_4; add_child(vp)
	cam = Camera3D.new(); vp.add_child(cam); cam.rotation_degrees = Vector3(Iso5Ajustes.ANGULO, IsoNAjustes.GIRO, 0)
	var a := Environment.new(); a.background_mode = Environment.BG_COLOR; a.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; a.tonemap_mode = Environment.TONE_MAPPER_LINEAR; cam.environment = a
	final = ShaderMaterial.new(); final.shader = load("res://iso_nave/shaders/final.gdshader")
	mundo = IsoNMundo.new(); mundo.ambiente = a; mundo.final = final; vp.add_child(mundo); mundo.arma(cam.basis)
	var t := vp.get_texture(); var q := {"chico": t, "chicos": t, "nube": mundo.nube, "der": cam.basis.x, "arr": cam.basis.y, "mira": -cam.basis.z}; for k in q: final.set_shader_parameter(k, q[k])
	chispas = Iso5Chispas.new(); chispas.mundo = mundo; vp.add_child(chispas); chispas.custom_aabb = AABB(Vector3(-50, -50, -50), Vector3(300, 250, 1000)); _fogon = OmniLight3D.new(); _fogon.light_color = Color("ffc878"); _fogon.omni_range = 8.0; _fogon.light_energy = 0.0; vp.add_child(_fogon); son = IsoNSonidos.new(); add_child(son)
	var c := CanvasLayer.new(); add_child(c); _rect = ColorRect.new(); _rect.set_anchors_preset(Control.PRESET_FULL_RECT); _rect.mouse_filter = Control.MOUSE_FILTER_IGNORE; _rect.material = final; c.add_child(_rect)
	tomero = IsoSTomero.new(); tomero.j = self; vp.add_child(tomero); tomero.carga("../../iso_nave/modelos/tomero", Iso5Tomero.REPITEN); tomero.arma = tomero.mallas.filter(func(m): return String(m.name).begins_with("escopeta"))[0]; tomero.fal = tomero.mallas.filter(func(m): return String(m.name).begins_with("fal"))[0]
	hilux = IsoNHilux.new(); vp.add_child(hilux); hilux.arma(self); historia = IsoNHistoria.new(); add_child(historia); historia.arma(self); nevada = IsoNNevada.new(); vp.add_child(nevada); nevada.arma(self); _suelo = IsoSPiso.new(); _suelo.cuesta = true; vp.add_child(_suelo); _suelo.arma(self)
	controles = IsoNControles.new(); controles.j = self; c.add_child(controles); hud = IsoNHud.new(); hud.j = self; c.add_child(hud)
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; Input.emulate_touch_from_mouse = false; Input.emulate_mouse_from_touch = false
	if adentro: _entra()
	else: _pone_pixeles(pixeles); empieza_en(0); hud._cap_t = 99.0; _tiempos.clear()
	(func(): listo.emit()).call_deferred()
# ---------- lo que va y viene con el resto del juego ----------
func _entra() -> void:
	pixeles = true; titulo = 0.0; _pone_pixeles(true); son.con_musica(trae.get("musica", true)); var s: Dictionary = trae.get("sigue", {}); _llego = clampi(int(s.get("desde", 0)), 0, DESDE.size() - 1); empieza_en(_llego); guardo.emit(estado())
	if s.has("desde"): hud._cap_t = 99.0
func lleva() -> Dictionary: return {"vida": tomero.vida, "escopeta": true, "fal": true}
func estado() -> Dictionary: return {"capitulo": 9, "donde": ["LA SUBIDA", "DE NOCHE", "EL ALUD", "A PIE", "EL DRON", "EL VIENTO BLANCO", "EL FILO"][maxi(0, _llego)], "desde": maxi(0, _llego)}
## En qué parte está, por lo que lleva andado.
func _por_donde() -> int: var z: float = historia._camino if historia.va < IsoNHistoria.BAJAN else tomero.pos.y; return (0 if z > 505.0 else 1 if z > 340.0 else 2) if historia.va < IsoNHistoria.BAJAN else 6 if historia.va == IsoNHistoria.FILO or z < 48.0 else 5 if z < 117.0 else 4 if z < 200.0 else 3
func _va_guardando() -> void:
	if _termina and final_t >= 1.0 and not _aviso: _aviso = true; termino.emit(lleva()); return
	if _muerto <= 0.0 and not _fundiendo and not _termina and _por_donde() > _llego: _llego = _por_donde(); guardo.emit(estado())

func empieza_en(cual: int) -> void:
	_desde = cual; for z in poseidos: z.queue_free()
	poseidos.clear(); _tiempos.clear(); _callar.clear(); hud._dice = []; hud._cartel_t = 0.0; hud._ayuda_t = 0.0; hud._cap_t = 99.0; _fundiendo = false; apuntando = false; final_t = 0.0; _termina = false; _muerto = 0.0; _negro = 1.0; _blanco = 0.0
	_hechos = {}; for q in [["radio", 1], ["noche", 2], ["helados", 4], ["dron_ya", 5], ["dron", 5], ["viento", 6]]: if cual >= q[1]: _hechos[q[0]] = true
	tomero.vida = Iso5Ajustes.VIDAS; tomero.cargada = 2; tomero.cartuchos = 24; tomero.balas = 30; tomero.con_fal = false; tomero.estado = "libre"; tomero.agachado = false; tomero.torcido = 0.0; tomero._agarra = null; tomero._rafaga = 0; tomero.ahora = ""; mundo.borra_huellas(); _suelo.limpia(); historia.desde(cual); nevada.ya(historia.nieva()); _mide_pantalla(); foco = _adonde(); _ancha = 1.0 if historia.ancha() else 0.0; _mide_pantalla()
	son.musica("res://musica/tunuyan.mp3" if cual == 0 else "res://musica/noche.mp3", 0.34)
func termina() -> void: _termina = true

# ---------- la pantalla ----------
func _pone_pixeles(si: bool) -> void: pixeles = si; mundo.pixeles(si); final.set_shader_parameter("liso", 0.0 if si else 1.0); vp.msaa_3d = Viewport.MSAA_DISABLED if si else Viewport.MSAA_2X; var c := ConfigFile.new(); c.set_value("camara", "vista", vista); c.set_value("camara", "con_pixeles", pixeles); c.save(GUSTOS); _mide_pantalla()
func _mide_pantalla() -> void:
	if not hud: return
	var s := Vector2(get_tree().root.size); var dedos := controles.dedos; _medida = s; _base = maxf(1.0, roundf(s.y / (Iso5Ajustes.ALTO_CELU if dedos else Iso5Ajustes.ALTO)))
	var k := _base * lerpf(Iso5Ajustes.VISTAS[int(minf(_paso_zoom, 1.99))], Iso5Ajustes.VISTAS[mini(int(_paso_zoom) + 1, 2)], fmod(minf(_paso_zoom, 1.99), 1.0)); k = lerpf(k, _base / IsoNAjustes.ANCHA, smoothstep(0.0, 1.0, _ancha))
	if pixeles: escala = maxf(1.0, roundf(k)); ppm = Iso5Ajustes.PPM
	else: escala = _afloja; ppm = Iso5Ajustes.PPM * k / escala
	var t := Vector2i((s / escala).ceil()) + Vector2i(4, 4); t += t % 2; if vp.size != t: vp.size = t
	if cam.projection == Camera3D.PROJECTION_ORTHOGONAL: cam.size = t.y / ppm; cam.near = 1.0; cam.far = 90.0
	hud.e = maxf(1.0, roundf(s.y / (290.0 if dedos else 330.0))); for q in [["pantalla", s], ["tam", Vector2(t)], ["escala", escala], ["ppm", ppm], ["unidad", maxf(1.0, k if not pixeles else escala)]]: final.set_shader_parameter(q[0], q[1])
func acerca(n: int) -> void: n = clampi(n, 0, 2); if n != vista: vista = n; son.toca("elige", 0.25); _pone_pixeles(pixeles)
func _zoom(dt: float) -> void:
	_apunto -= dt; if tomero.apunta: _apunto = 0.9
	var meta := 0 if historia.mira_a != null or titulo > 0.0 else mini(vista, 1) if _apunto > 0.0 else vista; var va := move_toward(_paso_zoom, meta, dt / Iso5Ajustes.ACERCA); var an := move_toward(_ancha, 1.0 if historia.ancha() else 0.0, dt / 2.2)
	if va != _paso_zoom or an != _ancha: _paso_zoom = va; _ancha = an; _mide_pantalla()
func en_pantalla(p: Vector3) -> Vector2: var d := p - foco; return get_tree().root.size / 2.0 + Vector2(d.dot(cam.basis.x), -d.dot(cam.basis.y)) * ppm * escala
func al_suelo(d: Vector2) -> Vector2:
	var x := Vector2(cam.basis.x.x, cam.basis.x.z); var f := Vector2(-cam.basis.z.x, -cam.basis.z.z).normalized(); return (x * d.x + f * (-d.y / sin(deg_to_rad(-Iso5Ajustes.ANGULO)))).normalized() * d.length()

# ---------- lo que piden los demás ----------
func despues(s: float, que: Callable) -> void: _tiempos.append([s, que])
func al_callar(que: Callable) -> void: _callar.append(que)
func funde(que: Callable) -> void: _fundido = que; _fundiendo = true
func sacude(f: float) -> void: _tiembla = maxf(_tiembla, f)
func duele() -> void: _dolor = 0.55; sacude(2.0)
func traza(a: Vector3, b: Vector3) -> void: var n := int(a.distance_to(b) / 1.1); for i in range(1, n): chispas.salta(a.lerp(b, float(i) / n), 1, Color("ffe9b0"), 0.05, Vector3.UP, 0.05, 1.2, 0.0)
func amigos() -> Array: return historia.amigos.filter(func(q): return q.sigue)
func presa(z: Iso5Poseido) -> Node3D:
	if historia.maneja(): return tomero
	var m: Node3D = tomero; var d := z.pos.distance_to(tomero.pos) - 2.5
	if not z.estado in ["quieto", "duda"]: for q in amigos(): var l: float = z.pos.distance_to(q.pos); if l < d: d = l; m = q
	return m
func fogonazo(p: Vector3) -> void: _fogon.position = p; _fogon_t = 0.09
func ruido(p: Vector2, r: float, dt: float) -> void: for z in poseidos: z.oye(p, r, dt)
func perdio() -> void: _muerto = 0.01
func murio(z: Iso5Poseido) -> void: despues(1.2, func() -> void: if is_instance_valid(z): _suelo.charco(z.pos))
func dice(k: String) -> void: if not _hechos.has(k): _hechos[k] = true; hud.decir(dialogos[k])
# ---------- el sigilo (lo que preguntan las clases de iso_sigilo/) ----------
func hay_sigilo() -> bool: return historia.va == IsoNHistoria.PIE
func puede_ahorcar() -> bool: return hay_sigilo() and tomero.de_espaldas() != null
func va_a_mirar(z: IsoSPoseido) -> bool: return poseidos.filter(func(q): return q != z and q.vivo() and q.estado == "duda" and q._busca.distance_to(z._busca) < 4.0).size() < IsoSAjustes.VAN
func suena(_p: Vector2) -> bool: return false
func golpearon(_p: Vector2) -> void: pass
func larga_botella(_no: bool) -> void: pass
func como_se_hace() -> String: return "Agachado podés pasar al lado de los que están bajo la nieve sin despertarlos. Un tiro los levanta." + (" [%s]" % ("B" if controles.palanca else "C") if not controles.dedos else "")
## La noche, el farol del pibe, el fogonazo y la luz del dron.
func _mide_luz() -> void:
	var d := historia.dron; var f: float = historia.farol * 0.9 * maxf(0.0, 1.0 - historia._farol.position.distance_to(tomero.position) / IsoNAjustes.FAROL)
	luz_de_tomero = 1.0 if _fogon_t > 0.0 or d.activo and d.foco.distance_to(tomero.pos) < IsoNAjustes.DRON_RADIO else clampf(IsoNAjustes.NOCHE + f, 0.0, 1.0)
func _accion() -> Array:
	if puede_ahorcar(): return [tomero.de_espaldas().position + Vector3(0, 1.5, 0), 9.0, "MATAR", tomero.ahorca]
	var m := []; var d := 1e9; for l in historia.lugares(): var e := Vector2(l[0].x, l[0].z).distance_to(tomero.pos); if e < l[1] and e < d: d = e; m = l
	return m
func accion_texto() -> String: var a := _accion(); return a[2] if a and tomero.estado == "libre" and not hud.hablando() else ""
func accion_donde() -> Vector3: var a := _accion(); return a[0] if a else Vector3.ZERO

# ---------- lo que pide el jugador ----------
func pausar() -> void: if titulo <= 0.0 and _muerto <= 0.0: _pausa(true)
func _pausa(si: bool) -> void: pausado = si; controles.nada(); AudioServer.set_bus_mute(0, si)
func toco(donde := Vector2(-1, -1)) -> bool:
	if pausado: _pausa(false); return true
	if historia.cine.tapa(): historia.cine.toca(); return true
	if titulo > 0.0:
		if _arranco or _negro > 0.6: return true
		var o := opciones(); if donde.x >= 0.0: elegido = -1; for i in o.size(): if o[i].grow(3).has_point(donde): elegido = i
		if elegido < 0: elegido = 0; return true
		son.toca("elige", 0.6); if elegido == DESDE.size(): _pone_pixeles(not pixeles); return true
		_arranco = true; return true
	if adentro and final_t > 0.0: return true
	if final_t > 0.0: if final_t > 1.6: _camara_de_siempre(); titulo = 1.0; _arranco = false; elegido = 0; empieza_en(0); hud._cap_t = 99.0; _tiempos.clear()
	if final_t > 0.0: return true
	if donde.x >= 0.0 and historia.va == IsoNHistoria.PIE and hud.caja_arma().has_point(donde): boton("cambia"); return true
	if hud.hablando() and (donde.x < 0.0 or Rect2(hud.size * Vector2(0.28, 0.55), hud.size * Vector2(0.44, 0.4)).has_point(donde)): hud.sigue(); return true
	return false
func boton(b: String) -> void:
	if b == "lupa": acerca((vista + 1) % 3); return
	if b == "pixeles" and adentro: return # el juego va con píxeles (lo eligió Cris)
	if b == "pixeles": _pone_pixeles(not pixeles); son.toca("elige", 0.4); if titulo <= 0.0: hud.cartel("CON PÍXELES" if pixeles else "SIN PÍXELES")
	if b == "mudo": AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0)); return
	if titulo > 0.0 or _muerto > 0.0 or _fundiendo: return
	if historia.maneja() and b in ["tira", "golpe", "accion", "salta"]: historia.tira()
	if historia.maneja() or historia.quieta(): return
	if tomero.estado == "agarrado": tomero.forcejea(); return
	if b in ["golpe", "ataca"] and puede_ahorcar(): tomero.ahorca(); return
	match b:
		"tira":
			if tomero.apunta: tomero.dispara()
			else: _tira_rapido()
		"golpe": tomero.golpea()
		"salta": tomero.empuja()
		"agacha": tomero.agachado = not tomero.agachado
		"cambia": tomero.cambia()
		"accion": var a := _accion(); if a: a[3].call()
func _tira_rapido() -> void:
	var m := _cercano(tomero.alcance() * 0.8, 0.9); if m: tomero.mira = (m.pos - tomero.pos).normalized()
	tomero.abre = tomero._bien() * 1.7; tomero.dispara()
func primera_mira() -> Vector2:
	var d := tomero.mira; var z := _cercano(10.0, 9.0); if z: d = (z.pos - tomero.pos).normalized()
	return Vector2(Vector3(d.x, 0, d.y).dot(cam.basis.x), -Vector3(d.x, 0, d.y).dot(cam.basis.y)).normalized()
func _cercano(r: float, abre: float) -> Iso5Poseido:
	var m: Iso5Poseido = null
	for z in poseidos: if z.vivo() and not z.caido() and z.estado != "helado": var l := z.pos.distance_to(tomero.pos); if l < r and absf(angle_difference(tomero.mira.angle(), (z.pos - tomero.pos).angle())) < abre and mundo.corta(tomero.pos, z.pos) > 0.98: r = l; m = z
	return m
func _apunta() -> Vector2:
	var a := al_suelo(controles.apunta).normalized(); mira_lejos = 6.0
	if not controles.dedos and not controles.palanca and not apuntando:
		var m := (controles.raton - get_tree().root.size / 2.0) / (ppm * escala); var p := foco + cam.basis.x * m.x - cam.basis.y * m.y; var h := tomero.position.y + 1.1; p += -cam.basis.z * ((p.y - h) / cam.basis.z.y); var d := Vector2(p.x, p.z) - tomero.pos; mira_lejos = clampf(d.length(), 1.2, tomero.alcance()); return d.normalized() if d.length() > 0.2 else a
	var mejor := 0.3; var s := a
	for z in poseidos: if z.vivo() and not z.caido() and z.estado != "helado": var d := z.pos - tomero.pos; var f := absf(angle_difference(a.angle(), d.angle())); if d.length() < tomero.alcance() and f < mejor: mejor = f; s = d.normalized(); mira_lejos = d.length()
	return s

func _process(dt: float) -> void:
	if pausado: hud.queue_redraw(); return
	dt = minf(dt, 0.05); reloj_ += dt; _calidad(dt); if Vector2(get_tree().root.size) != _medida: _mide_pantalla()
	for q in _tiempos.duplicate(): q[0] -= dt; if q[0] <= 0.0: _tiempos.erase(q); if q[1].is_valid(): q[1].call()
	if titulo > 0.0:
		_negro = move_toward(_negro, 0.0, dt * 0.8); if _arranco: titulo -= dt * 1.4
		if titulo <= 0.0: empieza_en(elegido)
	elif _muerto > 0.0:
		_muerto += dt; _negro = clampf((_muerto - 2.0) / 1.2, 0, 1)
		if _muerto > 3.6: _otra_vez()
	elif _fundiendo:
		_negro = move_toward(_negro, 1.0, dt * 1.1)
		if _negro >= 1.0: _fundiendo = false; _fundido.call()
	elif _termina and adentro: _negro = move_toward(_negro, 1.0, dt * 0.7)
	else: _negro = move_toward(_negro, 0.0, dt * 0.9)
	if _termina: final_t += dt * 0.6
	if adentro: _va_guardando()
	if not hud.hablando() and not _callar.is_empty(): var c := _callar; _callar = []; for q in c: q.call()
	_mide_luz(); controles.lee(dt); var libre := titulo <= 0.0 and _muerto <= 0.0 and not _fundiendo; var q := al_suelo(controles.mueve) if libre else Vector2.ZERO; var al := Vector2.ZERO
	if historia.maneja():
		if titulo <= 0.0: hilux.maneja(q, dt)
		if libre and controles.apreta(): historia.tira()
	else:
		if historia.quieta(): q = Vector2.ZERO
		if historia.guia != null: q = (historia.guia as Vector2 - tomero.pos).limit_length(1.0); if q.length() < 0.3: q = Vector2.ZERO
		if libre and not historia.quieta() and controles.apunta != Vector2.ZERO: al = _apunta()
		if tomero.visible: _camina(q, al, dt)
	for o in historia.amigos: if o.visible: o.avanza(dt)
	for z in poseidos: z.avanza(dt)
	if titulo <= 0.0: historia.avanza(dt); historia.dron.avanza(dt)
	else: hilux.alumbra(dt, 0.0); hilux.apuntan(dt)
	mundo.avanza(dt, Vector2(foco.x, foco.z)); chispas.avanza(dt); _zoom(dt); _camara(dt, al); nevada.avanza(dt, historia.nieva(), _blanco); _suelo.avanza(dt); hud.avanza(dt); son.oye = tomero.pos
func _otra_vez() -> void: var z := tomero.pos.y; empieza_en(_desde if historia.maneja() and z > 505.0 else 1 if historia.maneja() else 5 if z < 116.0 else 4 if z < 199.0 else 3)
func _camina(q: Vector2, al: Vector2, dt: float) -> void:
	var honda := mundo.honda(tomero.pos); if tomero.v.length() > 0.8: rumbo = rumbo.slerp(tomero.v.normalized(), minf(1.0, dt * 1.6)) if rumbo.dot(tomero.v.normalized()) > -0.95 else tomero.v.normalized()
	tomero.mueve(q.limit_length(1.0) * (1.0 - IsoNAjustes.HONDA_FRENA * honda - 0.12 * _blanco), controles.corre and not tomero.agachado and historia.guia == null, al, dt); tomero.avanza(dt)
	if _pie.distance_to(tomero.pos) > 0.34: _pie_l = -_pie_l; var m := tomero.v.normalized(); mundo.pisa_nieve(tomero.pos + Vector2(-m.y, m.x) * 0.12 * _pie_l, 0.14, 0.85); _pie = tomero.pos; if tomero.v.length() > 2.0: chispas.salta(tomero.position + Vector3(0, 0.12, 0), 2, Color("8c9ac4"), 1.2, Vector3(-m.x * 0.4, 0.9, -m.y * 0.4), 0.5, 1.6)

# ---------- la cámara ----------
func _adonde() -> Vector3:
	if historia.mira_a != null: return historia.mira_a
	if historia.maneja(): var p := hilux.pos + hilux.v * 0.42 + mundo.rumbo(hilux.pos.y) * 3.0; return Vector3(p.x, mundo.alto(p.x, p.y) + 0.8, p.y)
	return Vector3(tomero.pos.x, mundo.alto(tomero.pos.x, tomero.pos.y) + 0.8, tomero.pos.y)
func _camara_de_siempre() -> void: cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.rotation_degrees = Vector3(Iso5Ajustes.ANGULO, IsoNAjustes.GIRO, 0); cam.cull_mask = 0xFFFFB; final.set_shader_parameter("suelta", 0.0); _mide_pantalla(); foco = _adonde()
func _camara(dt: float, al: Vector2) -> void:
	_dolor = move_toward(_dolor, 0.12 if tomero.vida <= 2 and tomero.vida > 0 and not historia.maneja() else 0.0, dt * 0.8); final.set_shader_parameter("dolor", _dolor); final.set_shader_parameter("negro", _negro); _fogon_t -= dt; _fogon.light_energy = 4.0 if _fogon_t > 0.0 else 0.0
	var s: Variant = historia.vuelo()
	if s != null:
		if cam.projection == Camera3D.PROJECTION_ORTHOGONAL: cam.projection = Camera3D.PROJECTION_PERSPECTIVE; cam.fov = 42.0; cam.near = 0.3; cam.far = 1800.0; cam.cull_mask = 0xFFFFF; mundo.todo_a_la_vista(); mundo.mat_cosa.set_shader_parameter("jugador", Vector3(0, -900, 0)); vista_nave()
		cam.transform = s; final.set_shader_parameter("suelta", 1.0); final.set_shader_parameter("corre", Vector2.ZERO); _luces_aire(true); return
	if cam.projection != Camera3D.PROJECTION_ORTHOGONAL: _camara_de_siempre()
	var mas := al * minf(4.2 if tomero.con_fal else 3.0, mira_lejos * 0.45); var a := _adonde() + Vector3(mas.x, 0, mas.y)
	foco = foco.lerp(a, 1.0 - exp(-dt * (2.2 if historia.mira_a != null else 3.4 if historia.maneja() else 4.5))); _tiembla = move_toward(_tiembla, 0.0, dt * 14.0)
	var ve := foco + (cam.basis.x * randf_range(-1, 1) + cam.basis.y * randf_range(-1, 1)) * _tiembla / Iso5Ajustes.PPM; var x := ve.dot(cam.basis.x) * ppm; var y := ve.dot(cam.basis.y) * ppm; var fx := floorf(x); var fy := floorf(y)
	cam.position = ve - cam.basis.x * ((x - fx) / ppm) - cam.basis.y * ((y - fy) / ppm) + cam.basis.z * 46.0; final.set_shader_parameter("corre", Vector2(x - fx, -(y - fy))); final.set_shader_parameter("centro", ve)
	var pe := (hilux.position if historia.maneja() else tomero.position) + Vector3(0, 1.0, 0); mundo.mat_cosa.set_shader_parameter("jugador", pe); mundo.mat_cosa.set_shader_parameter("abre", 3.2 if historia.maneja() else 1.7); _luces_aire(false)
func vista_nave() -> void: for m: MeshInstance3D in historia.vista.find_children("*", "MeshInstance3D", true, false): (m.material_override as ShaderMaterial).set_shader_parameter("nave", historia.nave.global_position)
## Lo que se ve de las luces en el aire: los faros, el freno, el dron y la ventana del refugio.
func _luces_aire(nada: bool) -> void:
	var p := PackedVector4Array(); var d := PackedVector4Array(); var c := PackedVector3Array(); var f := PackedVector4Array(); var fc := PackedVector3Array(); p.resize(3); d.resize(3); c.resize(3); f.resize(8); fc.resize(8); var S := get_tree().root.size
	if not nada:
		var H := hilux; var h := H.hacia(); for i in 2: var o := H.to_global(Vector3(2.3, 0.98, 0.57 * (i * 2 - 1))); p[i] = Vector4(o.x, o.y, o.z, H.faros); d[i] = Vector4(h.x, h.y, h.z, 0.88); c[i] = Vector3(1.0, 0.80, 0.50) * 0.62; _halo(f, fc, i, o, 34.0, H.faros * 0.8, Vector3(1.0, 0.86, 0.6))
		for i in 2: _halo(f, fc, 2 + i, H.to_global(Vector3(-2.4, 0.9, 0.66 * (i * 2 - 1))), 26.0, H.faros * (0.45 + 0.6 * H._frena), Vector3(1.0, 0.10, 0.06))
		var D: IsoNDron = historia.dron; if D.activo: var z := D.haz(); var k := D.color(); p[2] = Vector4(z[0].x, z[0].y, z[0].z, 1.0); d[2] = Vector4(z[1].x, z[1].y, z[1].z, 0.957); c[2] = Vector3(k.r, k.g, k.b) * 0.9; _halo(f, fc, 4, z[0], 40.0, 0.9, Vector3(k.r, k.g, k.b))
		var r: Array = mundo.mapa.refugio; var v := Vector2(r[0], r[1]) + Vector2(-1.3, 2.1).rotated(-0.62); _halo(f, fc, 5, Vector3(v.x, mundo.alto(v.x, v.y) + 1.0, v.y), 60.0, 0.75, Vector3(1.0, 0.55, 0.2))
		_halo(f, fc, 6, _fogon.position, 70.0, 0.9 if _fogon_t > 0.0 else 0.0, Vector3(1.0, 0.75, 0.4))
	if not nada and historia.farol > 0.01: _halo(f, fc, 7, historia._farol.position, 90.0 + 70.0 * _blanco, historia.farol * (0.62 + 0.25 * _blanco), Vector3(1.0, 0.66, 0.30))
	for q in [["cono", p], ["conod", d], ["conoc", c], ["faros", f], ["faroc", fc]]: final.set_shader_parameter(q[0], q[1])
func _halo(f: PackedVector4Array, c: PackedVector3Array, i: int, p: Vector3, r: float, cuanto: float, k: Vector3) -> void: var s := en_pantalla(p); if Rect2(Vector2.ZERO, _medida).grow(300).has_point(s): f[i] = Vector4(s.x, s.y, r, cuanto); c[i] = k

## Si el aparato no llega: sin píxeles, se dibuja más chico; después, sombras más livianas.
func _calidad(dt: float) -> void:
	_mide += dt; _cuadros += 1; if _mide < 3.0: return
	var fps := _cuadros / _mide; _mide = 0.0; _cuadros = 0; if fps > 40.0: return
	if not pixeles and _afloja < 2.0: _afloja = minf(2.0, _afloja + 0.35); _mide_pantalla()
	elif fps < 32.0: nevada.menos = 0.5; final.set_shader_parameter("pasos", 4); RenderingServer.directional_shadow_atlas_set_size(1024, true); vp.positional_shadow_atlas_size = 1024
