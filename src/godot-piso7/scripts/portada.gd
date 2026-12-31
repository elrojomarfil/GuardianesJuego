class_name Portada
extends Node3D
## La portada: el edificio Gómez sobre la Ciudad de noche, con lluvia y la cordillera. Al elegir un capítulo la cámara viaja a su lugar:
## la finca y la pista (el valle), la ventana de Josefa en el 7 (modelada con la Ciudad) y el hall con el ascensor (la planta baja).
## Los modelos salen de herramientas/exportar_portada.js y modelar_portada.py; el menú son las letras de menu.gd.

const OJO := 128.0
const SUELO := 348.0 ## la calle
const ESCALA := 0.575 ## la torre está medida a 8 px por metro y se ve a 4,6
const PUNTA := -129.0 ## la antena, en las medidas de la torre
const VENTANA_X := 0.0 ## la ventana prendida
const VENTANA_Z := 40.0
const PIEZA_PISO := 187.0
const LUGAR := {1: "finca", 2: "pista", 3: "ventana", 4: "hall", 5: "cancha", 6: "iglesia", 7: "esquina", 8: "esquina", 9: "cancha", 10: "ventana", 11: "pista", Tunuyan.CAPITULO: "sur"}
const PRESTADO := {8: 7, 9: 5, 10: 3, 11: 2} ## los capítulos nuevos se muestran en el lugar de otro: el Centro, el campamento, la pieza de Josefa y la pista con la cordillera
const OJOS := [Vector2(10, 12), Vector2(33, 9), Vector2(26, 20), Vector2(8, 31), Vector2(37, 34), Vector2(12, 50)] ## los del ascensor

var j: Juego
var materiales: Array[ShaderMaterial] = []
var mouse := 0.0 ## de -1 a 1
const NUBES := [[1.6, 0.0, 66.0, 380.0, 3.0], [2.6, 0.0, 84.0, 460.0, 11.0], [4.0, 0.0, 108.0, 560.0, 25.0]] ## como en el valle (valle.gd)
var _luna := Vector2(300, 30)
var _cielo := ShaderMaterial.new()
var _ella := Dibujos.new()
var _autos := MultiMesh.new()
var _auto: Array[Dictionary] = []
var _nodo := {}
var _rafaga := ColorRect.new()
var _en := "torre"
var _va := "" ## a dónde está yendo
var _t := 0.0
var _dura := 1.0
var _fin := Callable() ## lo que se hace al llegar
var _despues := "" ## a dónde ir cuando termine este viaje
var _puesta := "" ## la escena que está armada
var _corre := Vector3.ZERO

func armar(juego: Juego) -> void:
	j = juego
	name = "Portada"
	var atlas: Texture2D = preload("res://arte/atlas-portada.png")
	var m := j.material_de(atlas)
	m.set_shader_parameter("uLuz", preload("res://arte/luz-portada.png"))
	var g := j.guia_de(atlas)
	materiales.append(m)
	for d: Dictionary in Piso.trae("portada").grupos:
		var eje := Node3D.new()
		add_child(eje)
		for par: Array in [[m, 1], [g, 2]]:
			var n := MeshInstance3D.new()
			n.mesh = d.malla
			n.material_override = par[0]
			n.layers = par[1]
			eje.add_child(n)
		_nodo[d.tipo] = eje
	_cielo.shader = preload("res://shaders/cielo_portada.gdshader")
	Tormenta.pone_sierra(_cielo, 1240.0) # el Cordón del Plata, que es lo que se ve desde la Ciudad
	_cielo.set_shader_parameter("uNubes", Tormenta.NUBES)
	_cielo.render_priority = -10
	var cuadro := QuadMesh.new()
	cuadro.size = Vector2.ONE
	_suelto(cuadro, _cielo)
	var agua := ShaderMaterial.new()
	agua.shader = preload("res://shaders/lluvia.gdshader")
	agua.set_shader_parameter("uViento", j.ajustes.portada_viento)
	_suelto(gotas(j.ajustes.portada_lluvia), agua)
	_arma_autos()
	_ella.preparar("josefa", preload("res://arte/personajes.png"), preload("res://arte/personajes-n.png"))
	add_child(_ella)
	materiales.append(_ella.material_override)
	var r := ShaderMaterial.new()
	r.shader = preload("res://shaders/rafaga.gdshader")
	_rafaga.material = r
	_rafaga.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rafaga.visible = false
	j.add_child(_rafaga)
	j.move_child(_rafaga, j.hud.get_index())
	_rafaga.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false

