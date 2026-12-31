class_name Iso7Gente5
extends Iso5Companero
## Los vecinos en la parte de Tomero: el modelo sale del Cap. 7, del 6 o del 5. No pelean.

func pone(juego: Node, cual: String, p: Vector2, m: Vector2, l := Vector2.ZERO) -> void: super(juego, cual, p, m, l); pelea = false; for a in ["reza", "tapa", "duerme"]: if ap.has_animation(a): ap.get_animation(a).loop_mode = Animation.LOOP_LINEAR
func carga(cual: String, repiten: Array, tinte := Color.WHITE) -> void: Iso7Gente5.viste(self, load(Iso7Ajustes.modelo(cual)).instantiate(), repiten, tinte)
## Lo que hace Iso5Cuerpo.carga, con un modelo que ya se cargó.
static func viste(c: Iso5Cuerpo, n: Node3D, repiten: Array, tinte: Color) -> void:
	c.add_child(n); c.ap = n.find_children("*", "AnimationPlayer")[0]; c.esq = n.find_children("*", "Skeleton3D")[0]; c.ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for a in repiten: c.ap.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D"): m.material_override = Iso5Cuerpo._mat; m.layers = 3; m.extra_cull_margin = 2.0; m.set_instance_shader_parameter("tinte", tinte); m.set_instance_shader_parameter("golpe", 0.0); c.mallas.append(m)
	for b in Iso5Cuerpo.ARRIBA: var i := c.esq.find_bone(b); if i >= 0: c._arriba.append(i)
