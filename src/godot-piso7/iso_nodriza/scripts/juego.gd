extends Node
## El Cap. 11, "La nave": la batalla adentro de la nave nodriza. Lo abre scripts/juego.gd (con `adentro`); sola (iso_nodriza/juego.tscn) tiene un menú para empezar en cada parte. Tomero y Josefa la sabotean cada uno por su lado, sin verse.
## Arma el lugar, mueve la cámara, reparte los pedidos del jugador y dibuja. La historia está en historia.gd; las armas y los controles son los del Cap. 5 (iso_cap5/); el sigilo y los zombies, los de iso_sigilo/. Este juego no hereda de su sigilo.gd, así que contesta él lo que le preguntan.

signal guardo(estado: Dictionary) ## llegó a algo: es el momento de guardar la partida
signal termino(lleva: Dictionary) ## terminó: con qué se va
signal listo ## ya está todo armado y se puede ver

class SinPerro extends RefCounted: # acá no va, pero los controles preguntan por él
	var pos := Vector2(-999, -999)
	func orden() -> String: return ""
	func manda() -> void: pass

const GUSTOS := "user://iso-nodriza.cfg"
var mundo: IsoMMundo
var reloj_ := 0.0 ## para lo que dicen los voluntarios
var tomero: Iso5Tomero ## el que se maneja ahora: Tomero o Josefa. Se llama así porque así lo buscan los poseídos y los controles
var tom: Iso5Tomero
var jos: IsoMJosefa ## vestida, con el arma de plasma
var des: IsoMJosefa ## recién salida del tubo
var perro := SinPerro.new()
var historia: IsoMHistoria
var poseidos: Array[Iso5Poseido] = []
var balas: IsoMBalas
var chispas: Iso5Chispas
var son: IsoMSonidos
var hud: IsoMHud
var controles: IsoMControles
var cam: Camera3D
var cam_luz: Camera3D
var vp: SubViewport ## el color
var vl: SubViewport ## la luz
var va: SubViewport ## el aire
var final: ShaderMaterial
var mat_aire: ShaderMaterial
var dialogos: Dictionary
var rumbo := Vector2(1, 0)
var foco := Vector3.ZERO
var escala := 2.0
var titulo := 1.0
var acaba := 0.0
var final_t := 0.0
var elegido := 0
var pausado := false
var adentro := false ## la abrió el juego: sin menú, y al terminar avisa
var trae := {} ## capitulo, musica y "sigue": lo de guardo
var _anotado := "" ## lo último que se guardó
var _aviso := false
var apuntando := false
var mira_lejos := 6.0
var vista := 0
var guarda := {} ## lo que ya se rompió de la parte donde está: no se vuelve a hacer si lo matan
var negro := 1.0
var _paso_zoom := 0.0
var _apunto := 0.0
var _base := 2.0
var _arranco := false
var _hechos := {}
var _tiempos: Array = []
var _callar: Array = []
var _tiembla := 0.0
var _dolor := 0.0
var _muerto := 0.0
var _termina := false
var _medida := Vector2.ZERO
var _parte := 0
var _fundido := Callable()
var _fundiendo := 0.0 ## velocidad a la que se va a negro
var _destellos: Array = []
var _fina := 2.0
var _lento := 0.0
var _cuadros := 0
var _mide := 0.0
var luz_de_tomero := 1.0 ## cuánto se lo ve, de 0 a 1
var apunta_botella := false ## acá no hay botellas
var _suelo: IsoMPiso
var _lin := 0.0
var _negro: float: ## con el nombre que usan las clases de iso_sigilo/
	get: return negro
var _gira := 0.0 ## cuánto se inclina la cámara

func menu() -> Array: return IsoMAjustes.ORDEN.map(func(k): return [IsoMAjustes.NOMBRES[k]])
func opciones() -> Array: var s := Vector2(get_tree().root.size); var e: float = hud.e; return range(menu().size()).map(func(i): return Rect2(s.x / 2 + (-152 if i % 2 == 0 else 4) * e, s.y * 0.50 + (i / 2) * 19 * e, 148 * e, 17 * e))

