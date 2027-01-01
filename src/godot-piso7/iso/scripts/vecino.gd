class_name IsoVecino
extends IsoCuerpo
## Uno que no es poseído: el vecino, la vecina, el nene o el puestero. Camina adonde le digan, hace lo que le digan, y él sabe usar la pala.

var j: Node
var quien := ""
var pos := Vector2.ZERO
var mira := Vector2(0, 1)
var hace := "quieto"
var sube := 0.0 ## lo que está más arriba que el piso (el techo)
var pala: MeshInstance3D
var martillo: MeshInstance3D
var pelea := false
var _va: Variant = null
var _corre := false
var _luego := Callable()
var _pega := -1.0
var _trabado := 0.0

const REPITEN := ["quieto", "camina", "corre", "habla", "come", "sentado", "tapa", "martilla", "aguanta", "senala", "guardia", "caballito", "duerme", "saluda", "agita", "mirando"]
func pone(juego: Node, cual: String, p: Vector2, m := Vector2(0, 1)) -> void:
	j = juego; quien = cual; carga(cual, []); planta(p, m)
	for a in REPITEN: if ap.has_animation(a): ap.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	for q in mallas:
		if String(q.name).begins_with("pala"): pala = q
		if String(q.name).begins_with("martillo"): martillo = q
	anima("quieto")
func planta(p: Vector2, m := Vector2(0, 1), que := "quieto") -> void: pos = p; mira = m.normalized(); hace = que; _va = null; _pega = -1.0; position = Vector3(p.x, j.mundo.piso(p.x, p.y) + sube, p.y); encara(mira)
func anda(p: Vector2, corre := false, luego := Callable()) -> void: _va = p; _corre = corre; _luego = luego; _trabado = 0.0
func yendo() -> bool: return _va != null
func mirar(p: Vector2) -> void: if p.distance_to(pos) > 0.1: mira = (p - pos).normalized()

func avanza(dt: float) -> void:
	if _pega >= 0.0:
		var antes := _pega; _pega += dt; if antes < 0.36 and _pega >= 0.36: _descarga()
		if _pega > 0.8: _pega = -1.0
	elif pelea and _busca_pelea(): pass
	elif _va != null:
		var d: Vector2 = j.mundo.camino(pos, _va) - pos; var falta: float = pos.distance_to(_va); var vel := 2.9 if _corre else 1.35; _trabado += dt
		if falta < 0.12 or _trabado > 14.0:
			pos = _va; _va = null; anima(hace, 1.0, 0.2); var l := _luego; _luego = Callable()
			if l.is_valid(): l.call()
		else: mira = mira.slerp(d.normalized(), minf(1.0, dt * 9.0)); pos += d.normalized() * minf(vel * dt, d.length()); pos = j.mundo.saca(pos, 0.24) if falta > 0.8 else pos; anima("corre" if _corre else "camina", (vel / 3.0 if _corre else vel / 1.0) * (1.4 if quien == "nene" else 1.0), 0.15)
	else: anima(hace, 1.0, 0.2)
	if pala: pala.visible = _pega >= 0.0 or ahora in ["guardia", "pega"]
	if martillo: martillo.visible = ahora == "martilla"
	position = Vector3(pos.x, j.mundo.piso(pos.x, pos.y) + sube, pos.y); encara(mira); super.avanza(dt)

func _busca_pelea() -> bool:
	for z: IsoPoseido in j.poseidos:
		if z.vivo() and z.estado in ["busca", "ataca", "agarra", "quieto", "atento", "duda", "alerta", "traspie"] and z.pos.distance_to(pos) < 1.7 and j.mundo.adentro(z.pos.x, z.pos.y) == 1 and j.mundo.corta(pos, z.pos) > 0.95: mirar(z.pos); _pega = 0.0; _va = null; anima("pega", 1.0, 0.08, true); return true
	return false
func _descarga() -> void:
	j.son.toca("aire", 0.5, pos)
	for z: IsoPoseido in j.poseidos: if z.vivo() and z.pos.distance_to(pos) < 1.9 and absf(angle_difference(mira.angle(), (z.pos - pos).angle())) < 0.9: z.pega(3.2, (z.pos - pos).normalized(), true); return
