extends "res://iso_cap5/scripts/juego.gd"
## La muestra de sigilo: la calle Alem del Cap. 5, con zombies que se mueven con peso y otra manera de pasar. Lo que no está acá es lo de iso_cap5/, que no cambia.

const EMPIEZA := [["ENTRAR SIN QUE TE VEAN", 0], ["MIRARLOS DE CERCA", 1], ["PELEAR", 2]]
const PIEZAS := {"historia": "historia", "tomero": "tomero", "controles": "controles", "hud": "hud", "perro": "perro", "poseido": "poseido"}
var luz_de_tomero := 1.0
var apunta_botella := false
var cae_en := Vector2.ZERO ## dónde caería la botella
var _luz_t := 0.0
var _destella := 0.0
var _vuelan: Array = [] ## las botellas en el aire
var _vidrios: Array = [] ## dónde hay vidrios en el piso
var _cruje := 0.0
var _aros: Array[MeshInstance3D] = []
var _aro_i := 0
var _paso_aro := 0.0
var _conos: Array[MeshInstance3D] = []
var _cono_i := 0
var _charcos: Array[MeshInstance3D] = []
var _auto := {} ## el que tiene alarma: pos, suena, nodo, luz
var _pitido := 0.0
var _marca: MeshInstance3D

func _crea(que: String) -> Node: return load("res://iso_sigilo/scripts/%s.gd" % PIEZAS[que]).new()
func menu() -> Array: return EMPIEZA
func opciones() -> Array: var s := Vector2(get_tree().root.size); var e: float = hud.e; return range(EMPIEZA.size()).map(func(i): return Rect2(s.x / 2 - 80 * e, s.y * 0.5 + i * 21 * e, 160 * e, 18 * e))
func _ready() -> void:
	super._ready(); var s: Shader = load("res://iso_sigilo/shaders/piso.gdshader"); var q := PlaneMesh.new(); q.size = Vector2(2, 2)
	for k in 8: _aros.append(_en_el_piso(q, s, 0))
	for k in 14: _charcos.append(_en_el_piso(q, s, 1))
	_marca = _en_el_piso(q, s, 2)
	for k in 5: var c := _en_el_piso(ImmediateMesh.new(), s, 3); c.visible = true; _conos.append(c)
	var p := Vector2(-83.0, 24.4); _auto = {"pos": p, "suena": 0.0, "nodo": null, "sacude": 0.0, "luz": OmniLight3D.new()}; for n in ciudad.get_children(): if n is Node3D and Vector2(n.position.x, n.position.z).distance_to(p) < 0.1: _auto.nodo = n
	var l: OmniLight3D = _auto.luz; l.light_color = Color("ff9a30"); l.omni_range = 8.0; l.light_energy = 0.0; l.position = Vector3(p.x, 1.1, p.y); vp.add_child(l); empieza_en(1) # detrás del menú, los que andan dando vueltas
func _en_el_piso(m: Mesh, s: Shader, que: int) -> MeshInstance3D:
	var o := MeshInstance3D.new(); o.mesh = m; var t := ShaderMaterial.new(); t.shader = s; t.set_shader_parameter("que", que); t.render_priority = 1 if que == 1 else 3; o.material_override = t; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.visible = false; o.extra_cull_margin = 30.0; vp.add_child(o); return o
## Empieza de nuevo: sin vidrios, ni sangre, ni alarma.
func limpia() -> void: _vuelan.map(func(b): b.n.queue_free()); _vuelan.clear(); _vidrios.clear(); _auto.suena = 0.0; apunta_botella = false; for q in _charcos + _aros: q.visible = false

# ---------- el ruido ----------
func ruido(p: Vector2, r: float, dt: float) -> void:
	if p == tomero.pos and dt < 0.1: # está caminando
		for v in _vidrios: if v.distance_to(p) < 0.95: r = maxf(r, IsoSAjustes.RUIDO_VIDRIO_AGACHADO if tomero.agachado else IsoSAjustes.RUIDO_VIDRIO); _cruje -= dt; if _cruje < 0.0: _cruje = 0.4; son.toca("casquillo", 0.45, null, -0.2)
		_paso_aro -= dt; if _paso_aro < 0.0 and r > 2.0: _paso_aro = 0.42 if r < 5.0 else 0.34; _aro(p, r, 0.28 if r < 5.0 else 0.5)
	elif r > 2.0: _aro(p, minf(r, 24.0), 0.8)
	super.ruido(p, r, dt)