func _suelto(malla: Mesh, mat: ShaderMaterial) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = malla
	n.material_override = mat
	n.custom_aabb = AABB(Vector3(-20000, -3000, -9000), Vector3(60000, 6000, 18000))
	add_child(n)
	materiales.append(mat)
	return n

## Una tirita de un píxel por gota; lo demás lo hace el shader con cuatro números al azar.
static func gotas(cuantas: int) -> ArrayMesh:
	var azar := RandomNumberGenerator.new()
	azar.seed = 7
	var pts := PackedVector3Array()
	var az := PackedFloat32Array()
	for i in cuantas:
		var q := [azar.randf(), azar.randf(), azar.randf(), azar.randf()]
		for e: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			pts.append(Vector3(e.x, e.y, 0))
			az.append_array(PackedFloat32Array(q))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pts
	arr[Mesh.ARRAY_CUSTOM0] = az
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return malla

## Los autos que pasan por las calles: dos luces y el reflejo en el asfalto mojado.
func _arma_autos() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 71
	for i in 7:
		_auto.append({"z": 520.0 + (1 + i % 5) * 286.0 - 20.0 + (8.0 if i % 2 else -8.0), "x": azar.randf() * 2600.0, "v": (1.0 if i % 2 else -1.0) * (46.0 + azar.randf() * 40.0)})
	_autos.transform_format = MultiMesh.TRANSFORM_3D
	_autos.use_colors = true
	_autos.use_custom_data = true
	_autos.mesh = QuadMesh.new()
	_autos.instance_count = _auto.size() * 3
	var n := MultiMeshInstance3D.new()
	n.multimesh = _autos
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/mancha.gdshader")
	n.material_override = m
	n.custom_aabb = AABB(Vector3(-9000, -3000, -9000), Vector3(18000, 6000, 18000))
	add_child(n)
	materiales.append(m)

func _mueve_autos() -> void:
	var i := 0
	for a in _auto:
		var x := fposmod(float(a.x) + j.tiempo * float(a.v), 2600.0) - 1700.0
		var s := signf(a.v)
		var l := maxf(2.0, (400.0 + a.z) / 400.0 * 1.1)
		for q: Array in [[Vector3(x, SUELO - 6.0, a.z), Vector2(l * 1.4, l), Color8(255, 240, 208), 2.4], [Vector3(x + s * (l * 2.0 + 30.0), SUELO - 0.6, a.z + 4.0), Vector2(60, 8), Color8(255, 226, 176), 0.5], [Vector3(x - s * 22.0, SUELO - 6.0, a.z), Vector2(l, l), Color8(255, 44, 30), 1.8]]:
			var piso: bool = q[1].x == 60.0
			var b := Basis(Vector3(q[1].x, 0, 0), Vector3(0, 0, -q[1].y) if piso else Vector3(0, q[1].y, 0), Vector3.UP if piso else Vector3.BACK)
			_autos.set_instance_transform(i, Transform3D(b, Datos.p3(q[0].x, q[0].y, q[0].z)))
			_autos.set_instance_color(i, q[2])
			_autos.set_instance_custom_data(i, Color(q[3], 0, 0, 0))
			i += 1

# ---------- la cámara: escenas y viajes ----------

## Pone la portada de cero, en la torre.
func empezar() -> void:
	_en = "torre"
	_va = ""
	_fin = Callable()
	_despues = ""
	_puesta = ""
	_t = 0.0

## El lugar que se está viendo.
func puesta() -> String:
	return _puesta

func viajando() -> bool:
	return _fin.is_valid()

## Muestra el lugar de lo elegido en el menú (0: la torre).
func muestra(capitulo: int) -> void:
	if not viajando():
		_ir(LUGAR.get(capitulo, "torre"), Callable(), 0.0)

## Viaja al lugar del capítulo y ahí hace lo que sigue. largo: el viaje de NUEVA PARTIDA, por encima de la Ciudad.
func viajar(capitulo: int, fin: Callable, largo := false) -> void:
	if not viajando():
		_despues = ""
		_ir(LUGAR[capitulo], fin, j.ajustes.portada_entrada if largo and _en == "torre" else 0.0)

## Corta el viaje: se llega ya.
func salta() -> void:
	if not viajando(): # todavía no salió
		return
	var f := _fin
	_fin = Callable()
	f.call()