func _ready() -> void:
	dialogos = JSON.parse_string(FileAccess.get_file_as_string("res://iso_nodriza/datos/dialogos.json")); var g := ConfigFile.new(); if g.load(GUSTOS) == OK: vista = clampi(int(g.get_value("camara", "vista", 0)), 0, 2)
	vp = SubViewport.new(); vp.own_world_3d = true; vl = SubViewport.new(); va = SubViewport.new(); va.disable_3d = true
	for v in [vp, vl, va]: v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; v.msaa_3d = Viewport.MSAA_DISABLED; v.positional_shadow_atlas_size = 0; add_child(v)
	cam = Camera3D.new(); vp.add_child(cam); vl.world_3d = vp.find_world_3d(); cam_luz = Camera3D.new(); vl.add_child(cam_luz)
	for c in [cam, cam_luz]: c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.near = 1.0; c.far = 80.0; c.rotation_degrees = Vector3(Iso5Ajustes.ANGULO, Iso5Ajustes.GIRO, 0); var a := Environment.new(); a.background_mode = Environment.BG_COLOR; a.background_color = Color.BLACK; a.tonemap_mode = Environment.TONE_MAPPER_LINEAR; c.environment = a
	cam.cull_mask = 1; cam_luz.cull_mask = 2; mundo = IsoMMundo.new(); vp.add_child(mundo); mundo.arma(cam.basis)
	Iso5Cuerpo._mat = mundo.material("cuerpo"); mat_aire = mundo.material("aire"); final = ShaderMaterial.new(); final.shader = load(IsoMMundo.SH % "final")
	chispas = Iso5Chispas.new(); chispas.mundo = mundo; vp.add_child(chispas); chispas.multimesh.mesh.surface_set_material(0, mundo.material("chispa")); chispas.layers = 3; chispas.custom_aabb = AABB(Vector3(-5, -5, -5), Vector3(95, 20, 95)); balas = IsoMBalas.new(); vp.add_child(balas); balas.arma(self); son = IsoMSonidos.new(); add_child(son)
	var r := ColorRect.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.material = mat_aire; va.add_child(r)
	for m in [final, mat_aire]: m.set_shader_parameter("chico", vp.get_texture()); m.set_shader_parameter("clara", vl.get_texture())
	final.set_shader_parameter("aire", va.get_texture()); mat_aire.set_shader_parameter("pasos", 12)
	var c := CanvasLayer.new(); add_child(c); var t := ColorRect.new(); t.set_anchors_preset(Control.PRESET_FULL_RECT); t.mouse_filter = Control.MOUSE_FILTER_IGNORE; t.material = final; c.add_child(t)
	tom = IsoSTomero.new(); tom.j = self; vp.add_child(tom); tom.carga("../../iso_nave/modelos/tomero", Iso5Tomero.REPITEN); tom.arma = tom.mallas.filter(func(m): return String(m.name).begins_with("escopeta"))[0]; tom.fal = tom.mallas.filter(func(m): return String(m.name).begins_with("fal"))[0]
	jos = IsoMJosefa.new(); des = IsoMJosefa.new(); for q in [[jos, "josefa"], [des, "josefa-tubo"]]: q[0].j = self; vp.add_child(q[0]); q[0].viste(q[1])
	for q in [tom, jos, des]: q.visible = false; for m in q.mallas: m.set_instance_shader_parameter("propio", 1.0)
	tomero = tom; historia = IsoMHistoria.new(); add_child(historia); historia.arma(self); _suelo = IsoMPiso.new(); vp.add_child(_suelo); _suelo.arma(self); mundo.reparte()
	controles = IsoMControles.new(); controles.j = self; c.add_child(controles); hud = IsoMHud.new(); hud.j = self; c.add_child(hud)
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; Input.emulate_touch_from_mouse = false; Input.emulate_mouse_from_touch = false; _mide_pantalla()
	if adentro: titulo = 0.0; son.con_musica(trae.get("musica", true)); _entra()
	else: empieza_en(0); al_menu()
	(func(): listo.emit()).call_deferred()
