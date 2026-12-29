extends SceneTree
## Pasa la malla que escribió Blender (datos/*.bin) a recursos de Godot, con los vértices repetidos unidos: pesa menos y carga al toque.
##   godot --headless --path . -s herramientas/armar_malla.gd
func _initialize() -> void:
	ProjectSettings.set_setting("compression/formats/zstd/compression_level", 19)
	var pide := OS.get_cmdline_user_args() # solo esas, si se nombra alguna
	for n: String in ["piso7", "piso6", "piso5", "piso1", "piso0", "valle"]:
		if pide.is_empty() or n in pide:
			_guarda(n, Datos.sueltos())
	for n: String in ["piezas", "casas", "esc1", "esc5", "avioneta", "vuelo", "gambarte", "portada", "campamento", "calle", "cuadras", "plazoleta", "hospital", "farmacia", "viaje", "negocios", "centro", "basilica", "encuentro", "pueblo", "casa"]:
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
	print("guardado ", n, ": ", r.guarda(n) / 1024, " KB")

const FORMATO := (Mesh.ARRAY_CUSTOM_RGBA_HALF << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_HALF << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)

## Saca los decimales que no se ven: así se unen más vértices y comprime mucho más.
func _redondea(a: Array) -> void:
	for par: Array in [[Mesh.ARRAY_VERTEX, 128.0], [Mesh.ARRAY_NORMAL, 64.0], [Mesh.ARRAY_TEX_UV, 32.0], [Mesh.ARRAY_TEX_UV2, 16384.0]]:
		var v: Variant = a[par[0]]
		for i: int in v.size():
			v[i] = (v[i] * par[1]).round() / par[1]
		a[par[0]] = v
	for k: int in [Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM1]:
		var v: PackedFloat32Array = a[k]
		for i in v.size():
			v[i] = roundf(v[i] * 128.0) / 128.0
		a[k] = v

func _mitad(v: PackedFloat32Array, i: int) -> PackedByteArray:
	var b := PackedByteArray()
	b.resize(8)
	for k in 4:
		b.encode_half(k * 2, v[i + k])
	return b

func _une(m: ArrayMesh) -> ArrayMesh:
	var a := m.surface_get_arrays(0)
	_redondea(a)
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
	var d0 := PackedByteArray()
	var d1 := PackedByteArray()
	for i in sirve:
		pos.append(a[Mesh.ARRAY_VERTEX][i])
		nor.append(a[Mesh.ARRAY_NORMAL][i])
		uv.append(a[Mesh.ARRAY_TEX_UV][i])
		uv2.append(a[Mesh.ARRAY_TEX_UV2][i])
		d0.append_array(_mitad(c0, i * 4))
		d1.append_array(_mitad(c1, i * 4))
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
	s.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b, [], {}, FORMATO)
	print(idx.size(), " → ", sirve.size())
	return s
