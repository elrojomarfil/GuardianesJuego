# PROTOTYPE - NOT FOR PRODUCTION
extends Node
## El Cap. 5 en vista isométrica, de la plazoleta Pellegrini al Hospital Central: la muestra. Arma el lugar, mueve la cámara de a píxeles enteros, reparte los pedidos del jugador y lleva la historia.

var mundo: Mundo
var tomero: Tomero
var perro: Perro
var rumbo := Vector2.RIGHT ## para dónde viene yendo
var lejos := false ## la cámara de lejos, para mostrar el hospital
var poseidos: Array[Poseido] = []
var chispas: Chispas
var son: Sonidos
var hud: Hud
var controles: Controles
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

## El menú: desde dónde se puede probar
const DESDE := [["DESDE EL PRINCIPIO", 0], ["LA CUADRA DE LA GALERÍA", 1], ["EL PERRO", 2], ["LA ESQUINA DEL HOSPITAL", 3], ["LA ENTRADA DEL HOSPITAL", 4]]
var elegido := 0
var historia: Historia
var _callar: Array = []
var _fundido := Callable()
var _fundiendo := false
var _muertos := {}
## Se va a negro, hace eso y vuelve.
func funde(que: Callable) -> void: _fundido = que; _fundiendo = true
## Cuando terminen de hablar.
func al_callar(que: Callable) -> void: _callar.append(que)
func fin() -> void: acaba = 0.01
func opciones() -> Array: var s := Vector2(get_tree().root.size); var e: float = hud.e; return range(DESDE.size()).map(func(i): return Rect2(s.x / 2 - 92 * e, s.y * 0.5 + i * 19 * e, 184 * e, 17 * e))
func empieza_en(cual: int) -> void: _guarda = historia.desde(cual); _empieza()
func _ready() -> void:
	dialogos = JSON.parse_string(FileAccess.get_file_as_string("res://datos/dialogos.json"))
	vp = SubViewport.new(); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_DISABLED; vp.positional_shadow_atlas_size = 0; add_child(vp)
	cam = Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.near = 1.0; cam.far = 90.0; cam.rotation_degrees = Vector3(Ajustes.ANGULO, Ajustes.GIRO, 0); vp.add_child(cam)
	var a := Environment.new(); a.background_mode = Environment.BG_COLOR; a.background_color = Color("2a2620"); a.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; a.tonemap_mode = Environment.TONE_MAPPER_LINEAR; cam.environment = a
	final = ShaderMaterial.new(); final.shader = load("res://shaders/final.gdshader"); mundo = Mundo.new(); mundo.ambiente = a; mundo.final = final; vp.add_child(mundo); mundo.arma(cam.basis)
	chispas = Chispas.new(); chispas.mundo = mundo; vp.add_child(chispas); _fogon = OmniLight3D.new(); _fogon.light_color = Color("ffc878"); _fogon.omni_range = 6.5; _fogon.light_energy = 0.0; vp.add_child(_fogon)
	son = Sonidos.new(); add_child(son)
	var c := CanvasLayer.new(); add_child(c); _rect = ColorRect.new(); _rect.set_anchors_preset(Control.PRESET_FULL_RECT); _rect.mouse_filter = Control.MOUSE_FILTER_IGNORE; _rect.material = final; c.add_child(_rect)
	var t := vp.get_texture(); for k in {"chico": t, "chicos": t, "sol": load("res://arte/sol.png"), "der": cam.basis.x, "arr": cam.basis.y, "mira": -cam.basis.z, "asol": Ajustes.ASOL.normalized(), "ppm": Ajustes.PPM}.keys(): final.set_shader_parameter(k, {"chico": t, "chicos": t, "sol": load("res://arte/sol.png"), "der": cam.basis.x, "arr": cam.basis.y, "mira": -cam.basis.z, "asol": Ajustes.ASOL.normalized(), "ppm": Ajustes.PPM}[k])
	tomero = Tomero.new(); tomero.j = self; vp.add_child(tomero); tomero.carga("tomero", Tomero.REPITEN); tomero.arma = tomero.mallas.filter(func(m): return String(m.name).begins_with("escopeta"))[0]; tomero.fal = tomero.mallas.filter(func(m): return String(m.name).begins_with("fal"))[0]
	controles = Controles.new(); controles.j = self; c.add_child(controles); hud = Hud.new(); hud.j = self; c.add_child(hud)
	perro = Perro.new(); vp.add_child(perro); perro.pone(self); historia = Historia.new(); add_child(historia); historia.arma(self)
	var g := ConfigFile.new(); if g.load(GUSTOS) == OK: vista = clampi(int(g.get_value("camara", "vista", 0)), 0, 2)
	empieza_en(0); mundo._siembra(tomero.pos, 60); _mide_pantalla()

