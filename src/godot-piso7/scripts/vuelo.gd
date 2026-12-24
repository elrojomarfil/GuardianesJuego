class_name Vuelo
extends Node3D
## Los dos vuelos del Cap. 2, de costado y vistos de lejos: al norte, con la cordillera al fondo, hasta la cancha de Gambarte; al sur, mirando
## al llano del este, hasta la huella al lado de Tunuyán. En el camino amanece. No hay enemigos: hay que cuidar el motor y no volar bajo.
## Adelante acelera y calienta, atrás frena, arriba trepa y calienta, abajo pica y enfría; ACCIÓN abre las aletas del capó: enfría mucho, pero frena y baja.
## El valle lo exporta herramientas/exportar_vuelo.js; el estadio y la Ciudad los modela herramientas/modelar_estadio.py. Los números están en ajustes.gd (los del juego de siempre).

const SUELO := 200.0 ## la altura del suelo en la pantalla
const REPITE := 1800.0
const CIUDAD := 1742.0 ## cuánto antes de la cancha empieza la Ciudad (X0 en herramientas/modelar_estadio.py)
const CERCA_X := 2800.0 ## desde dónde se cuenta el paisaje: la pista de donde salió
const RUEDAS := 58.0 ## las ruedas, desde la x del vuelo
const URGENTES := ["fuego", "bajo", "humo", "lento", "llego"]
const NOCHE_ALBA_DIA := {
	"ambN": [Vector3(0.2, 0.25, 0.4), Vector3(0.4, 0.34, 0.46), Vector3(0.4, 0.43, 0.5)], "ambS": [Vector3(0.17, 0.22, 0.36), Vector3(0.36, 0.27, 0.36), Vector3(0.4, 0.3, 0.28)],
	"solN": [Vector3(0.45, 0.6, 1), Vector3(0.9, 0.6, 0.6), Vector3(0.82, 0.74, 0.62)], "solS": [Vector3(0.4, 0.5, 0.9), Vector3(1.2, 0.6, 0.42), Vector3(1.7, 1, 0.54)],
	"nieN": [Vector3(0.05, 0.08, 0.13), Vector3(0.22, 0.17, 0.28), Vector3(0.34, 0.4, 0.5)], "nieS": [Vector3(0.03, 0.05, 0.09), Vector3(0.36, 0.19, 0.2), Vector3(0.85, 0.47, 0.26)]}

signal llego

var j: Juego
var materiales: Array[ShaderMaterial] = []
var destino := "N"
var dist := 0.0
var largo := 8600.0
var x := 40.0
var y := 56.0
var v := 65.0
var vy := 0.0
var temp := 30.0
var humo := false
var bajo := 0.0
var fuego := 0.0
var estalla := 0.0
var fin := 0.0
var alba := 0.0
var pista := Vector2.INF ## de dónde a dónde se puede tocar, o INF si todavía no apareció
var avioneta := Avioneta.new()
var manchas := Manchas.new()
var _punto := 0.0 ## desde dónde se reintenta: el último tercio pasado
var _dicho := {}
var _linea: Array = [] ## lo que se está diciendo
var _linea_t := 0.0
var _cola: Array = []
var _t := 0.0
var _palanca := Vector2.ZERO
const NUBES_N := [[0.6, 0.012, 74.0, 360.0, 5.0], [1.2, 0.06, 104.0, 420.0, 14.0], [2.0, 0.1, 56.0, 560.0, 31.0]] ## como en el valle (valle.gd)
const NUBES_S := [[0.6, 0.012, 108.0, 330.0, 7.0], [1.2, 0.03, 82.0, 400.0, 19.0], [2.0, 0.06, 48.0, 480.0, 28.0]]
var _cielo := ShaderMaterial.new()
var _tramos: Array[Dictionary] = []
var _nodo := {}
var _aves := Dibujos.new()
var _bandadas: Array[Dictionary] = []
var _prox_bandada := 4.0
var _termino := false

