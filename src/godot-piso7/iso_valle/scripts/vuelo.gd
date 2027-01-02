## 
class_name IsoVVuelo
extends Node3D
## Los dos vuelos del Cap. 2 en vista isométrica, sobre el mapa real: tres lugares por vuelo, a escala, separados por una nube.
## Las cuentas son las del juego (src/godot-piso7/scripts/vuelo.gd): adelante acelera y calienta, atrás frena, arriba trepa y calienta, abajo pica y enfría; las aletas del capó enfrían mucho, pero frenan y bajan.
## Las distancias del juego están en píxeles; acá se pasan a metros con M. El avión va siempre para -z: el mapa ya viene girado (herramientas/vuelo_mapa.py).

const PPM := 6.0
const M := 0.35 ## metros por píxel del juego
const ALTO_M := 0.30 ## y para arriba
const VEL := Vector2(45, 115)
const ATERRIZA := 70.0
const TOQUE := 70.0
const TECHO := 40.0
const SUELO := 178.0
const BAJO := 136.0
const TRAMO := {"N": [1003.0, 1003.0], "S": [817.0, 817.0]} ## metros de cada lugar, antes de la nube
const SOBRE_LA_POPULAR := Vector2(-13.5, 45.0) ## ángulo y distancia al llegar a la cancha: con el ángulo del viaje se metía adentro de la tribuna sur
const CARPAS := 13.0 ## cuánto se corre la bajada para el sur, por el campamento
const FRENA := 1.5 ## la frenada: cuanto más grande, más fuerte al principio y más suave al final
const HUELLA := {"N": Vector2(1020.0, 1118.0), "S": Vector2(642.0, 803.0)} ## dónde se puede tocar, en el último
const URGENTES := ["fuego", "bajo", "humo", "lento", "llego"]
const W := 150.0
const ATRAS := 130.0
## La cámara, solo en los vuelos (pedido de Cris, 02/01/2027): baja, para que se vean el cielo, las nubes, la montaña y la Ciudad. Por cada lugar: para dónde mira (90 es justo al costado; menos, adelante), cuánto para abajo, cuánto abre y qué tan lejos está, y cuánto más adelante del avión apunta.
## En la cancha mira un poco para atrás: así, del otro lado de la platea, quedan la cordillera y la Ciudad, como en las fotos de Cris.
const CAMARA := {"N": [[66.0, -9.0, 46.0, 50.0, 9.0], [66.0, -9.0, 46.0, 50.0, 9.0], [102.0, -9.5, 46.0, 50.0, 13.0]], "S": [[70.0, -8.0, 46.0, 50.0, 9.0], [70.0, -8.0, 46.0, 50.0, 9.0], [78.0, -8.5, 46.0, 50.0, 11.0]]}
const SIERRA := [520.0, 620.0, 760.0] ## qué parte de la cordillera se ve desde cada lugar: en 1920 se termina y se repite al revés
const CELDA := 300.0 ## lo de lejos viene en cuadrados de este lado (herramientas/vuelo_lejos.py)
const LEJOS := 4600.0
const LADOS := {"n3": [3900.0, 300.0, 2400.0, 2700.0], "": [3300.0, 300.0, 900.0, 4200.0]} ## hasta dónde llega el mapa de lejos: izquierda, derecha, atrás, adelante
const SIGUE := Vector3(420.0, 112.0, 62.0) ## después de la cinemática: a cuánto de la huella se sigue, a qué altura y a qué velocidad
const TRAMOS_DE := 90.0 ## cada cuánto se corta el paisaje, para no dibujar lo que no se ve

var j: Node
var activo := false
var destino := "N"
var avioneta := IsoVAvioneta.new()
var dist := 0.0
var y := 56.0
var v := 65.0
var vy := 0.0
var temp := 30.0
var humo := false
var bajo := 0.0
var fuego := 0.0
var estalla := 0.0
var fin := 0.0
var aletas := false
var linea := "" ## lo que piensa
var linea_se_ve := 0.0
var aviso := ""
var mal := false
var cual := -1 ## en qué lugar está
var _punto := 0.0
var _dicho := {}
var _linea: Array = []
var _linea_t := 0.0
var _cola: Array = []
var _t := 0.0
var _sigue := -1.0 ## adónde salta cuando la nube tapa todo
var _nube := 0.0
var _lugar: Node3D
var _mat := {}
var _estadio: Node3D
var _luz: OmniLight3D
var _toco := 1.0 ## a qué velocidad apoyó las ruedas
var _rueda := 6.0 ## y cuántos segundos tarda en pararse
var _arbol: ArrayMesh
var _aves: MultiMesh
var _bandada: Array = []
var _prox := 5.0
var _termino := false
var _visto := false ## la cinemática de la llegada, una vez por viaje
var _humos: Array = []