# ---------- lo que va y viene con el resto del juego ----------
func _entra() -> void:
	var s: Dictionary = trae.get("sigue", {}); var g: Variant = str_to_var(s.guarda) if s.has("guarda") else null; if g is Dictionary: guarda = g
	empieza_en(clampi(int(s.get("desde", 0)), 0, IsoMAjustes.ORDEN.size() - 1), true)
	if not s.has("desde"): hud.capitulo("CAPÍTULO 11", ["LA NAVE"]); for q in _tiempos: q[0] += 4.8 # que no hablen arriba del título
func lleva() -> Dictionary: return {}
func estado() -> Dictionary: return {"capitulo": 11, "donde": {"escudos": "LOS ESCUDOS", "tubo": "EL TUBO", "nidos": "LOS NIDOS", "energia": "LA ENERGÍA", "otro": "TOMERO", "nucleo": "EL NÚCLEO", "salida": "LA SALIDA"}[parte()], "desde": _parte, "guarda": var_to_str(guarda)}
## Se guarda al empezar cada parte y cada vez que se rompe algo.
func _va_guardando() -> void:
	if _muerto > 0.0 or _fundiendo > 0.0 or _termina: return
	var e := estado(); var a := "%s %s" % [e.desde, e.guarda]; if a != _anotado: _anotado = a; guardo.emit(e)
func al_menu() -> void: titulo = 1.0; _arranco = false; _termina = false; final_t = 0.0; _tiempos.clear(); _callar.clear(); hud.limpia()

## Pone a uno de los dos en su lugar y saca a los otros.
func encarna(quien: Iso5Tomero, p: Vector2, m := Vector2.RIGHT) -> void:
	for q in [tom, jos, des]: q.visible = q == quien; if q != quien: q.estado = "libre"; q._agarra = null
	tomero = quien; quien.pos = p; quien.mira = m; quien.v = Vector2.ZERO; quien.estado = "libre"; quien.ahora = ""; quien.position = Vector3(p.x, 0, p.y); quien.encara(m); quien.anima("quieto"); quien._empuje = Vector2.ZERO; quien._agarra = null; rumbo = m; apuntando = false
	mundo.baja(1.0, p, true); foco = _adonde(); mundo.pon("c_lin", Vector3(1.0, 0.86, 0.62) if quien == tom else Vector3(0.42, 0.92, 1.1))
func empieza_en(cual: int, otra_vez := false) -> void:
	_parte = cual; if not otra_vez: guarda = {}
	for z in poseidos: z.queue_free()
	poseidos.clear(); _tiempos.clear(); _callar.clear(); _destellos.clear(); balas.borra(); hud.limpia(); _suelo.limpia(); _fundiendo = 0.0; apuntando = false; final_t = 0.0; _termina = false; _muerto = 0.0; negro = 1.0; _gira = 0.0; _tiembla = 0.0; mundo.olvida()
	if not otra_vez: _hechos = {}
	for q in [tom, jos, des]: q.vida = Iso5Ajustes.VIDAS; q.agachado = false; q.torcido = 0.0; q._rafaga = 0; q.con_fal = false; q._luego = Callable()
	tom.cargada = 2; tom.cartuchos = maxi(tom.cartuchos if otra_vez else 0, 36); tom.balas = maxi(tom.balas if otra_vez else 0, 36); jos.calor = 0.0; historia.empieza(IsoMAjustes.ORDEN[cual])