func _aro(p: Vector2, r: float, fuerte: float) -> void: var a := _aros[_aro_i]; _aro_i = (_aro_i + 1) % _aros.size(); a.position = Vector3(p.x, mundo.piso(p.x, p.y) + 0.06, p.y); a.visible = true; a.set_meta("t", 0.0); a.set_meta("r", r); a.set_meta("f", fuerte)
## Si va a ver qué fue: van unos pocos, los demás se quedan mirando.
func va_a_mirar(z: IsoSPoseido) -> bool:
	var n := 0; var cerca := 0
	for q: IsoSPoseido in poseidos:
		if q == z or not q.vivo() or q.fantasma or q._busca.distance_to(z._busca) > 4.0: continue
		if q.estado == "duda": n += 1
		elif q.estado == "atento" and q.pos.distance_to(z._busca) < z.pos.distance_to(z._busca) - 0.5: cerca += 1
	return n + cerca < IsoSAjustes.VAN

# ---------- la luz ----------
## Cuánta luz le da a Tomero, de 0 a 1: los faroles, el fuego, la vidriera, el fogonazo.
func _mide_luz() -> void:
	var s := 0.0; var o := tomero.pos
	for q in ciudad.luces:
		var p := Vector2(q.pos.x, q.pos.z); var d := Vector2(p.distance_to(o), q.pos.y - 0.9).length(); if d > q.n.omni_range: continue
		var k: float = pow(1.0 - d / q.n.omni_range, 1.2) * q.base * 0.62; if k > 0.04 and mundo.corta(o, o.lerp(p, 0.9), 1.0 if q.pos.y < 2.0 else 2.5) < 0.97: k *= 0.15
		s += k
	luz_de_tomero = clampf(maxf(s, _destella), 0.0, 1.0)

# ---------- la botella ----------
func puede_ahorcar() -> bool: return tomero.de_espaldas() != null
func boton(b: String) -> void:
	if b == "perro": b = "botella"
	if b == "botella":
		if titulo > 0.0 or _muerto > 0.0 or acaba > 0.0 or _fundiendo or tomero.estado != "libre": return
		if tomero.botellas <= 0: hud.cartel("NO TE QUEDAN BOTELLAS"); return
		apunta_botella = true; cae_en = tomero.pos + tomero.mira * 6.0; return
	if b in ["golpe", "tira"] and apunta_botella: apunta_botella = false; return
	if b == "golpe" and titulo <= 0.0 and _muerto <= 0.0 and puede_ahorcar(): tomero.ahorca(); return
	super.boton(b)
func larga_botella(se_arrepiente: bool) -> void:
	if not apunta_botella: return
	apunta_botella = false; if not se_arrepiente and tomero.estado == "libre": tomero.lanza(cae_en)
func _elige_donde(dt: float) -> void:
	if not apunta_botella: return
	if tomero.estado != "libre": apunta_botella = false; return
	var a := cae_en
	if controles.dedos: a = tomero.pos + (al_suelo(controles.bot_lleva.limit_length(1.6) / 1.6) * IsoSAjustes.LANZA_LEJOS if controles.bot_fue else tomero.mira * 6.0)
	elif controles.palanca: a = cae_en + al_suelo(controles.apunta) * 9.0 * dt if controles.apunta != Vector2.ZERO else cae_en
	else: var m: Vector2 = (controles.raton - get_tree().root.size / 2.0) / (Iso5Ajustes.PPM * escala); var p := foco + cam.basis.x * m.x - cam.basis.y * m.y; p += -cam.basis.z * ((p.y - 0.15) / cam.basis.z.y); a = Vector2(p.x, p.z)
	cae_en = tomero.pos + (a - tomero.pos).limit_length(IsoSAjustes.LANZA_LEJOS)
	if tomero.v.length() < 0.2 and cae_en.distance_to(tomero.pos) > 0.5: tomero.mira = tomero.mira.slerp((cae_en - tomero.pos).normalized(), minf(1.0, dt * 9.0))