func armar(juego: Juego) -> void:
	j = juego
	name = "Vuelo"
	var atlas: Texture2D = preload("res://arte/atlas-vuelo.png")
	var m := j.material_de(atlas)
	var g := j.guia_de(atlas)
	materiales.append(m)
	for d: Dictionary in Piso.trae("vuelo").grupos:
		var copias := 4 if d.tipo in ["suelo", "tramo"] else 1
		for i in copias:
			var eje := Node3D.new()
			add_child(eje)
			for par: Array in [[m, 1], [g, 2]]:
				var n := MeshInstance3D.new()
				n.mesh = d.malla
				n.material_override = par[0]
				n.layers = par[1]
				eje.add_child(n)
			if copias > 1:
				_tramos.append({"nodo": eje, "i": i, "x0": float(d.pieza), "tipo": d.tipo})
			else:
				_nodo[d.tipo] = eje
	_armar_ciudad()
	_cielo.shader = preload("res://shaders/cielo_vuelo.gdshader")
	_cielo.set_shader_parameter("uCapas", preload("res://arte/cielo.png"))
	_cielo.set_shader_parameter("uNubes", Tormenta.NUBES)
	_cielo.render_priority = -10
	var q := MeshInstance3D.new()
	var cuadro := QuadMesh.new()
	cuadro.size = Vector2.ONE
	q.mesh = cuadro
	q.material_override = _cielo
	q.custom_aabb = AABB(Vector3(-20000, -3000, -5000), Vector3(60000, 6000, 10000))
	add_child(q)
	materiales.append(_cielo)
	avioneta.escala = 0.5
	avioneta.piso = SUELO
	add_child(avioneta)
	avioneta.armar(j)
	avioneta.con_piloto(true)
	materiales.append_array(avioneta.materiales)
	manchas.afuera = true
	manchas.piso = SUELO
	add_child(manchas)
	materiales.append(manchas.material)
	_aves.preparar("volantes", preload("res://arte/volantes.png"), preload("res://arte/volantes-n.png"))
	_aves.custom_aabb = q.custom_aabb
	(_aves.material_override as ShaderMaterial).set_shader_parameter("uTinta", Vector4(0.012, 0.012, 0.02, 0.96))
	add_child(_aves)
	materiales.append(_aves.material_override)
	visible = false

## El estadio Feliciano Gambarte con el club y la Ciudad alrededor. Va por pedazos, para dibujar solo los que se ven.
func _armar_ciudad() -> void:
	var atlas: Texture2D = preload("res://arte/atlas-gambarte.png")
	var m := j.material_de(atlas)
	m.set_shader_parameter("uLuz", preload("res://arte/luz-gambarte.png"))
	var g := j.guia_de(atlas)
	materiales.append(m)
	var eje := Node3D.new()
	add_child(eje)
	for d: Dictionary in Piso.trae("gambarte").grupos:
		for par: Array in [[m, 1], [g, 2]]:
			var n := MeshInstance3D.new()
			n.mesh = d.malla
			n.material_override = par[0]
			n.layers = par[1]
			eje.add_child(n)
	_nodo.ciudad = eje

## Sale para el norte o para el sur, desde el principio o desde el último tercio pasado.
func empezar(a: String, desde := 0.0) -> void:
	destino = a
	largo = j.ajustes.vuelo_largo_n if a == "N" else j.ajustes.vuelo_largo_s
	dist = desde
	_punto = desde
	x = 40.0
	y = 56.0
	v = j.ajustes.vuelo_vel.x + 20.0
	vy = 0.0
	temp = 30.0
	humo = false
	bajo = 0.0
	fuego = 0.0
	estalla = 0.0
	fin = 0.0
	pista = Vector2.INF
	_termino = false
	_dicho = {}
	_linea = []
	_cola = []
	_t = 0.0
	_bandadas.clear()
	_prox_bandada = 4.0
	manchas.limpiar_sangre()
	avioneta.visible = true
	avioneta.vueltas = 60.0
	visible = true
	if desde == 0.0:
		decir("salida")