func arma(juego: Node) -> void:
	j = juego; add_child(avioneta); avioneta.arma(j); for o: MeshInstance3D in avioneta.find_children("*", "MeshInstance3D", true, false): if o.material_override is ShaderMaterial: o.material_override.set_shader_parameter("vuela", true)
	visible = false; var l := OmniLight3D.new(); l.position = Vector3(6, 6, 2); l.omni_range = 14.0; l.light_energy = 4.5; l.light_color = Color("c8d4ff"); avioneta.add_child(l); _luz = l # para que no se pierda de noche
	var ru := load("res://iso_valle/arte/ruido.png")
	for q in [["suelo", {"ruido": ru, "cancha": load("res://iso_valle/arte/cancha.png")}], ["casa", {"ruido": ru}], ["hilera", {"ruido": ru}], ["arbol", {"dibujo": load("res://iso_valle/arte/vuelo-arboles.png")}], ["ave", {}], ["caja", {}], ["lejos", {"ruido": ru}], ["cielo", {"uNubes": Tormenta.NUBES}]]:
		var m := ShaderMaterial.new(); m.shader = load("res://iso_valle/shaders/vuelo_%s.gdshader" % q[0]); _mat[q[0]] = m; for k in q[1]: m.set_shader_parameter(k, q[1][k])
	_arbol = ArrayMesh.new(); var a := []; a.resize(Mesh.ARRAY_MAX); var w := 32.0 / PPM; var b := -8.0 / PPM; var h := 72.0 / PPM
	a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-w, b, 0), Vector3(w, b, 0), Vector3(w, h, 0), Vector3(-w, h, 0)]); a[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]); a[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK]); a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3]); _arbol.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var al := ArrayMesh.new(); a = []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(0, 0, -0.35), Vector3(-0.75, 0, 0.1), Vector3(0, 0, 0.3), Vector3(0, 0, -0.35), Vector3(0.75, 0, 0.1), Vector3(0, 0, 0.3)]); al.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	_aves = MultiMesh.new(); _aves.transform_format = MultiMesh.TRANSFORM_3D; _aves.use_custom_data = true; _aves.mesh = al; _aves.instance_count = 40; var o := MultiMeshInstance3D.new(); o.multimesh = _aves; o.material_override = _mat.ave; o.custom_aabb = AABB(Vector3(-200, 0, -1500), Vector3(400, 60, 1800)); add_child(o)
	Tormenta.pone_sierra(_mat.cielo, 0.0); var c := MeshInstance3D.new(); var cu := QuadMesh.new(); cu.size = Vector2.ONE; c.mesh = cu; c.material_override = _mat.cielo; c.custom_aabb = AABB(Vector3(-9000, -900, -9000), Vector3(18000, 1800, 18000)); _mat.cielo.render_priority = -10; c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(c)
	for i in 40: _aves.set_instance_custom_data(i, Color(randf(), 0, 0)); _aves.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ZERO), Vector3.ZERO))

# ---------- el paisaje ----------
func _base(k: int) -> float: var l: Array = TRAMO[destino]; return 0.0 if k == 0 else l[0] if k == 1 else l[0] + l[1] ## en metros
func largo() -> float: return (_base(2) + HUELLA[destino].x) / M
func pista() -> Vector2: return Vector2(_base(2) + HUELLA[destino].x, _base(2) + HUELLA[destino].y) / M
func _malla(ver: PackedVector3Array, nor: PackedVector3Array, col: PackedColorArray, uv: PackedVector2Array, m: Material) -> void:
	if ver.is_empty(): return
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = ver; a[Mesh.ARRAY_NORMAL] = nor; if not col.is_empty(): a[Mesh.ARRAY_COLOR] = col; a[Mesh.ARRAY_TEX_UV] = uv
	var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); var o := MeshInstance3D.new(); o.mesh = me; o.material_override = m; _lugar.add_child(o)
