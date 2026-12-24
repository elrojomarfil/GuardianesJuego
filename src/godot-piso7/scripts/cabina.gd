class_name Cabina
extends RefCounted
## La cabina de la avioneta en primera persona. Dos momentos: "arranque" (recién subido, mirando a lo largo del valle: hay que poner el
## motor en marcha) y "pista" (después de la curva, de frente a la cordillera: hay que poner la trompa derecha sobre la huella).
## Por el parabrisas se ve el valle de verdad, corrido hasta quedar debajo del que maneja. El mueble está en pieza.gd; los dibujos vivos, en hud.gd.

const LEJOS := 4.0 ## el valle se agranda esto alrededor de la vista: se ve igual, pero queda todo detrás de la cabina
const OJOS := 58.0 ## a qué altura del suelo va la vista
const TABLERO := -172.0 ## a qué profundidad está
const COSAS := [["ckPista", "Pista"], ["ckGps", "GPS"], ["ckNafta", "Nafta"], ["ckLlave", "Llave y magnetos"], ["ckArranque", "Arranque"], ["ckCebador", "Cebador"], ["ckAcel", "Acelerador"], ["ckMapa", "Mapa"]]
const PISTA := [-51.0, 47.0, 51.0, 98.0, -60.0, -60.0] ## el pedazo de parabrisas por donde se la mira

var j: Juego
var fase := "arranque"
var llave := false
var cebado := false
var acel := false
var motor := false
var intentos := 0
var manivela := 0.0
var alineando := false
var corrida := 0.0 ## cuánto se fue la trompa de la huella
var derecha := 0.0 ## segundos que lleva bien puesta
var _t := 0.0
var _pala := MeshInstance3D.new()
var _disco := MeshInstance3D.new()

func _init(juego: Juego) -> void:
	j = juego

## La hélice, adelante del capó. eje: el nodo de la cabina.
func armar(eje: Node3D) -> Array[ShaderMaterial]:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/mancha.gdshader")
	m.set_shader_parameter("uTinte", Color8(58, 60, 68))
	m.set_shader_parameter("uSuelto", 1.0)
	var b := BoxMesh.new()
	b.size = Vector3(7, 104, 2)
	_pala.mesh = b
	_pala.material_override = m
	var d := ShaderMaterial.new()
	d.shader = preload("res://shaders/helice.gdshader")
	var q := QuadMesh.new()
	q.size = Vector2(112, 112)
	_disco.mesh = q
	_disco.material_override = d
	for n: MeshInstance3D in [_pala, _disco]:
		n.position = Datos.p3(0, 142, 78)
		eje.add_child(n)
	return [m, d]

func reiniciar() -> void:
	llave = false
	cebado = false
	acel = false
	motor = false
	intentos = 0
	manivela = 0.0
	alineando = false
	derecha = 0.0

func entrar() -> void:
	fase = "pista" if j.planta is Valle and (j.planta as Valle).pista.fase == "pista" else "arranque"
	_t = 0.0
	if fase == "pista":
		llave = true
		cebado = true
		acel = true
		motor = true
		alineando = true
		derecha = 0.0
		corrida = randf_range(26.0, 40.0) * (-1.0 if randf() < 0.5 else 1.0)
		j.hud.decir("ckAlinear")
	else:
		reiniciar()

func se_ve(g: String) -> bool:
	match g:
		"llaveSi": return llave
		"llaveNo": return not llave
		"cebadorSi": return not cebado
		"cebadorNo": return cebado
		"acelSi": return acel
		"acelNo": return not acel
		"mapaCabina": return j.partida.mapa
	return true

## Devuelve si se quedó con el cuadro: mientras se acomoda no se toca nada más.
func paso(dt: float, e: Dictionary) -> bool:
	_t += dt
	manivela = maxf(0.0, manivela - dt)
	var gira := 40.0 if motor else 9.0 if manivela > 0.0 else 0.0
	_pala.rotation.z -= gira * dt
	_pala.visible = not motor
	_disco.visible = motor
	(_disco.material_override as ShaderMaterial).set_shader_parameter("uGira", 1.0)
	if motor:
		j.sonido.sigue("avioneta-vuela", j.sonido.centro, 0.75, 0.74 if fase == "pista" else 0.68)
	if not alineando or j.hud.hablando():
		return alineando
	var va: float = (e.palanca as Vector2).x
	var toque: Vector2 = e.toque
	if toque.x >= 0.0:
		corrida -= (-7.0 if toque.x < j.ancho / 2.0 else 7.0)
	corrida += (sin(j.tiempo * 0.9) * 7.0 + (signf(corrida) if corrida else 1.0) * 3.0) * dt - (signf(va) if absf(va) > 0.35 else 0.0) * 34.0 * dt
	corrida = clampf(corrida, -60.0, 60.0)
	derecha = derecha + dt if absf(corrida) < 4.0 else 0.0
	if derecha > 1.0:
		alineando = false
		j.hud.decir("ckAlineado", func() -> void: _afuera((j.planta as Valle).pista.alineada))
	return true

func _afuera(sigue: Callable) -> void:
	j._negro_meta = 1.0
	j.luego(0.4, func() -> void:
		j.pieza.cual = ""
		j.hud.soltar()
		j._negro_meta = 0.0
		sigue.call())