## Lo que piensa mientras vuela: se lee arriba sin frenar nada. Lo urgente corta lo que esté; lo demás espera su turno.
func decir(k: String) -> void:
	if _dicho.has(k):
		return
	_dicho[k] = true
	var l: Array = Datos.textos.get("vuelo_%s%s" % [k, destino], Datos.textos.get("vuelo_" + k, []))
	if l.is_empty():
		return
	if _linea.is_empty() or k in URGENTES:
		_linea = l.duplicate()
		_linea_t = 0.0
	else:
		_cola.append(l)

func _pasa_lineas(dt: float) -> void:
	if _linea.is_empty():
		return
	_linea_t += dt
	if _linea_t > 3.2:
		_linea_t = 0.0
		_linea.pop_front()
		if _linea.is_empty() and not _cola.is_empty():
			_linea = (_cola.pop_front() as Array).duplicate()

## Dónde está el estadio, en distancia volada.
func _estadio() -> float:
	return largo * 0.97

## El aire de cada tramo, fijo para que se pueda aprender: -1 una bajada fría de la cordillera, 1 una térmica que levanta pero calienta.
func aire(d: float) -> int:
	var z := floorf(d / 520.0)
	var h := sin(z * 12.9898) * 43758.5453
	var r := h - floorf(h)
	var u := fmod(d, 520.0) / 520.0
	if z < 2.0 or u < 0.25 or u > 0.75 or (pista != Vector2.INF and d > pista.x - 500.0):
		return 0
	return -1 if r < 0.42 else 1 if r > 0.72 else 0

func paso(dt: float, e: Dictionary) -> void:
	_t += dt
	_pasa_lineas(dt)
	alba = clampf(dist / largo, 0.0, 1.0)
	var c := j.ajustes
	var fuerza := 0.2
	if fin > 0.0:
		fin += dt
		v = maxf(0.0, v - 30.0 * dt)
		dist += v * dt
		vy = 0.0
		fuerza = 0.15
		if v > 5.0 and randf() < 0.5:
			_tierra(1)
		if fin > 4.5 and not _termino:
			_termino = true
			llego.emit()
	elif fuego > 0.0:
		_se_cae(dt)
		fuerza = 0.05 if estalla > 0.0 else 0.2
	else:
		fuerza = _vuela(dt, e)
	if fuego == 0.0 or estalla == 0.0:
		avioneta.vueltas = lerpf(14.0, 62.0, clampf(fuerza, 0.0, 1.0)) if fin == 0.0 or fin < 2.5 else maxf(0.0, avioneta.vueltas - 12.0 * dt)
	if estalla == 0.0 and not (fin > 3.4):
		j.sonido.sigue("avioneta-vuela", j.sonido.centro, (0.72 if fin == 0.0 else 0.5 * maxf(0.0, 1.0 - fin / 3.4)), 0.62 + 0.5 * fuerza)
	_acomoda(dt, bool(e.accion) and fin == 0.0 and fuego == 0.0)
	_mueve_bandadas(dt)
	manchas.paso(dt)
	_hud()
	if c.vuelo_bajo < y and fin == 0.0 and fuego == 0.0 and bajo > 0.3:
		j.sacudir(0.03)

