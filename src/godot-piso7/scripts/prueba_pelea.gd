class_name PruebaPelea
extends RefCounted
## La prueba de la pelea animada en 3D (`-- pelea`): Tomero solo contra tres en la calle del Cap. 5, sin armas de fuego. Cuando caen los tres vienen otros:
## una vuelta a los puños y otra con la barreta. No es parte de la historia ni se guarda.

const X := 1980.0 ## entre el contenedor y la camioneta: el lugar más parejo de luz para mirar los cuerpos
const QUIENES := [["poseido", 74.0], ["mujer", -92.0], ["gordo", 128.0]] ## a qué distancia de Tomero sale cada uno
const PAUSA := 2.6

var calle: Calle
var vuelta := 0
var van: Array[Poseido] = []
var _falta := 0.6

func _init(c: Calle) -> void:
	calle = c

## Los que acompañan a Tomero en esa calle y las tandas no están: acá está solo.
func vacia() -> void:
	for g: Peleador in [calle.voluntaria, calle.pibe, calle.chofer, calle.soldado]:
		g.visible = false
		g.en_guardia = false
	calle.j.perro.visible = false
	for e in calle.enemigos:
		e.modo = "nada"
		e.visible = false

## Cayó y vuelve: solo, en el mismo lugar, y le salen otra vez los tres de esa vuelta.
func de_nuevo() -> void:
	if not van.is_empty():
		vuelta -= 1
		van.clear()
	_falta = 0.6
	vacia()

func paso(dt: float) -> void:
	if van.any(func(z: Poseido) -> bool: return z.modo != "nada"):
		return
	_falta -= dt
	if _falta > 0.0:
		return
	_falta = PAUSA
	sale()

func sale() -> void:
	var j := calle.j
	van.clear()
	j.partida.barreta = vuelta % 2 == 1
	j.partida.vida = j.ajustes.vida
	j.partida.vidas = j.ajustes.vidas
	j.hud.avisar("BARRETA EN MANO" if j.partida.barreta else "A LOS PUÑOS")
	for q: Array in QUIENES:
		for e in calle.enemigos:
			var z := e as Poseido
			if z.tipo == q[0] and z.zona == "piso" and z not in van and not z.get_meta("solo_a_ellos", false):
				z.x = j.josefa.centro() + q[1]
				z.casa = z.x
				z.volver(true)
				z.grupo = null
				z.hondo = 0.0
				z.visible = true
				z.despertar()
				van.append(z)
				break
	calle.rodeo.prender(false) # para que los cuente de nuevo, con su vida de más
	vuelta += 1
