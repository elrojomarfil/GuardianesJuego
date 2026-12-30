# PROTOTYPE - NOT FOR PRODUCTION
extends Node
## Tunuyán en vista isométrica: la muestra. Arma el lugar, mueve la cámara de a píxeles enteros, reparte los pedidos del jugador y lleva la historia.

var mundo: Mundo
var tomero: Tomero
var caballo: Caballo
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
var _guarda := {"pos": Vector2(-10.5, 46.0), "caballo": Vector2(-18.2, 35.4), "montado": false}
var _lento := 0.0
var _cuadros := 0
var _mide := 0.0
var _rect: ColorRect

## Dónde están: tipo, x, z, grupo. La manada, en el potrero donde dobla el camino; los otros, en la casa.
const HAY := [["poseido", 14.1, 14.8, "manada"], ["mujer", 17.4, 13.2, "manada"], ["gordo", 19.2, 16.0, "manada"], ["viejita", 15.2, 17.8, "manada"], ["poseido", 21.0, 13.4, "manada"], ["mujer", 11.2, 16.4, "manada"], ["poseido", 17.2, 19.4, "manada"],
	["poseido", 31.0, 4.4, "campo"], ["viejita", -13.6, 26.4, "campo"], ["poseido", 4.8, -7.0, "campo"], ["mujer", 28.0, -9.5, "campo"],
	["gordo", 14.0, -22.6, "casa"], ["poseido", 24.5, -25.6, "casa"], ["mujer", 9.2, -26.4, "casa"], ["poseido", 30.5, -37.2, "casa"], ["viejita", 18.4, -33.2, "casa"], ["mujer", 37.2, -26.4, "casa"]]

func _ready() -> void:
	dialogos = JSON.parse_string(FileAccess.get_file_as_string("res://datos/dialogos.json"))
	vp = SubViewport.new(); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_DISABLED; vp.positional_shadow_atlas_size = 0; add_child(vp)
	cam = Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.near = 1.0; cam.far = 90.0; cam.rotation_degrees = Vector3(Ajustes.ANGULO, Ajustes.GIRO, 0); vp.add_child(cam)
	var a := Environment.new(); a.background_mode = Environment.BG_COLOR; a.background_color = Color("2a2620"); a.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; a.ambient_light_color = Ajustes.SOMBRA; a.ambient_light_energy = Ajustes.SOMBRA_FUERZA; a.tonemap_mode = Environment.TONE_MAPPER_LINEAR; cam.environment = a
	mundo = Mundo.new(); vp.add_child(mundo); mundo.arma(cam.basis)
	chispas = Chispas.new(); chispas.mundo = mundo; vp.add_child(chispas); _fogon = OmniLight3D.new(); _fogon.light_color = Color("ffc878"); _fogon.omni_range = 6.5; _fogon.light_energy = 0.0; vp.add_child(_fogon)
	son = Sonidos.new(); add_child(son)
	var c := CanvasLayer.new(); add_child(c); _rect = ColorRect.new(); _rect.set_anchors_preset(Control.PRESET_FULL_RECT); _rect.mouse_filter = Control.MOUSE_FILTER_IGNORE; final = ShaderMaterial.new(); final.shader = load("res://shaders/final.gdshader"); _rect.material = final; c.add_child(_rect)
	var t := vp.get_texture(); for k in {"chico": t, "chicos": t, "sol": load("res://arte/sol.png"), "der": cam.basis.x, "arr": cam.basis.y, "mira": -cam.basis.z, "asol": Ajustes.ASOL.normalized(), "ppm": Ajustes.PPM}.keys(): final.set_shader_parameter(k, {"chico": t, "chicos": t, "sol": load("res://arte/sol.png"), "der": cam.basis.x, "arr": cam.basis.y, "mira": -cam.basis.z, "asol": Ajustes.ASOL.normalized(), "ppm": Ajustes.PPM}[k])
	caballo = Caballo.new(); caballo.j = self; vp.add_child(caballo); caballo.carga("manso", Caballo.REPITEN)
	tomero = Tomero.new(); tomero.j = self; vp.add_child(tomero); tomero.carga("tomero", Tomero.REPITEN); tomero.arma = tomero.mallas.filter(func(m): return String(m.name).begins_with("escopeta"))[0]
	controles = Controles.new(); controles.j = self; c.add_child(controles); hud = Hud.new(); hud.j = self; c.add_child(hud)
	_empieza(); get_tree().root.size_changed.connect(_mide_pantalla); _mide_pantalla()