func _empieza() -> void:
	for z in poseidos: z.queue_free()
	poseidos.clear(); _tiempos.clear(); _callar.clear(); hud._dice = []; hud.nombra = Callable(); _fundiendo = false; apuntando = false; acaba = 0.0; lejos = false; _hechos = _guarda.hechos.duplicate(true); _muertos = _guarda.muertos.duplicate()
	tomero.pos = _guarda.pos; tomero.position = Vector3(tomero.pos.x, mundo.piso(tomero.pos.x, tomero.pos.y), tomero.pos.y); tomero.vida = Ajustes.VIDAS; tomero.cargada = 2; tomero.cartuchos = maxi(_guarda.cartuchos, 10); tomero.balas = maxi(_guarda.balas, 12); tomero.con_fal = false; tomero.estado = "libre"; tomero.torcido = 0.0; tomero._agarra = null; tomero._rafaga = 0; tomero.ahora = ""; rumbo = Vector2.RIGHT; tomero.mira = rumbo
	_muerto = 0.0; _negro = 1.0; historia.acomoda(_guarda.va); foco = tomero.position + Vector3(0, 0.8, 0); _mide_pantalla()
func guarda(va: int) -> void: _guarda = {"pos": tomero.pos, "va": va, "hechos": _hechos.duplicate(true), "muertos": _muertos.duplicate(), "cartuchos": tomero.cartuchos, "balas": tomero.balas}
func nuevo(tipo: String, p: Vector2, grupo: String, cual: Variant = null) -> Poseido:
	var z := Poseido.new(); vp.add_child(z); z.pone(self, tipo, mundo.saca(p, 0.32), grupo); poseidos.append(z); if cual != null: z.set_meta("cual", cual)
	return z

var _medida := Vector2.ZERO
func _mide_pantalla() -> void:
	var s := Vector2(get_tree().root.size); var dedos := controles.dedos; _medida = s; _base = maxf(1.0, roundf(s.y / (Ajustes.ALTO_CELU if dedos else Ajustes.ALTO))); var n := mini(int(_paso_zoom), 1); escala = lerpf(_escala_de(n), _escala_de(n + 1), smoothstep(0.0, 1.0, _paso_zoom - n)); if lejos: escala = maxf(1.0, floorf(_base / 2.0))
	cam.far = 190.0 if lejos else 90.0; mundo.sol.directional_shadow_max_distance = 170.0 if lejos else 78.0
	var t := Vector2i((s / (escala if lejos else _escala_de(int(_paso_zoom)))).ceil()) + Vector2i(4, 4); t += t % 2 # mientras se acerca se dibuja lo de más lejos, y recién al llegar se achica
	if vp.size != t: vp.size = t
	cam.size = t.y / Ajustes.PPM; hud.e = maxf(1.0, roundf(s.y / (290.0 if dedos else 330.0))); final.set_shader_parameter("pantalla", s); final.set_shader_parameter("tam", Vector2(t)); final.set_shader_parameter("escala", escala)

## La lupa. Quieta, la escala es siempre un número entero: el dibujo no se deforma, solo se ven menos cosas y más grandes.
var vista := 0 ## la que eligió: 0 la de siempre, 1 cerca, 2 más cerca
var _paso_zoom := 0.0 ## por dónde va la cámara, de 0 a 2
var _apunto := 0.0 ## cuánto falta para volver a cerrar después de apuntar
var _base := 2.0
var _ralo := -1
const GUSTOS := "user://iso.cfg"
func _escala_de(n: int) -> float: return maxf(_base + n, roundf(_base * Ajustes.VISTAS[n]))
func acerca(n: int) -> void:
	n = clampi(n, 0, 2); if n == vista: return
	vista = n; son.toca("elige", 0.25); var c := ConfigFile.new(); c.set_value("camara", "vista", vista); c.save(GUSTOS)
