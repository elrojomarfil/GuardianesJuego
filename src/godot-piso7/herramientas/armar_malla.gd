extends SceneTree
## Pasa la malla que escribió Blender (datos/*.bin) a recursos de Godot, con los vértices repetidos unidos: pesa menos y carga al toque.
##   godot --headless --path . -s herramientas/armar_malla.gd
func _initialize() -> void:
	var pide := OS.get_cmdline_user_args() # solo esas, si se nombra alguna
	for n: String in ["piso7", "piso6", "piso5", "piso1", "piso0", "valle"]:
		if pide.is_empty() or n in pide:
			_guarda(n, Datos.sueltos())
	for n: String in ["piezas", "casas", "esc1", "esc5", "avioneta", "vuelo", "portada"]:
		if pide.is_empty() or n in pide:
			_guarda(n, {})
	quit()

func _guarda(n: String, sueltos: Dictionary) -> void:
	var lista: Array[Dictionary] = []
	for g in Datos.grupos(n):
		g.malla = _une(g.malla)
		lista.append(g)
	var r := Piso.new()
	r.grupos = lista
	r.sueltos = sueltos
	print("guardado ", n, ": ", ResourceSaver.save(r, "res://datos/%s.res" % n, ResourceSaver.FLAG_COMPRESS))

func _une(m: ArrayMesh) -> ArrayMesh:
	var a := m.surface_get_arrays(0)
	var vis := {}
	var idx := PackedInt32Array()
	var sirve := PackedInt32Array()
	var c0: PackedFloat32Array = a[Mesh.ARRAY_CUSTOM0]
	var c1: PackedFloat32Array = a[Mesh.ARRAY_CUSTOM1]
	for i in (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size():
		var k := [a[Mesh.ARRAY_VERTEX][i], a[Mesh.ARRAY_NORMAL][i], a[Mesh.ARRAY_TEX_UV][i], a[Mesh.ARRAY_TEX_UV2][i], c0.slice(i * 4, i * 4 + 4), c1.slice(i * 4, i * 4 + 4)].hash()
		if not vis.has(k):
			vis[k] = sirve.size()
			sirve.append(i)
		idx.append(vis[k])
	var pos := PackedVector3Array()
	var nor := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var d0 := PackedFloat32Array()
	var d1 := PackedFloat32Array()
	for i in sirve:
		pos.append(a[Mesh.ARRAY_VERTEX][i])
		nor.append(a[Mesh.ARRAY_NORMAL][i])
		uv.append(a[Mesh.ARRAY_TEX_UV][i])
		uv2.append(a[Mesh.ARRAY_TEX_UV2][i])
		d0.append_array(c0.slice(i * 4, i * 4 + 4))
		d1.append_array(c1.slice(i * 4, i * 4 + 4))
	var b := []
	b.resize(Mesh.ARRAY_MAX)
	b[Mesh.ARRAY_VERTEX] = pos
	b[Mesh.ARRAY_NORMAL] = nor
	b[Mesh.ARRAY_TEX_UV] = uv
	b[Mesh.ARRAY_TEX_UV2] = uv2
	b[Mesh.ARRAY_CUSTOM0] = d0
	b[Mesh.ARRAY_CUSTOM1] = d1
	b[Mesh.ARRAY_INDEX] = idx
	var s := ArrayMesh.new()
	s.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b, [], {}, Datos.FORMATO)
	print(idx.size(), " → ", sirve.size())
	return s
