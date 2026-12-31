class_name Iso5Despedida
extends RefCounted
## El final del capítulo: en la puerta del hospital esperan los voluntarios con dos autos y la bolsa que les dio el médico. Tomero les dice que sigan sin él, se van, y él sale a pie con Clara y el perro.
## La idea es de Cris (2026-12-27 y 2026-12-31): el capítulo termina al salir del hospital. Lo que venía después está guardado en historia_vuelta.gd.
## paso: 0 esperan, 1 hablan, 2 suben, 3 se van los autos, 4 se van ellos.

const AUTOS := [["auto-corola", 301.6], ["auto-doce", 295.0]] ## el de adelante y el de atrás: en qué x de Alem están parados
const CARRIL := 2.7 ## por dónde van, corrido del medio de la calle hacia el hospital
const MEDIO := Vector2(2.0, 0.85) ## medio largo y medio ancho de un auto
## Dónde espera cada uno, a cuánto del portón y qué hace; a qué auto sube y por qué puerta (a lo largo, y de qué lado).
const ESPERAN := {"voluntaria": [Vector2(0.9, 5.7), "quieto", 0, Vector2(0.1, -1.25)], "chofer": [Vector2(2.7, 5.6), "quieto", 0, Vector2(0.3, 1.25)], "pibe": [Vector2(-3.0, 5.7), "llevaq", 1, Vector2(-0.6, -1.25)], "soldado": [Vector2(-4.6, 6.6), "apunta", 1, Vector2(0.3, 1.25)]}
const ACELERA := 2.4
const VEL := 9.5
const SIGUE_EL_OTRO := 1.3 ## segundos que tarda en salir el de atrás
const SE_FUERON := 5.0 ## cuánto se los mira irse
const CAMINAN := 34.0 ## metros que harían, para el lado del Centro: el fundido llega antes

var h: Iso5Historia
var j: Node
var paso := 0
var t := 0.0
var _autos: Array = [] ## {n, faro, x, v, ch}
var _llamo := 0.0
var _sale := false

func _init(historia: Iso5Historia) -> void:
	h = historia; j = h.j; var m := ShaderMaterial.new(); m.shader = load("res://iso_cap5/shaders/cuerpo.gdshader")
	for q in AUTOS:
		var n: Node3D = load("res://iso_cap5/modelos/%s.glb" % q[0]).instantiate(); for o: MeshInstance3D in n.find_children("*", "MeshInstance3D"): o.material_override = m
		var f := SpotLight3D.new(); f.light_color = Color("ffe4b0"); f.light_energy = 14.0; f.spot_range = 20.0; f.spot_angle = 30.0; f.spot_attenuation = 0.8; f.position = Vector3(1.9, 1.15, 0); f.rotation_degrees = Vector3(-15, -90, 0); n.add_child(f)
		var r := OmniLight3D.new(); r.light_color = Color("ff3020"); r.light_energy = 1.4; r.omni_range = 3.2; r.position = Vector3(-2.35, 0.7, 0); n.add_child(r)
		j.mundo.add_child(n); _autos.append({"n": n, "x": q[1], "v": 0.0, "ch": j.mundo._suma({"c": Vector2(9999, 9999), "m": Vector2(MEDIO.length(), 0), "r": 0.0, "x": Vector2.RIGHT, "y": Vector2.DOWN, "alto": 1.35, "tipo": ""})})
	for i in _autos.size(): _estorba(i, true)
	guarda()

## Contra un auto parado se choca. Se vuelve a anotar en la grilla del mapa donde está; al irse, queda lejos.
func _estorba(i: int, si: bool) -> void:
	var c: Dictionary = j.mundo.choques[_autos[i].ch]; if not si: c.c = Vector2(9999, 9999); return
	var a := _donde(AUTOS[i][1]); c.c = a[0]; c.m = MEDIO; c.x = a[1]; c.y = Vector2(-a[1].y, a[1].x); var e := Vector2.ONE * (MEDIO.x + 1.0)
	for x in range(floori((c.c.x - e.x) / 4), floori((c.c.x + e.x) / 4) + 1): for y in range(floori((c.c.y - e.y) / 4), floori((c.c.y + e.y) / 4) + 1):
		var k := Vector2i(x, y); var l: PackedInt32Array = j.mundo.grilla.get(k, PackedInt32Array()); if not l.has(_autos[i].ch): l.append(_autos[i].ch); j.mundo.grilla[k] = l
## En esa x de la calle: el punto y para dónde va.
func _donde(x: float) -> Array: var p: Vector2 = j.mundo.alem(x, CARRIL); return [p, (j.mundo.alem(x + 1.5, CARRIL) - j.mundo.alem(x - 1.5, CARRIL)).normalized()]
func _pone(a: Dictionary) -> void: var q := _donde(a.x); a.n.position = Vector3(q[0].x, j.mundo.piso(q[0].x, q[0].y), q[0].y); a.n.rotation.y = -atan2(q[1].y, q[1].x)
## Todavía no es el momento: ni autos ni voluntarios.
func guarda() -> void:
	for i in _autos.size(): _autos[i].n.visible = false; _estorba(i, false)