func acciones(c: String) -> Array:
	var h := j.hud
	match c:
		"ckLlave": return [["Apagar" if llave else "Prender", _toca_llave]]
		"ckArranque": return [["Arrancar", _arranca]]
		"ckCebador": return [["Bombear", _ceba]]
		"ckAcel": return [["Un poquito", func() -> void: acel = true; j.sonido.toca("clic"); h.decir("ckAcel")], ["Examinar", h.decir.bind("ckCuadrante")]]
		"ckGps": return [["Prender", func() -> void: h.decir("ckGps" if llave else "ckGpsApagado")]]
		"ckNafta": return [["Mirar", h.decir.bind("ckNafta")]]
		"ckPista": return [["Mirar", h.decir.bind("ckPista")]]
		"ckMapa": return [["Mirar", func() -> void: h.mapa = true; j.sonido.toca("papel")]]
	return []

func _ceba() -> void:
	if cebado:
		j.hud.decir("ckCebarYa")
		return
	cebado = true
	j.sonido.toca("clic")
	j.hud.decir("ckCebar")

func _toca_llave() -> void:
	if motor:
		j.hud.decir("ckNoApagar")
		return
	llave = not llave
	j.sonido.toca("clic")
	j.hud.decir("ckMaster" if llave else "ckMasterOff")

## Sin cebar, la primera vez tose y se apaga; la segunda arranca de pura suerte.
func _arranca() -> void:
	if motor or manivela > 0.0:
		j.hud.decir("ckYaAnda")
		return
	if not llave:
		j.sonido.toca("clic")
		j.hud.decir("ckSinLlave")
		return
	intentos += 1
	manivela = 1.1
	j.sonido.toca("manivela")
	if not cebado and intentos < 2:
		j.sonido.toca("avioneta-tose")
		j.luego(0.9, func() -> void:
			if j.pieza.cual == "cabina":
				j.hud.decir("ckTose"))
		return
	j.sonido.toca("avioneta-arranca")
	j.luego(0.9, func() -> void:
		if j.pieza.cual != "cabina":
			return
		motor = true
		j.sacudir(0.2)
		j.hud.decir("ckArrancaBien" if cebado and acel else "ckArrancaSuerte", func() -> void: _afuera((j.planta as Valle).pista.arranco)))

# ---------- lo que se ve por el parabrisas ----------

## Corre el valle para que quede debajo de la vista, y le pone su propia luz.
func mostrar_afuera() -> void:
	var v := j.planta as Valle
	v.visible = true
	for e in v.enemigos:
		e.visible = false
	v.pista.avioneta.visible = false
	var tiembla := sin(j.tiempo * 31.0) * 0.5 if motor else 0.0
	var ojo := Datos.p3(Pieza.LUGAR.cabina, 84.0, -400.0)
	var b := Basis.IDENTITY if fase == "pista" else Basis(Vector3.UP, PI / 2.0)
	var yo := Datos.p3(Aerodromo.CODO - corrida * 0.5, Datos.PISO - OJOS - tiembla, Aerodromo.PARADA.y + Aerodromo.RADIO) if fase == "pista" else Datos.p3(Aerodromo.PARADA.x + 20.0, Datos.PISO - OJOS - tiembla, Aerodromo.PARADA.y)
	b = b.scaled(Vector3.ONE * LEJOS)
	v.transform = Transform3D(b, ojo - b * yo)
	var n := v.luz()
	n.merge({"PISO": 84.0 + (OJOS + tiembla) * LEJOS, "uNiebla": Vector4(0.0019 / LEJOS, -400.0 + 460.0 * LEJOS, 46.0 * LEJOS, 0.0), "uCie": Vector3(0.05, 0.09, 0.14), "uLunaD": v.LUNA})
	n.uPortal = 1.0 if fase == "pista" else 0.0
	n.uSierra = n.uPortal
	var cero := PackedVector4Array()
	cero.resize(8)
	cero.fill(Vector4.ZERO)
	n.uLp = cero
	j.olvida(v)
	for m in v.materiales:
		for k: String in n:
			m.set_shader_parameter(k, n[k])
	v._cielo.set_shader_parameter("uPortalP", Vector2(floorf(j.ancho / 2.0 - 72.0 + corrida * 0.02), 44.0))
	v._cielo.set_shader_parameter("uCamX", 1500.0)

func dejar_de_mostrar() -> void:
	if j.planta is Valle and j.planta.transform != Transform3D.IDENTITY:
		j.olvida(j.planta)
		j.planta.transform = Transform3D.IDENTITY
		for m in j.planta.materiales:
			m.set_shader_parameter("uNiebla", null)
			m.set_shader_parameter("uSierra", 1.0)
		(j.planta as Valle).pista.avioneta.visible = true

func luces() -> Array:
	var l := [[Vector3(-60, 60, -330), 330.0, Vector3(0.3, 0.36, 0.62)], [Vector3(-120, 40, 0), 300.0, Vector3(0.5, 0.62, 1.0)]]
	if llave: # las lucecitas del tablero
		l.append([Vector3(0, 122, -205), 95.0, Vector3(0.95, 0.5, 0.28)])
	if fase == "pista":
		l.append([Vector3(-90, 60, 60), 260.0, Vector3(0.1, 0.62, 0.3) * (0.85 + 0.15 * sin(j.tiempo * 1.6))])
	return l

## Un punto del tablero, en píxeles desde el medio de la pantalla, llevado a donde se lo ve.
func en_el_tablero(x: float, y: float) -> Vector2:
	var k := (400.0 + TABLERO) / 400.0
	return j.pieza.proyecta(Vector3(x * k, 84.0 + (y - 84.0) * k, TABLERO), j.ancho)