## La curva: de la mano al suelo, más alta cuanto más lejos.
func arco(de: Vector3, a: Vector2, k: float) -> Vector3: var l := Vector2(de.x, de.z).distance_to(a); var p := de.lerp(Vector3(a.x, mundo.piso(a.x, a.y), a.y), k); p.y += sin(k * PI) * (0.5 + l * 0.14); return p
func vuela_botella(de: Vector3, a: Vector2) -> void:
	var n := Node3D.new(); for q in [[Vector3(0.09, 0.2, 0.09), 0.0], [Vector3(0.045, 0.12, 0.045), 0.15]]: var o := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = q[0]; var m := StandardMaterial3D.new(); m.albedo_color = Color("4f8a4a"); m.emission_enabled = true; m.emission = Color("1c3a20"); b.material = m; o.mesh = b; o.position.y = q[1]; n.add_child(o)
	vp.add_child(n); n.position = de; _vuelan.append({"n": n, "de": de, "a": a, "t": 0.0, "dura": 0.35 + Vector2(de.x, de.z).distance_to(a) * 0.055})
func _botellas(dt: float) -> void:
	for b in _vuelan.duplicate():
		b.t += dt; var k: float = b.t / b.dura; var p := arco(b.de, b.a, minf(k, 1.0)); b.n.rotation += Vector3(11, 3, 7) * dt; b.n.position = p; var s := Vector2(p.x, p.z); var pega := k >= 1.0
		for c in mundo.grilla.get(Vector2i(floori(s.x / 4), floori(s.y / 4)), PackedInt32Array()): var q: Dictionary = mundo.choques[c]; if q.alto > p.y and mundo._dentro(q, s, 0.05): pega = true; if q.c.distance_to(_auto.pos) < 0.2: _alarma()
		for z: IsoSPoseido in poseidos: if not pega and z.vivo() and z.pos.distance_to(s) < 0.34 and p.y < 1.8: pega = true; z._da(Vector2(3.0, randf_range(-3, 3))); z._empuje = (z.pos - tomero.pos).normalized() * 0.8
		if pega: _vuelan.erase(b); b.n.queue_free(); _rompe(s, p.y)
func _rompe(p: Vector2, y: float) -> void:
	son.toca("vidrio", 0.8, p); chispas.salta(Vector3(p.x, y + 0.05, p.y), 16, Color("7fc07a"), 2.6, Vector3.UP * 0.7, 9.0, 1.1); ruido(p, IsoSAjustes.RUIDO_BOTELLA, 0.9); _vidrios.append(p); if _vidrios.size() > 10: _vidrios.pop_front()

# ---------- el auto con alarma ----------
func _alarma() -> void: if _auto.suena <= 0.0: _pitido = 0.0; _auto.suena = IsoSAjustes.ALARMA; hud.cartel("LA ALARMA")
func suena(p: Vector2) -> bool: return _auto.suena > 0.0 and p == _auto.pos
## A qué lado del auto se para cada uno.
func lado_del_auto(z: IsoSPoseido, a: Vector2) -> Vector2:
	if not z.has_meta("lado"): z.set_meta("lado", (z.pos - a).angle() + randf_range(-0.7, 0.7))
	return mundo.saca(a + Vector2.from_angle(z.get_meta("lado")) * Vector2(1.6, 1.1), 0.42)
func golpearon(p: Vector2) -> void: if p == _auto.pos: _auto.sacude = 1.0
func _el_auto(dt: float) -> void:
	_auto.sacude = move_toward(_auto.sacude, 0.0, dt * 2.5); if _auto.nodo: _auto.nodo.rotation.x = sin(reloj_ * 31.0) * 0.035 * _auto.sacude
	var l: OmniLight3D = _auto.luz; if _auto.suena <= 0.0: l.light_energy = 0.0; return
	_auto.suena -= dt; var prende := fmod(_auto.suena, 0.8) > 0.4; l.light_energy = 2.6 if prende else 0.0; _pitido -= dt
	if _pitido <= 0.0: _pitido = 0.8; son.toca("alarma", 0.75, _auto.pos); _aro(_auto.pos, 20.0, 0.6); for z: IsoSPoseido in poseidos: if z.pos.distance_to(_auto.pos) < 26.0 and randf() < 0.5: z.va_al_auto(_auto.pos)
var reloj_ := 0.0