## Vuela y devuelve cuánto exige el motor, de 0 a 1.
func _vuela(dt: float, e: Dictionary) -> float:
	var c := j.ajustes
	var p: Vector2 = e.palanca
	var aletas: bool = e.accion
	_palanca = p
	var ix := signf(p.x) if absf(p.x) > 0.3 else 0.0
	var iy := signf(p.y) if absf(p.y) > 0.3 else 0.0
	_punto = maxf(_punto, floorf(alba * 3.0) / 3.0 * largo)
	if temp >= 99.5 and not humo:
		humo = true
		decir("humo")
		j.sonido.toca("puerta-cerrada")
	if humo and temp < c.vuelo_humo_hasta:
		humo = false
	var quiere := c.vuelo_vel.y if ix > 0.0 else c.vuelo_vel.x if ix < 0.0 else (c.vuelo_vel.x + c.vuelo_vel.y) / 2.0
	v += (quiere - (18.0 if aletas else 0.0) - v) * dt * 0.9
	var xs := (v - c.vuelo_vel.x) / (c.vuelo_vel.y - c.vuelo_vel.x)
	x += (20.0 + xs * (j.ancho - 150.0) - x) * dt * 1.5
	var zona := aire(dist + x + RUEDAS)
	var baja := c.vuelo_cae - xs * c.vuelo_sustenta + (c.vuelo_cae_aletas if aletas else 0.0) + (c.vuelo_cae_humo if humo else 0.0) + (c.vuelo_bajada if zona < 0 else -c.vuelo_termica if zona > 0 else 0.0)
	if iy < 0.0:
		baja -= c.vuelo_trepa * (0.55 if humo else 1.0)
	elif iy > 0.0:
		baja += c.vuelo_pica
	vy += (baja - vy) * dt * 2.2
	y += vy * dt
	if y < c.vuelo_techo:
		y = c.vuelo_techo
		vy = maxf(0.0, vy)
	if zona != 0:
		decir("bajada" if zona < 0 else "termica")
		_corriente(zona)
	var ruedas := dist + x + RUEDAS
	var bajando := pista != Vector2.INF and ruedas > pista.x - 260.0 and ruedas < pista.y + 20.0
	bajo = bajo + dt if y > c.vuelo_bajo and not bajando else 0.0
	if bajo > 0.3:
		decir("bajo")
	var calor := xs * c.vuelo_calor_vel + (c.vuelo_calor_trepa if iy < 0.0 else 0.0) + (c.vuelo_calor_termica if zona > 0 else 0.0) + (c.vuelo_calor_bajo if bajo > 0.0 else 0.0)
	var frio := c.vuelo_frio + (c.vuelo_frio_pica if iy > 0.0 else 0.0) + (c.vuelo_frio_aletas if aletas else 0.0)
	temp = clampf(temp + (calor - frio) * dt, 20.0, 100.0)
	if temp > 80.0:
		decir("calor")
	if temp >= 100.0 and bajo > 0.0:
		_se_prende()
		y = minf(y, c.vuelo_bajo - 10.0)
		return 0.3
	dist += v * dt
	if alba > (0.42 if destino == "N" else 0.62): # al este se dice cuando el sol asoma de verdad
		decir("medio")
	if alba > 0.84:
		decir("cerca")
	if pista == Vector2.INF and (dist > _estadio() - j.ancho - 60.0 if destino == "N" else alba > 0.94):
		var a := _estadio() + 200.0 if destino == "N" else dist + j.ancho + 60.0
		pista = Vector2(a, a + c.vuelo_huella)
		decir("aterriza")
	if y >= c.vuelo_suelo:
		_toca(ruedas)
	if pista != Vector2.INF and ruedas > pista.y + 40.0 and fin == 0.0 and fuego == 0.0:
		dist -= 900.0 if destino == "N" else 700.0
		pista = Vector2.INF
		_dicho.erase("aterriza")
		_dicho.erase("otraVuelta")
		decir("otraVuelta")
	if temp > 75.0 and randf() < (temp - 70.0) / (12.0 if humo else 40.0) * dt * 60.0:
		_humo(1.6 if humo else 0.9, Color(0.2, 0.2, 0.21) if humo else Color(0.55, 0.55, 0.58), 4.0 if humo else 2.0)
	return 0.3 + 0.15 * sin(_t * 9.0) if humo else 0.45 + 0.45 * xs + (0.1 if iy < 0.0 else 0.0)

func _toca(ruedas: float) -> void:
	var c := j.ajustes
	var adentro := pista != Vector2.INF and ruedas > pista.x and ruedas < pista.y
	if adentro and vy < c.vuelo_toque and v < c.vuelo_vel_aterriza:
		y = c.vuelo_suelo
		vy = 0.0
		fin = 0.01
		decir("llego")
		j.sonido.toca("pisa")
		_tierra(14)
	elif adentro: # rebota: venía muy rápido
		y = c.vuelo_suelo - 4.0
		vy = -50.0
		j.sacudir(0.3)
		j.sonido.toca("golpe")
		_tierra(8)
		_dicho.erase("lento")
		decir("lento")
	else:
		_se_prende()

