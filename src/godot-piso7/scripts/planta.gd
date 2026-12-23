class_name Planta
extends Node3D
## Un piso del edificio: su malla, sus cosas sueltas, su sangre, sus enemigos y lo que pasa ahí. Todos tienen la misma forma: el
## departamento B y el pasillo son una sola parte ("piso") y el departamento A es otra (la zona "7A" o "6A").
## Cada piso es una clase que hereda de esta (planta7.gd, planta6.gd). El juego (juego.gd) usa el que está puesto y no sabe cuál es.

const PASILLO := Vector2(0, 940) ## de dónde a dónde va la cámara
const DEPTO_A := Vector2(980, 1580)
const W0 := 1000.0 ## las paredes del departamento A
const W1 := 1560.0
const ESCALERA := 890.0

var j: Juego
var numero := 0
var objetos := Objetos.new()
var manchas := Manchas.new()
var enemigos: Array[Enemigo] = []
var materiales: Array[ShaderMaterial] = []
var _grupos: Array[Dictionary] = []

func armar(juego: Juego) -> void:
	j = juego
	name = "Piso%d" % numero
	var piso: Piso = load("res://datos/piso%d.res" % numero)
	var atlas: Texture2D = load("res://arte/atlas-piso%d.png" % numero)
	var m := j.material_de(atlas)
	m.set_shader_parameter("uLuz", load("res://arte/luz-piso%d.png" % numero))
	materiales.append(m)
	var g := j.guia_de(atlas)
	objetos.sonido = j.sonido
	objetos.mallas = piso.sueltos
	objetos.sueltos = sueltos()
	var casa := Node3D.new()
	casa.name = "Habitaciones"
	for n: Node3D in [casa, manchas, objetos]:
		add_child(n)
	for d: Dictionary in piso.grupos:
		d = d.duplicate()
		var eje := Node3D.new()
		eje.name = (d.tipo as String).capitalize().replace(" ", "")
		eje.position = d.pivote
		casa.add_child(eje, true)
		for par: Array in [[m, 1], [g, 2]]:
			var n := MeshInstance3D.new()
			n.mesh = d.malla
			n.material_override = par[0]
			n.layers = par[1]
			eje.add_child(n)
		d.nodo = eje
		d.a = 0.0
		if d.tipo == "lampara":
			objetos.lampara(eje, d.pivote)
		_grupos.append(d)
	materiales.append(manchas.material)
	materiales.append_array(objetos.materiales)
	_puebla()

## Suma un enemigo al piso.
func _suma(e: Enemigo) -> void:
	e.ajustes = j.ajustes
	e.sonido = j.sonido
	e.pega_a_josefa.connect(j.josefa.herir)
	e.agarra_a_josefa.connect(j.la_agarra.bind(e))
	e.sacude.connect(j.sacudir)
	e.empuja.connect(objetos.empujar)
	add_child(e)
	enemigos.append(e)
	materiales.append(e.material_override)

## Deja el piso a la vista y andando, o lo guarda como está.
func poner(si: bool) -> void:
	visible = si
	process_mode = Node.PROCESS_MODE_INHERIT if si else Node.PROCESS_MODE_DISABLED
	if not si:
		for e in enemigos:
			e.silueta.visible = false

## Las puertas y lo que está o ya se sacó.
func mover_puertas(dt: float) -> void:
	for g in _grupos:
		if g.tipo in ["fijo", "muebles", "lampara"]:
			continue
		var n: Node3D = g.nodo
		n.visible = se_ve(g.tipo)
		g.a += (giro(g.tipo) - g.a) * minf(1.0, dt * g.vel)
		n.rotation.y = g.a

func camara() -> Vector2:
	return PASILLO if j.zona == "piso" else DEPTO_A

## Entre qué paredes pega la luz de la linterna.
func paredes() -> Vector2:
	return Vector2(20, 920) if j.zona == "piso" else Vector2(1000, 1560)

## La pared entre el B y el pasillo, con el hueco de la puerta: de dónde a dónde, si está abierta y a qué altura.
func muro() -> Vector4:
	return Vector4(450, 474, 1.0 if giro("puertaB") != 0.0 else 0.0, 122) if j.zona == "piso" else Vector4.ZERO

func _di(clave: String) -> Callable:
	return j.hud.decir.bind(clave)

## Lo que se usa una sola vez: da algo y dice primera; después dice otra.
func _una_vez(que: String, primera: String, otra: String, da: Callable) -> void:
	if j.partida.hecho.get(que, false):
		j.hud.decir(otra)
		return
	j.partida.hecho[que] = true
	da.call()
	j.sonido.toca("agarra")
	j.hud.decir(primera)

# ---------- lo propio de cada piso ----------

func _puebla() -> void:
	pass

## Lo que hay tirado: tipo, x, z, giro y color (ver objetos.gd).
func sueltos() -> Array:
	return []

func giro(_tipo: String) -> float:
	return 0.0

func se_ve(_tipo: String) -> bool:
	return true

func ventana() -> Vector4:
	return Vector4.ZERO

## Hasta dónde camina Josefa.
func limites() -> Vector2:
	return Vector2(6, 890) if j.zona == "piso" else Vector2(994, 1534)

## Las luces del piso. pone(lugar, alcance, color, cuánto se nota en el aire).
func luces(_pone: Callable) -> void:
	pass

## Lo que se puede usar en la parte donde está Josefa: [x, cartel, qué hace].
func lugares() -> Array:
	return []

## Está pasando algo que no deja usar nada.
func ocupado() -> bool:
	return false

func paso(_dt: float) -> void:
	pass

## Acomoda todo según la partida: qué murió, qué se sacó.
func acomodar() -> void:
	pass

## Llegó por la escalera. de: el piso del que viene.
func llega(_de: int) -> void:
	pass

## Volvió a empezar después de que la alcanzaran.
func vuelve() -> void:
	pass

## Por dónde vuelve si la alcanzaron.
func entrada() -> float:
	return ESCALERA if j.zona == "piso" else 1004.0

func musica() -> String:
	return "miedo" if j.partida.apagado else ""

## Sale de la pieza en primera persona que hay en este piso.
func sale_de_pieza() -> void:
	pass