func _empieza() -> void:
	for z in poseidos: z.queue_free()
	poseidos.clear()
	for h in HAY:
		if h[3] != "casa" and _guarda.get("casa", false): continue
		var z := Poseido.new(); vp.add_child(z); z.pone(self, h[0], Vector2(h[1], h[2]), h[3]); poseidos.append(z)
	tomero.pos = _guarda.pos; tomero.position = Vector3(tomero.pos.x, mundo.piso(tomero.pos.x, tomero.pos.y), tomero.pos.y); tomero.vida = Ajustes.VIDAS; tomero.cargada = 2; tomero.cartuchos = maxi(tomero.cartuchos, Ajustes.CARTUCHOS); tomero.estado = "libre"; tomero.montado = false; tomero.torcido = 0.0; tomero.ahora = ""; tomero.mira = Vector2(-0.6, -0.8)
	caballo.pos = _guarda.caballo; caballo.rumbo = 2.2; caballo.v = 0.0; caballo.y = mundo.piso(caballo.pos.x, caballo.pos.y); caballo.viene = false; foco = tomero.position; _muerto = 0.0; _negro = 1.0

func _mide_pantalla() -> void:
	var s := Vector2(get_tree().root.size); var dedos := controles.dedos; escala = maxf(1.0, roundf(s.y / (Ajustes.ALTO_CELU if dedos else Ajustes.ALTO))); var t := Vector2i((s / escala).ceil()) + Vector2i(4, 4); t += t % 2; vp.size = t; cam.size = t.y / Ajustes.PPM; hud.e = maxf(1.0, roundf(s.y / (290.0 if dedos else 330.0))); final.set_shader_parameter("pantalla", s); final.set_shader_parameter("tam", Vector2(t)); final.set_shader_parameter("escala", escala)

# ---------- de la pantalla al suelo ----------
func en_pantalla(p: Vector3) -> Vector2: var d := p - foco; return get_tree().root.size / 2.0 + Vector2(d.dot(cam.basis.x), -d.dot(cam.basis.y)) * Ajustes.PPM * escala
## Una dirección de la pantalla, en el suelo: arriba es para el fondo, y las diagonales van adonde se ven.
func al_suelo(d: Vector2) -> Vector2:
	var x := Vector2(cam.basis.x.x, cam.basis.x.z); var f := Vector2(-cam.basis.z.x, -cam.basis.z.z).normalized(); return (x * d.x + f * (-d.y / sin(deg_to_rad(-Ajustes.ANGULO)))).normalized() * d.length()

# ---------- lo que pasa ----------
func despues(s: float, que: Callable) -> void: _tiempos.append([s, que])
func sacude(f: float) -> void: _tiembla = maxf(_tiembla, f)
func duele() -> void: _dolor = 0.55; sacude(2.0)
func encabrito() -> void: tomero.ahora = ""
func fogonazo(p: Vector3) -> void: _fogon.position = p; _fogon_t = 0.09
func ruido(p: Vector2, r: float, dt: float) -> void: for z in poseidos: z.oye(p, r, dt)
func perdio() -> void: _muerto = 0.01
func murio(_z: Poseido) -> void: if poseidos.all(func(z): return z.grupo != "casa" or not z.vivo()) and not _hechos.has("limpia"): _hechos.limpia = true; despues(1.6, hud.ayuda.bind("La casa quedó en silencio. Entrá.", 7.0))
func dice(k: String, una := true) -> void: if not (una and _hechos.has(k)): _hechos[k] = true; hud.decir(dialogos[k])