func _ir(a: String, fin: Callable, dura: float) -> void:
	if _va != "": # ya va para algún lado: primero llega
		if fin.is_valid():
			_fin = fin
		_despues = a if a != _va else ""
		return
	if _en == a:
		_fin = fin
		return
	_va = a
	_t = 0.0
	_dura = dura if dura > 0.0 else j.ajustes.portada_viaje
	_fin = fin
	j.sonido.toca("aire")

func _en_el_valle(q: String) -> bool:
	return q in ["finca", "pista"]

func _cam_valle(q: String) -> float:
	return 0.0 if q == "finca" else minf(Valle.LARGO - j.ancho, Aerodromo.PARADA.x - j.ancho * 0.68)

func paso(dt: float) -> void:
	_rafaga.visible = false
	if visible and j.sonido.tiene("lluvia"): # llueve sobre la Ciudad
		j.sonido.sigue("lluvia", j.cam_x + j.ancho / 2.0, j.ajustes.lluvia_adentro)
	if _va != "":
		_t += dt
		var u := minf(1.0, _t / _dura)
		if _en_el_valle(_en) and _en_el_valle(_va): # la finca y la pista están en el mismo valle: se va derecho
			var k := 4.0 * u * u * u if u < 0.5 else 1.0 - pow(2.0 - 2.0 * u, 3.0) / 2.0
			_valle(_en if u < 0.5 else _va, lerpf(_cam_valle(_en), _cam_valle(_va), k))
		else:
			var m := 0.62 if _va == "finca" and _dura > j.ajustes.portada_viaje else 0.5
			if u < m:
				_escena(_en, pow(u / m, 3.0), _va)
			else:
				_escena(_va, pow(1.0 - (u - m) / (1.0 - m), 3.0), _en)
			_pone_rafaga(maxf(0.0, 1.0 - absf(u - m) / 0.16), _en_el_valle(_en) or _en_el_valle(_va))
		if u >= 1.0:
			_en = _va
			_va = ""
			if _despues != "" and _despues != _en:
				var a := _despues
				var f := _fin
				_despues = ""
				_fin = Callable()
				_ir(a, f, 0.0)
	else:
		_escena(_en, 0.0, "")
		if viajando():
			salta()

func _pone_rafaga(a: float, de_costado: bool) -> void:
	_rafaga.visible = a > 0.0
	var m: ShaderMaterial = _rafaga.material
	m.set_shader_parameter("uA", a)
	m.set_shader_parameter("uDe_costado", 1.0 if de_costado else 0.0)
	m.set_shader_parameter("uR", Vector2(j.ancho, Datos.ALTO))
	m.set_shader_parameter("uT", j.tiempo)

## Una escena. e: cuánto falta para llegar (o cuánto se fue), de 0 a 1; otra: de dónde viene o a dónde va.
func _escena(n: String, e: float, otra: String) -> void:
	if _en_el_valle(n):
		_valle(n, _cam_valle(n) + (760.0 if n == "finca" else 420.0) * e)
		return
	if n == "hall":
		_hall(e)
		return
	if n == "cancha":
		_cancha(e)
		return
	if n == "iglesia":
		_iglesia(e)
		return
	if n == "sur":
		_sur(e)
		return
	if n == "esquina":
		_esquina(e)
		return
	if _puesta != n:
		_pone(n)
		j.planta.poner(false)
		visible = true
	var torre := n == "torre"
	if torre:
		_corre = Vector3(88.0 - j.ancho, -30.0, 0.0)
		if otra in ["ventana", "hall"]:
			_corre += Vector3((j.ancho * 0.5 - 88.0) * e, 150.0 * e, 130.0 * e)
		elif otra != "":
			_corre += Vector3(-260.0 * e, -26.0 * e, 1500.0 * e)
	else:
		_corre = Vector3(VENTANA_X + 27.0 - j.ancho * 0.7, -10.0 + (190.0 if otra == "hall" else -190.0) * e, -60.0 * e)
	position = Vector3(-_corre.x, _corre.y, _corre.z)
	j.cam_x = 0.0
	var t := j.tiempo
	_nodo.torre.visible = torre
	_nodo.ventana.visible = not torre
	_ella.visible = not torre
	for i in 3:
		_nodo["baliza%d" % i].visible = torre and _baliza(i)
		_nodo["radio%d" % i].visible = sin(t * 1.9 + i * 2.1) > 0.1
	for i in 6:
		_nodo["luces%d" % i].visible = sin(t * TAU / 26.0 + i * 2.1) + sin(t * 0.083 + i * 4.0) * 0.6 > -0.75
	_mueve_autos()
	if not torre: # Josefa mira la Ciudad desde su pieza
		var k := "josefa_quieto_%d" % (int(t * 5.0) % 6)
		_ella.empezar()
		_ella.pone(k, VENTANA_X - 9.0 + sin(t * 0.4) * 1.5, PIEZA_PISO - _ella.medida(k).y, VENTANA_Z + 26.0, true)
		_ella.listo()
	_luna = Vector2(floorf(maxf(j.ancho * 0.5, j.ancho - 88.0 - 76.0) if torre else 46.0), 30.0)
	_cielo.set_shader_parameter("uLejosY", -_corre.y * 0.05)