func _zoom(dt: float) -> void:
	_apunto -= dt; if tomero.apunta: _apunto = 0.9 # de lo más cerca, para apuntar se abre un paso
	var meta := 0 if historia.mira_a != null or titulo > 0.0 or acaba > 0.0 else mini(vista, 1) if _apunto > 0.0 else vista
	var va := move_toward(_paso_zoom, meta, dt / Ajustes.ACERCA); if va != _paso_zoom: _paso_zoom = va; _mide_pantalla()

# ---------- de la pantalla al suelo ----------
func en_pantalla(p: Vector3) -> Vector2: var d := p - foco; return get_tree().root.size / 2.0 + Vector2(d.dot(cam.basis.x), -d.dot(cam.basis.y)) * Ajustes.PPM * escala
## Una dirección de la pantalla, en el suelo: arriba es para el fondo, y las diagonales van adonde se ven.
func al_suelo(d: Vector2) -> Vector2:
	var x := Vector2(cam.basis.x.x, cam.basis.x.z); var f := Vector2(-cam.basis.z.x, -cam.basis.z.z).normalized(); return (x * d.x + f * (-d.y / sin(deg_to_rad(-Ajustes.ANGULO)))).normalized() * d.length()

# ---------- lo que pasa ----------
func despues(s: float, que: Callable) -> void: _tiempos.append([s, que])
func sacude(f: float) -> void: _tiembla = maxf(_tiembla, f)
func duele() -> void: _dolor = 0.55; sacude(2.0)
## La línea de una bala.
func traza(a: Vector3, b: Vector3) -> void: var n := int(a.distance_to(b) / 1.1); for i in range(1, n): chispas.salta(a.lerp(b, float(i) / n), 1, Color("ffe9b0"), 0.05, Vector3.UP, 0.05, 1.2, 0.0)
func amigos() -> Array: return historia.amigos.filter(func(q): return q.sigue)
## A quién va cada uno: al que tenga más cerca, con ventaja para Tomero.
func presa(z: Poseido) -> Node3D:
	var m: Node3D = tomero; var d := z.pos.distance_to(tomero.pos) - 2.5
	if not z.estado in ["quieto", "duda"]: for q in amigos(): var l: float = z.pos.distance_to(q.pos); if l < d: d = l; m = q
	return m
func fogonazo(p: Vector3) -> void: _fogon.position = p; _fogon_t = 0.09
func ruido(p: Vector2, r: float, dt: float) -> void:
	for z in poseidos: z.oye(p, r, dt)
func perdio() -> void: _muerto = 0.01; _hechos.perdio = true
func murio(z: Poseido) -> void: if z.has_meta("cual"): _muertos[z.get_meta("cual")] = true
func dice(k: String, una := true) -> void: if not (una and _hechos.has(k)): _hechos[k] = true; hud.decir(dialogos[k].map(func(q): return {"who": q.who, "text": String(q.text).replace("{perro}", historia.nombre)}))

## Un toque o una tecla cualquiera: pasa el título, el diálogo o el final. Devuelve si se usó.
func toco(donde := Vector2(-1, -1)) -> bool:
	if titulo > 0.0:
		if _arranco or _negro > 0.6: return true
		var o := opciones(); if donde.x >= 0.0: elegido = -1; for i in o.size(): if o[i].grow(3).has_point(donde): elegido = i
		if elegido < 0: elegido = 0; return true
		_arranco = true; son.toca("elige", 0.6); return true
	if acaba > 0.0: if acaba > 0.98: titulo = 1.0; _arranco = false; elegido = 0; empieza_en(0); son.musica("", 0.0)
	if acaba > 0.0 or titulo > 0.0: return true
	if hud.nombra.is_valid(): hud.toca_nombre(donde); return true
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
	if titulo > 0.0 or _muerto > 0.0 or _fundiendo or historia.quieta(): return
	if b == "perro": perro.manda(); return
	if tomero.estado == "agarrado": tomero.forcejea(); return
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
	var m: Poseido = null; var d := tomero.alcance() * 0.8
	for z in poseidos:
		if not z.vivo() or z.estado == "piso": continue
		var l := z.pos.distance_to(tomero.pos); if l < d and absf(angle_difference(tomero.mira.angle(), (z.pos - tomero.pos).angle())) < 0.9 and mundo.corta(tomero.pos, z.pos) > 0.98: d = l; m = z
	if m: tomero.mira = (m.pos - tomero.pos).normalized()
	tomero.abre = tomero._bien() * 1.7; tomero.dispara()
