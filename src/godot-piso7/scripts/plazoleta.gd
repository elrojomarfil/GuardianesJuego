class_name Plazoleta
extends RefCounted
## La plazoleta Carlos Pellegrini, donde arranca a pie el Cap. 5 (herramientas/modelar_plazoleta.py): la camioneta choca contra ella, se la recorre entera por el
## eje de la glorieta, y en la esquina de San Juan se cruza Alem corriendo en diagonal hasta la vereda norte (pedidos de Cris del 2026-12-29).
## Tomero y los que lo rodean están siempre en z = 0, donde un píxel del dibujo es uno de la pantalla: lo que se corre es el lugar. "corrida" es cuánto se
## alejó Alem: 0 en la calle y en la vereda norte, EJE en la plazoleta.

const EJE := 666.0
const ENTRA := 1.9 ## segundos que corren, de la camioneta para adentro
const DIAGONAL := Vector2(-790.0, -430.0) ## de dónde a dónde se cruza en diagonal
const OESTE := -2390.0
const VUELVE := -1560.0 ## por la vereda norte se puede volver hasta acá, a la relojería
const LUCES := [[-2090.0, 70.0], [-1625.0, 300.0], [-1228.0, 60.0], [-866.0, 70.0]] ## las farolas prendidas (FAROLAS)

var calle: Calle
var j: Juego
var corrida := 0.0
var enfrente := false ## está de ese lado, o cruzando en diagonal
var _entra := false
var _x := 0.0
var _van := 0
var _antes := 0.0 ## la corrida del cuadro anterior
var _puesta := -1.0 ## con cuál están puestas las mallas

func _init(c: Calle) -> void:
	calle = c
	j = c.j

## si: se sigue desde la plazoleta.
func reinicia(si: bool) -> void:
	enfrente = si
	corrida = EJE if si else 0.0
	_antes = corrida
	_entra = false

func entrando() -> bool:
	return _entra

## Bajaron de la camioneta: corren para adentro.
func entra() -> void:
	_entra = true
	enfrente = true
	_x = j.josefa.px
	j.manchas.limpiar_sangre()
	_van = 0
	_corren()

## Los que van con él corren también: cambian de lugar alrededor suyo, así no se deslizan parados.
func _corren() -> void:
	_van += 1
	var s := 1.0 if _van % 2 else -1.0
	var grupo := calle._grupo()
	for i in 4:
		if not grupo[i].ocupado():
			grupo[i].va(j.josefa.centro() + s * [30.0, 48.0, -30.0, -56.0][i], true)

## Lo que toca el jugador: al entrar corre solo, y en la diagonal de San Juan corre siempre, para donde lleve la palanca.
func antes(e: Dictionary) -> void:
	if _entra:
		e.merge({"palanca": Vector2(0.95, 0), "corre": true, "salto": false, "empuja": false, "accion": false, "accion_toco": false}, true)
	elif en_diagonal() and absf((e.palanca as Vector2).x) > 0.25:
		e.merge({"palanca": Vector2(signf((e.palanca as Vector2).x) * 0.95, 0), "corre": true}, true)

func en_diagonal() -> bool:
	return enfrente and not _entra and j.josefa.centro() > DIAGONAL.x

func limites(r: Vector2) -> Vector2:
	if _entra:
		return Vector2(_x, _x + 0.01)
	return Vector2(OESTE if enfrente else maxf(r.x, VUELVE), r.y)

func paso(dt: float) -> void:
	if calle.va_por == 10:
		corrida = calle.asalto.corrida()
	elif _entra:
		if calle._grupo().all(func(g: Peleador) -> bool: return not g.yendo()) and corrida < EJE * 0.85:
			_corren()
		corrida = move_toward(corrida, EJE, (EJE - Asalto.CORRE) / ENTRA * dt)
		_entra = corrida < EJE
	elif enfrente:
		corrida = EJE * (1.0 - clampf(inverse_lerp(DIAGONAL.x, DIAGONAL.y, j.josefa.centro()), 0.0, 1.0))
		if corrida <= 0.0: # ya está en la vereda norte
			enfrente = false
	var d := corrida - _antes
	_antes = corrida
	if d != 0.0:
		for z in calle.enemigos: # los que cayeron quedan donde cayeron
			if not z.vivo() and z.visible:
				z.hondo += d

## Corre las mallas, menos la camioneta que anda. La de la plazoleta va EJE más cerca que Alem.
func mover(grupos: Array[Dictionary], sueltos: Array[MeshInstance3D]) -> void:
	if corrida == _puesta:
		return
	_puesta = corrida
	for g in grupos:
		if not (g.tipo as String).begins_with("auto"):
			(g.nodo as Node3D).position.z = (g.pivote as Vector3).z - corrida + (EJE if es(g.tipo) else 0.0)
	for n in sueltos:
		n.position.z = -34.0 - corrida

func es(tipo: String) -> bool:
	return tipo.begins_with("plazoleta")

func se_ve() -> bool:
	return corrida > 0.0

func luces(pone: Callable) -> void:
	var medio := j.cam_x + j.ancho / 2.0
	for l: Array in LUCES:
		if absf(l[0] - medio) < j.ancho / 2.0 + 120.0:
			pone.call(Vector3(l[0], Datos.PISO - 100.0, l[1] - 10.0 + corrida - EJE), 210.0, Vector3(2.1, 1.75, 1.15), 0.3)
