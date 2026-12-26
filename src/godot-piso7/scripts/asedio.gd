class_name Asedio
extends RefCounted
## La horda frente al edificio Gómez, en la vuelta del Cap. 5 (pedido de Cris del 2026-12-26): van llegando de los dos lados y de la bocacalle, cada
## vez más, hasta que no se puede aguantar. Recién ahí suenan las campanas, y se van de a poco: primero los de atrás, al final los que los tienen
## agarrados. No hay cinemática: se maneja a Tomero todo el tiempo. Pelean con las reglas de rodeo.gd. Los números, en ajustes.gd ("La horda del edificio").

const CERCA := 150.0 ## a qué distancia cuenta como que los rodea
const BOCACALLE := Vector2(5030, 5170) ## por acá salen de la niebla del fondo

var calle: Calle
var j: Juego
var activo := false
var t := 0.0
var ahogo := 0.0 ## cuánto hace que no da más
var llegaron := 0
var _crece := 0.0 ## por dónde va la horda, de 0 a 1
var _falta := 0.0 ## cuánto falta para que llegue otro
var _eran := 0 ## cuántos había cuando empezaron las campanas

func _init(c: Calle) -> void:
	calle = c
	j = c.j

func empieza() -> void:
	activo = true
	t = 0.0
	ahogo = 0.0
	_crece = 0.0
	_falta = 0.0
	llegaron = 0

func termina() -> void:
	activo = false

## Mientras dura, a Tomero y a Clara les queda siempre un último corazón: las campanas llegan justo a tiempo.
func cuida(si: bool) -> void:
	j.josefa.minimo = 1.0 if si else 0.0
	j.clara.minimo = 1 if si else 0

## Si al que lo tenía lo mataron el perro o un vecino, se suelta.
func _afloja() -> void:
	if j.josefa.agarre and not calle.enemigos.any(func(e: Enemigo) -> bool: return e.modo == "tiene"):
		j.josefa.agarre.lleva = 999.0

## Nadie los agarra, y los que escucharon ya se están yendo.
func libres() -> bool:
	_afloja()
	return j.josefa.agarre == null and j.clara.quien == null and calle.enemigos.all(func(e: Enemigo) -> bool: return not e.vivo() or not (e as Poseido).se_va() or (e as Poseido).llama != INF)

## Los que todavía pelean, en esa cuadra.
func quedan() -> Array[Poseido]:
	var l: Array[Poseido] = []
	for e in calle.enemigos:
		var z := e as Poseido
		if z and z.vivo() and z.visible and z.zona == "piso" and absf(z.x - Calle.CASA) < 800.0 and z.llama == INF and not z.se_va() and z.modo not in ["tirado", "come"]:
			l.append(z)
	return l

func cerca() -> Array[Poseido]:
	return quedan().filter(func(z: Poseido) -> bool: return absf(z.x - j.josefa.centro()) < CERCA)

## No da más: casi sin vida, él o Clara, sin balas, o con demasiados encima.
func no_da_mas(encima: int) -> bool:
	var p := j.partida
	return p.vida <= 2.0 or j.clara.vida <= 1 or encima >= j.ajustes.asedio_rodeado or p.balas_fal + p.cartuchos <= 0 and encima >= j.ajustes.asedio_encima

## Un cuadro de la horda que crece. Devuelve si ya es hora de las campanas.
func paso(dt: float) -> bool:
	var a := j.ajustes
	cuida(true)
	_afloja()
	t += dt
	var encima := cerca().size()
	var mal := no_da_mas(encima)
	_crece = minf(1.0, _crece + dt / a.asedio_crece * (2.0 if mal else 1.0)) # si ya viene perdiendo, se cierran más rápido
	ahogo = ahogo + dt if mal and encima >= a.asedio_encima else maxf(0.0, ahogo - dt * 0.4)
	_falta -= dt
	if _falta <= 0.0 and quedan().size() < roundi(lerpf(a.asedio_hay.x, a.asedio_hay.y, _crece)):
		_falta = lerpf(a.asedio_cada.x, a.asedio_cada.y, _crece) * randf_range(0.8, 1.2)
		_llega()
	return t > a.asedio_minimo and ahogo > a.asedio_ahogo or t > a.asedio_maximo

func _llega() -> void:
	var el := j.josefa.centro()
	var de := {-1: 0, 1: 0}
	for z in quedan():
		de[1 if z.x > el else -1] += 1
	var lado := 1 if de[1] < de[-1] else -1
	if de[1] == de[-1]:
		lado = 1 if llegaron % 2 else -1
	for e: Enemigo in calle._de("horda"):
		if e.modo != "nada":
			continue
		var z := e as Poseido
		z.casa = (j.cam_x if lado < 0 else j.cam_x + j.ancho) + lado * randf_range(26.0, 60.0)
		z.hondo = randf_range(0.0, 60.0)
		if lado < 0 and llegaron % 3 == 1:
			z.casa = randf_range(BOCACALLE.x, BOCACALLE.y)
			z.hondo = 190.0
		z.volver(true)
		z.vida += j.ajustes.asedio_vida
		z.llama = INF
		z.lejos = 0.0
		z.fondo = randf_range(4.0, 36.0)
		z.prisa = j.ajustes.asedio_prisa
		z.grupo = calle.rodeo
		z.visible = true
		z.despertar()
		llegaron += 1
		return

# ---------- las campanas ----------

func suenan() -> void:
	_eran = maxi(1, quedan().size())

## Una campanada. Con la primera levantan la cabeza; con las otras se van yendo, del más lejano al que lo tiene agarrado.
func toque(n: int) -> void:
	var l := quedan()
	if n == 1:
		for z in l:
			z.escucha(randf_range(0.7, 1.3), false)
		return
	var q: Array = j.ajustes.asedio_se_van
	var pueden_quedar := roundi(_eran * (1.0 - float(q[mini(n, q.size()) - 1])))
	l.sort_custom(func(a: Poseido, b: Poseido) -> bool: return _apego(a) > _apego(b))
	for i in maxi(0, l.size() - pueden_quedar):
		_suelta(l[i])

func _apego(z: Poseido) -> float:
	return absf(z.x - j.josefa.centro()) - (1000.0 if z.modo in ["tiene", "tieneE"] else 500.0 if z.tuyo or z.modo == "ataca" else 0.0)

func _suelta(z: Poseido) -> void:
	if z.modo == "tiene" and j.josefa.agarre:
		j.josefa.agarre.lleva = 999.0
	elif z.modo == "tieneE":
		z.empujar(-z.cara, 22.0)
	z.lejos = [16.0, 44.0, 70.0][randi() % 3] # pasan por atrás
	z.escucha(randf_range(0.3, 1.0), true)
