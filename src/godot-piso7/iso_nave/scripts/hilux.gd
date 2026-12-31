class_name IsoNHilux
extends Node3D
## La camioneta: se la lleva apuntando con la palanca hacia donde uno quiere ir. Patina en la nieve, deja huella y de noche alumbra.

const EJES := [1.555, -1.295] ## adelante y atrás
const TROCHA := 0.70
const RUEDA := 0.385
var j: Node
var pos := Vector2.ZERO
var rumbo := 0.0 ## ángulo en el suelo
var v := Vector2.ZERO
var aguante := IsoNAjustes.AGUANTE
var faros := 0.0 ## 0 a 1
var motor := true
var trabada := false ## encajada: las ruedas giran en el lugar
var _ruedas: Array[Node3D] = []
var _faro: SpotLight3D
var _cola: OmniLight3D
var _mallas: Array[MeshInstance3D] = []
var _abordo := {}
var _dobla := 0.0
var _gira := 0.0
var _y := 0.0
var _vy := 0.0
var _cabecea := Vector2.ZERO
var _frena := 0.0
var _pisadas := [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
var _golpe := 0.0
var _espera := 0.0
var _turno := 0
var _nieve_t := 0.0

func arma(juego: Node) -> void:
	j = juego; var n: Node3D = load("res://iso_nave/modelos/hilux.glb").instantiate(); add_child(n)
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D"): m.material_override = j.mundo.mat_auto; m.set_instance_shader_parameter("nieve", 1.4 if m.name == "nieve" else 0.0); m.extra_cull_margin = 1.0; _mallas.append(m)
	var r: MeshInstance3D = n.find_child("rueda", true, false)
	for i in 4:
		var q := Node3D.new(); q.position = Vector3(EJES[i / 2], RUEDA, TROCHA * (1 if i % 2 else -1)); add_child(q); var w := r.duplicate() as MeshInstance3D; w.transform = Transform3D(Basis(Vector3.UP, 0.0 if i % 2 else PI), Vector3.ZERO); q.add_child(w); w.material_override = j.mundo.mat_auto; w.set_instance_shader_parameter("nieve", 0.0); _ruedas.append(q)
	r.visible = false
	_faro = SpotLight3D.new(); _faro.light_color = Color("ffcf90"); _faro.spot_range = 34.0; _faro.spot_angle = 31.0; _faro.spot_angle_attenuation = 0.45; _faro.spot_attenuation = 0.85; _faro.position = Vector3(2.45, 1.15, 0); _faro.rotation_degrees = Vector3(-7.5, -90, 0); _faro.shadow_enabled = true; _faro.shadow_bias = 0.05; _faro.shadow_blur = 1.2; add_child(_faro)
	_cola = OmniLight3D.new(); _cola.light_color = Color("ff2a18"); _cola.omni_range = 5.5; _cola.position = Vector3(-2.75, 0.9, 0); add_child(_cola)
	_sube("tomero", Vector3(-1.32, 0.66, 0.34), "apunta_adelante", 0.0, false); _sube("soldado", Vector3(-1.40, 0.66, -0.36), "apunta_adelante", 0.0, false); _sube("voluntaria", Vector3(-2.05, 0.60, 0.42), "sentado", PI / 2, false); _sube("pibe", Vector3(-1.95, 0.60, -0.45), "sentado", -PI / 2, false)
func _sube(cual: String, p: Vector3, a: String, g: float, propio: bool) -> void:
	var c := Iso5Cuerpo.new(); add_child(c); c.position = p; c.carga(cual if propio else "../../iso_nave/modelos/" + cual, [a]); c.anima(a); c.rotation.y = g; _abordo[cual] = {"c": c, "a": a, "g": g, "t": 9.0, "mira": 0.0}
	for m in c.mallas: m.visible = String(m.name).begins_with("cuerpo") or (a != "sentado" and String(m.name).begins_with("fal"))
func baja_a_todos() -> void: for n in _abordo: _abordo[n].c.visible = false
func suben(si := true) -> void: for n in _abordo: _abordo[n].c.visible = si
func adelante() -> Vector2: return Vector2.from_angle(rumbo)
func planta(p: Vector2, r: float) -> void: pos = p; rumbo = r; v = Vector2.ZERO; _y = j.mundo.alto(p.x, p.y); _golpe = 0.0; trabada = false; for i in 4: _pisadas[i] = _en(i); _acomoda(1.0, 0.016)
func _en(i: int) -> Vector2: var f := adelante(); return pos + f * float(EJES[i / 2]) + Vector2(-f.y, f.x) * TROCHA * (1 if i % 2 else -1)

## quiere: para dónde va la palanca, en el suelo, de largo 0 a 1.
func maneja(quiere: Vector2, dt: float) -> void:
	var f := adelante(); var va := v.dot(f); var honda: float = j.mundo.honda(pos); var tope := lerpf(IsoNAjustes.TOPE, IsoNAjustes.TOPE_HONDA, honda); _frena = 0.0; _golpe -= dt; _espera -= dt
	var gira := 0.0; var pide := 0.0
	if quiere.length() > 0.1 and not trabada:
		var d := angle_difference(rumbo, quiere.angle())
		if absf(d) > 2.2: pide = -quiere.length(); _frena = 1.0 if va > 0.5 else 0.0; gira = -clampf(angle_difference(rumbo + PI, quiere.angle()) * 1.6, -1.0, 1.0) if va < -0.3 else 0.0 # para atrás
		else: pide = quiere.length() * (1.0 - 0.45 * minf(1.0, absf(d))); gira = clampf(d * 1.8, -1.0, 1.0)
	elif trabada: pide = quiere.length()
	_dobla = move_toward(_dobla, gira, dt * 4.0)
	if trabada: va = move_toward(va, 0.0, dt * 9.0)
	elif pide > 0.0: va = move_toward(va, tope * pide, dt * (IsoNAjustes.ACELERA if va < tope else 7.0))
	elif pide < 0.0: va = move_toward(va, 3.2 * pide, dt * IsoNAjustes.FRENA)
	else: va = move_toward(va, 0.0, dt * 2.6)
	rumbo += _dobla * IsoNAjustes.GIRA * clampf(va / 5.0, -1.0, 1.0) * dt; f = adelante(); var l := Vector2(-f.y, f.x); var patina := v.dot(l); patina = lerpf(patina, 0.0, 1.0 - exp(-dt * IsoNAjustes.AGARRA)); v = f * va + l * patina
	var sigue := pos + v * dt; var libre := sigue
	for e: float in [1.45, -1.35]: # dos redondeles, adelante y atrás
		var c := sigue + f * e; var s: Vector2 = j.mundo.saca(c, 0.92); var empuja := s - c
		if empuja.length() > 0.001: libre += empuja; rumbo += f.cross(empuja) * signf(e) * 0.30; var n := empuja.normalized(); var contra := -v.dot(n); if contra > 0.0: v += n * contra * 1.15; if contra > 3.0 and _golpe <= 0.0: choca(contra * 0.22, c - n)
	pos = libre; _gira += (va if not trabada else pide * 9.0) * dt / RUEDA; _acomoda(minf(1.0, dt * 10.0), dt); _huellas(); _polvo(dt, va, patina, pide)
	j.son.sigue("auto-motor", 0.34 + 0.22 * absf(pide), 0.72 + absf(va) / 13.0 + (0.5 * absf(pide) if trabada else 0.0))
func choca(cuanto: float, donde: Vector2) -> void: _golpe = 0.7; aguante = maxf(0.0, aguante - cuanto); j.son.toca("choque", minf(0.9, 0.3 + cuanto * 0.4)); j.sacude(3.0 + cuanto * 2.0); j.chispas.salta(Vector3(donde.x, _y + 0.7, donde.y), 14, Color("dfe8f4"), 4.0, Vector3.UP, 0.8, 2.4)
func _acomoda(k: float, dt: float) -> void:
	var W: IsoNMundo = j.mundo; var a: Array = range(4).map(func(i): var p := _en(i); return W.alto(p.x, p.y) - 0.07 * W.honda(p) - 0.03); var y: float = (a[0] + a[1] + a[2] + a[3]) / 4.0
	_vy += (y - _y) * 190.0 * dt - _vy * 15.0 * dt; _y += _vy * dt; if absf(_y - y) > 0.4: _y = y; _vy = 0.0
	var c := Vector2(atan2((a[0] + a[1] - a[2] - a[3]) / 2.0, 2.85), atan2((a[1] + a[3] - a[0] - a[2]) / 2.0, 1.4)); _cabecea = _cabecea.lerp(c, k); position = Vector3(pos.x, _y, pos.y); basis = Basis(Vector3.UP, -rumbo) * Basis(Vector3(0, 0, 1), _cabecea.x) * Basis(Vector3.RIGHT, -_cabecea.y)
	for i in 4: _ruedas[i].rotation = Vector3(0, -_dobla * 0.5 if i < 2 else 0.0, 0); (_ruedas[i].get_child(0) as Node3D).rotation = Vector3(0, 0 if i % 2 else PI, 0); (_ruedas[i].get_child(0) as Node3D).rotate_object_local(Vector3(0, 0, 1), -_gira * (1 if i % 2 else -1))
func _huellas() -> void:
	for i in 4:
		var p := _en(i); var u: Vector2 = _pisadas[i]; var l := u.distance_to(p); if l < 0.09: continue
		_pisadas[i] = p; if l > 3.0: continue
		var n := ceili(l / 0.11); for k in n: j.mundo.pisa_nieve(u.lerp(p, float(k + 1) / n), 0.13, 0.85)
func _polvo(dt: float, va: float, patina: float, pide: float) -> void:
	_nieve_t -= dt * (absf(va) * 1.5 + absf(patina) * 7.0 + (26.0 * absf(pide) if trabada else 0.0)); if _nieve_t > 0.0: return
	_nieve_t = 1.0; var i := randi_range(2, 3); var p := _en(i); var f := adelante(); j.chispas.salta(Vector3(p.x, _y + 0.15, p.y), 3 if trabada else 2, Color("e4ebf6") if faros < 0.5 else Color("8f9cc0"), 2.6 if trabada else 1.6, Vector3(-f.x, 0.9, -f.y), 0.7, 2.2, 7.0)
func alumbra(dt: float, cuanto: float) -> void:
	faros = move_toward(faros, cuanto, dt * 2.5); _faro.light_energy = 6.5 * faros; _faro.visible = faros > 0.01; _cola.light_energy = (0.9 + 1.6 * _frena) * faros + 0.25 * _frena; _cola.visible = _cola.light_energy > 0.01
	for m in _mallas: m.set_instance_shader_parameter("prende", faros); m.set_instance_shader_parameter("frena", _frena)
func boca() -> Vector3: return to_global(Vector3(2.35, 0.98, 0))
func cola() -> Vector3: return to_global(Vector3(-2.45, 0.85, 0))
func hacia() -> Vector3: return (basis * Vector3(1, -0.13, 0)).normalized()

## Los de la caja: siguen con la mira al que esté más cerca.
func apuntan(dt: float) -> void:
	for n in _abordo:
		var a: Dictionary = _abordo[n]; if not a.c.visible: continue
		a.t += dt; if a.t > 0.3 and a.c.ahora != a.a: a.c.anima(a.a, 1.0, 0.1)
		if a.a != "sentado": a.c.rotation.y = lerp_angle(a.c.rotation.y, a.mira if a.t < 1.2 else 0.0, minf(1.0, dt * 13.0))
		a.c.avanza(dt)
func tira() -> void:
	if _espera > 0.0: return
	_espera = IsoNAjustes.TIRA_CADA; var m: Iso5Poseido = null; var d := IsoNAjustes.TIRA_LEJOS
	for z: Iso5Poseido in j.poseidos: if z.vivo() and z.visible: var l := z.pos.distance_to(pos); if l < d: d = l; m = z
	var quien := "tomero" if _turno % 3 else "soldado"; _turno += 1; var a: Dictionary = _abordo[quien]; var o: Vector3 = a.c.global_position; var q := (m.pos if m else pos + adelante() * 14.0) - Vector2(o.x, o.z); var h := q.normalized(); a.t = 0.0; a.mira = atan2(-h.y, h.x) + rumbo; a.c.rotation.y = a.mira; a.c.anima("tira", 1.6, 0.02, true)
	var b := o + Vector3(h.x, 1.2, h.y); j.son.toca("fal", 0.7); j.fogonazo(b); j.chispas.salta(b, 6, Color("ffe0a0"), 7.0, Vector3(h.x, 0.05, h.y), 0.07, 1.4, 0.0); var hasta := q.length(); var y1: float = (m.position.y if m else _y) + 1.1; j.traza(b, Vector3(o.x + h.x * hasta, y1, o.z + h.y * hasta)); j.sacude(1.0); j.ruido(pos, 30.0, 0.4)
	if m and randf() < 0.86: m.pega(Iso5Ajustes.FAL_DANIO * 1.35, h, randf() < 0.45, true)
## Los que se lleva por delante.
func atropella() -> void:
	var f := adelante(); var va := v.length()
	for z: Iso5Poseido in j.poseidos:
		if not z.vivo(): continue
		var d := z.pos - pos; var x := d.dot(f); var y := d.dot(Vector2(-f.y, f.x)); if absf(x) > 2.65 or absf(y) > 1.15: continue
		if va > IsoNAjustes.ATROPELLA: z.pega(30.0, (v.normalized() * 1.2 + Vector2(-f.y, f.x) * signf(y) * 0.8).normalized(), true, true); z._empuje = v * 0.75; v *= 0.86; aguante = maxf(0.0, aguante - 0.25); j.son.toca("golpe", 0.9); j.sacude(3.0)
		else: z.pos += Vector2(-f.y, f.x) * signf(y) * (1.16 - absf(y)); if z.estado in ["busca", "ataca"] and _golpe <= 0.0: _golpe = 1.1; aguante = maxf(0.0, aguante - 0.45); j.son.toca("golpe", 0.7); j.sacude(1.5)
