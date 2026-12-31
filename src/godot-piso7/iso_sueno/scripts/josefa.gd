class_name SuJosefa
extends SuCuerpo
## Josefa, en el sueño: camina y corre. Lo demás se lo pide cada escena con hacer().

var j: Node
var pos := Vector2.ZERO
var mira := Vector2.RIGHT
var v := Vector2.ZERO
var estado := "libre" ## libre, hace, puesta (la acomoda la escena), muerto
var botiquin := 0
var vida := 5
var t := 0.0
var quieta_ := "quieto0" ## con qué se queda parada, y con qué anda
var camina_ := "camina0"
var corre_ := "corre0"
var pisa := "descalzo"
var _cuanto := 0.0
var _luego := Callable()
var _paso := 0.0
var _empuje := Vector2.ZERO

func hacer(a: String, cuanto := 0.0, luego := Callable()) -> void: estado = "hace"; t = 0.0; _cuanto = cuanto if cuanto > 0.0 else dura(a); _luego = luego; v = Vector2.ZERO; anima(a, 1.0, 0.06, true)
func puesta(a: String, p: Vector3, d: Vector2, funde := 0.1) -> void: estado = "puesta"; v = Vector2.ZERO; pos = Vector2(p.x, p.z); position = p; mira = d; encara(d); anima(a, 1.0, funde)
func suelta() -> void: estado = "libre"
func empujon(d: Vector2) -> void: _empuje = d
func mueve(q: Vector2, corre: bool, dt: float) -> void:
	t += dt
	if estado == "puesta" or estado == "muerto": return
	if estado == "hace" and t >= _cuanto: estado = "libre"; var l := _luego; _luego = Callable(); if l.is_valid(): l.call(); if estado != "libre": return
	if estado == "hace": q = Vector2.ZERO
	var vel := SuAjustes.CORRE if corre else SuAjustes.CAMINA
	v = v.move_toward(q.limit_length(1.0) * vel, dt * 16.0); _empuje = _empuje.move_toward(Vector2.ZERO, dt * 14.0); var antes := pos; pos = j.escena.saca(pos + (v + _empuje) * dt, 0.28); var va := antes.distance_to(pos) / maxf(dt, 0.0001)
	if q.length() > 0.1: mira = Vector2.from_angle(lerp_angle(mira.angle(), q.angle(), minf(1.0, dt * 11.0)))
	encara(mira); position = Vector3(pos.x, j.escena.piso(pos.x, pos.y), pos.y)
	if estado != "libre": return
	if va < 0.25: anima(quieta_, 1.0, 0.16); return
	if va > 2.7: anima(corre_, va / 4.0)
	else: anima(camina_, va / 1.6)
	_paso += va * dt; if _paso > (1.35 if va > 2.7 else 0.74): _paso = 0.0; j.escena.piso_un_pie(va > 2.7)