func _baliza(i: int) -> bool:
	return sin(j.tiempo * 2.4 - i) > 0.2

func _pone(n: String) -> void:
	_puesta = n
	j.josefa.visible = false
	j.josefa.silueta.visible = false
	j.espe.visible = false

func _valle(n: String, camara: float) -> void:
	if _puesta != n:
		_pone(n)
		visible = false
		j.poner_piso(Valle.NUMERO)
		(j.planta as Valle).de_adorno(n == "pista")
	j.cam_x = camara
	_corre = Vector3.ZERO
	if n == "finca": # Tomero en la puerta de su casa
		j.tomero.visible = true
		j.tomero.silueta.visible = true
		j.tomero.paso(j.get_process_delta_time(), {"palanca": Vector2.ZERO, "accion": false, "accion_toco": false, "salto": false, "empuja": false, "corre": false})
		j.tomero.acomodar_silueta(j.cam_x)
	(j.planta as Valle).paso_de_adorno(j.get_process_delta_time())

func _hall(e: float) -> void:
	if _puesta != "hall":
		_pone("hall")
		visible = false
		j.poner_piso(0)
	j.cam_x = 580.0 - j.ancho * 0.7
	_corre = Vector3(0, 0, -150.0 * e)

func _cancha(e: float) -> void:
	if _puesta != "cancha":
		_pone("cancha")
		visible = false
		j.poner_piso(Cap5.CAMPAMENTO)
		j.zona = "piso"
		(j.planta as Campamento).de_adorno()
	j.cam_x = 1166.0 - j.ancho * 0.72 + 420.0 * e
	_corre = Vector3.ZERO
	j.planta.paso(j.get_process_delta_time())
	j.planta.mover_puertas(j.get_process_delta_time())

func _iglesia(e: float) -> void:
	if _puesta != "iglesia":
		_pone("iglesia")
		visible = false
		j.poner_piso(Cap6.CENTRO)
		j.zona = "piso"
		(j.planta as Centro).de_adorno()
	j.cam_x = Centro.IGLESIA - j.ancho * 0.64 - 420.0 * e
	_corre = Vector3.ZERO
	j.planta.paso(j.get_process_delta_time())

func _esquina(e: float) -> void:
	if _puesta != "esquina":
		_pone("esquina")
		visible = false
		j.poner_piso(Encuentro.NUMERO)
		j.zona = "piso"
		(j.planta as Encuentro).de_adorno()
	j.cam_x = Encuentro.ESQUINA - j.ancho * 0.7 + 420.0 * e
	_corre = Vector3.ZERO
	j.planta.paso(j.get_process_delta_time())

## Tunuyán: el camino de tierra y el caballo suelto.
func _sur(e: float) -> void:
	if _puesta != "sur":
		_pone("sur")
		visible = false
		j.poner_piso(Tunuyan.PUEBLO)
		j.zona = "piso"
		(j.planta as Pueblo).de_adorno()
	j.cam_x = Pueblo.SUELTO - j.ancho * 0.7 + 420.0 * e
	_corre = Vector3.ZERO
	j.planta.paso(j.get_process_delta_time())

func ojo() -> Vector3:
	var t := j.tiempo
	if _puesta == "hall":
		return Vector3(j.ancho / 2.0 + _vaiven() * 0.35, j.ajustes.ojo_y + sin(t * 0.27) * 1.2, -400.0 + _corre.z)
	if _puesta == "finca":
		return Vector3(j.ancho / 2.0 + (j.tomero.centro() - j.ancho / 2.0) * 0.22, j.ajustes.ojo_y, -400.0)
	return Vector3(j.ancho / 2.0 + _vaiven(), (j.ajustes.ojo_y if _puesta in ["pista", "cancha", "esquina", "sur"] else j.ajustes.ojo_y + Centro.BAJA if _puesta == "iglesia" else OJO) + sin(t * 0.27) * 1.2, -400.0)

