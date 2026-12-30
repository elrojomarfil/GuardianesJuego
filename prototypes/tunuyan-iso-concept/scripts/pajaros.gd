# PROTOTYPE - NOT FOR PRODUCTION
class_name Pajaros
extends Node3D
## Bandadas en el pasto: comen quietas, y si pasa algo rápido o suena un tiro, levantan vuelo todas juntas.

const DONDE := [Vector2(-22, 71), Vector2(4, 52), Vector2(-40, 52), Vector2(10, 24), Vector2(-33, 27), Vector2(34, 22), Vector2(47, 8), Vector2(-60, 38), Vector2(20, -8), Vector2(70, 32), Vector2(66, -58), Vector2(80, -70), Vector2(-2, -4), Vector2(24, 60), Vector2(54, 52), Vector2(-74, 60)]
var j: Node
var _l: Array = []

func arma(juego: Node) -> void:
	j = juego; var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(0.13, 0, 0), Vector3(-0.12, 0, 0), Vector3(-0.02, 0.0, 0.27), Vector3(0.13, 0, 0), Vector3(-0.12, 0, 0), Vector3(-0.02, 0.0, -0.27), Vector3(0.15, 0.03, 0), Vector3(-0.17, 0.02, 0.05), Vector3(-0.17, 0.02, -0.05)])
	var n := PackedVector3Array(); for i in 9: n.append(Vector3.UP)
	a[Mesh.ARRAY_NORMAL] = n; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); var mat := ShaderMaterial.new(); mat.shader = load("res://shaders/pajaro.gdshader")
	for d in DONDE:
		var u := MultiMesh.new(); u.transform_format = MultiMesh.TRANSFORM_3D; u.use_custom_data = true; u.mesh = m; u.instance_count = 7; var o := MultiMeshInstance3D.new(); o.multimesh = u; o.material_override = mat; o.custom_aabb = AABB(Vector3(d.x - 40, -3, d.y - 40), Vector3(80, 40, 80)); add_child(o); var b := {"c": d, "u": u, "o": o, "t": -1.0, "p": []}
		for i in 7: b.p.append({"o": d + Vector2.from_angle(randf() * TAU) * randf_range(0.3, 2.4), "g": randf() * TAU, "f": randf()})
		_l.append(b); _dibuja(b)
func espanta(p: Vector2, r: float) -> void: for b in _l: if b.t < 0.0 and p.distance_to(b.c) < r: b.t = 0.0; b.va = (b.c - p).normalized() if p.distance_to(b.c) > 0.1 else Vector2.RIGHT; j.son.toca("aire", 0.5, b.c, 0.5); j.despues(0.12, func(): j.son.toca("aire", 0.4, b.c, 0.7))
func avanza(dt: float) -> void:
	for b in _l:
		if b.t >= 0.0: b.t += dt; if b.t > 40.0 and j.tomero.pos.distance_to(b.c) > 30.0: b.t = -1.0
		b.o.visible = b.t < 7.0 and j.tomero.pos.distance_to(b.c) < 45.0; if b.o.visible: _dibuja(b)
func _dibuja(b: Dictionary) -> void:
	for i in 7:
		var q: Dictionary = b.p[i]; var t: float = b.t - q.f * 0.35; var p := Vector3(q.o.x, j.mundo.alto(q.o.x, q.o.y) + 0.12, q.o.y); var g: float = q.g; var ala := 0.0
		if t > 0.0: var d: Vector2 = (b.va as Vector2).rotated((q.f - 0.5) * 1.1); p += Vector3(d.x, 0, d.y) * (t * 3.0 + t * t * 0.9) + Vector3.UP * (2.4 * t + 0.25 * t * t); g = d.angle(); ala = 1.0
		elif fmod(Time.get_ticks_msec() * 0.001 + q.f * 5.0, 3.0) < 0.3: p.y -= 0.05
		b.u.set_instance_transform(i, Transform3D(Basis(Vector3.UP, -g), p)); b.u.set_instance_custom_data(i, Color(ala, q.f, 0, 0))