## Un toque o una tecla cualquiera: pasa el título, el diálogo o el final. Devuelve si se usó.
func toco(donde := Vector2(-1, -1)) -> bool:
	if titulo > 0.0:
		if not _arranco and _negro < 0.6: _arranco = true; son.musica("res://musica/tunuyan.mp3", 0.32); son.toca("elige", 0.6)
		return true
	if acaba > 0.9: acaba = 0.0; return true
	if hud.hablando() and (donde.x < 0.0 or Rect2(hud.size * Vector2(0.28, 0.55), hud.size * Vector2(0.44, 0.4)).has_point(donde)): hud.sigue(); return true
	return false

func _lugares() -> Array:
	var l := []; var q: Dictionary = mundo.mapa.lugares; var v3 := func(a: Array, y := 1.0) -> Vector3: return Vector3(a[0], a[1] + y, a[2])
	if tomero.montado: return [] if caballo.v > 0.6 else [[caballo.position + Vector3(0, 2.6, 0), 9.0, "BAJAR", boton.bind("monta")]]
	l.append([caballo.position + Vector3(0, 2.2, 0), 2.1, "MONTAR", boton.bind("monta")])
	l.append([v3.call(q.difunta, 2.3), 2.5, "MIRAR", func(): dice("tuErmitaOtra" if _hechos.has("tuErmita") else "tuErmita", false); _hechos.tuErmita = true; tomero.vida = mini(Ajustes.VIDAS, tomero.vida + 2)])
	l.append([v3.call(q.bebedero), 1.9, "MIRAR", func(): dice("tuBebedero", false)])
	l.append([Vector3(-27.5, 1.0, 22.5), 1.8, "MIRAR", func(): dice("tuVacaOtra" if _hechos.has("tuVaca") else "tuVaca", false)])
	if _hechos.has("limpia"): l.append([Vector3(19.0, 1.4, -37.0), 1.6, "RADIO", func(): son.toca("radio", 0.5); dice("tuRadioMuda", false)]); l.append([Vector3(13.6, 2.0, -37.0), 1.5, "ALMANAQUE", func(): dice("tuAlmanaque", false)])
	if not _hechos.has("cajones"): l.append([Vector3(33.6, 1.2, -37.8), 1.7, "REVISAR", func(): _hechos.cajones = true; tomero.cartuchos += 6; son.toca("casquillo", 0.7); hud.ayuda("Seis cartuchos.", 3.0)])
	return l
func _accion() -> Array:
	var m := []; var d := 1e9
	for l in _lugares(): var e := Vector2(l[0].x, l[0].z).distance_to(tomero.pos); if e < l[1] and e < d: d = e; m = l
	return m
func accion_texto() -> String: var a := _accion(); return a[2] if a and tomero.estado == "libre" else ""
func accion_donde() -> Vector3: var a := _accion(); return a[0] if a else Vector3.ZERO

func boton(b: String) -> void:
	if titulo > 0.0 or _muerto > 0.0: return
	if tomero.estado == "agarrado": tomero.forcejea(); return
	match b:
		"tira":
			if tomero.apunta: tomero.dispara()
			else: _tira_rapido()
		"apunta": apuntando = not apuntando and not tomero.montado; tomero.agachado = false
		"golpe": tomero.golpea()
		"salta":
			if tomero.montado: caballo.salta()
			else: tomero.empuja()
		"agacha": if not tomero.montado: tomero.agachado = not tomero.agachado
		"silba": if not tomero.montado: son.toca("silbido", 0.7); ruido(tomero.pos, 13.0, 0.35); despues(0.5, func(): caballo.viene = true)
		"monta":
			if tomero.montado:
				if caballo.v < 1.2 and not caballo.en_aire: tomero.monta(false)
			elif tomero.pos.distance_to(caballo.pos) < 2.1 and tomero.estado == "libre":
				tomero.monta(true); if not _hechos.has("monto"): _hechos.monto = true; dice("tuCaballo"); despues(4.0, hud.ayuda.bind("Palanca: apenas corrida va al paso, a fondo galopa. Para el otro lado, frena y da la vuelta." if controles.dedos else "WASD: trote. SHIFT: galope. CTRL: al paso. ESPACIO: salta. Para el otro lado, frena y da la vuelta.", 9.0))
		"accion": var a := _accion(); if a: a[3].call()
		"mudo": AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))
