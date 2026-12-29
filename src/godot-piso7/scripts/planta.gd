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
	var n_ := archivo()
	name = n_.capitalize().replace(" ", "")
	var piso: Piso = Piso.trae(n_)
	objetos.sonido = j.sonido
	objetos.mallas = piso.sueltos
	objetos.sueltos = sueltos()
	objetos.paredes = topes()
	manchas.afuera = exterior()
	var casa := Node3D.new()
	casa.name = "Habitaciones"
	for n: Node3D in [casa, manchas, objetos]:
		add_child(n)
	_pone_malla(n_, piso, casa)
	materiales.append(manchas.material)
	materiales.append_array(objetos.materiales)
	_puebla()

## Cuelga de casa los grupos de una malla, con su atlas y la luz que calculó Blender.
func _pone_malla(n_: String, piso: Piso, casa: Node3D) -> void:
	var atlas: Texture2D = load("res://arte/atlas-%s.png" % n_)
	var m := j.material_de(atlas)
	m.set_shader_parameter("uLuz", load("res://arte/luz-%s.png" % n_))
	materiales.append(m)
	var g := j.guia_de(atlas)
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

## Suma un enemigo al piso.
func _suma(e: Enemigo) -> void:
	e.ajustes = j.ajustes
	e.sonido = j.sonido
	e.pega_a_josefa.connect(j.le_pega.bind(e))
	e.agarra_a_josefa.connect(j.la_agarra.bind(e))
	e.sacude.connect(j.sacudir)
	e.empuja.connect(objetos.empujar)
	add_child(e)
	enemigos.append(e)
	materiales.append(e.material_override)

## Suma un poseído: cómo se llama (para recordar si murió), qué es, dónde está y entre qué paredes, y desde cuánto ve.
func _pone_uno(nombre: String, tipo: String, donde: String, x: float, cara: int, entre: Vector2, ve: float) -> Poseido:
	var z := Poseido.new()
	z.nacer(nombre, tipo, donde, x, cara, entre, ve)
	z.preparar("poseidos", load("res://arte/poseidos.png"), load("res://arte/poseidos-n.png"), Color(1, 1, 0), j.vp_sil)
	if j.ajustes.pelea_3d:
		Poseido.viste_3d(z, tipo)
	z.manchas = manchas
	_suma(z)
	z.sangra.connect(manchas.salpica.bind("poseido"))
	z.perdio_pierna.connect(_vuela_pierna.bind(z))
	z.murio.connect(func() -> void:
		var m: Array = j.partida.visto.get_or_add("muertos%d" % numero, [])
		if nombre not in m:
			m.append(nombre))
	return z

func _vuela_pierna(donde: Vector2, hacia: int, z: Poseido) -> void:
	var q := Pierna.new()
	q.preparar("poseidos", load("res://arte/poseidos.png"), load("res://arte/poseidos-n.png"), Color(0, 1, 0), j.vp_sil)
	if z.en_3d():
		Poseido.viste_3d(q, z.tipo)
		q._en_3d = true
	q.soltar(z.tipo, donde, hacia)
	add_child(q)
	j.sumar_material(q)

func _acomoda_poseidos() -> void:
	var muertos: Array = j.partida.visto.get("muertos%d" % numero, [])
	for e in enemigos:
		if e is Poseido:
			if String(e.name) in muertos:
				e.modo = "nada"
				e.visible = false
			else:
				(e as Poseido).volver(true)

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
		if g.tipo in ["fijo", "muebles", "lampara", "lejos"]:
			continue
		var n: Node3D = g.nodo
		n.visible = se_ve(g.tipo)
		g.a += (giro(g.tipo) - g.a) * minf(1.0, dt * g.vel)
		n.rotation.y = g.a

## Hacia dónde mira la cámara cuando no sigue al que se maneja, o INF.
func foco() -> float:
	return INF

## Mientras duermen, la linterna está apagada.
func duermen() -> bool:
	return false

## Dónde se centra la cámara mientras se sigue jugando, para que entre algo grande además del que se maneja, o INF.
func encuadre() -> float:
	return INF

## Algo que la cámara muestra un momento, con el que se maneja quieto pero a la vista, o INF.
func mira() -> float:
	return INF

## Se oyó un tiro del fusil.
## Lo que se puede llamar con el botón del perro, si no es el perro: el caballo de Tunuyán. Vacío, nada.
func llamado() -> String:
	return ""

func llama() -> void:
	pass

func ruido(_x: float) -> void:
	pass

## Cuánto baja el ojo de la cámara: con más cielo a la vista entra algo alto que está lejos. El plano de los personajes no se mueve.
func baja_ojo() -> float:
	return 0.0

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

## Cómo se llaman sus archivos (datos/, arte/).
func archivo() -> String:
	return "piso%d" % numero

## Es al aire libre: sin techo, sin linterna, con el cielo atrás.
func exterior() -> bool:
	return false

## Lo que cambia de la luz: valores para los shaders que tapan a los del edificio.
func luz() -> Dictionary:
	return {}

## Dónde hay una pared que frena lo que rueda por el piso.
func topes() -> Array:
	return [10, 462, 930, 990, 1570]

## Alguien pisó en x.
func pisa(_x: float, _corre: bool, _vol := 1.0) -> void:
	pass

## Se están escapando: Espe corre con ellos sin frenarse a mirar, y no se quedan con ella.
func escapan() -> bool:
	return false

## Algo del piso, que no es un enemigo suelto, le da miedo a Espe: dónde está, o INF.
func miedo_de_espe() -> float:
	return INF

## Lo que brilla solo, además de los ojos: [lugar, radio, color].
func brillos() -> Array:
	return []

## El tiro pasa por p: devuelve si le dio a algo propio del piso.
func tiro(_p: Vector2, _danio: int) -> bool:
	return false

## Antes de que se mueva el que juega: el piso puede quedarse con lo que tocó.
func antes(_e: Dictionary) -> void:
	pass

## Un golpe de puño que no le dio a un enemigo suelto. Devuelve si le dio a algo propio del piso.
func golpe(_desde: float, _dir: int, _llega: float, _saca: int) -> bool:
	return false

## Un perdigón pasa por p, a d de la boca. ojo: ya se sabe que le da (ver tiro_directo). ya: ese disparo ya le había dado.
func escopetazo(_p: Vector2, _d: float, _ojo: bool, _ya := false) -> bool:
	return false

## Si un tiro desde ahí le da al punto débil de lo que haya, dónde. Si no, INF.
func tiro_directo(_desde: Vector2, _dir: Vector2, _alcance: float) -> Vector2:
	return Vector2.INF

## Vuelve a empezar a su manera, después de que lo alcanzaran. Devuelve si lo hizo.
func vuelve_a_su_modo() -> bool:
	return false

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

## Lo que el perro puede mostrar: {x, clave, como: "escarba", o "mira" si está al fondo, aparece: lo que pasa cuando escarbó}.
func tesoros() -> Array:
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
	for e in enemigos: # los muertos siguen muertos; los otros vuelven a su lugar como estaban
		if e is Poseido and e.vivo():
			(e as Poseido).volver(false)
	objetos.reiniciar()

## Por dónde vuelve si la alcanzaron.
func entrada() -> float:
	return ESCALERA if j.zona == "piso" else 1004.0

func musica() -> String:
	return "miedo" if j.partida.apagado else ""

## Sale de la pieza en primera persona que hay en este piso.
func sale_de_pieza() -> void:
	pass