func parte() -> String: return IsoMAjustes.ORDEN[_parte]
## Terminó una parte: corte a negro y la que sigue.
func siguiente() -> void: funde(func(): empieza_en(_parte + 1) if _parte + 1 < IsoMAjustes.ORDEN.size() else termina())
func termina() -> void: _termina = true

# ---------- la pantalla ----------
func _mide_pantalla() -> void:
	if not hud: return
	var s := Vector2(get_tree().root.size); _medida = s; _base = maxf(1.0, roundf(s.y / Iso5Ajustes.ALTO_DENTRO)); var n := mini(int(_paso_zoom), 1); escala = lerpf(_escala_de(n), _escala_de(n + 1), smoothstep(0.0, 1.0, _paso_zoom - n))
	var t := Vector2i((s / escala).ceil()) + Vector2i(4, 4); t += t % 2; if vp.size != t: vp.size = t
	var l := Vector2i(Vector2(t) * minf(_fina, escala)); if vl.size != l: vl.size = l
	var a := Vector2i(Vector2(t) * 0.5); if va.size != a: va.size = a
	cam.size = t.y / Iso5Ajustes.PPM; cam_luz.size = cam.size; mat_aire.set_shader_parameter("tam", Vector2(t)); mat_aire.set_shader_parameter("metros", Vector2(t) / Iso5Ajustes.PPM); hud.e = maxf(1.0, roundf(s.y / (290.0 if controles.dedos else 330.0))); for q in [["pantalla", s], ["tam", Vector2(t)], ["escala", escala]]: final.set_shader_parameter(q[0], q[1])
func _escala_de(n: int) -> float: return maxf(1.0, roundf(_base * Iso5Ajustes.VISTAS[n]))
func acerca(n: int) -> void: n = clampi(n, 0, 2); if n != vista: vista = n; son.toca("elige", 0.25); var c := ConfigFile.new(); c.set_value("camara", "vista", vista); c.save(GUSTOS)
func _zoom(dt: float) -> void:
	_apunto -= dt; if tomero.apunta: _apunto = 0.9
	var meta: int = historia.zoom() if historia.zoom() >= 0 else mini(vista, 1) if _apunto > 0.0 else vista; var z := move_toward(_paso_zoom, meta, dt / Iso5Ajustes.ACERCA); if z != _paso_zoom: _paso_zoom = z; _mide_pantalla()
func en_pantalla(p: Vector3) -> Vector2: var d := p - foco; return get_tree().root.size / 2.0 + Vector2(d.dot(cam.basis.x), -d.dot(cam.basis.y)) * Iso5Ajustes.PPM * escala
func al_suelo(d: Vector2) -> Vector2:
	var x := Vector2(cam.basis.x.x, cam.basis.x.z).normalized(); var f := Vector2(-cam.basis.z.x, -cam.basis.z.z).normalized(); return (x * d.x + f * (-d.y / sin(deg_to_rad(-Iso5Ajustes.ANGULO)))).normalized() * d.length()

# ---------- lo que piden los demás ----------
func despues(s: float, que: Callable) -> void: _tiempos.append([s, que])
func al_callar(que: Callable) -> void: _callar.append(que)
func funde(que: Callable, vel := 1.1) -> void: _fundido = que; _fundiendo = vel
func sacude(f: float) -> void: _tiembla = maxf(_tiembla, f)
func duele() -> void: _dolor = 0.55; sacude(2.0)
func traza(a: Vector3, b: Vector3) -> void: var n := int(a.distance_to(b) / 1.1); for i in range(1, n): chispas.salta(a.lerp(b, float(i) / n), 1, Color("ffe9b0"), 0.05, Vector3.UP, 0.05, 1.2, 0.0)
func amigos() -> Array: return historia.amigos.filter(func(q): return q.sigue)
func presa(z: Iso5Poseido) -> Node3D:
	var m: Node3D = tomero; var d := z.pos.distance_to(tomero.pos) - 2.0
	if not z.estado in ["quieto", "duda"]: for q in amigos(): var l: float = z.pos.distance_to(q.pos); if l < d and q.visible: d = l; m = q
	return m
