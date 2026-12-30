# PROTOTYPE - NOT FOR PRODUCTION
class_name Escalera
extends Node
## La escalera: Josefa la cruza sola entre un piso y otro, con la linterna. Un toque la saltea.

const PISO := 2.88 ## lo que baja de un palier al otro
const CAMINO := [Vector3(0.65, 0, 0.3), Vector3(0.62, 0, 1.2), Vector3(0.62, -1.44, 3.4), Vector3(0.62, -1.44, 4.05), Vector3(2.07, -1.44, 4.05), Vector3(2.07, -1.44, 3.4), Vector3(2.07, -2.88, 1.2), Vector3(2.05, -2.88, 0.3)]
var j: Node
var fase := 0 ## 0: no pasa nada; 1: se va del piso; 2: en la escalera; 3: llega
var negro := 0.0
var baja := 0.0 ## cuánto inclina la linterna
var _t := 0.0
var _va := 0.0
var _de := 7
var _a := 6
var _sale := false
var _paso := 0.0
var _luego := Callable()

## luego: lo que arma el piso que sigue. Si no hay, termina en la escalera.
func cruza(de: int, a: int, luego := Callable()) -> void: _de = de; _a = a; _luego = luego; fase = 1; _t = 0.0; negro = 0.0; j.guia = Vector2(11.3, 1.95)
func saltea() -> void: if fase == 2 and _t > 0.3: _sale = true
func _largo() -> float: return range(CAMINO.size() - 1).reduce(func(s, i): return s + CAMINO[i].distance_to(CAMINO[i + 1]), 0.0)
func _en(s: float) -> Array: ## dónde y hacia dónde
	if _a > _de: s = _largo() - s
	for i in CAMINO.size() - 1:
		var l: float = CAMINO[i].distance_to(CAMINO[i + 1]); if s <= l or i == CAMINO.size() - 2: var d: Vector3 = (CAMINO[i + 1] - CAMINO[i]) / l; return [CAMINO[i] + d * clampf(s, 0.0, l), -d if _a > _de else d]
		s -= l
	return []

func avanza(dt: float) -> void:
	_t += dt; var J: Josefa = j.josefa
	match fase:
		1:
			negro = clampf((_t - 0.35) / 0.4, 0.0, 1.0); if _t > 0.8: _entra()
		2:
			var tot := _largo(); _va = minf(tot, _va + Ajustes.E_CAMINA * dt); var q := _en(_va); var d := Vector2(q[1].x, q[1].z)
			J.pos = Vector2(q[0].x, q[0].z); J.v = d.normalized() * Ajustes.E_CAMINA; J.mira = Vector2.from_angle(rotate_toward(J.mira.angle(), d.angle(), dt * 7.0)); J.position = Vector3(q[0].x, _alto(q[0]), q[0].z); J.encara(J.mira); J.anima("camina", Ajustes.E_CAMINA / 1.4, 0.12); if j.espe.esta(): var e := _en(maxf(0.0, _va - 0.8)); j.espe.en_escalera(Vector3(e[0].x, _alto(e[0]), e[0].z), Vector2(e[1].x, e[1].z), dt)
			baja = move_toward(baja, q[1].y * 0.75, dt * 2.0)
			_paso -= dt; if _paso < 0.0 and tot - _va > 1.5: _paso = 1.9; j.son.toca("pasos-escalera", 0.55)
			if tot - _va < 1.0: _sale = true
			if _sale: negro = move_toward(negro, 1.0, dt * 2.6)
			else: negro = move_toward(negro, 0.0, dt * 2.6)
			if negro >= 1.0 and _sale: _llega()
		3: negro = move_toward(negro, 0.0, dt * 2.2); if negro <= 0.0: fase = 0
## Pisa escalones, no una rampa.
func _alto(p: Vector3) -> float: return ceilf(p.y / 0.18 - 0.5) * 0.18 if p.z > 1.2 and p.z < 3.4 else p.y
func _entra() -> void:
	fase = 2; _t = 0.0; _va = 0.0; _sale = false; _paso = 0.25; j.guia = null; j.josefa.estado = "libre"; j.mundo.pone("escalera"); j.quienes(); j.son.toca("puerta-cierra", 0.6)
	for n in j.mundo.piezas: if n.begins_with("arriba_"): j.mundo.piezas[n].visible = n == "arriba_%d" % maxi(_de, _a)
	for n in j.mundo.piezas: if n.begins_with("abajo_"): j.mundo.piezas[n].visible = n == "abajo_%d" % mini(_de, _a)
	var q := _en(0.0); j.josefa.position = q[0]; j.josefa.pos = Vector2(q[0].x, q[0].z); j.josefa.mira = Vector2(q[1].x, q[1].z).normalized(); j.foco = q[0] + Vector3(0, 0.8, 0)
func _llega() -> void:
	baja = 0.0
	if not _luego.is_valid(): j.fin(); fase = 0; return
	fase = 3; negro = 1.0; var J: Josefa = j.josefa; J.position.y = 0.0; J.pos = Vector2(11.25, 2.35); J.mira = Vector2(-0.35, 1).normalized(); J.v = Vector2.ZERO; _luego.call(); j.espe.venir(); J.position = Vector3(J.pos.x, 0, J.pos.y); j.foco = J.position + Vector3(0, 0.8, 0)
## Los carteles de salida de las dos puertas.
func luces() -> Array:
	var r := Rect2(0, 0, 2.7, 4.7); return [[Vector3(0.65, 2.1, 0.3), 3.6, Color(0.10, 0.85, 0.40) * 0.8, r], [Vector3(2.05, 2.1 - PISO, 0.3), 3.6, Color(0.10, 0.85, 0.40) * 0.8, r]]