func _se_prende() -> void:
	fuego = 0.01
	estalla = 0.0
	decir("fuego")
	j.sonido.toca("golpe")
	j.sacudir(0.6)

## Se viene abajo en llamas, revienta contra el suelo y vuelve a intentar desde el último tercio.
func _se_cae(dt: float) -> void:
	var c := j.ajustes
	fuego += dt
	if estalla > 0.0:
		estalla += dt
		v = 0.0
		if randf() < 0.6:
			_llama(Vector3(dist + x + randf_range(30, 74), SUELO - 4.0, randf_range(-8, 8)), Vector3(randf_range(-8, 8), randf_range(-60, -20), 0), randf_range(3, 6))
		if randf() < 0.4:
			manchas.suelta(Vector3(dist + x + randf_range(30, 70), SUELO - 16.0, 4), Vector3(randf_range(-14, 4), -34, 0), randf_range(5, 9), Color(0.13, 0.12, 0.12), 1.8, -0.05)
		if estalla > 3.0:
			empezar(destino, _punto)
		return
	vy = vy + (18.0 + sin(fuego * 9.0) * 30.0 - vy) * dt * 3.0 if fuego < 1.5 else minf(160.0, vy + 120.0 * dt)
	y += vy * dt
	dist += v * dt
	v = maxf(30.0, v - 10.0 * dt)
	var m := avioneta.punto(Avioneta.CAPO)
	for i in 3:
		_llama(m + Vector3(randf_range(-8, 6), randf_range(-4, 4), randf_range(-4, 4)), Vector3(-v * 0.4 - randf() * 30.0 + v, randf_range(-50, -20) + vy, 0), randf_range(2, 5))
	manchas.suelta(m, Vector3(v * 0.5 + randf_range(-14, 10), randf_range(-26, -4), randf_range(-8, 8)), randf_range(4, 8), Color(0.15, 0.14, 0.14), randf_range(0.8, 1.6), randf_range(-0.12, 0.0))
	if y >= c.vuelo_suelo:
		y = c.vuelo_suelo
		estalla = 0.01
		avioneta.visible = false
		j.sacudir(1.2)
		j.sonido.toca("revienta", 1.4)
		var p := Vector3(dist + x + 50.0, SUELO - 8.0, 0)
		for i in 90:
			var a := randf() * PI
			var s := randf_range(40, 190)
			var q := Vector3(cos(a) * s, -sin(a) * s, randf_range(-40, 40))
			if i % 3:
				_llama(p, q, randf_range(2, 7))
			else:
				manchas.suelta(p, q, randf_range(2, 4), Color(0.72, 0.56, 0.14) if i % 2 else Color(0.18, 0.16, 0.15), randf_range(0.9, 1.6), 0.8)

func _llama(p: Vector3, q: Vector3, s: float) -> void:
	manchas.suelta(p, q, s, [Color(1.0, 0.62, 0.16), Color(1.0, 0.36, 0.08), Color(1.0, 0.86, 0.42)].pick_random(), randf_range(0.4, 0.9), -0.1, 1.6)

func _humo(vida: float, k: Color, s: float) -> void:
	manchas.suelta(avioneta.punto(Avioneta.CAPO + Vector3(-14, 8, 0)), Vector3(v * 0.35 - 30.0, -10, 0), s * randf_range(0.7, 1.3), k, vida, -0.03)

func _tierra(n: int) -> void:
	for i in n:
		manchas.suelta(Vector3(dist + x + 56.0 + randf_range(-4, 4), SUELO - 1.0, randf_range(-8, 8)), Vector3(v - randf_range(20, 60), -randf() * 30.0, 0), randf_range(1.5, 3.5), Color(0.34, 0.46, 0.26) if destino == "N" else Color(0.62, 0.48, 0.32), 0.8, 0.05)

## El viento que se ve: hilos que bajan de la cordillera o suben del campo.
func _corriente(zona: int) -> void:
	if randf() < 0.35:
		manchas.suelta(Vector3(dist + j.ancho * randf_range(0.3, 1.2), 30.0 + randf() * 130.0, randf_range(-10, 30)), Vector3(0, -zona * 34.0, 0), 1.0, Color(0.62, 0.76, 0.95) if zona < 0 else Color(1.0, 0.8, 0.55), 1.6, 0.0, 0.25)

