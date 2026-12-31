extends "res://iso_cap5/scripts/juego.gd"
## El sigilo, encima del juego del Cap. 5: la luz que le da a Tomero, el ruido, la botella, el auto con alarma y lo que queda en el piso. Lo usan la muestra (juego.gd), la calle del Cap. 5 (juego_cap5.gd) la parte de Tomero del Cap. 7 (iso_cap7/scripts/juego_tomero.gd) y el Cap. 8 (iso_cap8/scripts/juego.gd).

var luz_de_tomero := 1.0
var apunta_botella := false
var cae_en := Vector2.ZERO ## dónde caería la botella
var _luz_t := 0.0
var _destella := 0.0
var _vuelan: Array = [] ## las botellas en el aire
var _vidrios: Array = [] ## dónde hay vidrios en el piso
var _cruje := 0.0
var _conos: Array[MeshInstance3D] = []
var _charcos: Array[MeshInstance3D] = []
var _auto := {} ## el que tiene alarma: pos, suena, nodo, luz
var _pitido := 0.0
var _marca: MeshInstance3D

func _crea(que: String) -> Node: return {"tomero": IsoSTomero, "controles": IsoSControles, "hud": IsoSHud, "poseido": IsoSPoseido}[que].new() if que in ["tomero", "controles", "hud", "poseido"] else super._crea(que)
## Si ahora se juega con sigilo: está el ojo arriba y se marca lo que ve cada zombie cuando aparece.
func hay_sigilo() -> bool: return true
func _pasa_a(cual: String) -> void: super._pasa_a(cual); limpia()
func como_se_hace() -> String:
	if controles.dedos: return "Agachado hacés menos ruido y les cuesta más verte. Si no te vio, acercate por la espalda: TIRAR pasa a ser ATACAR."
	return "%s: agacharte. Agachado hacés menos ruido y les cuesta más verte. Si no te vio, acercate por la espalda y matalo con %s." % (["B", "A"] if controles.palanca else ["C", "E"])
func como_se_tira() -> String: return "Es una sola. Sostené BOTELLA, arrastrá hasta donde tiene que caer y soltá: van a ir a mirar ahí." if controles.dedos else "Es una sola. Sostené LB, elegí con la palanca derecha dónde cae y soltá: van a ir a mirar ahí." if controles.palanca else "Es una sola. Sostené G, elegí con el mouse dónde cae y soltá: van a ir a mirar ahí."
func _ready() -> void:
	super._ready(); _arma_sigilo()
## Lo que se dibuja en el piso y el auto con alarma. El Cap. 8 arma lo suyo y después llama acá.
func _arma_sigilo() -> void:
	var s: Shader = load("res://iso_sigilo/shaders/piso.gdshader"); var q := PlaneMesh.new(); q.size = Vector2(2, 2)
	for k in 14: _charcos.append(_en_el_piso(q, s, 1))
	_marca = _en_el_piso(q, s, 2)
	for k in 8: _conos.append(_en_el_piso(ImmediateMesh.new(), s, 3))
	var p := Vector2(-83.0, 24.4); _auto = {"pos": p, "suena": 0.0, "nodo": null, "sacude": 0.0, "luz": OmniLight3D.new()}; for n in ciudad.get_children(): if n is Node3D and Vector2(n.position.x, n.position.z).distance_to(p) < 0.1: _auto.nodo = n
	var l: OmniLight3D = _auto.luz; l.light_color = Color("ff9a30"); l.omni_range = 8.0; l.light_energy = 0.0; l.position = Vector3(p.x, 1.1, p.y); vp.add_child(l)
func _en_el_piso(m: Mesh, s: Shader, que: int) -> MeshInstance3D:
	var o := MeshInstance3D.new(); o.mesh = m; var t := ShaderMaterial.new(); t.shader = s; t.set_shader_parameter("que", que); t.render_priority = 1 if que == 1 else 3; o.material_override = t; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.visible = false; o.extra_cull_margin = 30.0; vp.add_child(o); return o
## Empieza de nuevo: sin vidrios, ni sangre, ni alarma.
func limpia() -> void:
	_vuelan.map(func(b): b.n.queue_free()); _vuelan.clear(); _vidrios.clear(); if _auto: _auto.suena = 0.0
	apunta_botella = false; for q in _charcos: q.visible = false