# ---------- lo que queda en el piso ----------
func murio(z: Iso5Poseido) -> void: super.murio(z); despues(1.2, func() -> void: if is_instance_valid(z): charco(z.pos))
func charco(p: Vector2) -> void: if _charcos: var c: MeshInstance3D = _charcos.pop_front(); _charcos.append(c); c.position = Vector3(p.x, mundo.piso(p.x, p.y) + 0.03, p.y); c.rotation.y = randf() * TAU; c.visible = true; c.set_meta("t", 0.0); c.set_meta("r", randf_range(0.55, 0.85)); (c.material_override as ShaderMaterial).set_shader_parameter("azar", randf() * 50.0)
## Uno que ya estaba muerto cuando llegó.
func un_muerto(p: Vector2) -> void:
	var z: IsoSPoseido = nuevo("mujer", p, ""); z.estado = "muerto"; z.vida = 0.0; z.ap.advance(0.0); z.encara(z.mira); z._a_trapo(z._ahora_en_el_mundo(), Vector3(1.4, 0, 0.6), 0.0); for i in 150: z.trapo.avanza(1.0 / 60.0)
	z._mezcla = 0.0; z.trapo.golpes = 0; z.trapo.quieto = false; charco(p)

func _process(dt: float) -> void:
	super._process(dt); if pausado: return
	dt = minf(dt, 0.05); reloj_ += dt; _luz_t -= dt; _destella = 1.0 if _fogon_t > 0.0 else move_toward(_destella, 0.0, dt * 2.0); if _luz_t < 0.0: _luz_t = IsoSAjustes.LUZ_CADA; _mide_luz()
	_elige_donde(dt); _botellas(dt); _el_auto(dt); _marca.visible = apunta_botella; if apunta_botella: _marca.position = Vector3(cae_en.x, mundo.piso(cae_en.x, cae_en.y) + 0.07, cae_en.y); _marca.scale = Vector3(0.45, 1, 0.45)
	for a in _aros: if a.visible: var t: float = a.get_meta("t", 0.0) + dt; a.set_meta("t", t); var k: float = t / 0.75; a.visible = k < 1.0; var r: float = a.get_meta("r") * (1.0 - pow(1.0 - minf(k, 1.0), 2.5)) + 0.05; a.scale = Vector3(r, 1, r); a.material_override.set_shader_parameter("fuerte", a.get_meta("f") * (1.0 - k)); a.material_override.set_shader_parameter("radio", r)
	for c in _charcos: if c.visible: var t: float = c.get_meta("t", 9.0) + dt; c.set_meta("t", t); var r: float = c.get_meta("r") * (1.0 - exp(-t * 0.45)) + 0.02; c.scale = Vector3(r, 1, r); c.material_override.set_shader_parameter("radio", r)
	_dibuja_conos()

## Para dónde miran, mientras está agachado o apunta una botella. Se rehace uno por cuadro.
func _dibuja_conos() -> void:
	var si: bool = titulo <= 0.0 and historia.modo == 0 and (tomero.agachado or apunta_botella) and acaba <= 0.0; for c in _conos: c.visible = si
	if not si: return
	var l: Array = poseidos.filter(func(z): return z.vivo() and z.estado in ["quieto", "atento", "duda"] and z.pos.distance_to(tomero.pos) < 14.0); l.sort_custom(func(a, b): return a.pos.distance_squared_to(tomero.pos) < b.pos.distance_squared_to(tomero.pos))
	_cono_i = (_cono_i + 1) % _conos.size(); var m := _conos[_cono_i].mesh as ImmediateMesh; m.clear_surfaces(); if _cono_i >= l.size(): return
	var z: IsoSPoseido = l[_cono_i]; var r: float = IsoSAjustes.VE * lerpf(IsoSAjustes.OSCURO, 1.0, luz_de_tomero) * (IsoSAjustes.AGACHADO if tomero.agachado else 1.0); var c := Color("ffe9b0").lerp(Color("ff7040"), clampf(z.alerta, 0.0, 1.0)); var n := 12; var antes := Vector3.ZERO; var medio := Vector3(z.pos.x, mundo.piso(z.pos.x, z.pos.y) + 0.08, z.pos.y)
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in n + 1:
		var d := Vector2.from_angle(z.hacia() + lerpf(-IsoSAjustes.ABRE, IsoSAjustes.ABRE, float(i) / n)); var q := z.pos + d * r * mundo.corta(z.pos, z.pos + d * r, IsoSAjustes.ALTO_AGACHADO if tomero.agachado else 1.4); var e := Vector3(q.x, mundo.piso(q.x, q.y) + 0.08, q.y)
		if i > 0: for v in [[medio, 0.34], [antes, 0.05], [e, 0.05]]: m.surface_set_color(Color(c, v[1])); m.surface_add_vertex(v[0])
		antes = e
	m.surface_end()