func _pone_lugar(k: int) -> void:
	if k == cual: return
	cual = k; if _lugar: _lugar.queue_free()
	_lugar = Node3D.new(); add_child(_lugar); var nom := destino.to_lower() + str(k + 1); var tx: Texture2D = load("res://iso_valle/datos/vuelo/%s.png" % nom); var lados := Vector2(tx.get_size()) / 2.0; _humos = []
	var s := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = lados; s.mesh = p; s.position = Vector3(0, 0, ATRAS - lados.y / 2.0); s.material_override = _mat.suelo; s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _lugar.add_child(s)
	_mat.suelo.set_shader_parameter("mapa", tx); _mat.suelo.set_shader_parameter("lados", lados); _mat.suelo.set_shader_parameter("origen", Vector2(-W, ATRAS)); _mat.suelo.set_shader_parameter("medio", -1070.0)
	var d := FileAccess.get_file_as_bytes("res://iso_valle/datos/vuelo/%s.bin" % nom); var nv := d.decode_s32(0); var nh := d.decode_s32(4); var na := d.decode_s32(8); var n := int(ceilf(lados.y / TRAMOS_DE)); var i := 12
	var V := []; var N := []; var C := []; var U := []; for q in n: V.append(PackedVector3Array()); N.append(PackedVector3Array()); C.append(PackedColorArray()); U.append(PackedVector2Array())
	var c := 0
	for q in nv: # las casas y los autos
		var pos := Vector3(d.decode_s16(i), d.decode_s16(i + 2), d.decode_s16(i + 4)) / 20.0; if q % 3 == 0: c = clampi(int((ATRAS - pos.z) / TRAMOS_DE), 0, n - 1)
		V[c].append(pos); N[c].append(Vector3(d.decode_s8(i + 6), d.decode_s8(i + 7), d.decode_s8(i + 8)) / 127.0); C[c].append(Color8(d[i + 9], d[i + 10], d[i + 11], d[i + 12])); U[c].append(Vector2(d.decode_s16(i + 13), d.decode_s16(i + 15)) / 20.0); i += 18
	for q in n: _malla(V[q], N[q], C[q], U[q], _mat.casa); V[q] = PackedVector3Array(); N[q] = PackedVector3Array(); U[q] = PackedVector2Array()
	for q in nh: # las hileras de la viña
		var a := Vector3(d.decode_s16(i), 0, -d.decode_s16(i + 2)) / 20.0; var b := Vector3(d.decode_s16(i + 4), 0, -d.decode_s16(i + 6)) / 20.0; i += 8; var f := (b - a).normalized(); var l := Vector3(-f.z, 0, f.x) * 0.5; var r := Vector3(0, 1.6, 0); c = clampi(int((ATRAS - (a.z + b.z) / 2.0) / TRAMOS_DE), 0, n - 1)
		for g in [[a - l, b - l, b - l * 0.7 + r, a - l * 0.7 + r, -l * 2.0], [b + l, a + l, a + l * 0.7 + r, b + l * 0.7 + r, l * 2.0], [a - l * 0.7 + r, b - l * 0.7 + r, b + l * 0.7 + r, a + l * 0.7 + r, Vector3.UP]]:
			for e in [0, 1, 2, 0, 2, 3]: V[c].append(g[e]); N[c].append(g[4]); U[c].append(Vector2.ZERO)
	for q in n: _malla(V[q], N[q], PackedColorArray(), U[q], _mat.hilera)
	var T := []; for q in n: T.append(PackedFloat32Array())
	var tono := [Color("467028"), Color("507a2e"), Color("527e2c"), Color("687438")] if destino == "S" else [Color("56682e"), Color("6a7434"), Color("5e7432"), Color("6e6c3a")]; var az := RandomNumberGenerator.new(); az.seed = 4
	for q in na:
		var x := d.decode_s16(i) / 20.0; var u := d.decode_s16(i + 2) / 20.0; var t := d.decode_s16(i + 4); var e := d.decode_s16(i + 6) / 100.0; i += 8; var k2: Color = (tono[t] as Color).lerp(Color("9a8a3c"), az.randf() * (0.4 if t == 1 else 0.22)).srgb_to_linear() * az.randf_range(0.8, 1.15)
		T[clampi(int((u + ATRAS) / TRAMOS_DE), 0, n - 1)].append_array([1, 0, 0, x, 0, 1, 0, 0, 0, 0, 1, -u, k2.r, k2.g, k2.b, 1, az.randi() % 4, t, e, 0])
	for q in n:
		if T[q].is_empty(): continue
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = _arbol; mm.instance_count = T[q].size() / 20; mm.buffer = T[q]; var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = _mat.arbol; o.custom_aabb = AABB(Vector3(-W - 6, -2, ATRAS - (q + 1) * TRAMOS_DE - 6), Vector3(2 * W + 12, 18, TRAMOS_DE + 12)); _lugar.add_child(o)
	_pone_lejos(nom, lados)
	if nom == "n3": _pone_estadio(); _humos = [Vector3(-62, 6, -330), Vector3(48, 6, -610), Vector3(70, 5, -860)]
	elif nom == "n2": _humos = [Vector3(-86, 5, -120)]
	elif nom == "s2": _humos = [Vector3(-60, 5, -200)]
	if k == 2: _conos()
## Lo que sigue hasta el horizonte: el suelo, las casas y los árboles, ya listos en datos/vuelo/*-lejos.
func _pone_lejos(nom: String, cerca: Vector2) -> void:
	var q: Array = LADOS.get(nom, LADOS[""]); var s := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(q[0] + q[1], q[2] + q[3]); s.mesh = p; s.position = Vector3((q[1] - q[0]) / 2.0, -0.35, (q[2] - q[3]) / 2.0); s.material_override = _mat.lejos; s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _lugar.add_child(s)
	_mat.lejos.set_shader_parameter("mapa", load("res://iso_valle/datos/vuelo/%s-lejos.png" % nom)); _mat.lejos.set_shader_parameter("cerca", Vector4(-W + 1.0, W - 1.0, ATRAS - cerca.y + 1.0, ATRAS - 1.0))
	var d := FileAccess.get_file_as_bytes("res://iso_valle/datos/vuelo/%s-lejos.bin" % nom).decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP); var i := 0; var listas := []
	for k in 2:
		var l := []; var n := d.decode_s32(i); i += 16
		for c in n: l.append([d.decode_s32(i), d.decode_s32(i + 4), d.decode_s32(i + 8), d.decode_s32(i + 12)]); i += 16
		listas.append(l)
	var caja := BoxMesh.new(); caja.size = Vector3.ONE; var am := caja.surface_get_arrays(0); var v: PackedVector3Array = am[Mesh.ARRAY_VERTEX]; for g in v.size(): v[g].y += 0.5
	am[Mesh.ARRAY_VERTEX] = v; var mc := ArrayMesh.new(); mc.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, am)
	for k in 2:
		var total := 0; for c: Array in listas[k]: total += c[3]
		for c: Array in listas[k]:
			var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = mc if k == 0 else _arbol; mm.instance_count = c[3]; mm.buffer = d.slice(i + c[2] * 80, i + (c[2] + c[3]) * 80).to_float32_array()
			var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = _mat.caja if k == 0 else _mat.arbol; o.custom_aabb = AABB(Vector3(c[0] * CELDA - 30, -2, -(c[1] + 1) * CELDA - 30), Vector3(CELDA + 60, 60 if k == 0 else 20, CELDA + 60)); _lugar.add_child(o)
			if c[0] * CELDA < -450.0 or absf(c[1] * CELDA - 500.0) > 1000.0: o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		i += total * 80