# ---------- el ruido ----------
func ruido(p: Vector2, r: float, dt: float) -> void:
	if p == tomero.pos and dt < 0.1: # está caminando
		for v in _vidrios: if v.distance_to(p) < 0.95: r = maxf(r, IsoSAjustes.RUIDO_VIDRIO_AGACHADO if tomero.agachado else IsoSAjustes.RUIDO_VIDRIO); _cruje -= dt; if _cruje < 0.0: _cruje = 0.4; son.toca("casquillo", 0.45, null, -0.2)
	super.ruido(p, r, dt)
## Si va a ver qué fue: van unos pocos, los demás se quedan mirando.
func va_a_mirar(z: IsoSPoseido) -> bool:
	var n := 0; var cerca := 0
	for q: Iso5Poseido in poseidos:
		if q == z or not q is IsoSPoseido or not q.vivo() or q.fantasma or q._busca.distance_to(z._busca) > 4.0: continue
		if q.estado == "duda": n += 1
		elif q.estado == "atento" and q.pos.distance_to(z._busca) < z.pos.distance_to(z._busca) - 0.5: cerca += 1
	return n + cerca < IsoSAjustes.VAN

# ---------- lo que hace cada uno ----------
## Los que están en la calle, cada uno en lo suyo. hay: [quién, x por la calle, cuánto corrido]. tareas, por su número: vaga (vueltas de tantos metros), come (a un muerto, en x y cuánto corrido), golpea (el frente que tenga al norte). El que no está se queda quieto. hay puede ser un Dictionary, si cada uno tiene nombre en vez de número.
func pone_a_hacer(tareas: Dictionary, hay: Variant) -> void:
	var muertos := {}
	for z: Iso5Poseido in poseidos.duplicate():
		if not z is IsoSPoseido or not z.has_meta("cual") or not tareas.has(z.get_meta("cual")): continue
		var q: Array = tareas[z.get_meta("cual")]; var h: Array = hay[z.get_meta("cual")]
		match q[0]:
			"vaga":
				var r: Array[Vector2] = []; for p in [Vector2.ZERO, Vector2(1.0, 0.45), Vector2(0.35, -0.5)]: r.append(mundo.saca(mundo.alem(h[1] + p.x * q[1], clampf(h[2] + p.y * absf(q[1]), -4.0, 11.5)), 0.4))
				z.ocupa("vaga", z.pos, r)
			"come":
				var m: Vector2 = mundo.alem(q[1], q[2]); if not muertos.has(m): muertos[m] = 0; un_muerto(m)
				a_comer(z, m, muertos[m]); muertos[m] += 1
			"golpea":
				var p := _pared(h[1], h[2]); if p == Vector2.INF: continue
				z.pos = mundo.saca(p, 0.35); z.ocupa("golpea", p + (p - mundo.alem(h[1], h[2] - 3.0)).normalized() * 0.8)
## Lo pone a comer a ese muerto, del lado que esté libre.
func a_comer(z: IsoSPoseido, m: Vector2, lado := 0) -> void: z.pos = mundo.saca(m + Vector2(0.75, 0.35).rotated(lado * PI), 0.3); z.ocupa("come", m)
## Parado contra el frente que hay al norte de ese punto, o nada si está lejos.
func _pared(x: float, fuera: float) -> Vector2:
	for i in 50: var p: Vector2 = mundo.alem(x, fuera + i * 0.15); if mundo.corta(p, mundo.alem(x, fuera + i * 0.15 + 0.7), 1.2) < 0.98: return p
	return Vector2.INF
## Salen a ver qué hay, sin saber dónde está.
func salen_a_buscar(l: Array) -> void:
	for z in l: if z is IsoSPoseido: z.sabe = false; z.alerta = 0.0; z._signo = 0.0; z._busca = mundo.saca(tomero.pos + Vector2.from_angle(randf() * TAU) * randf_range(3.0, 6.0), 0.4); z._duda()