func destello(p: Vector3, c: Color, r: float, cuanto: float) -> void: _destellos.append([p, c, r, cuanto, cuanto])
func fogonazo(p: Vector3) -> void: destello(p, Color(3.2, 2.3, 1.1), 7.0, 0.12)
func ruido(p: Vector2, r: float, dt: float) -> void: for z in poseidos: z.oye(p, r, dt)
func perdio() -> void: historia.perdio(); _muerto = 0.01
func murio(z: Iso5Poseido) -> void:
	historia.murio(z); if z is IsoSPoseido: despues(1.2, func() -> void: if is_instance_valid(z): _suelo.charco(z.pos))
func dice(k: String) -> void: if not _hechos.has(k): _hechos[k] = true; hud.decir(dialogos[k])
# ---------- el sigilo (lo que preguntan las clases de iso_sigilo/) ----------
func hay_sigilo() -> bool: return historia.hay_sigilo()
func puede_ahorcar() -> bool: return hay_sigilo() and tomero.de_espaldas() != null
func va_a_mirar(z: IsoSPoseido) -> bool: return poseidos.filter(func(q): return q != z and q.vivo() and q.estado == "duda" and q._busca.distance_to(z._busca) < 4.0).size() < IsoSAjustes.VAN
func suena(_p: Vector2) -> bool: return false
func golpearon(_p: Vector2) -> void: pass
func larga_botella(_no: bool) -> void: pass
## La penumbra, las luces de la nave que tiene cerca, los fogonazos y su linterna.
func _mide_luz() -> void:
	var l := IsoMAjustes.PENUMBRA + 0.2 * _lin; var a := Vector2(tomero.pos.x, tomero.pos.y)
	for q in _destellos: if Vector2(q[0].x, q[0].z).distance_to(a) < q[2] * 0.7: l += 0.8
	for q in mundo.alumbran(a).slice(0, 4): if (q[3] as Rect2).has_point(a): l += (q[2] as Color).get_luminance() * IsoMAjustes.ALUMBRA * maxf(0.0, 1.0 - Vector2(q[0].x, q[0].z).distance_to(a) / q[1])
	luz_de_tomero = move_toward(luz_de_tomero, clampf(l, 0.0, 1.0), 0.06)
func _accion() -> Array:
	if puede_ahorcar(): return [tomero.de_espaldas().position + Vector3(0, 1.5, 0), 9.0, "MATAR", tomero.ahorca]
	var m := []; var d := 1e9; for l in historia.lugares(): var e := Vector2(l[0].x, l[0].z).distance_to(tomero.pos); if e < l[1] and e < d: d = e; m = l
	return m
func accion_texto() -> String: var a := _accion(); return a[2] if a and tomero.estado == "libre" and not hud.hablando() and not historia.quieta() else ""
func accion_donde() -> Vector3: var a := _accion(); return a[0] if a else Vector3.ZERO
func suelta_enemigo(z: Iso5Poseido) -> Iso5Poseido: vp.add_child(z); poseidos.append(z); return z