## La cancha: las tribunas y el campamento son los del Cap. 5. Se llega por la punta del codo, con la platea a la izquierda.
func _pone_estadio() -> void:
	var e: Node3D = load("res://iso_valle/modelos/estadio.glb").instantiate(); e.position = Vector3(0, 0, -1070.0); e.rotation.y = PI / 2.0; _lugar.add_child(e)
	for o: MeshInstance3D in e.find_children("*", "MeshInstance3D"):
		for i in o.mesh.get_surface_count():
			var n: String = o.mesh.surface_get_material(i).resource_name.get_slice(".", 0); var m := ShaderMaterial.new(); m.shader = load("res://iso_valle/shaders/mundo.gdshader"); m.set_shader_parameter("dibujo", load("res://iso_valle/arte/%s.png" % {"lisos": "lisos-estadio", "prende": "lisos-estadio"}.get(n, n))); m.set_shader_parameter("brilla", 0.7 if n == "prende" else 0.06 if n in ["butaca", "carteles"] else 0.0); o.set_surface_override_material(i, m)
func _conos() -> void:
	var h: Vector2 = HUELLA[destino]; var m := StandardMaterial3D.new(); m.albedo_color = Color("ff6a20"); m.emission_enabled = true; m.emission = Color("ff5a10"); m.emission_energy_multiplier = 0.5; var c := CylinderMesh.new(); c.top_radius = 0.08; c.bottom_radius = 0.42; c.height = 1.0; c.radial_segments = 6; c.material = m
	var n := 9; for i in n: for s in [-1, 1]: var o := MeshInstance3D.new(); o.mesh = c; o.position = Vector3((CARPAS if destino == "N" else 0.0) + s * 9.5, 0.5, -lerpf(h.x, h.y, float(i) / (n - 1))); _lugar.add_child(o)

# ---------- empezar y terminar ----------
func empieza(lado: int, desde := 0.0) -> void:
	destino = "N" if lado > 0 else "S"; activo = true; visible = true; _dicho = {}; _linea = []; _cola = []; _punto = desde; _termino = false; _visto = false; _t = 0.0; cual = -1; linea = ""
	_de_nuevo(desde); _pone_lugar(_en_cual(dist)); _mundo(false); j.ppm = PPM; j._mide_pantalla(); j.foco = _mira(); if desde == 0.0: _di("salida")
	j.hud.ayuda("Palanca: volar. Arriba trepa, abajo pica, a la derecha acelera. ALETAS enfría el motor." if j.controles.dedos else "W y S: subir y bajar. D acelera, A frena. ESPACIO: aletas del capó, enfrían el motor.", 8.0)
func _de_nuevo(desde: float) -> void: dist = desde; y = 56.0; v = 65.0; vy = 0.0; temp = 30.0; humo = false; bajo = 0.0; fuego = 0.0; estalla = 0.0; fin = 0.0; _sigue = -1.0; _bandada = []; _prox = 4.0; avioneta.visible = true; avioneta.piloto(true); avioneta.vueltas = 56.0; avioneta.cabeceo = 0.0; avioneta.alabeo = 0.0
func corta() -> void:
	if not activo: return
	activo = false; visible = false; if _lugar: _lugar.queue_free(); _lugar = null
	cual = -1; _nube = 0.0; j.final.set_shader_parameter("nube", 0.0); j.final.set_shader_parameter("velo", 0.0); j.ppm = IsoVAjustes.PPM; _sin_aire(); j.gira(); j.mundo._hora = -1.0; _mundo(true); j._mide_pantalla()
## Mientras se vuela, el valle no se dibuja: queda su luz.
func _mundo(si: bool) -> void:
	for n in j.mundo.get_children(): if n is Node3D and not n is DirectionalLight3D: if si: n.visible = n.get_meta("se_ve", true)
	else: n.set_meta("se_ve", n.visible); n.visible = false
	j.espeja(IsoVAjustes.ESPEJO if si else 1.0); j.tomero.visible = si and j.tomero.visible; j.historia.pista.visible = si; j.historia.ente.visible = si; for z in j.poseidos: z.visible = si
	j.mundo.sol.directional_shadow_max_distance = 78.0 if si else 330.0; j.final.set_shader_parameter("ppm", IsoVAjustes.PPM if si else PPM); j.final.set_shader_parameter("sol", load("res://iso_valle/arte/sol.png") if si else _gris()); j.chispas.custom_aabb = AABB(Vector3(-210, -5, -110), Vector3(420, 40, 220)) if si else AABB(Vector3(-200, -5, -1500), Vector3(400, 80, 1800))
func _gris() -> Texture2D: var im := Image.create(4, 4, false, Image.FORMAT_RGB8); im.fill(Color(0.42, 0.42, 0.42)); return ImageTexture.create_from_image(im)

# ---------- lo que piensa ----------
func _di(k: String) -> void:
	if _dicho.has(k): return
	_dicho[k] = true; var l: Array = j.dialogos.get("vuelo_%s%s" % [k, destino], j.dialogos.get("vuelo_" + k, [])); if l.is_empty(): return
	if _linea.is_empty() or k in URGENTES: _linea = l.duplicate(); _linea_t = 0.0
	else: _cola.append(l)
func _lineas(dt: float) -> void:
	if not _linea.is_empty():
		_linea_t += dt; if _linea_t > 3.2: _linea_t = 0.0; _linea.pop_front(); if _linea.is_empty() and not _cola.is_empty(): _linea = (_cola.pop_front() as Array).duplicate()
	linea = _linea[0] if not _linea.is_empty() else ""; linea_se_ve = clampf(minf(_linea_t * 5.0, (3.2 - _linea_t) * 5.0), 0.0, 1.0)