## Hacia dónde queda la mira al empezar a apuntar: al más cercano que se vea, o para donde estaba mirando.
func primera_mira() -> Vector2:
	var d := tomero.mira; var z := _cercano(10.0); if z and mundo.corta(tomero.pos, z.pos) > 0.98: d = (z.pos - tomero.pos).normalized()
	return Vector2(Vector3(d.x, 0, d.y).dot(cam.basis.x), -Vector3(d.x, 0, d.y).dot(cam.basis.y)).normalized()
func _cercano(r: float) -> Poseido:
	var m: Poseido = null; for z in poseidos: if z.vivo() and z.pos.distance_to(tomero.pos) < r: r = z.pos.distance_to(tomero.pos); m = z
	return m

func _process(dt: float) -> void:
	dt = minf(dt, 0.05); _calidad(dt); if Vector2(get_tree().root.size) != _medida: _mide_pantalla()
	for q in _tiempos.duplicate(): q[0] -= dt; if q[0] <= 0.0: _tiempos.erase(q); if q[1].is_valid(): q[1].call()
	if titulo > 0.0:
		_negro = move_toward(_negro, 0.0, dt * 0.8)
		if _arranco: titulo -= dt * 1.4; if titulo <= 0.0: empieza_en(DESDE[elegido][1])
	elif _muerto > 0.0:
		_muerto += dt; _negro = clampf((_muerto - 2.0) / 1.2, 0, 1); if _muerto > 3.6: _empieza()
	elif _fundiendo:
		_negro = move_toward(_negro, 1.0, dt * 1.3); if _negro >= 1.0 and not hud.hablando(): _fundiendo = false; _fundido.call(); _mide_pantalla(); foco = (historia.mira_a if historia.mira_a != null else Vector3(tomero.pos.x, 0.8, tomero.pos.y))
	else: _negro = move_toward(_negro, 0.0, dt * 1.2)
	if not hud.hablando() and not _callar.is_empty(): var c: Array = _callar; _callar = []; for q in c: q.call()
	controles.lee(dt); var libre := titulo <= 0.0 and _muerto <= 0.0 and acaba <= 0.0 and not _fundiendo and not historia.quieta(); var q := al_suelo(controles.mueve) if libre else Vector2.ZERO; var al := _apunta() if libre and controles.apunta != Vector2.ZERO else Vector2.ZERO
	if historia.guia != null: q = (mundo.camino(tomero.pos, historia.guia, tomero) - tomero.pos).limit_length(1.0)
	if tomero.v.length() > 0.8: rumbo = rumbo.slerp(tomero.v.normalized(), minf(1.0, dt * 1.6)) if rumbo.dot(tomero.v.normalized()) > -0.95 else tomero.v.normalized()
	tomero.mueve(q, controles.corre and not tomero.agachado and historia.guia == null, al, dt); tomero.avanza(dt); if titulo <= 0.0: perro.avanza(dt)
	for o in historia.amigos: o.avanza(dt)
	if not historia._quieta: for z in poseidos: z.avanza(dt)
	if lejos and not historia.pasea: _ralo = (_ralo + 1) % 3; vp.render_target_update_mode = SubViewport.UPDATE_ONCE if _ralo == 0 else SubViewport.UPDATE_DISABLED # la cámara está quieta: de lejos se dibuja uno de cada tres, que es lo que pesa
	elif _ralo >= 0: _ralo = -1; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	if titulo <= 0.0: historia.avanza(dt)
	_pisan(); _viento(dt); mundo.avanza(dt, Vector2(foco.x, foco.z)); chispas.avanza(dt); _historia(dt); _zoom(dt); _camara(dt, al); hud.avanza(dt); son.oye = tomero.pos