# ---------- la luz ----------
## Cuánta luz le da a Tomero, de 0 a 1: los faroles, el fuego, la vidriera, el fogonazo.
func _mide_luz() -> void:
	var s := 0.0; var o := tomero.pos
	if parte == "hospital": # adentro alumbran las velas, y un poco lo que entra por las ventanas
		for q in mundo.alumbran(o): var p := Vector2(q[0].x, q[0].z); s += pow(maxf(0.0, 1.0 - p.distance_to(o) / q[1]), 1.2) * q[2].r * 0.45 * (1.0 if mundo.corta(o, o.lerp(p, 0.9), 1.0) > 0.97 else 0.15)
		luz_de_tomero = clampf(maxf(s + historia.claridad(), _destella), 0.0, 1.0); return
	for q in ciudad.luces:
		var p := Vector2(q.pos.x, q.pos.z); var d := Vector2(p.distance_to(o), q.pos.y - 0.9).length(); if d > q.n.omni_range: continue
		var k: float = pow(1.0 - d / q.n.omni_range, 1.2) * q.base * 0.62; if k > 0.04 and mundo.corta(o, o.lerp(p, 0.9), 1.0 if q.pos.y < 2.0 else 2.5) < 0.97: k *= 0.15
		s += k
	luz_de_tomero = clampf(maxf(s, _destella), 0.0, 1.0)

# ---------- la botella ----------
func puede_ahorcar() -> bool: return hay_sigilo() and tomero.de_espaldas() != null
func _accion() -> Array:
	if puede_ahorcar(): return [tomero.de_espaldas().position + Vector3(0, 1.5, 0), 9.0, "MATAR", tomero.ahorca]
	return super._accion()
func boton(b: String) -> void:
	if b == "perro" and not con_perro: b = "botella" # LB
	if b == "botella":
		if titulo > 0.0 or _muerto > 0.0 or acaba > 0.0 or _fundiendo or historia.quieta() or historia.segura() or tomero.estado != "libre" or not hay_sigilo(): return
		if tomero.botellas <= 0: return
		apunta_botella = true; cae_en = tomero.pos + tomero.mira * 6.0; return
	if b in ["golpe", "tira"] and apunta_botella: apunta_botella = false; return
	if b in ["golpe", "ataca"] and titulo <= 0.0 and _muerto <= 0.0 and not _fundiendo and not historia.quieta() and puede_ahorcar(): tomero.ahorca(); return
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
func una_botella() -> Node3D:
	var n := Node3D.new(); for q in [[Vector3(0.09, 0.2, 0.09), 0.0], [Vector3(0.045, 0.12, 0.045), 0.15]]: var o := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = q[0]; var m := StandardMaterial3D.new(); m.albedo_color = Color("4f8a4a"); m.emission_enabled = true; m.emission = Color("1c3a20"); b.material = m; o.mesh = b; o.position.y = q[1]; n.add_child(o)
	vp.add_child(n); return n
func vuela_botella(de: Vector3, a: Vector2) -> void:
	var n := una_botella(); n.position = de; _vuelan.append({"n": n, "de": de, "a": a, "t": 0.0, "dura": 0.35 + Vector2(de.x, de.z).distance_to(a) * 0.055})
func _botellas(dt: float) -> void:
	for b in _vuelan.duplicate():
		b.t += dt; var k: float = b.t / b.dura; var p := arco(b.de, b.a, minf(k, 1.0)); b.n.rotation += Vector3(11, 3, 7) * dt; b.n.position = p; var s := Vector2(p.x, p.z); var pega := k >= 1.0
		for c in mundo.grilla.get(Vector2i(floori(s.x / 4), floori(s.y / 4)), PackedInt32Array()): var q: Dictionary = mundo.choques[c]; if q.alto > p.y and mundo._dentro(q, s, 0.05): pega = true; if q.c.distance_to(_auto.pos) < 0.2: _alarma()
		for z: Iso5Poseido in poseidos: if not pega and z is IsoSPoseido and z.vivo() and z.pos.distance_to(s) < 0.34 and p.y < 1.8: pega = true; z._da(Vector2(3.0, randf_range(-3, 3))); z._empuje = (z.pos - tomero.pos).normalized() * 0.8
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
	if _pitido <= 0.0: _pitido = 0.8; son.toca("alarma", 0.75, _auto.pos); for z: Iso5Poseido in poseidos: if z is IsoSPoseido and z.pos.distance_to(_auto.pos) < 26.0 and randf() < 0.5: z.va_al_auto(_auto.pos)
var reloj_ := 0.0