# ---------- volar ----------
func alba() -> float: return clampf(dist / largo(), 0.0, 1.0)
func alto() -> float: return maxf(0.0, (SUELO - y) * ALTO_M)
func _en_cual(d: float) -> int: var m := d * M; return 0 if m < _base(1) else 1 if m < _base(2) else 2
func _u() -> float: return dist * M - _base(cual) ## metros desde el principio de este lugar
func _donde() -> Vector3: return Vector3(_lado() + (sin(_t * 0.5) * 0.8 if fin == 0.0 else 0.0), alto(), -_u())
## En la cancha se baja por la mitad sur: la del norte la ocupan las carpas.
func _lado() -> float: return CARPAS if destino == "N" and cual == 2 else 0.0
func _mira() -> Vector3: var p := _donde(); var c := camara(); return Vector3(p.x, 3.0 + p.y * 0.8, p.z - c[4] + 7.0 * (v - VEL.x) / (VEL.y - VEL.x))
func camara() -> Array:
	var c: Array = CAMARA[destino][maxi(cual, 0)]
	if destino != "N" or cual != 2: return c
	var k := smoothstep(pista().x - 160.0 / M, pista().x - 30.0 / M, dist); c = c.duplicate(); c[1] = lerpf(c[1], SOBRE_LA_POPULAR.x, k); c[3] = lerpf(c[3], SOBRE_LA_POPULAR.y, k); return c
## Pone la cámara del vuelo: con perspectiva, para que haya horizonte.
func encuadra(cam: Camera3D, foco: Vector3, tiembla: float) -> void:
	var c := camara(); cam.projection = Camera3D.PROJECTION_PERSPECTIVE; cam.fov = c[2]; cam.near = 2.0; cam.far = LEJOS; cam.rotation_degrees = Vector3(c[1], c[0], 0.0)
	cam.position = foco + cam.basis.z * c[3] + (cam.basis.x * randf_range(-1, 1) + cam.basis.y * randf_range(-1, 1)) * tiembla * 0.12
	var t := Vector2(j.vp.size); var hor := t.y * 0.5 * (1.0 - tan(deg_to_rad(-c[1])) / tan(deg_to_rad(c[2] * 0.5))); var a := alba(); var norte := destino == "N"; var m: ShaderMaterial = _mat.cielo; var px := dist * 0.9
	var astro := Vector4(floorf(t.x * 0.24 - dist * 0.012), 30.0, 0.0, 0.0) if norte else Vector4(floorf(t.x * 0.60), floorf(hor + 13.0 - 58.0 * smoothstep(0.45, 1.0, a)), 0.0, 0.0)
	var nubes := [[0.6, 0.012, hor - 62.0, 330.0, 5.0], [1.2, 0.05, hor - 24.0, 400.0, 14.0], [2.0, 0.09, hor - 88.0, 430.0, 31.0]] if norte else [[0.6, 0.012, hor - 30.0, 300.0, 7.0], [1.2, 0.03, hor - 64.0, 340.0, 19.0], [2.0, 0.06, hor - 98.0, 400.0, 28.0]]
	for q in [["uR", t], ["uT", _t], ["uHor", hor], ["uAlba", a], ["uSur", 0.0 if norte else 1.0], ["uDist", px], ["uDesde", SIERRA[maxi(cual, 0)]], ["uAstro", astro], ["uBan", Tormenta.bancos(_t, px, nubes)]]: m.set_shader_parameter(q[0], q[1])
	j.final.set_shader_parameter("astro", Vector3((astro.x + 0.5) / t.x, (astro.y + 0.5) / t.y, 0.0 if norte else smoothstep(0.4, 0.8, a)))
func avisa_huella() -> bool: return cual == 2 and dist > pista().x - 900.0
## El aire de cada tramo, fijo para que se pueda aprender: -1 una bajada fría de la cordillera, 1 una térmica que levanta pero calienta.
func aire(d: float) -> int:
	var z := floorf(d / 520.0); var h := sin(z * 12.9898) * 43758.5453; var r := h - floorf(h); var u := fmod(d, 520.0) / 520.0; if z < 2.0 or u < 0.25 or u > 0.75 or d > pista().x - 1100.0: return 0
	return -1 if r < 0.42 else 1 if r > 0.72 else 0