func _vaiven() -> float:
	return sin(j.tiempo * 0.13) * j.ajustes.portada_vaiven + sin(j.tiempo * 0.047 + 1.0) * j.ajustes.portada_vaiven * 0.5 + mouse * j.ajustes.portada_mouse

# ---------- la luz ----------

func _t8(y: float) -> float:
	return OJO + (y - OJO) * ESCALA

func luces(pone: Callable) -> void:
	var t := j.tiempo
	var p := func(x: float, y: float, z: float, r: float, c: Vector3, w: float) -> void: pone.call(Vector3(x, y, z) - _corre, r, c, w)
	match _puesta:
		"torre":
			var f := 0.86 + 0.14 * sin(t * 2.3) * sin(t * 5.1)
			p.call(1.0, _t8(85), -10.0, 78.0, Vector3(2.3, 1.45, 0.62) * f, 0.9) # la linterna de la torre
			p.call(-27.0, _t8(240), -44.0, 90.0, Vector3(1.25, 0.82, 0.46), 0.5)
			p.call(31.0, _t8(240), -52.0, 90.0, Vector3(1.25, 0.82, 0.46), 0.5)
			if _baliza(0):
				p.call(0.0, _t8(PUNTA), -4.0, 40.0, Vector3(2, 0.3, 0.2), 0.9)
		"ventana":
			var f := 0.94 + 0.06 * sin(t * 7.0) * sin(t * 3.1)
			p.call(VENTANA_X + 45.0, 138.0, VENTANA_Z + 34.0, 120.0, Vector3(1.3, 0.8, 0.4) * f, 0.3)
			p.call(VENTANA_X + 27.0, 140.0, VENTANA_Z - 12.0, 96.0, Vector3(1.1, 0.66, 0.34) * f, 0.5)
		"hall":
			var f := 0.25 if sin(t * 13.0) * sin(t * 2.9) > 0.55 else 1.0
			var v := 0.85 + 0.15 * sin(t * 1.3)
			pone.call(Vector3(580, 140, Datos.FONDO - 14.0), 170.0, Vector3(0.3, 1.5, 0.7) * v, 0.8)
			pone.call(Vector3(580, 92, Datos.FONDO - 30.0), 190.0, Vector3(1.5, 1.25, 0.8) * f, 0.7)
			pone.call(Vector3(330, 120, Datos.FONDO - 20.0), 210.0, Vector3(0.5, 0.62, 1.0), 0.3)
			pone.call(Vector3(86, 110, Datos.FONDO + 22.0), 120.0, Vector3(0.5, 0.6, 1.0), 0.3)
		_:
			j.planta.luces(pone)

func luz() -> Dictionary:
	if _puesta not in ["torre", "ventana"]:
		return j.planta.luz()
	var torre := _puesta == "torre"
	return {"uAstro": Vector4(_luna.x, _luna.y, j.ajustes.rayos_luna, 250.0), "uAstroC": Vector3(0.42, 0.56, 0.9), "uBan": Tormenta.bancos(j.tiempo, 0.0, NUBES), "uExt": 1.0, "uAmb": Vector3(0.155, 0.185, 0.29) if torre else Vector3(0.13, 0.165, 0.3), "uCie": Vector3(0.05, 0.07, 0.13), "uLunaD": Vector3(-60, 48, 40) if torre else Vector3(-60, 60, 60),
		"uLunaC": Vector3(0.62, 0.72, 1.0) if torre else Vector3(0.4, 0.52, 0.86), "uVen": Vector4.ZERO, "uNiebla": Vector4(0.0001, 700.0, 120.0, 0.00016), "uNieC": Vector3(0.085, 0.115, 0.205),
		"uZF": 9000.0, "PISO": SUELO - _corre.y, "TECHO": -900.0, "uRincon": 1.0, "uFaro": Vector3(1.4, 0.77, 0.34), "uVol": Vector4.ZERO, "uFlo": 0.0, "uLim": Vector2(-1e6, 1e6)}

func brillos() -> Array:
	if _puesta != "hall":
		return []
	var l := []
	for o: Vector2 in OJOS:
		if sin(j.tiempo * 0.9 + o.x) > -0.93:
			l.append([Vector2(559, 113) + o, 5.0, Color(0.15, 0.4, 0.22)])
	return l

## Se va: arranca un capítulo.
func cerrar() -> void:
	visible = false
	_rafaga.visible = false
	_fin = Callable()
	_va = ""
	_puesta = ""
