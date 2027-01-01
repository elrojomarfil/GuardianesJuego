class_name IsoEPiso
extends IsoSPiso
## La sangre y lo que ve cada zombie cuando aparece, como en iso_sigilo/, pero con las cuentas de luz del edificio: lo que Josefa no ve no se dibuja.

func arma(juego: Node) -> void:
	j = juego; var q := PlaneMesh.new(); q.size = Vector2(2, 2)
	for k in 6: _charcos.append(pone(q, 1))
	for k in 4: _conos.append(pone(ImmediateMesh.new(), 3))
func pone(m: Mesh, que: int) -> MeshInstance3D:
	var o := super.pone(m, que); var t: ShaderMaterial = j.mundo.material("charco"); t.set_shader_parameter("que", que); t.render_priority = 1 if que == 1 else 3; o.material_override = t; o.layers = 1 if que == 1 else 2; return o
