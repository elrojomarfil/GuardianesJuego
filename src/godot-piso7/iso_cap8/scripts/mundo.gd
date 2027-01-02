class_name Iso8Mundo
extends Iso5Mundo
## Lorenzo Barcala, de Mitre a España, y la casa del refugio (herramientas/barrio.py). Es la calle de siempre con tres cosas más: hay cuatro lugares adonde se entra, la calle cambia con los días y las cosas de la casa aparecen y desaparecen.

const A := "res://iso_cap8/"
const ENTRAN := ["casa", "almacen", "farmacia", "radio"] ## cada uno con su <nombre>_caja en el mapa y su <nombre>_techo en el modelo
const SE_ABRE := {"frente": 1.9, "techos": 1.9, "sur": 5.2, "casa": 1.9, "tapia": 1.9}
var dia := 2 ## cómo está la calle: 1, 2, 5 o 7
var _todos: Array = []

func arma(b: Basis) -> void:
	der = b.x; arr = b.y; mira = -b.z
	mapa = JSON.parse_string(FileAccess.get_file_as_string(A + "datos/mapa%s.json" % suf)); var q: Array = mapa.marco; x0 = q[0]; z0 = q[1]; ancho = q[2]; fondo = q[3]; pm = q[4]; _pw = int(ancho * pm); _ph = int(fondo * pm)
	_piso = FileAccess.get_file_as_bytes(A + "datos/piso%s.bin" % suf).decompress(_pw * _ph, FileAccess.COMPRESSION_DEFLATE)
	huellas = Image.create(HN, HN, false, Image.FORMAT_RGF); huellas.fill(Color(-999, 0, 0)); _huellas_t = ImageTexture.create_from_image(huellas); _todos = mapa.choca
	_choques(); _caminos(); _luz(); _ciudad(); _pasto(); _arboles(); pone_dia(1)
func _arte(n: String) -> Texture2D: return load(A + "arte/%s%s.png" % [n, suf]) if n in ["suelo", "carteles"] else load(A + "arte/interior.png") if n == "interior" else load("res://iso_cap5/arte/%s.png" % n)
## Un punto de la casa: a, hacia el este desde la medianera; b, desde la calle, para adentro negativo.
func casa(a: float, b: float) -> Vector2: var q: Array = mapa.lugares.casa_caja; return Vector2(q[0], q[1]) + Vector2(cos(q[4]), -sin(q[4])) * (a - q[2] - 0.1) + Vector2(sin(q[4]), cos(q[4])) * (b + q[3] + 0.1)
func techo() -> String: return ""
func en(cual: String, p: Vector2) -> bool: var q: Array = mapa.lugares[cual + "_caja"]; var d := p - Vector2(q[0], q[1]); return absf(d.dot(Vector2(cos(q[4]), -sin(q[4])))) < q[2] and absf(d.dot(Vector2(sin(q[4]), cos(q[4])))) < q[3]
func adentro(x: float, z: float) -> int: return 1 if ENTRAN.any(func(k): return en(k, Vector2(x, z))) else 0
## Cómo está la calle ese día: lo que hay tirado, lo quemado, y por dónde se puede pasar.
func pone_dia(d: int) -> void:
	dia = d; for n: String in objetos: if n.begins_with("dia"): objetos[n].visible = n.begins_with("dia%d_" % d) or n.begins_with("dia5_") and d == 7 and n != "dia5_bidones" 
	mapa.choca = _todos.filter(func(c): return c[6] == "" or c[6] == "dia%d" % d or c[6] == "dia5" and d == 7); choques.clear(); grilla.clear(); _rutas.clear(); _choques(); _caminos()
func muestra(n: String, si: bool) -> void: objetos[n].visible = si

func _ciudad() -> void:
	var c: Node3D = load(A + "modelos/barrio.glb").instantiate(); add_child(c); var marco := Vector4(x0, z0, ancho, fondo); var hechos := {}
	mat_suelo = _material("suelo", {"huellas": _huellas_t, "mapa": _arte("suelo"), "pasto": _arte("pasto"), "franja": 0.0, "tierra": _arte("tierra"), "barro": _arte("barro"), "ruido": _arte("ruido"), "der": der, "arr": arr, "ppm": Iso5Ajustes.PPM, "marco": marco})
	for o: MeshInstance3D in c.find_children("*", "MeshInstance3D"):
		var n := String(o.name); objetos[n] = o; var fam := n.get_slice("_", 0); var abre: float = SE_ABRE.get(fam, 0.0); if n.ends_with("_techo"): fam = n; abre = 1.9
		for i in o.mesh.get_surface_count():
			var q: String = o.mesh.surface_get_material(i).resource_name.get_slice(".", 0); var k := q + "|" + fam
			if not hechos.has(k):
				if q == "suelo_pasto": hechos[k] = mat_suelo
				elif q.begins_with("suelo_"): hechos[k] = _material("calle", {"dibujo": _arte(q.trim_prefix("suelo_")), "mapa": _arte("suelo"), "ruido": _arte("ruido"), "der": der, "arr": arr, "ppm": Iso5Ajustes.PPM, "marco": marco, "asfalto": 1.0 if q in ["suelo_asfalto", "suelo_barro"] else 0.0, "agua": 1.0 if q == "suelo_agua" else 0.0})
				else:
					var m := _material("mundo", {"dibujo": _arte(DIBUJO.get(q, q)), "brilla": BRILLA.get(q, 0.0)}); hechos[k] = m; mat[q] = m
					if abre > 0.0: m.set_shader_parameter("recorta", 1.0); m.set_shader_parameter("abre", abre); recortan.append(m)
			o.set_surface_override_material(i, hechos[k])
		if fam == "suelo": o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_autos(); Pintadas.pone(self, suf, recortan)
