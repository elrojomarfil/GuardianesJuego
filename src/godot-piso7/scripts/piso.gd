class_name Piso
extends RefCounted
## Un piso ya armado: los grupos de la malla (con su bisagra y su tipo) y las mallas de las cosas sueltas.
## Va en datos/*.malla, todo comprimido de una vez: pesa la mitad que un recurso de Godot, que comprime de a 4 KB.
var grupos: Array[Dictionary] = []
var sueltos: Dictionary = {}

static func trae(n: String) -> Piso:
	var f := FileAccess.open("res://datos/%s.malla" % n, FileAccess.READ)
	var largo := f.get_32()
	var d: Dictionary = bytes_to_var(f.get_buffer(f.get_length() - 4).decompress(largo, FileAccess.COMPRESSION_ZSTD))
	var p := Piso.new()
	for g: Dictionary in d.grupos:
		g.malla = _malla(g.malla)
		p.grupos.append(g)
	for k: String in d.sueltos:
		p.sueltos[k] = _malla(d.sueltos[k])
	return p

func guarda(n: String) -> int:
	var d := {"grupos": [], "sueltos": {}}
	for g in grupos:
		var q := g.duplicate()
		q.malla = (g.malla as ArrayMesh).get("_surfaces")
		(d.grupos as Array).append(q)
	for k: String in sueltos:
		d.sueltos[k] = (sueltos[k] as ArrayMesh).get("_surfaces")
	var b := var_to_bytes(d)
	var f := FileAccess.open("res://datos/%s.malla" % n, FileAccess.WRITE)
	f.store_32(b.size())
	f.store_buffer(b.compress(FileAccess.COMPRESSION_ZSTD))
	return f.get_length()

static func _malla(s: Array) -> ArrayMesh:
	var m := ArrayMesh.new()
	m.set("_surfaces", s)
	return m