# ---------- cómo se ve ----------

func _acomoda(dt: float, aletas: bool) -> void:
	var a := avioneta
	var suelo := fin > 0.0
	var sube := Avioneta.PARADA if suelo and v < 25.0 else clampf(-vy * 0.006, -0.34, 0.26)
	if fuego > 0.0:
		sube = clampf(-vy * 0.006, -0.8, 0.2)
	a.cabeceo = lerpf(a.cabeceo, sube, minf(1.0, dt * (1.6 if suelo else 4.0)))
	a.alabeo = lerpf(a.alabeo, 0.0 if suelo else sin(_t * 1.1) * 0.05 + (sin(fuego * 7.0) * 0.5 if fuego > 0.0 else 0.0) + _palanca.x * 0.05, minf(1.0, dt * 3.0))
	a.rumbo = sin(_t * 0.6) * 0.03 if not suelo else 0.0
	a.aletas = move_toward(a.aletas, 1.0 if aletas else 0.0, dt * 4.0)
	a.calor = smoothstep(70.0, 100.0, temp) * (0.8 + 0.2 * sin(_t * 9.0)) if fuego == 0.0 else 1.0
	a.luna = _sol()
	a.poner(dist + x + RUEDAS, y + SUELO - j.ajustes.vuelo_suelo + (sin(_t * 1.7) * 1.2 if not suelo else 0.0), 0.0)
	a.paso(dt)
	var vuelta := floorf((dist - REPITE) / REPITE)
	var est := _estadio()
	var libre := Vector2(est - CIUDAD, INF) if destino == "N" else Vector2(pista.x - 30.0, pista.y + 60.0) if pista != Vector2.INF else Vector2.INF
	var pueblo := largo * 0.94 + j.ancho + j.ajustes.vuelo_huella + 100.0
	for t in _tramos:
		var x0: float = (vuelta + t.i) * REPITE
		t.nodo.position.x = x0
		var desde: float = x0 + t.x0
		t.nodo.visible = not (libre != Vector2.INF and desde + 300.0 > libre.x and desde < libre.y and (t.tipo != "suelo" or destino == "N")) and not (t.tipo != "suelo" and destino == "S" and desde + 300.0 > pueblo - 80.0 and desde < pueblo + 580.0)
	(_nodo.ciudad as Node3D).visible = destino == "N"
	(_nodo.ciudad as Node3D).position.x = est
	(_nodo.huella as Node3D).visible = destino == "S" and pista != Vector2.INF
	(_nodo.huella as Node3D).position.x = pista.x if pista != Vector2.INF else 0.0
	(_nodo.pueblo as Node3D).visible = destino == "S"
	(_nodo.pueblo as Node3D).position.x = pueblo

## A qué altura va la vista: al entrar a la Ciudad sube de a poco, para que detrás de la platea se vean las casas y el centro.
func ojo_y() -> float:
	if destino == "S":
		return 130.0
	return 148.0 - 90.0 * smoothstep(0.0, 1.0, 1.0 - (_estadio() - dist) / 2700.0)

func _sol() -> Vector3:
	return Vector3(34, 58, -62).lerp(Vector3(46, 44, 40), alba) if destino == "N" else Vector3(-8, 34, -80)

func _de_la_hora(k: String) -> Vector3:
	var l: Array = NOCHE_ALBA_DIA[k + destino]
	var u := clampf(alba, 0.0, 0.9999) * 2.0
	return (l[int(u)] as Vector3).lerp(l[int(u) + 1], fmod(u, 1.0))