func avanza(dt: float) -> void:
	_t += dt; _lineas(dt); var fuerza := 0.2
	if _sigue >= 0.0: # se mete en la nube y sale en el lugar que sigue
		_nube = move_toward(_nube, 1.0, dt * 1.5); if _nube >= 1.0: dist = _sigue; _sigue = -1.0; _pone_lugar(_en_cual(dist)); if estalla > 0.0: _de_nuevo(dist)
		if _nube >= 1.0: j.foco = _mira(); _bandada = []
	else: _nube = move_toward(_nube, 0.0, dt * 0.8)
	if fin > 0.0:
		fin += dt; v = _toco * pow(maxf(0.0, 1.0 - fin / _rueda), FRENA); dist += v * dt; vy = 0.0; if randf() < v / 26.0: _tierra(1 if destino == "N" else 2)
		if fin > _rueda + 1.8 and not _termino: _termino = true; j.historia.aterrizo(destino)
	elif fuego > 0.0: _se_cae(dt)
	else: fuerza = _vuela(dt)
	if estalla == 0.0: avioneta.vueltas = lerpf(20.0, 62.0, clampf(fuerza, 0.0, 1.0)) if fin < _rueda * 0.8 else maxf(0.0, avioneta.vueltas - 9.0 * dt)
	if estalla == 0.0 and fin < _rueda + 1.0: j.son.sigue("avioneta-vuela", 0.72 if fin == 0.0 else 0.5 * maxf(0.0, 1.0 - fin / (_rueda + 1.0)), 0.62 + 0.5 * fuerza)
	var sube := IsoVAvioneta.PARADA * (1.0 - smoothstep(0.12, 0.62, v / maxf(_toco, 1.0))) + 0.012 * sin(_t * 23.0) * v / 60.0 if fin > 0.0 else -vy * 0.006 + 0.16 * _cerca_del_piso() if fuego == 0.0 and _cerca_del_piso() > 0.0 else clampf(-vy * 0.006, -0.34, 0.26) if fuego == 0.0 else clampf(-vy * 0.006, -0.8, 0.2)
	avioneta.cabeceo = lerpf(avioneta.cabeceo, sube, minf(1.0, dt * (1.6 if fin > 0.0 else 4.0))); avioneta.alabeo = lerpf(avioneta.alabeo, 0.0 if fin > 0.0 else sin(_t * 1.1) * 0.07 + (sin(fuego * 7.0) * 0.5 if fuego > 0.0 else 0.0), minf(1.0, dt * 3.0)); avioneta.position = _donde() + Vector3(0, sin(_t * 1.7) * 0.25 * (1.0 - _cerca_del_piso()) if fin == 0.0 else 0.45 * absf(sin(fin * 4.2)) * exp(-fin * 2.3) + 0.03 * absf(sin(_t * 19.0)) * v / 60.0, 0); avioneta.avanza(dt, 0.0); avioneta.basis = Basis(Vector3.UP, PI / 2.0 + (sin(_t * 0.6) * 0.03 if fin == 0.0 else 0.0)) * avioneta.basis
	_mueve_aves(dt); for p: Vector3 in _humos: if absf(p.z + _u()) < 130.0 and randf() < 0.45: j.chispas.salta(p + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)), 1, Color("35323a"), 3.0, Vector3(0.5, 1.2, -0.2), 3.2, 16.0, -0.6)
	var a := smoothstep(0.22, 0.80, alba()); _luz.light_energy = lerpf(4.5, 1.2 if destino == "N" else 5.5, a); j.mundo.hora(a); j.mundo.sol.light_energy = lerpf(1.5, 1.4, a); j.mundo.ambiente.ambient_light_energy = lerpf(1.05, 0.8 if destino == "N" else 1.0, a); _mat.casa.set_shader_parameter("noche", 1.0 - a); j.final.set_shader_parameter("nube", _nube); j.final.set_shader_parameter("velo", 0.16 if fin == 0.0 else 0.0); j.final.set_shader_parameter("color_nube", Color("5a6a98").lerp(Color("ffd0b4"), a)); _aire(a)
	j.mundo.portal.light_energy *= 0.35; j.historia.mira_a = _mira(); _letreros()
## El aire del vuelo: lo lejano se va al color del horizonte. Al sur el sol sale adelante, sobre el llano del este.
const HORIZONTE := {"N": [Color8(27, 42, 62), Color8(186, 122, 142), Color8(206, 190, 198)], "S": [Color8(18, 27, 44), Color8(176, 100, 88), Color8(214, 166, 118)]}
func _aire(a: float) -> void:
	var l: Array = HORIZONTE[destino]; var t := alba() * 2.0; var h: Color = (l[0] as Color).lerp(l[1], smoothstep(0.0, 1.0, t)) if t < 1.0 else (l[1] as Color).lerp(l[2], smoothstep(0.0, 1.0, t - 1.0)); var e: Environment = j.mundo.ambiente
	e.fog_enabled = true; e.fog_mode = Environment.FOG_MODE_EXPONENTIAL; e.fog_light_color = h; e.fog_density = 0.00055 if destino == "N" else 0.00034; e.fog_sky_affect = 0.0; e.fog_sun_scatter = 0.0; e.fog_light_energy = 1.0
	j.final.set_shader_parameter("rayos", 0.06); j.final.set_shader_parameter("bruma", 0.05); j.final.set_shader_parameter("borde", 0.25); _mat.caja.set_shader_parameter("noche", 1.0 - a)
	if destino == "N": j.mundo.sol.light_color = (j.mundo.sol.light_color if a < 1.0 else IsoVAjustes.HORAS[1].sol as Color).lerp(Color("fff0da"), smoothstep(0.66, 0.9, alba())) # a la cancha se llega ya de mañana
	else: j.mundo.sol.light_color = Color("a4c2ff").lerp(Color("ffcea0"), a); j.mundo.sol.basis = Basis.looking_at(Vector3(-0.55, -0.85, 0.35).lerp(Vector3(0.86, -0.34, 0.42), smoothstep(0.35, 0.6, alba())).normalized())
