extends SceneTree
## Vuelve a comprimir datos/*.malla con todo el esfuerzo (compression/formats/zstd en project.godot). No cambia lo que hay adentro: lo comprueba.
##   godot --headless --path . -s herramientas/aprieta.gd
func _initialize() -> void:
	var antes := 0
	var ahora := 0
	for n in DirAccess.get_files_at("res://datos"):
		if not n.ends_with(".malla"):
			continue
		var f := FileAccess.open("res://datos/" + n, FileAccess.READ)
		antes += f.get_length()
		var largo := f.get_32()
		var crudo := f.get_buffer(f.get_length() - 4).decompress(largo, FileAccess.COMPRESSION_ZSTD)
		f.close()
		var b := crudo.compress(FileAccess.COMPRESSION_ZSTD)
		assert(b.decompress(largo, FileAccess.COMPRESSION_ZSTD) == crudo)
		f = FileAccess.open("res://datos/" + n, FileAccess.WRITE)
		f.store_32(largo)
		f.store_buffer(b)
		ahora += b.size() + 4
	print("mallas: de %d a %d KB" % [antes / 1024, ahora / 1024])
	quit()
