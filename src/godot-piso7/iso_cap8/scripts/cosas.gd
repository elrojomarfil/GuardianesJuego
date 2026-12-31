class_name Iso8Cosas
## Lo suelto: el gato, la linterna, el saco, la mesa del plan y el dibujo (herramientas/cosas.py); el auto negro; y las personas de cada carpeta.

const DE := {"espe": 8, "clara_ropa": 8, "rubia": 8, "padre": 8, "madre": 8, "joven": 8, "senora": 8, "oficinista": 8, "obrero": 8, "hernan": 8, "duena": 8, "abuelo": 8} ## los demás son los del Cap. 5
const REPITEN := ["come", "reza", "tapa", "aguanta", "da", "duerme", "sentada", "esconde", "abraza"]
static func trae(m: Iso5Mundo, n: String) -> Node3D:
	var todo: Node3D = load("res://iso_cap8/modelos/cosas8.glb").instantiate(); var o: MeshInstance3D = todo.find_child(n); o.owner = null; o.get_parent().remove_child(o); todo.free(); var caja := Node3D.new(); caja.add_child(o); m.add_child(caja)
	for i in o.mesh.get_surface_count():
		var r: String = o.mesh.surface_get_material(i).resource_name.get_slice(".", 0); var d: String = Iso5Mundo.DIBUJO.get(r, r); o.set_surface_override_material(i, m._material("mundo", {"dibujo": load("res://iso_cap8/arte/carteles-cosas8.png") if d == "carteles" else load("res://iso_cap5/arte/%s.png" % d), "brilla": Iso5Mundo.BRILLA.get(r, 0.0)}))
	return caja
static func auto(m: Iso5Mundo, cual: String, p: Vector2, giro: float, tinte: Color) -> Node3D:
	var ch: Node3D = load("res://iso_cap5/modelos/auto-%s.glb" % cual).instantiate(); ch.position = Vector3(p.x, 0, p.y); ch.rotation_degrees.y = giro; m.add_child(ch); var mc := m._material("cuerpo")
	for o: MeshInstance3D in ch.find_children("*", "MeshInstance3D"): o.material_override = mc; o.set_instance_shader_parameter("tinte", tinte)
	return ch
static func persona(j: Node, q: String, a: Array) -> Iso5Companero:
	var c := Iso5Companero.new(); j.vp.add_child(c); c.pone(j, ("../../iso_cap8/modelos/" if DE.has(q) else "") + q, Vector2.ZERO, Vector2.RIGHT); c.quien = "clara" if q == "clara_ropa" else q; c.pelea = false; c.visible = false; a.append(c)
	for n in REPITEN: if c.ap.has_animation(n): c.ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	for m in c.mallas: if not String(m.name).begins_with("cuerpo"): m.visible = false # nadie anda con el arma en la mano
	return c