func arranca() -> void:
	paso = 0; t = 0.0; _sale = false; _llamo = 0.0
	for i in _autos.size(): var a: Dictionary = _autos[i]; a.x = AUTOS[i][1]; a.v = 0.0; a.n.visible = true; _pone(a); _estorba(i, true)
	var p: Vector2 = j.mundo.lugar2("porton"); for c in _ellos(): var q: Array = ESPERAN[c.quien]; c.visible = true; c.sigue = false; c.planta(j.mundo.saca(p + q[0], 0.3), Vector2(0.9, 0.4) if c.quien == "soldado" else Vector2(-0.2, -1), q[1])
func _ellos() -> Array: return h.amigos.filter(func(c): return ESPERAN.has(c.quien))
func _uno(q: String) -> Iso5Companero: return _ellos().filter(func(c): return c.quien == q)[0]

func avanza(dt: float) -> void:
	t += dt; if paso < 4 and not _autos.is_empty(): j.son.sigue("auto-motor", (0.2 if paso < 3 else 0.42) * clampf(1.3 - j.tomero.pos.distance_to(Vector2(_autos[1].n.position.x, _autos[1].n.position.z)) / 30.0, 0.0, 1.0), 0.72 + _autos[1].v / 26.0)
	match paso:
		0: _esperan(dt)
		2: if t > 1.0 and _ellos().all(func(c): return not c.visible): _a(3)
		3: _se_van(dt)
		4: _se_van(dt); if not _sale and t > 3.6: _sale = true; j.fin()
func _a(n: int) -> void: paso = n; t = 0.0

func _esperan(dt: float) -> void:
	_llamo -= dt; var T: Iso5Tomero = j.tomero; var v := _uno("voluntaria"); var d := T.pos.distance_to(v.pos)
	if d < 9.0: v.mira = v.mira.slerp((T.pos - v.pos).normalized(), minf(1.0, dt * 4.0))
	if d > 17.0 and T.pos.y > j.mundo.lugar2("porton").y + 1.0 and _llamo <= 0.0: _llamo = 9.0; j.hud.cartel("LOS VOLUNTARIOS TE ESPERAN EN LA PUERTA")
	if d < 4.2 and j._hechos.has("c5Volvio") and not j.hud.hablando() and h.clara.pos.distance_to(T.pos) < 7.0: _hablan(v)
func _hablan(v: Iso5Companero) -> void:
	_a(1); h._para(); var T: Iso5Tomero = j.tomero; T.v = Vector2.ZERO; T.mira = (v.pos - T.pos).normalized(); for q in ["voluntaria", "chofer", "pibe"]: var c := _uno(q); c.mira = (T.pos - c.pos).normalized()
	h.clara.mira = (v.pos - h.clara.pos).normalized(); h.mira_a = Vector3((T.pos.x + v.pos.x) / 2.0 + 2.0, 0.9, (T.pos.y + v.pos.y) / 2.0 + 1.2); j.dice("c5Despedida", false); j.al_callar(_suben)
## Cada uno va hasta su puerta, y ahí ya está adentro.
func _suben() -> void:
	_a(2); var i := 0
	for c in _ellos():
		var q: Array = ESPERAN[c.quien]; var a := _donde(AUTOS[q[2]][1]); var p: Vector2 = a[0] + a[1] * q[3].x + Vector2(-a[1].y, a[1].x) * q[3].y; c.hace = "quieto"
		j.despues(0.15 + i * 0.35, func(): if paso == 2: c.apura = 1.7; c.anda(p); _sube(c, 0.0)); i += 1
func _sube(c: Iso5Companero, va: float) -> void:
	if paso != 2: return
	if c._va == null or va > 6.0: c.visible = false; j.son.toca("puerta-cierra", 0.55, c.pos, 0.35); return
	j.despues(0.1, _sube.bind(c, va + 0.1))
func _se_van(dt: float) -> void:
	for i in _autos.size():
		var a: Dictionary = _autos[i]; if not a.n.visible or paso == 3 and t < 0.7 + i * SIGUE_EL_OTRO: continue
		if a.v == 0.0: _estorba(i, false)
		a.v = minf(VEL, a.v + ACELERA * dt); a.x += a.v * dt; _pone(a); if a.x > 372.0: a.n.visible = false
	if paso == 3 and t > SE_FUERON: _se_queda_con_ella()
func _se_queda_con_ella() -> void:
	_a(4); t = -999.0; h.clara.mira = (j.tomero.pos - h.clara.pos).normalized(); j.tomero.mira = -h.clara.mira; j.dice("c5ClaraAnda", false)
	j.al_callar(func(): t = 0.0; h.mira_a = Vector3(j.tomero.pos.x - 4.0, 0.9, j.tomero.pos.y + 0.5); j.perro.modo = "sigue"; h.guia = j.mundo.saca(j.mundo.alem(j.tomero.pos.x - CAMINAN, 5.0), 0.4))
