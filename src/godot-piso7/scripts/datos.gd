class_name Datos
extends RefCounted
## Lee lo que se trajo del juego en JavaScript: la malla de cada piso, los cuadros de los sprites y los textos.

const PISO := 183.0
const TECHO := 38.0
const FONDO := 84.0
const ALTO := 216.0
const FORMATO := (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)

static var ente: Dictionary = json("res://datos/ente.json") ## lo arma herramientas/ente.py: los cuadros y dónde quedan el ojo y la boca
static var cap5: Dictionary = json("res://datos/cap5.json") ## lo arma herramientas/preparar_cap5.py: los cuadros y los diálogos del Cap. 5
static var cap6: Dictionary = json("res://datos/cap6.json") ## y el Cap. 6, herramientas/preparar_cap6.py
static var cap7: Dictionary = json("res://datos/cap7.json") ## y el Cap. 7, herramientas/preparar_cap7.py
static var cap8: Dictionary = json("res://datos/cap8.json") ## y Tunuyán, herramientas/preparar_tunuyan.py
static var dron: Dictionary = json("res://datos/dron.json") ## herramientas/invasores.py
static var conglomerado: Dictionary = json("res://datos/conglomerado.json") ## el jefe de la morgue: los cuadros y dónde quedan los forúnculos (herramientas/conglomerado_anda.py)
static var desprendidos: Dictionary = json("res://datos/desprendidos.json") ## y los que se le despegan
static var pelea3d: Dictionary = json("res://datos/pelea3d.json") ## los cuerpos animados en 3D: los poseídos, y Tomero en la pelea contra varios (herramientas/pelea3d_anda.py)
static var cuadros: Dictionary = _junta(json("res://datos/cuadros.json"))
static var textos: Dictionary = (json("res://datos/textos.json") as Dictionary).merged(cap5.textos).merged(cap6.textos).merged(cap7.textos).merged(cap8.textos)

static func _junta(c: Dictionary) -> Dictionary:
	c.merge({"ente": ente.cuadros, "volantes": json("res://datos/volantes.json").cuadros, "cap5": cap5.cap5, "fal": cap5.fal, "armas": json("res://datos/armas.json"), "cuadrupedo": json("res://datos/cuadrupedo.json"), "cap6": cap6.cap6, "josefa6": cap6.josefa6, "maquinas": cap7.maquinas, "dron": dron.cuadros, "cap7": cap7.cap7, "espe7": cap7.espe7, "tunuyan": cap8.tunuyan, "caballo": cap8.caballo, "conglomerado": conglomerado.cuadros, "desprendidos": desprendidos.cuadros}.merged(pelea3d.cuadros))
	(c.anims as Dictionary).merge(cap5.anims.merged(cap6.anims).merged(cap7.anims).merged(dron.anims, true).merged(cap8.anims).merged(conglomerado.anims).merged(desprendidos.anims).merged(pelea3d.anims))
	(c.boca as Dictionary).merge(cap5.boca)
	return c

static func json(ruta: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(ruta))

## Punto del juego (x a la derecha, y hacia abajo, z hacia el fondo) en coordenadas de Godot.
static func p3(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, -y, -z)

## Los grupos de la malla (lo fijo, las puertas, las lámparas) como mallas de Godot, con el pivote en su bisagra.
static func grupos(archivo := "piso7") -> Array[Dictionary]:
	var v := FileAccess.get_file_as_bytes("res://datos/%s.malla.bin" % archivo).to_float32_array()
	var info: Dictionary = json("res://datos/%s.grupos.json" % archivo)
	var a := int(info.ancho)
	var mapa := Vector2(info.luz[0], info.luz[1])
	var sale: Array[Dictionary] = []
	for g: Dictionary in info.grupos:
		var n := int(g.n)
		var pivote := p3(g.hx, float(g.get("hy", 0.0)), g.hz)
		var pos := PackedVector3Array(); pos.resize(n)
		var uv := PackedVector2Array(); uv.resize(n)
		var nor := PackedVector3Array(); nor.resize(n)
		var mat := PackedFloat32Array(); mat.resize(n * 4)
		var uv2 := PackedVector2Array(); uv2.resize(n)
		var luz := PackedFloat32Array(); luz.resize(n * 4)
		for i in n:
			var o := (int(g.i) + i) * a
			pos[i] = p3(v[o], v[o + 1], v[o + 2]) - pivote
			uv[i] = Vector2(v[o + 3], v[o + 4])
			nor[i] = p3(v[o + 5], v[o + 6], v[o + 7]).normalized()
			for k in 4:
				mat[i * 4 + k] = v[o + 8 + k]
				luz[i * 4 + k] = v[o + 14 + k]
			uv2[i] = Vector2(v[o + 12], v[o + 13]) / mapa
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = pos
		arr[Mesh.ARRAY_TEX_UV] = uv
		arr[Mesh.ARRAY_NORMAL] = nor
		arr[Mesh.ARRAY_CUSTOM0] = mat
		arr[Mesh.ARRAY_TEX_UV2] = uv2
		arr[Mesh.ARRAY_CUSTOM1] = luz
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, FORMATO)
		sale.append({"malla": m, "pivote": pivote, "tipo": g.tipo, "pieza": g.get("pieza", ""), "vel": float(g.vel)})
	return sale

## Las cosas sueltas modeladas en Blender (lata, botella, libro, caja), con el color en los vértices.
static func sueltos() -> Dictionary:
	var v := FileAccess.get_file_as_bytes("res://datos/sueltos.bin").to_float32_array()
	var info: Dictionary = json("res://datos/sueltos.json")
	var sale := {}
	for nombre: String in info:
		var desde := int(info[nombre][0])
		var n := int(info[nombre][1])
		var pos := PackedVector3Array(); pos.resize(n)
		var nor := PackedVector3Array(); nor.resize(n)
		var col := PackedColorArray(); col.resize(n)
		for i in n:
			var o := (desde + i) * 9
			pos[i] = Vector3(v[o], v[o + 1], v[o + 2])
			nor[i] = Vector3(v[o + 3], v[o + 4], v[o + 5])
			col[i] = Color(v[o + 6], v[o + 7], v[o + 8])
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = pos
		arr[Mesh.ARRAY_NORMAL] = nor
		arr[Mesh.ARRAY_COLOR] = col
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		sale[nombre] = m
	return sale
