extends "res://iso_edificio/scripts/juego.gd"
## Los Caps. 3 y 4 con el inventario de Josefa. El capítulo es el mismo, sin tocar: esto solo le agrega la bandolera.

var inv: InvEnlace

func _ready() -> void:
	super(); inv = InvEnlace.new(); add_child(inv); inv.arma(self); inv.limpia(); inv.pantalla.dedos = controles.dedos
	for q in historia._lugares: if q.c == "pieza" and q.t == "FOTO": q["otra"] = ["LLEVAR", _la_foto]; q["otra_si"] = func() -> bool: return not historia.tiene.has("foto_hermano")
## Propuesta: el recuerdo. Es la foto que ya estaba en la pared de su pieza.
func _la_foto() -> void: historia.tiene["foto_hermano"] = true; son.toca("papel", 0.7); josefa.toma()

func _empieza() -> void: super(); if inv: inv.de_dic(_guarda.get("inventario", {}))
func guarda(p: String) -> void: super(p); if inv: _guarda["inventario"] = inv.a_dic()
func _process(dt: float) -> void:
	if inv and not pausado and inv.avanza(dt): return
	super(dt); var t := inv.a_mano() if inv and tranquila() else {}
	if t and (not _acc or t.p.distance_to(josefa.pos) < Vector2(_acc.p.x, _acc.p.z).distance_to(josefa.pos)): _acc = {"p": Vector3(t.p.x, 0.5 + josefa.position.y, t.p.y), "t": "AGARRAR", "f": inv.levanta.bind(t)}

# ---------- lo que le contesta al inventario ----------
func persona() -> IsoEJosefa: return josefa
func filas() -> int: return 5
func puestos() -> Array: return []
func donde_esta() -> String: return mundo.ahora
func titulo_mochila() -> String: return "LA BANDOLERA DE JOSEFA"
func con_boton() -> bool: return not historia.quieta() and escalera.fase == 0
func hay_piso() -> bool: return not bajada.activa() and escalera.fase == 0
func cuanto() -> Dictionary:
	var J := josefa; var t: Dictionary = historia.tiene
	return {"linterna": int(J.linterna), "llaves": int(t.has("llaves")), "foto": int(t.has("foto_hermano")), "pistola": int(J.pistola), "barreta": int(t.has("barreta")), "manojo": int(t.has("llaves0")), "cinta": int(t.has("cinta") and not t.has("sin_cinta")), "revolver": int(J.revolver), "botiquin": J.botiquin, "pilas": J.pilas, "balas9": J.balas, "balas38": J.balas38}
func carga_de(id: String, n: int) -> void:
	match id:
		"botiquin": josefa.botiquin += n
		"pilas": josefa.pilas += n
		"balas9": josefa.balas += n
		"balas38": josefa.balas38 += n
		"cinta":
			if n > 0: historia.tiene.erase("sin_cinta")
			else: historia.tiene["sin_cinta"] = true # la dejó: si se borrara "cinta", el estante la daría de nuevo
func tranquila() -> bool: return titulo <= 0.0 and _muerto <= 0.0 and acaba <= 0.0 and not pausado and not historia.quieta() and escalera.fase == 0 and not bajada.suya() and guia == null and mirada == null and josefa.estado in ["libre", "hace"]
func peligra() -> bool:
	if josefa.estado == "agarrada" or bajada.activa() or historia.cero.masa.estado in ["toma", "pelea"]: return true
	return enemigos.any(func(z): return z.visible and z.vivo() and (not z.has_method("despierto") or z.despierto()) and z.pos.distance_to(josefa.pos) < 9.0)
func puede(id: String) -> String:
	var J := josefa
	match id:
		"pilas": return "CAMBIAR PILAS" if J.linterna and J.bateria < 0.98 else ""
		"balas9": return "CARGAR" if J.pistola and J.cargada < IsoEAjustes.BALAS else ""
		"balas38": return "CARGAR" if J.revolver and J.tambor < IsoEAjustes.TAMBOR else ""
		"botiquin": return "CURARSE" if J.vida < IsoEAjustes.VIDAS else ""
		"pistola": return "EMPUÑAR" if J.revolver and J.con_revolver else ""
		"revolver": return "EMPUÑAR" if not J.con_revolver else ""
	return ""
func usa(id: String) -> void:
	match id:
		"pilas": josefa.cambia_pila()
		"botiquin": josefa.cura()
		"pistola", "revolver": josefa.cambia_arma()
		"balas9", "balas38":
			if josefa.revolver and josefa.con_revolver != (id == "balas38"): josefa.cambia_arma()
			josefa.recarga()
func detalle(id: String) -> String:
	var J := josefa
	match id:
		"linterna": return "PILAS AL %d %%" % roundi(J.bateria * 100.0)
		"pistola": return "%d DE %d EN EL CARGADOR" % [J.cargada, IsoEAjustes.BALAS]
		"revolver": return "%d DE %d EN EL TAMBOR" % [J.tambor, IsoEAjustes.TAMBOR]
	return ""
## El edificio dibuja con su propia luz, y el color va en los vértices.
func en_el_suelo(id: String, p: Vector2) -> Node3D:
	var f := InvEnlace.chico(id); vp.add_child(f); f.position = Vector3(p.x, 0.01, p.y)
	for m: MeshInstance3D in f.find_children("*", "MeshInstance3D", true, false):
		var a := ArrayMesh.new()
		for s in m.mesh.get_surface_count():
			var q := m.mesh.surface_get_arrays(s); var b: StandardMaterial3D = m.mesh.surface_get_material(s); var c := PackedColorArray(); c.resize(q[Mesh.ARRAY_VERTEX].size()); c.fill((b.albedo_color if b and not b.albedo_texture else Color("d8ccb0")).srgb_to_linear()); var r := []; r.resize(Mesh.ARRAY_MAX); r[Mesh.ARRAY_VERTEX] = q[Mesh.ARRAY_VERTEX]; r[Mesh.ARRAY_NORMAL] = q[Mesh.ARRAY_NORMAL]; r[Mesh.ARRAY_INDEX] = q[Mesh.ARRAY_INDEX]; r[Mesh.ARRAY_COLOR] = c; a.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, r)
		m.mesh = a; m.material_override = IsoECuerpo.mat; m.layers = 3; m.set_instance_shader_parameter("golpe", 0.0); m.set_instance_shader_parameter("propio", 0.0)
	return f
