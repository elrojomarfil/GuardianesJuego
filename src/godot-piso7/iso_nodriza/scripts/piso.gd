class_name IsoMPiso
extends IsoSPiso
## Lo del piso, en la nave: acá el color y la luz se dibujan por separado, así que lleva su propio shader y va en las dos capas.

func pone(m: Mesh, que: int) -> MeshInstance3D:
	var o := super.pone(m, que); var t: ShaderMaterial = j.mundo.material("marca"); t.set_shader_parameter("que", que); t.render_priority = 2; o.material_override = t; o.layers = 3; return o