## Lo que levanta la ráfaga donde se está mirando: briznas y hojitas.
var _vuela_t := 0.0
func _viento(dt: float) -> void:
	_vuela_t -= dt; if _vuela_t > 0.0: return
	_vuela_t = 0.05; var p := Vector2(foco.x, foco.z) + Vector2(randf_range(-17, 17), randf_range(-15, 15)); var f := mundo.racha(p); if randf() > f * 0.45 or mundo.adentro(p.x, p.y) > 0: return
	var v := Mundo.VIENTO * randf_range(4.0, 7.0); chispas.vuela(Vector3(p.x, mundo.alto(p.x, p.y) + randf_range(0.5, 2.8), p.y), Vector3(v.x, randf_range(-0.2, 0.4), v.y), [Color("8a7c50"), Color("6a6a40"), Color("b8b4a8"), Color("8c7040")].pick_random())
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
		var m := (controles.raton - get_tree().root.size / 2.0) / (Ajustes.PPM * escala); var p := foco + cam.basis.x * m.x - cam.basis.y * m.y; var h := tomero.position.y + 1.1; p += -cam.basis.z * ((p.y - h) / cam.basis.z.y); var d := Vector2(p.x, p.z) - tomero.pos; mira_lejos = clampf(d.length(), 1.2, tomero.alcance()); return d.normalized() if d.length() > 0.2 else a
	var mejor := 0.3; var s := a # con el dedo o la palanca, se arrima al que tiene más cerca de la mira
	for z in poseidos: if z.vivo() and z.estado != "piso": var d := z.pos - tomero.pos; var f := absf(angle_difference(a.angle(), d.angle())); if d.length() < tomero.alcance() and f < mejor: mejor = f; s = d.normalized(); mira_lejos = d.length()
	return s

func _historia(dt: float) -> void:
	if acaba > 0.0: acaba = minf(1.0, acaba + dt * 0.4)
	_techo[0] = move_toward(_techo[0], 1.0 if mundo.adentro(tomero.pos.x, tomero.pos.y) == 1 else 0.0, dt * 3.5); for m: ShaderMaterial in mundo.materiales("suelas_techo"): m.set_shader_parameter("saca", _techo[0]) # el techo se abre cuando uno entra

func _camara(dt: float, al: Vector2) -> void:
	var mas := Vector2.ZERO
	if al != Vector2.ZERO: mas = mas * 0.5 + al * minf(4.2 if tomero.con_fal else lerpf(2.6, 4.2, minf(1.0, _paso_zoom)), mira_lejos * lerpf(0.4, 0.55, minf(1.0, _paso_zoom)))
	var en := Vector2(Vector3(mas.x, 0, mas.y).dot(cam.basis.x), Vector3(mas.x, 0, mas.y).dot(cam.basis.y)) * Ajustes.PPM * escala / (_medida * Vector2(0.36, 0.37)); if en.length() > 1.0: mas /= en.length() # sin que Tomero se salga de la pantalla
	var a := Vector3(tomero.pos.x + mas.x, mundo.alto(tomero.pos.x, tomero.pos.y) + 0.8, tomero.pos.y + mas.y); if historia.mira_a != null and titulo <= 0.0: a = historia.mira_a
	foco = foco.lerp(a, 1.0 - exp(-dt * (9.0 if historia.mira_a != null else 4.5))); _tiembla = move_toward(_tiembla, 0.0, dt * 14.0)
	var ve := foco + (cam.basis.x * randf_range(-1, 1) + cam.basis.y * randf_range(-1, 1)) * _tiembla / Ajustes.PPM; var x := ve.dot(cam.basis.x) * Ajustes.PPM; var y := ve.dot(cam.basis.y) * Ajustes.PPM; var fx := floorf(x); var fy := floorf(y)
	cam.position = ve - cam.basis.x * ((x - fx) / Ajustes.PPM) - cam.basis.y * ((y - fy) / Ajustes.PPM) + cam.basis.z * (90.0 if lejos else 42.0)
	final.set_shader_parameter("corre", Vector2(x - fx, -(y - fy))); final.set_shader_parameter("centro", ve); _dolor = move_toward(_dolor, 0.12 if tomero.vida <= 2 and tomero.vida > 0 else 0.0, dt * 0.8); final.set_shader_parameter("dolor", _dolor); final.set_shader_parameter("negro", _negro); final.set_shader_parameter("adentro", _techo[0]); mundo.faros(en_pantalla)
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
	if fps < 38.0: _lento += 1.0; if _lento == 1.0: final.set_shader_parameter("pasos", 3) 
	if fps < 30.0 and _lento >= 3.0: for l in mundo.get_children(): if l is DirectionalLight3D: l.directional_shadow_max_distance = 78.0; get_tree().root.get_viewport().positional_shadow_atlas_size = 0; RenderingServer.directional_shadow_atlas_set_size(1024, true)