func _sin_aire() -> void: j.mundo.ambiente.fog_enabled = false; j.final.set_shader_parameter("borde", 1.0); j.final.set_shader_parameter("astro", Vector3.ZERO); j.cam.projection = Camera3D.PROJECTION_ORTHOGONAL; j.cam.near = 1.0; j.cam.h_offset = 0.0
func _vuela(dt: float) -> float:
	var p: Vector2 = j.controles.mueve; aletas = j.controles.sostiene_aletas(); var ix := signf(p.x) if absf(p.x) > 0.3 else 0.0; var iy := signf(p.y) if absf(p.y) > 0.3 else 0.0
	_punto = maxf(_punto, floorf(alba() * 3.0) / 3.0 * largo())
	if temp >= 99.5 and not humo: humo = true; _di("humo"); j.son.toca("puerta-cerrada")
	if humo and temp < 85.0: humo = false
	v += ((VEL.y if ix > 0.0 else VEL.x if ix < 0.0 else (VEL.x + VEL.y) / 2.0) - (18.0 if aletas else 0.0) - v) * dt * 0.9; var xs := (v - VEL.x) / (VEL.y - VEL.x); var zona := aire(dist) if _sigue < 0.0 else 0
	var baja := 24.0 - xs * 22.0 + (30.0 if aletas else 0.0) + (14.0 if humo else 0.0) + (34.0 if zona < 0 else -30.0 if zona > 0 else 0.0)
	if iy < 0.0: baja -= 72.0 * (0.55 if humo else 1.0)
	elif iy > 0.0: baja += 50.0
	vy += (baja - vy) * dt * 2.2; if v < ATERRIZA and vy < TOQUE: vy = minf(vy, lerpf(200.0, 11.0, smoothstep(0.0, 0.85, _cerca_del_piso()))) # el colchón de aire: los últimos metros se apoya sola
	y += vy * dt; if y < TECHO: y = TECHO; vy = maxf(0.0, vy)
	if zona != 0: _di("bajada" if zona < 0 else "termica"); _corriente(zona)
	var h := pista(); if destino == "N" and dist > h.x - 100.0 and dist < h.x - 4.0: y = minf(y, SUELO - 9.5 / ALTO_M) # por arriba del codo
	var bajando := cual == 2 and dist > h.x - 330.0 and dist < h.y + 20.0; bajo = bajo + dt if y > BAJO and not bajando else 0.0; if bajo > 0.3: _di("bajo"); if fmod(_t, 0.25) < dt: j.sacude(0.6)
	var calor := xs * 7.0 + (8.0 if iy < 0.0 else 0.0) + (6.0 if zona > 0 else 0.0) + (18.0 if bajo > 0.0 else 0.0); var frio := 5.0 + (6.0 if iy > 0.0 else 0.0) + (16.0 if aletas else 0.0); temp = clampf(temp + (calor - frio) * dt, 20.0, 100.0); if temp > 80.0: _di("calor")
	if temp >= 100.0 and bajo > 0.0: _se_prende(); y = minf(y, BAJO - 10.0); return 0.3
	dist += v * dt
	if _sigue < 0.0 and cual < 2 and dist * M > _base(cual + 1) - v * M * 0.67: _sigue = (_base(cual + 1) + 0.5) / M
	if alba() > (0.42 if destino == "N" else 0.62): _di("medio")
	if alba() > 0.84: _di("cerca")
	if avisa_huella(): _di("aterriza"); _presenta()
	if y >= SUELO and _sigue < 0.0: _toca()
	if fin == 0.0 and fuego == 0.0 and dist > h.y + 130.0 and _sigue < 0.0: _sigue = h.x - 1500.0; for k in ["aterriza", "otraVuelta"]: _dicho.erase(k) # se pasó: da la vuelta
	if fin == 0.0 and _sigue > 0.0 and cual == 2: _di("otraVuelta"); y = minf(y, BAJO - 20.0)
	if temp > 75.0 and randf() < (temp - 70.0) / (12.0 if humo else 40.0) * dt * 60.0: j.chispas.salta(avioneta.position + Vector3(0, 1.2, -1.5), 1, Color("6a6a74") if humo else Color("8c8c94"), 2.0, Vector3(0.1, 0.3, -v * M * 0.2), 1.3 if humo else 0.8, 12.0 if humo else 7.0, -1.0)
	return 0.3 + 0.15 * sin(_t * 9.0) if humo else 0.45 + 0.45 * xs + (0.1 if iy < 0.0 else 0.0)
## La cinemática de la llegada al Gambarte. Al volver, el avión ya está en la última.
func _presenta() -> void:
	if destino != "N" or _visto or _sigue >= 0.0 or not j.historia.llegada.hay(): return
	_visto = true; j.historia.llegada.empieza(_sigue_en_la_ultima)
func _sigue_en_la_ultima() -> void:
	dist = maxf(dist, pista().x - SIGUE.x); y = SIGUE.y; v = SIGUE.z; vy = 0.0; bajo = 0.0; temp = minf(temp, 60.0); humo = false; _bandada = []; _nube = 0.0; avioneta.position = _donde(); j.foco = _mira()
## Cuánto falta para apoyarse en la huella: 0 a 11 m o más, 1 tocando.
func _cerca_del_piso() -> float: var h := pista(); return clampf(1.0 - (SUELO - y) / 36.0, 0.0, 1.0) if cual == 2 and fin == 0.0 and dist > h.x - 30.0 and dist < h.y else 0.0
func _toca() -> void:
	var h := pista(); var adentro := cual == 2 and dist > h.x - 6.0 and dist < h.y
	if adentro and vy < TOQUE and v < ATERRIZA: y = SUELO; vy = 0.0; fin = 0.01; _toco = v; _rueda = clampf((FRENA + 1.0) * (h.y + (3.0 if destino == "N" else 60.0) / M - dist) / maxf(v, 1.0), 2.0, 6.5); _di("llego"); j.son.toca("golpe", 0.35); j.sacude(0.5); _tierra(10)
	elif adentro: y = SUELO - 4.0; vy = -50.0; j.sacude(3.0); j.son.toca("golpe"); _tierra(8); _dicho.erase("lento"); _di("lento") # rebota: venía muy rápido
	else: _se_prende()