func luz() -> Dictionary:
	var norte := destino == "N"
	var hor := ojo_y() + (SUELO - ojo_y()) * 400.0 / 2800.0
	var u := float(floorf(hor) + 1.0)
	var astro := Vector4(floorf(j.ancho * 0.3 - dist * 0.012), 32.0, j.ajustes.rayos_luna * maxf(0.0, 1.0 - alba * 2.0), 270.0)
	if not norte:
		astro = Vector4(floorf(j.ancho * 0.62), floorf(u + 13.0 - 52.0 * smoothstep(0.45, 1.0, alba)), j.ajustes.rayos_sol * smoothstep(0.42, 0.72, alba), 330.0)
	return {"uAstro": astro, "uAstroC": Vector3(0.42, 0.56, 0.9) if norte else Vector3(1.0, 0.5, 0.22).lerp(Vector3(1.0, 0.72, 0.4), alba), "uBan": Tormenta.bancos(j.tiempo, dist, NUBES_N if norte else NUBES_S),
		"uExt": 1.0, "uAmb": _de_la_hora("amb"), "uCie": Vector3(0.06, 0.08, 0.14) if norte else Vector3(0.1, 0.07, 0.08), "uLunaD": _sol(), "uLunaC": _de_la_hora("sol"), "uVen": Vector4.ZERO, "uLamp": Vector4.ZERO,
		"uNiebla": Vector4(0.0011 if norte else 0.0014, 120.0, 90.0, 0.0003), "uNieC": _de_la_hora("nie"), "uZF": 2300.0, "PISO": SUELO, "TECHO": -400.0, "uRincon": 1.0, "uAlba": alba, "uSur": 0.0 if norte else 1.0, "uDist": dist, "uHor": u, "uFaro": Vector3.ZERO, "uVol": Vector4.ZERO, "uFlo": 0.0}

func luces(pone: Callable) -> void:
	if estalla > 0.0:
		pone.call(Vector3(dist + x + 50.0, SUELO - 20.0, -10), 260.0, Vector3(5, 2.4, 0.8) * (0.8 + 0.2 * sin(_t * 21.0)) * maxf(0.4, 1.5 - estalla * 0.4), 0.0)
	elif fuego > 0.0:
		var m := avioneta.punto(Avioneta.CAPO)
		pone.call(Vector3(m.x, m.y, -10), 130.0, Vector3(3, 1.2, 0.4) * (0.8 + 0.2 * sin(_t * 25.0)), 0.0)

func brillos() -> Array:
	var l := []
	if fuego > 0.0 and estalla == 0.0:
		var m := avioneta.punto(Avioneta.CAPO)
		l.append([Vector2(m.x, m.y), 26.0, Color(0.5, 0.22, 0.06)])
	elif estalla > 0.0:
		l.append([Vector2(dist + x + 50.0, SUELO - 16.0), 90.0 * minf(1.0, 0.4 + 0.3 / estalla), Color(0.8, 0.36, 0.1) * clampf(1.4 - estalla * 0.4, 0.2, 1.0)])
	if bajo > 0.0 and fmod(_t, 0.24) < 0.12 and fuego == 0.0: # avisa en rojo que va muy bajo
		var p := avioneta.punto(Vector3(-20, 26, 0))
		l.append([Vector2(p.x, p.y), 46.0, Color(0.55, 0.06, 0.04)])
	return l

func _hud() -> void:
	var s := ""
	if fuego > 0.0 or fin > 0.0:
		s = ""
	elif bajo > 0.3:
		s = "¡MUY BAJO!"
	elif humo:
		s = "MOTOR RECALENTADO: ENFRIALO"
	elif pista != Vector2.INF:
		s = "LENTO Y DESPACIO EN LA CANCHA" if destino == "N" else "LENTO Y DESPACIO SOBRE LA HUELLA"
	elif _t < 7.0 and dist < 600.0:
		s = "palanca: volar · ACCIÓN: aletas (enfría)" if j.hud.tactil else "flechas: volar · Z: aletas del capó (enfría)"
	j.hud.vuelo = {"va": alba, "destino": "GAMBARTE" if destino == "N" else "TUNUYÁN", "motor": temp / 100.0, "humo": humo, "alto": clampf((j.ajustes.vuelo_suelo - y) / (j.ajustes.vuelo_suelo - j.ajustes.vuelo_techo), 0.0, 1.0),
		"raya": (j.ajustes.vuelo_suelo - j.ajustes.vuelo_bajo) / (j.ajustes.vuelo_suelo - j.ajustes.vuelo_techo), "bajo": bajo > 0.0, "aviso": s, "mal": bajo > 0.3 or humo, "piensa": _linea[0] if not _linea.is_empty() else "", "seve": minf(1.0, minf(_linea_t * 5.0, (3.2 - _linea_t) * 5.0)), "manda": fin == 0.0 and fuego == 0.0}