# ---------- lo que pide el jugador ----------
func pausar() -> void: if titulo <= 0.0 and _muerto <= 0.0: _pausa(true)
func _pausa(si: bool) -> void: pausado = si; controles.nada(); AudioServer.set_bus_mute(0, si)
func toco(donde := Vector2(-1, -1)) -> bool:
	if pausado: _pausa(false); return true
	if titulo > 0.0:
		if _arranco or negro > 0.6: return true
		var o := opciones(); if donde.x >= 0.0: elegido = -1; for i in o.size(): if o[i].grow(3).has_point(donde): elegido = i
		if elegido < 0: elegido = 0; return true
		son.toca("elige", 0.6); _arranco = true; return true
	if final_t > 0.0 and adentro:
		if final_t > 1.6 and not _aviso: _aviso = true; termino.emit(lleva())
		return true
	if final_t > 0.0:
		if final_t > 1.6: elegido = 0; empieza_en(0); al_menu()
		return true
	if hud.foto_que.is_valid(): hud.guarda_foto(); return true
	if historia.saltea(): return true
	if donde.x >= 0.0 and tomero == tom and hud.caja_arma().has_point(donde) and not historia.quieta(): boton("cambia"); return true
	if hud.hablando() and (donde.x < 0.0 or Rect2(hud.size * Vector2(0.28, 0.55), hud.size * Vector2(0.44, 0.4)).has_point(donde)): hud.sigue(); return true
	return false
func boton(b: String) -> void:
	if b == "lupa": acerca((vista + 1) % 3); return
	if b == "mudo": AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0)); return
	if titulo > 0.0 or _muerto > 0.0 or _fundiendo > 0.0: return
	if historia.toca(b) or historia.quieta(): return
	if tomero.estado == "agarrado": tomero.forcejea(); return
	if b in ["golpe", "ataca"] and puede_ahorcar(): tomero.ahorca(); return
	match b:
		"tira":
			if tomero == des: return
			if tomero.apunta: tomero.dispara()
			else: _tira_rapido()
		"golpe": tomero.golpea()
		"salta": tomero.empuja()
		"agacha": tomero.agachado = not tomero.agachado
		"cambia": if tomero == tom: tomero.cambia()
		"accion": var a := _accion(); if a and accion_texto(): a[3].call()
func _tira_rapido() -> void:
	var m := _cercano(tomero.alcance() * 0.8, 0.9); if m: tomero.mira = (m.pos - tomero.pos).normalized()
	tomero.abre = tomero._bien() * 1.7; tomero.dispara()
func primera_mira() -> Vector2:
	var d := tomero.mira; var z := _cercano(10.0, 9.0); if z: d = (z.pos - tomero.pos).normalized()
	return Vector2(Vector3(d.x, 0, d.y).dot(cam.basis.x), -Vector3(d.x, 0, d.y).dot(cam.basis.y)).normalized()
func _cercano(r: float, abre: float) -> Iso5Poseido:
	var m: Iso5Poseido = null
	for z in poseidos: if z.vivo() and not z.caido() and z.estado != "cerrado": var l := z.pos.distance_to(tomero.pos); if l < r and absf(angle_difference(tomero.mira.angle(), (z.pos - tomero.pos).angle())) < abre and mundo.corta(tomero.pos, z.pos, 1.7) > (l - z.ancho - 0.35) / maxf(l, 0.1): r = l; m = z
	return m
func _apunta() -> Vector2:
	var a := al_suelo(controles.apunta).normalized(); mira_lejos = 6.0
	if not controles.dedos and not controles.palanca and not apuntando:
		var m := (controles.raton - get_tree().root.size / 2.0) / (Iso5Ajustes.PPM * escala); var p := foco + cam.basis.x * m.x - cam.basis.y * m.y; p += -cam.basis.z * ((p.y - 1.1) / cam.basis.z.y); var d := Vector2(p.x, p.z) - tomero.pos; mira_lejos = clampf(d.length(), 1.2, tomero.alcance()); return d.normalized() if d.length() > 0.2 else a
	var mejor := 0.3; var s := a
	for z in poseidos: if z.vivo() and not z.caido() and z.estado != "cerrado": var d := z.pos - tomero.pos; var f := absf(angle_difference(a.angle(), d.angle())); if d.length() < tomero.alcance() and f < mejor: mejor = f; s = d.normalized(); mira_lejos = d.length()
	return s