## TIRAR sin haber apuntado: al que tenga más cerca de adonde mira (a caballo, al más cercano), con la mira abierta.
func _tira_rapido() -> void:
	var m: Poseido = null; var d := Ajustes.ALCANCE * 0.8
	for z in poseidos:
		if not z.vivo() or z.estado == "piso": continue
		var l := z.pos.distance_to(tomero.pos); if l < d and (tomero.montado or absf(angle_difference(tomero.mira.angle(), (z.pos - tomero.pos).angle())) < 0.7) and mundo.corta(tomero.pos, z.pos) > 0.98: d = l; m = z
	if m: tomero.mira = (m.pos - tomero.pos).normalized()
	if tomero.montado: tomero._mapunta = 0.5
	tomero.abre = Ajustes.ABRE * 1.7; tomero.dispara()
## Hacia dónde queda la mira al empezar a apuntar: al más cercano que se vea, o para donde estaba mirando.
func primera_mira() -> Vector2:
	var d := tomero.mira; var z := _cercano(10.0); if z and mundo.corta(tomero.pos, z.pos) > 0.98: d = (z.pos - tomero.pos).normalized()
	return Vector2(Vector3(d.x, 0, d.y).dot(cam.basis.x), -Vector3(d.x, 0, d.y).dot(cam.basis.y)).normalized()
func _cercano(r: float) -> Poseido:
	var m: Poseido = null; for z in poseidos: if z.vivo() and z.pos.distance_to(tomero.pos) < r: r = z.pos.distance_to(tomero.pos); m = z
	return m

func _process(dt: float) -> void:
	dt = minf(dt, 0.05); _calidad(dt)
	for q in _tiempos.duplicate(): q[0] -= dt; if q[0] <= 0.0: _tiempos.erase(q); q[1].call()
	if titulo > 0.0:
		_negro = move_toward(_negro, 0.0, dt * 0.8)
		if _arranco: titulo -= dt * 1.4; if titulo <= 0.0: despues(0.6, _primera)
	elif _muerto > 0.0:
		_muerto += dt; _negro = clampf((_muerto - 2.0) / 1.2, 0, 1); if _muerto > 3.6: _empieza()
	else: _negro = move_toward(_negro, 0.0, dt * 1.2)
	if tomero.montado or tomero.estado in ["agarrado", "muerto"]: apuntando = false
	controles.lee(dt); var libre := titulo <= 0.0 and _muerto <= 0.0 and acaba <= 0.0; var q := al_suelo(controles.mueve) if libre else Vector2.ZERO; var al := _apunta() if libre and controles.apunta != Vector2.ZERO else Vector2.ZERO
	if tomero.montado: caballo.manda(q if q.length() > 0.1 else Vector2.ZERO, 0 if controles.paso else 2 if controles.corre else 1, dt); ruido(caballo.pos, [0.0, Ajustes.RUIDO_PASO, Ajustes.RUIDO_TROTE, Ajustes.RUIDO_GALOPE][0 if caballo.v < 0.3 else 1 if caballo.v < 2.4 else 2 if caballo.v < 5.8 else 3], dt); _atropella()
	else: caballo.solo(dt)
	caballo.avanza(dt); tomero.mueve(q, controles.corre and not tomero.agachado, al, dt); tomero.avanza(dt)
	for z in poseidos: z.avanza(dt)
	_pisan(); mundo.avanza(dt); chispas.avanza(dt); mundo.rueda.get_child(0).rotation.z += dt * (0.7 + 0.5 * sin(Time.get_ticks_msec() * 0.0004)); _historia(dt); _camara(dt, al); hud.avanza(dt); son.oye = tomero.pos

