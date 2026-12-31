class_name IsoMBalas
extends Node3D
## Las descargas que vuelan: las celestes son de Josefa; las ámbar, de la nave, y se esquivan. También las rayas que avisan.

const CUANTAS := 64
var j: Node
var _l: Array = [] ## {n, v, t, mia, d}
var _rayas: Array = []
func arma(juego: Node) -> void:
	j = juego; var m: ShaderMaterial = j.mundo.material("bala"); var b := SphereMesh.new(); b.radius = 0.5; b.height = 1.0; b.radial_segments = 8; b.rings = 4
	for i in CUANTAS: var n := MeshInstance3D.new(); n.mesh = b; n.material_override = m; n.layers = 3; n.visible = false; add_child(n); _l.append({"n": n, "t": 0.0})
	var c := BoxMesh.new(); for i in 10: var n := MeshInstance3D.new(); n.mesh = c; n.material_override = m; n.layers = 3; n.visible = false; add_child(n); _rayas.append({"n": n, "t": 0.0})
func borra() -> void: for q in _l + _rayas: q.t = 0.0; q.n.visible = false
func tira(p: Vector3, v: Vector2, mia: bool, danio := 1.0, tam := 0.2) -> void:
	for q in _l: if q.t <= 0.0: q.merge({"v": v, "t": 4.0, "mia": mia, "d": danio, "tam": tam}, true); q.n.visible = true; q.n.position = p; q.n.scale = Vector3(tam * (2.6 if mia else 1.5), tam, tam); q.n.rotation.y = atan2(-v.y, v.x); q.n.set_instance_shader_parameter("color", Color(0.35, 0.95, 1.0) if mia else Color(1.0, 0.46, 0.14)); return
## Una línea finita en el aire, un instante: por acá viene el tiro.
func avisa(a: Vector2, b: Vector2, cuanto: float, c := Color(1.0, 0.3, 0.14), y := 1.1, gordo := 0.035) -> void:
	for q in _rayas: if q.t <= 0.0: q.t = cuanto; q["todo"] = cuanto; q["c"] = c; var m := (a + b) / 2.0; q.n.visible = true; q.n.position = Vector3(m.x, y, m.y); q.n.scale = Vector3(a.distance_to(b), gordo, gordo); q.n.rotation.y = atan2(-(b - a).y, (b - a).x); return
func luces() -> Array:
	var l := []; for q in _l: if q.t > 0.0 and l.size() < 2: l.append([q.n.position, 2.6, Color(0.3, 0.9, 1.1) if q.mia else Color(1.1, 0.5, 0.16), Rect2(Vector2.ZERO, IsoMMundo.TAM)])
	return l
func avanza(dt: float) -> void:
	for q in _rayas: if q.t > 0.0: q.t -= dt; q.n.visible = q.t > 0.0; q.n.set_instance_shader_parameter("color", Color(q.c, 0.25 + 0.6 * (1.0 - q.t / q.todo)))
	for q in _l:
		if q.t <= 0.0: continue
		q.t -= dt; var a := Vector2(q.n.position.x, q.n.position.z); var b: Vector2 = a + q.v * dt; var fin: bool = q.t <= 0.0; var y: float = q.n.position.y; if not q.mia: q.n.position.y = move_toward(y, 1.0, dt * 1.6)
		if q.mia:
			for z: Iso5Poseido in j.poseidos: if z.vivo() and z.estado != "piso": var c := Geometry2D.get_closest_point_to_segment(z.pos, a, b); if c.distance_to(z.pos) < z.ancho + 0.14: z.pega(q.d, q.v.normalized(), false, true); b = c; fin = true; break
		else:
			for o in [j.tomero] + j.amigos():
				if not o.alcanzable() or Geometry2D.get_closest_point_to_segment(o.pos, a, b).distance_to(o.pos) > 0.24 + q.tam * 0.4: continue
				fin = true; if o == j.tomero: o.revolea(int(q.d), q.v.normalized() * 2.2)
				else: o.sufre(q.v.normalized())
		if not fin and j.mundo.corta(a, b, 1.35) < 1.0: fin = true
		q.n.position.x = b.x; q.n.position.z = b.y
		if fin: q.t = 0.0; q.n.visible = false; j.chispas.salta(q.n.position, 6, Color("a0f0ff") if q.mia else Color("ffa040"), 2.6, -Vector3(q.v.x, -0.4, q.v.y).normalized() * 0.6, 0.25, 1.4, 3.0); j.destello(q.n.position, Color(0.4, 1.2, 1.5) if q.mia else Color(1.5, 0.7, 0.2), 2.6, 0.12)
