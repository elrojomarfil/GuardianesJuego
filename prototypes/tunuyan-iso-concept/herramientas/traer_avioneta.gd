# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# La avioneta del juego (src/godot-piso7), pasada a metros: godot --headless --path . -s herramientas/traer_avioneta.gd -- /ruta/avioneta.malla
const PX := 20.0
func _init() -> void:
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.READ); var largo := f.get_32(); var d: Dictionary = bytes_to_var(f.get_buffer(f.get_length() - 4).decompress(largo, FileAccess.COMPRESSION_ZSTD)); var alto: float = load("res://arte/avioneta.png").get_height(); print("atlas ", alto)
	for g: Dictionary in d.grupos:
		var m := ArrayMesh.new(); m.set("_surfaces", g.malla); var a := m.surface_get_arrays(0); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var c := AABB(v[0], Vector3.ZERO); for p in v: c = c.expand(p)
		print(g.tipo, " pivote ", g.pivote, " caja ", c, " n ", v.size(), " uv ", a[Mesh.ARRAY_TEX_UV].slice(0, 2) if a[Mesh.ARRAY_TEX_UV] else "no", " ", range(a.size()).filter(func(i): return a[i] != null))
		var w := PackedVector3Array(); for p in v: w.append(p / PX)
		var b := []; b.resize(Mesh.ARRAY_MAX); b[Mesh.ARRAY_VERTEX] = w; b[Mesh.ARRAY_NORMAL] = a[Mesh.ARRAY_NORMAL]; b[Mesh.ARRAY_TEX_UV] = a[Mesh.ARRAY_TEX_UV]; if a[Mesh.ARRAY_INDEX]: b[Mesh.ARRAY_INDEX] = a[Mesh.ARRAY_INDEX]
		var n := ArrayMesh.new(); n.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b); ResourceSaver.save(n, "res://modelos/avioneta-%s.res" % g.tipo)
	quit()