var _pisaron := {} ## dónde dejó cada uno la última huella
## Los que se mueven aplastan el pasto, y el que va rápido por el pasto alto levanta briznas.
func _pisan() -> void:
	var l: Array = [[caballo, 0.62, caballo.v]] if tomero.montado else [[caballo, 0.62, caballo.v], [tomero, 0.45, tomero.v.length()]]
	for z in poseidos: if z.vivo() and z.pos.distance_to(tomero.pos) < 24.0: l.append([z, 0.4, 1.0])
	for q in l:
		var p: Vector2 = q[0].pos; var u: Vector2 = _pisaron.get(q[0], Vector2(999, 999)); var d := p - u; if d.length() < 0.2: continue
		_pisaron[q[0]] = p; if u.x > 900.0 or d.length() > 3.0 or (q[0] == caballo and caballo.en_aire): continue
		mundo.pisa(p, q[1], d); var alto := mundo.pasto_alto(p)
		if alto > 0.4 and q[2] > 2.0 and randf() < 0.55: chispas.salta(Vector3(p.x, mundo.alto(p.x, p.y) + 0.5, p.y), 2 if q[2] < 5.0 else 4, [Color("b8a45c"), Color("8a8440"), Color("d0bc70")].pick_random(), 1.5 + q[2] * 0.15, Vector3(-d.normalized().x * 0.5, 0.9, -d.normalized().y * 0.5), 0.9, 1.3, 4.0)

func _apunta() -> Vector2:
	var a := al_suelo(controles.apunta).normalized(); mira_lejos = 6.0
	if not controles.dedos and not controles.palanca: # el mouse: al punto del suelo, a la altura del pecho
		var m := (controles.raton - get_tree().root.size / 2.0) / (Ajustes.PPM * escala); var p := foco + cam.basis.x * m.x - cam.basis.y * m.y; var h := tomero.position.y + 1.1; p += -cam.basis.z * ((p.y - h) / cam.basis.z.y); var d := Vector2(p.x, p.z) - tomero.pos; mira_lejos = clampf(d.length(), 1.2, Ajustes.ALCANCE); return d.normalized() if d.length() > 0.2 else a
	var mejor := 0.3; var s := a # con el dedo o la palanca, se arrima al que tiene más cerca de la mira
	for z in poseidos: if z.vivo() and z.estado != "piso": var d := z.pos - tomero.pos; var f := absf(angle_difference(a.angle(), d.angle())); if d.length() < Ajustes.ALCANCE and f < mejor: mejor = f; s = d.normalized(); mira_lejos = d.length()
	return s

func _atropella() -> void:
	if caballo.v < 1.5: return
	for z in poseidos:
		if not z.vivo() or z.estado in ["cae", "piso"]: continue
		var d := z.pos - caballo.pos - caballo.dir() * 0.7; if d.length() > 1.05 or caballo.y - mundo.piso(z.pos.x, z.pos.y) > 0.8: continue
		if caballo.v > Ajustes.PISA: z.pega(6.0, (caballo.dir() + d.normalized() * 0.5).normalized(), true); caballo.v *= 0.86; sacude(2.0); son.toca("golpe", 1.0)
		else: z.suelta((caballo.dir() + d.normalized()).normalized()); caballo.v *= 0.7

func _primera() -> void: hud.cartel("TUNUYÁN"); hud.ayuda("Palanca izquierda: caminar. APUNTAR: la misma palanca lleva la mira. TIRAR: dispara. Manso está junto al molino." if controles.dedos else "WASD: caminar. SHIFT: correr. Clic derecho: apuntar. Clic: tirar o golpear. ESPACIO: empujar. Manso está junto al molino.", 11.0)
func _historia(dt: float) -> void:
	if titulo > 0.0: return
	var p := tomero.pos
	if p.distance_to(Vector2(2.4, 33.0)) < 6.0 and not _hechos.has("c1"): _hechos.c1 = true; hud.cartel("LA DIFUNTA CORREA")
	if p.distance_to(Vector2(16, 14)) < 17.0 and not _hechos.has("tuManada") and _cercano(17.0) and _cercano(17.0).grupo == "manada": dice("tuManada"); despues(2.5, hud.ayuda.bind("Al paso no te oyen. El trote los despierta de a poco, y el galope enseguida.", 7.0))
	if p.distance_to(Vector2(20, -17)) < 5.0 and not _hechos.has("c2"): _hechos.c2 = true; hud.cartel("LA CASA"); tomero.vida = Ajustes.VIDAS; _guarda = {"pos": Vector2(20, -13), "caballo": Vector2(22.4, -11.5), "casa": true}
	if mundo.adentro(p.x, p.y) == 1 and p.y < -30.9 and _hechos.has("limpia") and not _hechos.has("fin"): _hechos.fin = true; despues(6.0, func(): acaba = 0.01); dice("tuAlmanaque")
	if acaba > 0.0: acaba = minf(1.0, acaba + dt)
	var donde := mundo.adentro(p.x, p.y) # el techo se abre cuando uno entra
	for i in 2:
		_techo[i] = move_toward(_techo[i], 1.0 if donde == i + 1 else 0.0, dt * 3.5); var o: String = ["techo", "techo2"][i]; for m: ShaderMaterial in mundo.materiales(o): m.set_shader_parameter("saca", _techo[i])

