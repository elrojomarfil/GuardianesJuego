class_name IsoEMotas
extends MultiMeshInstance3D
## El polvo que flota en la luz de las ventanas y de la linterna. Se mueve solo, en el shader; acá se lo reparte al cambiar de piso.

var mundo: IsoEMundo

func _ready() -> void:
	var b := BoxMesh.new(); b.size = Vector3(1.0, 0.5, 1.0) / IsoEAjustes.PPM; b.material = mundo.material("mota"); layers = 3; cast_shadow = SHADOW_CASTING_SETTING_OFF
	multimesh = MultiMesh.new(); multimesh.transform_format = MultiMesh.TRANSFORM_3D; multimesh.use_custom_data = true; multimesh.mesh = b; custom_aabb = AABB(Vector3(-5, -5, -5), Vector3(40, 40, 40)); mundo.motas = self
## Adelante de cada ventana, hasta donde llega el haz.
func reparte(ventanas: Array, cuartos: Dictionary) -> void:
	var r := RandomNumberGenerator.new(); r.seed = 5; multimesh.instance_count = 0; multimesh.instance_count = ventanas.size() * IsoEAjustes.MOTAS; var i := 0
	for q in ventanas:
		var c: Rect2 = cuartos[q.cuarto]; var hondo := minf(5.0, c.size.y if q.eje == "h" else c.size.x)
		for k in IsoEAjustes.MOTAS:
			var a := r.randf_range(q.a - 0.2, q.b + 0.2); var d := r.randf() * hondo; var y := maxf(0.1, r.randf_range(0.8, 2.2) - d * 0.43); multimesh.set_instance_transform(i, Transform3D(Basis(), Vector3(a, y, c.position.y + d) if q.eje == "h" else Vector3(c.position.x + d, y, a))); multimesh.set_instance_custom_data(i, Color(r.randf(), r.randf(), r.randf(), r.randf())); i += 1