func _process(dt: float) -> void:
	if pausado: hud.queue_redraw(); return
	dt = minf(dt, 0.05); reloj_ += dt; _calidad(dt); if Vector2(get_tree().root.size) != _medida: _mide_pantalla()
	for q in _tiempos.duplicate(): q[0] -= dt; if q[0] <= 0.0: _tiempos.erase(q); if q[1].is_valid(): q[1].call()
	if titulo > 0.0:
		negro = move_toward(negro, 0.0, dt * 0.8); if _arranco: titulo -= dt * 1.4; negro = maxf(negro, 1.0 - titulo)
		if titulo <= 0.0: empieza_en(elegido)
	elif _muerto > 0.0:
		_muerto += dt; negro = clampf((_muerto - 2.0) / 1.2, 0, 1); if _muerto > 3.6: empieza_en(_parte, true)
	elif _fundiendo > 0.0:
		negro = move_toward(negro, 1.0, dt * _fundiendo); if negro >= 1.0: _fundiendo = 0.0; _fundido.call()
	elif not _termina: negro = move_toward(negro, historia.oscuro(), dt * (0.9 if historia.oscuro() < negro else 9.0))
	if _termina: final_t += dt * 0.6
	if adentro: _va_guardando()
	if not hud.hablando() and not _callar.is_empty(): var c := _callar; _callar = []; for q in c: q.call()
	_mide_luz(); controles.lee(dt); var libre := titulo <= 0.0 and _muerto <= 0.0 and _fundiendo <= 0.0; var q := al_suelo(controles.mueve) if libre else Vector2.ZERO; var al := Vector2.ZERO
	if historia.quieta(): q = Vector2.ZERO
	if historia.guia != null: q = (historia.guia as Vector2 - tomero.pos).limit_length(1.0); if q.length() < 0.2: q = Vector2.ZERO
	if libre and not historia.quieta() and tomero != des and controles.apunta != Vector2.ZERO: al = _apunta()
	if historia.camina():
		if tomero.v.length() > 0.8: rumbo = rumbo.slerp(tomero.v.normalized(), minf(1.0, dt * 1.6)) if rumbo.dot(tomero.v.normalized()) > -0.95 else tomero.v.normalized()
		tomero.mueve(q.limit_length(1.0) * historia.freno(), controles.corre and not tomero.agachado and historia.corre() , al, dt)
	tomero.avanza(dt)
	for o in historia.amigos: if o.visible: o.avanza(dt)
	if titulo <= 0.0:
		for z in poseidos.duplicate(): if is_instance_valid(z): z.avanza(dt)
	historia.avanza(dt); balas.avanza(dt); mundo.avanza(dt, tomero.pos if historia.ojo == null else historia.ojo); chispas.avanza(dt); _suelo.avanza(dt); _zoom(dt); _camara(dt, al); _luz(dt); hud.avanza(dt); son.oye = tomero.pos