func _camara(dt: float, al: Vector2) -> void:
	var mas := Vector2.ZERO; if tomero.montado: mas = caballo.dir() * minf(caballo.v * 0.42, 3.6)
	if al != Vector2.ZERO: mas = mas * 0.5 + al * minf(2.6, mira_lejos * 0.4)
	var a := Vector3(tomero.pos.x + mas.x, mundo.alto(tomero.pos.x, tomero.pos.y) + 0.8, tomero.pos.y + mas.y); foco = foco.lerp(a, 1.0 - exp(-dt * 4.5)); _tiembla = move_toward(_tiembla, 0.0, dt * 14.0)
	var ve := foco + (cam.basis.x * randf_range(-1, 1) + cam.basis.y * randf_range(-1, 1)) * _tiembla / Ajustes.PPM; var x := ve.dot(cam.basis.x) * Ajustes.PPM; var y := ve.dot(cam.basis.y) * Ajustes.PPM; var fx := floorf(x); var fy := floorf(y)
	cam.position = ve - cam.basis.x * ((x - fx) / Ajustes.PPM) - cam.basis.y * ((y - fy) / Ajustes.PPM) + cam.basis.z * 42.0
	final.set_shader_parameter("corre", Vector2(x - fx, -(y - fy))); final.set_shader_parameter("centro", ve); _dolor = move_toward(_dolor, 0.12 if tomero.vida <= 2 and tomero.vida > 0 else 0.0, dt * 0.8); final.set_shader_parameter("dolor", _dolor); final.set_shader_parameter("negro", _negro); final.set_shader_parameter("adentro", _techo[0])
	_fogon_t -= dt; _fogon.light_energy = 3.0 if _fogon_t > 0.0 else 0.0
	var pe := tomero.position + Vector3(0, 1.0, 0)
	for m: ShaderMaterial in [mundo.mat_hojas] + mundo.materiales("muros") + mundo.materiales("techo") + mundo.materiales("techo2"): m.set_shader_parameter("jugador", pe); m.set_shader_parameter("abre", 2.0 if tomero.montado else 1.55)
	var pasa := PackedVector4Array(); pasa.resize(10); pasa[0] = Vector4(tomero.pos.x, tomero.pos.y, 0.75, 1.0); pasa[1] = Vector4(caballo.pos.x + caballo.dir().x * 0.6, caballo.pos.y + caballo.dir().y * 0.6, 0.85, 1.0); pasa[2] = Vector4(caballo.pos.x - caballo.dir().x * 0.6, caballo.pos.y - caballo.dir().y * 0.6, 0.85, 1.0); var i := 3
	for z in poseidos: if i < 10 and z.pos.distance_to(tomero.pos) < 13.0: pasa[i] = Vector4(z.pos.x, z.pos.y, 1.0 if not z.parado() else 0.65, 0.9); i += 1
	mundo.mat_mata.set_shader_parameter("pasa", pasa)

## Si el aparato no llega, primero se simplifica el aire y después las sombras.
func _calidad(dt: float) -> void:
	_mide += dt; _cuadros += 1; if _mide < 3.0: return
	var fps := _cuadros / _mide; _mide = 0.0; _cuadros = 0; if titulo > 0.0: return
	if fps < 38.0: _lento += 1.0; if _lento == 1.0: final.set_shader_parameter("pasos", 3) 
	if fps < 30.0 and _lento >= 3.0: for l in mundo.get_children(): if l is DirectionalLight3D: l.directional_shadow_max_distance = 78.0; get_tree().root.get_viewport().positional_shadow_atlas_size = 0; RenderingServer.directional_shadow_atlas_set_size(1024, true)
