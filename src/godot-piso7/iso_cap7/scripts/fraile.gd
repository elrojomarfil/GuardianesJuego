class_name Iso7Fraile
extends IsoSPoseido
## Fray Agustín, de rodillas frente al altar. Es el modelo del Cap. 6 con los movimientos de los poseídos con peso (los esqueletos son el mismo; el de él suma el hueso de la pistola). Reza de espaldas hasta que lo llaman; después pelea como cualquiera, y aguanta más.

func pone(juego: Node, _cual: String, p: Vector2, g: String) -> void:
	if _datos.is_empty(): _datos = JSON.parse_string(FileAccess.get_file_as_string("res://iso_sigilo/datos/cuerpos.json"))
	j = juego; tipo = "gordo"; ficha = Iso7Ajustes.FRAILE; vida = ficha.vida; pos = p; casa = p; grupo = g; mira = Vector2.LEFT; _antes_pos = p; _medidas = _datos.medidas.poseido
	Iso7Gente5.viste(self, load(Iso7Ajustes.modelo("fraile")).instantiate(), ["reza"], Color(0.80, 0.94, 0.78)); _aprende(); estado = "reza"; anima("reza")
	for i in esq.get_bone_count(): _rinv.append(esq.get_bone_global_rest(i).affine_inverse()); _hueso[esq.get_bone_name(i)] = i
	position = Vector3(pos.x, j.mundo.piso(pos.x, pos.y), pos.y); _piso_antes = position.y; encara(mira)
## Suma las animaciones del poseído a las suyas, y les cambia el nombre del que las hace.
func _aprende() -> void:
	var o: Node = load("res://iso_sigilo/modelos/poseido.glb").instantiate(); var a: AnimationPlayer = o.find_children("*", "AnimationPlayer")[0]; var suya: AnimationLibrary = ap.get_animation_library("").duplicate(); var mio := String(ap.get_animation("reza").track_get_path(0)).get_slice("/", 0)
	for n in a.get_animation_list():
		var q: Animation = a.get_animation(n).duplicate(true); for i in q.get_track_count(): var r := String(q.track_get_path(i)); q.track_set_path(i, NodePath(mio + r.substr(r.find("/"))))
		q.loop_mode = Animation.LOOP_LINEAR if n in SUELTOS else Animation.LOOP_NONE; if suya.has_animation(n): suya.remove_animation(n)
		suya.add_animation(n, q)
	ap.remove_animation_library(""); ap.add_animation_library("", suya); o.free()
func manso() -> bool: return estado in ["reza", "alza"] or super()
func parado() -> bool: return estado == "alza" or super()
func oye(donde: Vector2, radio: float, dt: float) -> void: if not manso(): super(donde, radio, dt)
## Lo llamaron: se para despacio, todavía de espaldas, y se da vuelta.
func se_para() -> void: if estado == "reza": estado = "alza"; t = 0.0; anima("quieto", 1.0, 1.3)
func avanza(dt: float) -> void:
	super(dt); if estado == "alza" and t > 1.6: mira = Vector2.from_angle(rotate_toward(mira.angle(), (j.tomero.pos - pos).angle(), dt * 1.5)); encara(mira)