func _se_prende() -> void: fuego = 0.01; estalla = 0.0; _di("fuego"); j.son.toca("golpe"); j.sacude(4.0)
func _llama(p: Vector3, q: Vector3, s: float) -> void: j.chispas.salta(p, 1, [Color("ffa028"), Color("ff6014"), Color("ffdc70")].pick_random(), 1.0, q, 0.7, s, -1.0)
## Se viene abajo en llamas, revienta y vuelve a intentar desde el último tercio.
func _se_cae(dt: float) -> void:
	fuego += dt
	if estalla > 0.0:
		estalla += dt; v = 0.0; var c := avioneta.position; if randf() < 0.6: _llama(c + Vector3(randf_range(-2, 2), 0.5, randf_range(-3, 3)), Vector3(0, 6, 0), 12.0)
		if randf() < 0.4: j.chispas.salta(c + Vector3(0, 2, 0), 1, Color("221f20"), 3.0, Vector3(0.4, 1.4, 0), 2.0, 16.0, -0.6)
		if estalla > 2.4 and _sigue < 0.0: _dicho.erase("fuego"); _sigue = maxf(0.0, _punto)
		return
	vy = vy + (18.0 + sin(fuego * 9.0) * 30.0 - vy) * dt * 3.0 if fuego < 1.5 else minf(160.0, vy + 120.0 * dt); y += vy * dt; dist += v * dt; v = maxf(30.0, v - 10.0 * dt)
	for i in 3: _llama(avioneta.position + Vector3(randf_range(-0.6, 0.6), 1.3, -1.6), Vector3(randf_range(-2, 2), 3, -v * M * 0.4), 9.0)
	j.chispas.salta(avioneta.position + Vector3(0, 1.4, -1), 1, Color("4a464a"), 2.0, Vector3(0, 0.8, -v * M * 0.2), 1.6, 14.0, -0.8)
	if y >= SUELO:
		y = SUELO; estalla = 0.01; avioneta.visible = false; j.sacude(9.0); j.son.toca("revienta", 1.4); for i in 60: var a := randf() * TAU; _llama(avioneta.position + Vector3(0, 1, 0), Vector3(cos(a), randf(), sin(a)) * randf_range(4, 22), randf_range(8, 22))
func _tierra(n: int) -> void: j.chispas.salta(avioneta.position + Vector3(0, 0.2, 1), n, Color("8a9a58") if destino == "N" else Color("c0a078"), 4.0, Vector3(0, 0.7, 0.6), 0.9, 9.0, 1.0)
## El viento que se ve: hilos que bajan de la cordillera o suben del campo.
func _corriente(z: int) -> void:
	for i in 2: if randf() < 0.7: j.chispas.salta(avioneta.position + Vector3(randf_range(-16, 16), randf_range(-6, 10), randf_range(-30, 6)), 1, Color("a8c4f0") if z < 0 else Color("ffcf90"), 1.0, Vector3(0, z * 11.0, 0), 0.9, 4.0, 0.0)
func _letreros() -> void:
	mal = bajo > 0.3 or humo; aviso = "" if fuego > 0.0 or fin > 0.0 else "¡MUY BAJO!" if bajo > 0.3 else "MOTOR RECALENTADO: ENFRIALO" if humo else ("LENTO Y DESPACIO EN LA CANCHA" if destino == "N" else "LENTO Y DESPACIO SOBRE LA HUELLA") if avisa_huella() and _sigue < 0.0 else ""

# ---------- las torcazas ----------
## Cada tanto cruza una bandada: se juntan, se alinean, no se chocan y, si la avioneta pasa cerca, se abren.
func _mueve_aves(dt: float) -> void:
	_prox -= dt; var yo := avioneta.position
	if _prox <= 0.0 and _bandada.is_empty() and not avisa_huella():
		_prox = randf_range(9, 18); var s := -1.0 if randf() < 0.5 else 1.0; var c := Vector3(-s * 75.0, randf_range(12, 30), yo.z - randf_range(55, 95))
		for i in randi_range(10, 22): _bandada.append({"p": c + Vector3(randf_range(-9, 9), randf_range(-3, 3), randf_range(-9, 9)), "v": Vector3(s * randf_range(13, 17), 0, randf_range(-6, 2))})
	var me := Vector3.ZERO; var mv := Vector3.ZERO; for b in _bandada: me += b.p / _bandada.size(); mv += b.v / _bandada.size()
	for b in _bandada:
		var ac: Vector3 = (me - b.p) * 0.25 + (mv - b.v) * 0.9; for o in _bandada: var d: Vector3 = b.p - o.p; var l := d.length(); if l > 0.01 and l < 2.6: ac += d / l * (2.6 - l) * 6.0
		var h: Vector3 = b.p - yo; if h.length() < 16.0: ac += h.normalized() * 60.0
		b.v = (b.v + ac * dt).limit_length(24.0); b.p += b.v * dt
	if not _bandada.is_empty() and (absf(me.x) > 100.0 or me.z > yo.z + 70.0): _bandada = []
	for i in 40: _aves.set_instance_transform(i, Transform3D(Basis.looking_at(_bandada[i].v.normalized()), _bandada[i].p) if i < _bandada.size() else Transform3D(Basis().scaled(Vector3.ZERO), Vector3.ZERO))
