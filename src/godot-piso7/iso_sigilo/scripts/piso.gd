class_name IsoSPiso
extends Node3D
## Lo que el sigilo dibuja en el piso: la sangre que queda y lo que ve cada zombie, que se marca apenas cuando aparece. Lo usan sigilo.gd y, sin heredar de él, el Cap. 9 (iso_nave).

var j: Node
var cuesta := false ## el terreno tiene pendiente (la montaña): la sangre va acostada en ella
var _conos: Array[MeshInstance3D] = []
var _charcos: Array[MeshInstance3D] = []

func arma(juego: Node) -> void:
	j = juego; var q := PlaneMesh.new(); q.size = Vector2(2, 2)
	for k in 14: _charcos.append(pone(q, 1))
	for k in 8: _conos.append(pone(ImmediateMesh.new(), 3))
## que: 1 sangre, 2 donde cae la botella, 3 lo que ve uno
func pone(m: Mesh, que: int) -> MeshInstance3D:
	var o := MeshInstance3D.new(); o.mesh = m; var t := ShaderMaterial.new(); t.shader = load("res://iso_sigilo/shaders/piso.gdshader"); t.set_shader_parameter("que", que); t.render_priority = 1 if que == 1 else 3; o.material_override = t; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.visible = false; o.extra_cull_margin = 30.0; add_child(o); return o
func limpia() -> void: for q in _charcos + _conos: q.visible = false
func alto(p: Vector2) -> float: return j.mundo.alto(p.x, p.y) if cuesta else j.mundo.piso(p.x, p.y)
func charco(p: Vector2) -> void:
	var c: MeshInstance3D = _charcos.pop_front(); _charcos.append(c); c.position = Vector3(p.x, alto(p) + (0.05 if cuesta else 0.03), p.y); var b := Basis(Vector3.UP, randf() * TAU)
	if cuesta: var n := Vector3(alto(p - Vector2(0.4, 0)) - alto(p + Vector2(0.4, 0)), 0.8, alto(p - Vector2(0, 0.4)) - alto(p + Vector2(0, 0.4))).normalized(); b = Basis(Quaternion(Vector3.UP, n)) * b
	c.basis = b; c.visible = true; c.set_meta("b", b); c.set_meta("t", 0.0); c.set_meta("r", randf_range(0.55, 0.85)); (c.material_override as ShaderMaterial).set_shader_parameter("azar", randf() * 50.0)
func avanza(dt: float) -> void:
	for c in _charcos: if c.visible: var t: float = c.get_meta("t") + dt; c.set_meta("t", t); var r: float = c.get_meta("r") * (1.0 - exp(-t * 0.45)) + 0.02; c.basis = (c.get_meta("b") as Basis) * Basis.from_scale(Vector3(r, 1, r)); c.material_override.set_shader_parameter("radio", r)
	_los_conos(dt)

## Lo que ve cada uno, apenas marcado cuando aparece en la pantalla por primera vez. Después se va y no vuelve (pedido de Cris).
func _los_conos(dt: float) -> void:
	var l := []; if j.titulo <= 0.0 and j.acaba <= 0.0 and j._negro < 0.3 and j.hay_sigilo():
		var caja := Rect2(Vector2.ZERO, Vector2(get_tree().root.size)).grow(-30.0)
		for z: Iso5Poseido in j.poseidos:
			if not z is IsoSPoseido: continue
			var t: float = z.get_meta("cono", -1.0); if t > IsoSAjustes.CONO_DURA or not z.vivo() or z.estado == "helado": continue
			if t < 0.0 and (l.size() >= _conos.size() or not caja.has_point(j.en_pantalla(z.position + Vector3(0, 1, 0)))): continue
			t = maxf(t, 0.0) + dt; z.set_meta("cono", 99.0 if z.sabe else t); l.append(z)
	for i in _conos.size(): _conos[i].visible = i < l.size(); if i < l.size(): _un_cono(_conos[i], l[i])
func _un_cono(o: MeshInstance3D, z: IsoSPoseido) -> void:
	var T: Iso5Tomero = j.tomero; var t: float = z.get_meta("cono"); o.material_override.set_shader_parameter("fuerte", minf(smoothstep(0.0, 0.5, t), smoothstep(IsoSAjustes.CONO_DURA, IsoSAjustes.CONO_DURA - 1.2, t)))
	var m := o.mesh as ImmediateMesh; m.clear_surfaces(); var r: float = IsoSAjustes.VE * lerpf(IsoSAjustes.OSCURO, 1.0, j.luz_de_tomero) * (IsoSAjustes.AGACHADO if T.agachado else 1.0); var c := Color("e8ecff"); var n := 10; var antes := Vector3.ZERO; var medio := Vector3(z.pos.x, alto(z.pos) + 0.08, z.pos.y)
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in n + 1:
		var d := Vector2.from_angle(z.hacia() + lerpf(-IsoSAjustes.ABRE, IsoSAjustes.ABRE, float(i) / n)); var q: Vector2 = z.pos + d * r * j.mundo.corta(z.pos, z.pos + d * r, IsoSAjustes.ALTO_AGACHADO if T.agachado else 1.4); var e := Vector3(q.x, alto(q) + 0.08, q.y)
		if i > 0: for v in [[medio, 0.2], [antes, 0.02], [e, 0.02]]: m.surface_set_color(Color(c, v[1])); m.surface_add_vertex(v[0])
		antes = e
	m.surface_end()
