class_name Plazoleta
extends RefCounted
## La vereda de enfrente de la primera cuadra del Cap. 5: la plazoleta Carlos Pellegrini (herramientas/modelar_plazoleta.py). Se cruza Alem desde la camioneta,
## se camina por el eje de la glorieta y se vuelve a la vereda norte en la esquina de San Juan, corriendo en diagonal (pedido de Cris del 2026-12-29).
## Tomero y los que lo rodean están siempre en z = 0, donde un píxel del dibujo es uno de la pantalla: lo que se corre es el lugar. "corrida" es cuánto se
## alejó Alem: 0 en la vereda norte, EJE en la plazoleta.

const EJE := 450.0
const CRUCE := -1335.0 ## por dónde se cruza: PASO, en modelar_plazoleta.py
const TARDA := 2.6 ## segundos en cruzar Alem
const DIAGONAL := Vector2(-748.0, -484.0) ## de dónde a dónde se cruza en diagonal
const OESTE := -2310.0
const LUCES := [-2290.0, -1420.0, -880.0] ## las farolas prendidas (FAROLAS)

var calle: Calle
var j: Juego
var corrida := 0.0
var enfrente := false ## está de ese lado, o volviendo
var _cruza := 0 ## 1, para la plazoleta; -1, para la vereda norte
var _x := 0.0
var _van := 0
var _antes := 0.0 ## la corrida del cuadro anterior
var _puesta := -1.0 ## con cuál están puestas las mallas

func _init(c: Calle) -> void:
	calle = c
	j = c.j

func reinicia() -> void:
	corrida = 0.0
	_antes = 0.0
	enfrente = false
	_cruza = 0

func cruzando() -> bool:
	return _cruza != 0

## Dónde se puede cruzar, y cómo se llama.
func lugares() -> Array:
	if cruzando() or corrida > 0.0 and corrida < EJE:
		return []
	return [[CRUCE, "VEREDA" if enfrente else "PLAZOLETA", _empieza]]

func _empieza() -> void:
	_cruza = -1 if enfrente else 1
	_x = j.josefa.px
	enfrente = true
	j.manchas.limpiar_sangre() # la del piso queda del otro lado
	_van = 0
	_corren()

## Los que van con él cruzan también: corren a cambiar de lugar alrededor suyo, así no se deslizan parados.
func _corren() -> void:
	_van += 1
	var s := 1.0 if _van % 2 else -1.0
	var grupo := calle._grupo()
	for i in 4:
		if not grupo[i].ocupado():
			grupo[i].va(j.josefa.centro() + s * [30.0, 48.0, -30.0, -56.0][i], true)

## Lo que toca el jugador: al cruzar corre solo, y en la diagonal de San Juan corre siempre, para donde lleve la palanca.
func antes(e: Dictionary) -> void:
	if cruzando():
		e.merge({"palanca": Vector2(0.95, 0), "corre": true, "salto": false, "empuja": false, "accion": false, "accion_toco": false}, true)
	elif en_diagonal() and absf((e.palanca as Vector2).x) > 0.25:
		e.merge({"palanca": Vector2(signf((e.palanca as Vector2).x) * 0.95, 0), "corre": true}, true)

func en_diagonal() -> bool:
	return enfrente and not cruzando() and j.josefa.centro() > DIAGONAL.x

func limites(r: Vector2) -> Vector2:
	if cruzando():
		return Vector2(_x, _x + 0.01)
	return Vector2(OESTE, r.y) if enfrente else r

func paso(dt: float) -> void:
	if not enfrente and calle.va_por in [11, 12] and absf(j.josefa.centro() - CRUCE) < 60.0 and not j.josefa.quieta and not j.partida.visto.get("c5Plazoleta", false):
		j.partida.visto.c5Plazoleta = true
		j.hud.avisar("ENFRENTE ESTÁ LA PLAZOLETA")
	if cruzando():
		if calle._grupo().all(func(g: Peleador) -> bool: return not g.yendo()) and absf(corrida - (EJE if _cruza > 0 else 0.0)) > EJE * 0.2:
			_corren()
		corrida = move_toward(corrida, EJE if _cruza > 0 else 0.0, EJE / TARDA * dt)
		if corrida <= 0.0 or corrida >= EJE:
			enfrente = _cruza > 0
			_cruza = 0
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

## Corre las mallas. La de la plazoleta va EJE más cerca que Alem.
func mover(grupos: Array[Dictionary], sueltos: Array[MeshInstance3D]) -> void:
	if corrida == _puesta:
		return
	_puesta = corrida
	for g in grupos:
		(g.nodo as Node3D).position.z = (g.pivote as Vector3).z - corrida + (EJE if es(g.tipo) else 0.0)
	for n in sueltos:
		n.position.z = -34.0 - corrida

func es(tipo: String) -> bool:
	return tipo.begins_with("plazoleta")

func se_ve() -> bool:
	return corrida > 0.0

func luces(pone: Callable) -> void:
	var medio := j.cam_x + j.ancho / 2.0
	for x: float in LUCES:
		if absf(x - medio) < j.ancho / 2.0 + 120.0:
			pone.call(Vector3(x, Datos.PISO - 100.0, 40.0 + corrida - EJE), 210.0, Vector3(2.1, 1.75, 1.15), 0.3)