# ---------- las torcazas ----------

## Cada tanto cruza una bandada: se juntan, se alinean, no se chocan y, si la avioneta pasa cerca, se abren aleteando más rápido.
func _mueve_bandadas(dt: float) -> void:
	_prox_bandada -= dt
	if _prox_bandada <= 0.0 and _bandadas.size() < 3 and pista == Vector2.INF:
		_prox_bandada = randf_range(9, 21)
		var f := 1.12 if randf() < 0.25 else randf_range(0.55, 0.95)
		var dir := -1.0 if randf() < 0.6 else 1.0
		var sp := randf_range(34, 52)
		var lado := signf(dir * sp - v * f)
		var y0 := randf_range(36, 126)
		var l := []
		for i in randi_range(7, 18):
			l.append({"p": Vector2((j.ancho + 30.0 if lado < 0.0 else -30.0) + randf_range(-30, 30) - lado * i * 9.0, y0 + randf_range(-20, 20)), "v": Vector2(dir * sp, 0), "a": randf(), "r": randf_range(3, 3.8), "planea": 0.0})
		_bandadas.append({"f": f, "dir": dir, "sp": sp, "t": 0.0, "onda": randf() * 6.0, "l": l})
	var yo := avioneta.punto(Vector3(0, 28, 0)) - Vector3(dist, 0, 0)
	_aves.empezar()
	for b in _bandadas.duplicate():
		b.t += dt
		var centro := Vector2.ZERO
		var medio := Vector2.ZERO
		for q: Dictionary in b.l:
			centro += q.p / b.l.size()
			medio += q.v / b.l.size()
		var separa := 11.0 if b.f < 0.85 else 22.0
		var afuera := true
		var t := "_l" if b.f < 0.85 else ""
		for q: Dictionary in b.l:
			var p: Vector2 = q.p
			var ac: Vector2 = (centro - p) * 0.22 + (medio - q.v) * 0.9 + (Vector2(b.dir * b.sp, sin(sin(b.t * 0.7 + b.onda) * 0.35) * b.sp) - q.v) * 0.5
			for o: Dictionary in b.l:
				var d: Vector2 = p - o.p
				var n := d.length()
				if n > 0.1 and n < separa:
					ac += d / n * (separa - n) * 9.0
			var huye := p - Vector2(yo.x, yo.y)
			if b.f > 0.9 and huye.length() < 60.0:
				ac += huye.normalized() * 900.0 / maxf(10.0, huye.length())
				q.r = 5.5
			q.v = (q.v + ac * dt).limit_length(b.sp * 1.8)
			q.p = p + (q.v - Vector2(v * b.f, 0)) * dt
			if q.planea > 0.0:
				q.planea -= dt
			else:
				q.a += q.r * dt
				if q.a >= 1.0:
					q.a -= 1.0
					if randf() < 0.12 and q.v.y > -5.0:
						q.planea = randf_range(0.3, 0.8)
			q.r += (3.2 + (1.4 if q.v.y < -6.0 else 0.0) - q.r) * dt
			afuera = afuera and (q.p.x < -60.0 or q.p.x > j.ancho + 60.0)
			if q.p.x > -30.0 and q.p.x < j.ancho + 30.0:
				_aves.pone(("torcaza%s_planea" % t) if q.planea > 0.0 else "torcaza%s_%d" % [t, int(q.a * 8.0) % 8], dist + q.p.x - 11.0, q.p.y - 11.0, 0.0 if b.f > 1.0 else 60.0, q.v.x < 0.0)
		if afuera and b.t > 2.0:
			_bandadas.erase(b)
	_aves.listo()
