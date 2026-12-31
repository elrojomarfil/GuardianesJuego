class_name Iso7Gente
extends Iso6Companero
## Los voluntarios del Cap. 5 en la parte de Josefa: pelean con lo que traen, y el soldado tira con el FAL. No se mueren.

func carga(cual: String, repiten: Array, tinte := Color.WHITE) -> void:
	if not _mat: _mat = ShaderMaterial.new(); _mat.shader = load("res://iso_cap6/shaders/cuerpo.gdshader")
	var n: Node3D = load(Iso7Ajustes.modelo(cual)).instantiate(); add_child(n); ap = n.find_children("*", "AnimationPlayer")[0]; esq = n.find_children("*", "Skeleton3D")[0]; ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for a in repiten: ap.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D"): m.material_override = _mat; m.layers = 3; m.extra_cull_margin = 2.0; m.set_instance_shader_parameter("tinte", tinte); m.set_instance_shader_parameter("golpe", 0.0); mallas.append(m)
	for b in ARRIBA: var i := esq.find_bone(b); if i >= 0: _arriba.append(i)
func manotazo(z: Iso6Poseido) -> void: super(z); if quien != "voluntaria": j.son.toca("grito-hombre", 0.3, pos)
func _libre(dt: float, T: Iso6Josefa) -> void:
	if quien != "soldado" or not sigue: super(dt, T); return
	if _piensa <= 0.0: _piensa = 0.3; _mas_cerca(17.0)
	if _presa and is_instance_valid(_presa) and _presa.vivo():
		mira = mira.slerp((_presa.pos - pos).normalized(), minf(1.0, dt * 8.0)); anima("apunta", 1.0, 0.15); if _espera <= 0.0: _espera = Iso7Ajustes.FAL_CADA * randf_range(0.8, 1.3); fal(_presa, Iso7Ajustes.FAL_DANIO)
	else: anima("quieto", 1.0, 0.25)
func _mas_cerca(m: float) -> void:
	_presa = null; for z: Iso6Poseido in j.poseidos: if z.vivo() and not z.manso(): var l := z.pos.distance_to(pos); if l < m: m = l; _presa = z
## Un tiro del FAL.
func fal(z: Iso6Poseido, danio: float) -> void:
	mira = (z.pos - pos).normalized(); estado = "tira"; t = 0.0; anima("tira", 1.0, 0.04, true); var boca := Vector3(pos.x, position.y + 1.3, pos.y) + Vector3(mira.x, 0, mira.y) * 0.9; j.fogonazo(boca); j.son.toca("fal", 0.5, pos); j.chispas.salta(boca, 6, Color("ffe0a0"), 6.0, Vector3(mira.x, 0.05, mira.y), 0.07, 1.4, 0.0)
	j.traza(boca, z.position + Vector3(0, 0.0 if z is Iso7Dron else 1.2, 0)); z.pega(danio, mira, danio > 5.0, true)