# ---------- lo que queda en el piso ----------
func murio(z: Iso5Poseido) -> void: super.murio(z); despues(1.2, func() -> void: if is_instance_valid(z): charco(z.pos))
func charco(p: Vector2) -> void: if _charcos: var c: MeshInstance3D = _charcos.pop_front(); _charcos.append(c); c.position = Vector3(p.x, mundo.piso(p.x, p.y) + 0.03, p.y); c.rotation.y = randf() * TAU; c.visible = true; c.set_meta("t", 0.0); c.set_meta("r", randf_range(0.55, 0.85)); (c.material_override as ShaderMaterial).set_shader_parameter("azar", randf() * 50.0)
## Uno que ya estaba muerto cuando llegó.
func un_muerto(p: Vector2, tipo := "mujer") -> void:
	var z: IsoSPoseido = nuevo(tipo, p, "caido"); z.estado = "muerto"; z.vida = 0.0; z.ap.advance(0.0); z.encara(z.mira); z._a_trapo(z._ahora_en_el_mundo(), Vector3(1.4, 0, 0.6), 0.0); for i in 150: z.trapo.avanza(1.0 / 60.0)
	z._mezcla = 0.0; z.trapo.golpes = 0; z.trapo.quieto = false; charco(p)

func _process(dt: float) -> void:
	super._process(dt); if pausado: return
	dt = minf(dt, 0.05); reloj_ += dt; _luz_t -= dt; _destella = 1.0 if _fogon_t > 0.0 else move_toward(_destella, 0.0, dt * 2.0); if _luz_t < 0.0 and hay_sigilo(): _luz_t = IsoSAjustes.LUZ_CADA; _mide_luz()
	_elige_donde(dt); _botellas(dt)
	if hay_sigilo(): _el_auto(dt)
	_marca.visible = apunta_botella; if apunta_botella: _marca.position = Vector3(cae_en.x, mundo.piso(cae_en.x, cae_en.y) + 0.07, cae_en.y); _marca.scale = Vector3(0.45, 1, 0.45)
	for c in _charcos: if c.visible: var t: float = c.get_meta("t", 9.0) + dt; c.set_meta("t", t); var r: float = c.get_meta("r") * (1.0 - exp(-t * 0.45)) + 0.02; c.scale = Vector3(r, 1, r); c.material_override.set_shader_parameter("radio", r)
	_dibuja_conos(dt)

## Lo que ve cada uno, apenas marcado cuando aparece en la pantalla por primera vez. Después se va y no vuelve (pedido de Cris).
func _dibuja_conos(dt: float) -> void:
	var l := []; if titulo <= 0.0 and acaba <= 0.0 and _negro < 0.3 and hay_sigilo():
		var caja := Rect2(Vector2.ZERO, Vector2(get_tree().root.size)).grow(-30.0)
		for z: Iso5Poseido in poseidos:
			if not z is IsoSPoseido: continue
			var t: float = z.get_meta("cono", -1.0); if t > IsoSAjustes.CONO_DURA or not z.vivo(): continue
			if t < 0.0 and (l.size() >= _conos.size() or not caja.has_point(en_pantalla(z.position + Vector3(0, 1, 0)))): continue
			t = maxf(t, 0.0) + dt; z.set_meta("cono", 99.0 if z.sabe else t); l.append(z)
	for i in _conos.size(): _conos[i].visible = i < l.size(); if i < l.size(): _un_cono(_conos[i], l[i])
func _un_cono(o: MeshInstance3D, z: IsoSPoseido) -> void:
	var t: float = z.get_meta("cono"); o.material_override.set_shader_parameter("fuerte", minf(smoothstep(0.0, 0.5, t), smoothstep(IsoSAjustes.CONO_DURA, IsoSAjustes.CONO_DURA - 1.2, t)))
	var m := o.mesh as ImmediateMesh; m.clear_surfaces(); var r: float = IsoSAjustes.VE * lerpf(IsoSAjustes.OSCURO, 1.0, luz_de_tomero) * (IsoSAjustes.AGACHADO if tomero.agachado else 1.0); var c := Color("e8ecff"); var n := 10; var antes := Vector3.ZERO; var medio := Vector3(z.pos.x, mundo.piso(z.pos.x, z.pos.y) + 0.08, z.pos.y)
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in n + 1:
		var d := Vector2.from_angle(z.hacia() + lerpf(-IsoSAjustes.ABRE, IsoSAjustes.ABRE, float(i) / n)); var q := z.pos + d * r * mundo.corta(z.pos, z.pos + d * r, IsoSAjustes.ALTO_AGACHADO if tomero.agachado else 1.4); var e := Vector3(q.x, mundo.piso(q.x, q.y) + 0.08, q.y)
		if i > 0: for v in [[medio, 0.2], [antes, 0.02], [e, 0.02]]: m.surface_set_color(Color(c, v[1])); m.surface_add_vertex(v[0])
		antes = e
	m.surface_end()