# ---------- la cámara y la luz ----------
func _adonde() -> Vector3: return historia.mira_a if historia and historia.mira_a != null else Vector3(tomero.pos.x, 0.8, tomero.pos.y)
func inclina(g: float, ya := false) -> void: _gira = g; if ya: _pone_giro(g)
func _pone_giro(g: float) -> void: var b := Basis.from_euler(Vector3(deg_to_rad(Iso5Ajustes.ANGULO), deg_to_rad(Iso5Ajustes.GIRO), 0)); b = b * Basis(Vector3(0, 0, 1), g); cam.basis = b; cam_luz.basis = b; for q in [["der", b.x], ["arr", b.y], ["mira", -b.z]]: mat_aire.set_shader_parameter(q[0], q[1])
var _giro_ya := 9.0
func _camara(dt: float, al: Vector2) -> void:
	var g := lerpf(_giro_ya, _gira, 1.0 - exp(-dt * 1.6)) if _giro_ya < 8.0 else _gira; if g != _giro_ya: _giro_ya = g; _pone_giro(g)
	_dolor = move_toward(_dolor, 0.12 if tomero.vida <= 2 and tomero.vida > 0 else 0.0, dt * 0.8); for k in [["dolor", _dolor], ["negro", negro], ["miedo", historia.miedo()], ["blanco", historia.blanco], ["tinte", historia.tinte]]: final.set_shader_parameter(k[0], k[1])
	var mas := al * minf(4.0 if tomero.con_fal else 3.0, mira_lejos * 0.45); var a := _adonde() + Vector3(mas.x, 0, mas.y); foco = foco.lerp(a, 1.0 - exp(-dt * (2.4 if historia.mira_a != null else 4.5))); _tiembla = move_toward(_tiembla, historia.tiembla(), dt * 14.0)
	var ve := foco + (cam.basis.x * randf_range(-1, 1) + cam.basis.y * randf_range(-1, 1)) * _tiembla / Iso5Ajustes.PPM; var x := ve.dot(cam.basis.x) * Iso5Ajustes.PPM; var y := ve.dot(cam.basis.y) * Iso5Ajustes.PPM; var fx := floorf(x); var fy := floorf(y); var c := ve - cam.basis.x * ((x - fx) / Iso5Ajustes.PPM) - cam.basis.y * ((y - fy) / Iso5Ajustes.PPM)
	cam.position = c + cam.basis.z * 40.0; cam_luz.position = cam.position; mat_aire.set_shader_parameter("centro", c); final.set_shader_parameter("corre", Vector2(x - fx, -(y - fy)))
func _luz(dt: float) -> void:
	_lin = move_toward(_lin, historia.linterna(), dt * 3.0)
	var W := mundo; var l := []; var todo := Rect2(Vector2.ZERO, IsoMMundo.TAM)
	for q in _destellos.duplicate():
		q[3] -= dt; if q[3] <= 0.0: _destellos.erase(q); continue
		l.append([q[0], q[2], q[1] * (q[3] / q[4]) * 1.4, todo])
	l = l.slice(0, 3); l.append_array(balas.luces()); l.append_array(historia.luces()); l.append_array(W.alumbran(tomero.pos)); var p := PackedVector4Array(); var c := PackedVector4Array(); var r := PackedVector4Array(); p.resize(8); c.resize(8); r.resize(8)
	for i in mini(8, l.size()): var q: Array = l[i]; p[i] = Vector4(q[0].x, q[0].y, q[0].z, q[1]); c[i] = Vector4(q[2].r, q[2].g, q[2].b, 0); r[i] = Vector4(q[3].position.x, q[3].position.y, q[3].end.x, q[3].end.y)
	var m := tomero.mira; var o := Vector3(tomero.pos.x + m.x * 0.55, 1.28, tomero.pos.y + m.y * 0.55)
	for q in [["luz_p", p], ["luz_c", c], ["luz_r", r], ["noche", historia.noche()], ["corte", W.corte], ["cielo", 0.95 if historia.P == "salida" and historia.va >= 4 else 0.0], ["lin_p", o], ["lin_d", Vector3(m.x, -0.17, m.y).normalized()], ["lin_f", _lin]]: W.pon(q[0], q[1])
	W.mat_memoria.set_shader_parameter("todo", 1.0); var s: Array = historia.sombras(); W.pon("cuerpos", PackedVector4Array([Vector4(tomero.pos.x, tomero.pos.y, 0.21, 1.6)] + s.slice(0, 2) + [Vector4.ZERO, Vector4.ZERO].slice(mini(2, s.size()))))
## Si el aparato no llega: la luz se dibuja más chica y el aire con menos pasos.
func _calidad(dt: float) -> void:
	_mide += dt; _cuadros += 1; if _mide < 3.0: return
	var fps := _cuadros / _mide; _mide = 0.0; _cuadros = 0; if fps < 40.0: _lento += 1.0; _fina = 1.3 if _lento < 4.0 else 1.0; _mide_pantalla(); mat_aire.set_shader_parameter("pasos", 12 if _lento < 3.0 else 8)
