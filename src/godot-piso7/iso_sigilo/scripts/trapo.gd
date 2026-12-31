class_name IsoSTrapo
extends RefCounted
## El cuerpo que ya no se sostiene: dieciséis puntos unidos por palitos, que caen, chocan contra el piso y las cosas, y quedan como quedan. De ahí salen los huesos.

enum {CADERA, PECHO, CUELLO, CABEZA, HOMBRO_C, HOMBRO_L, CODO_C, CODO_L, MANO_C, MANO_L, INGLE_C, INGLE_L, RODILLA_C, RODILLA_L, PIE_C, PIE_L}
const RADIO := [0.11, 0.12, 0.09, 0.11, 0.08, 0.08, 0.05, 0.05, 0.04, 0.04, 0.09, 0.09, 0.06, 0.06, 0.06, 0.06]
const PESO := [1.0, 1.0, 1.2, 1.5, 1.4, 1.4, 2.4, 2.4, 3.0, 3.0, 1.0, 1.0, 1.8, 1.8, 2.4, 2.4] ## al revés: cuanto más, más liviano
## Los que no cambian de largo.
const PALITOS := [[CADERA, PECHO], [PECHO, CUELLO], [CUELLO, CABEZA], [HOMBRO_C, HOMBRO_L], [CUELLO, HOMBRO_C], [CUELLO, HOMBRO_L], [PECHO, HOMBRO_C], [PECHO, HOMBRO_L], [INGLE_C, INGLE_L], [CADERA, INGLE_C], [CADERA, INGLE_L], [PECHO, INGLE_C], [PECHO, INGLE_L],
	[HOMBRO_C, CODO_C], [HOMBRO_L, CODO_L], [CODO_C, MANO_C], [CODO_L, MANO_L], [INGLE_C, RODILLA_C], [INGLE_L, RODILLA_L], [RODILLA_C, PIE_C], [RODILLA_L, PIE_L]]
## Los que no se pueden juntar más que una parte de su largo: nadie se dobla del todo.
const TOPES := [[CADERA, CUELLO, 0.74], [PECHO, CABEZA, 0.72], [INGLE_C, PIE_C, 0.42], [INGLE_L, PIE_L, 0.42], [HOMBRO_C, MANO_C, 0.35], [HOMBRO_L, MANO_L, 0.35], [CADERA, CABEZA, 0.7], [RODILLA_C, RODILLA_L, 0.9], [PIE_C, PIE_L, 0.8], [HOMBRO_C, INGLE_L, 0.72], [HOMBRO_L, INGLE_C, 0.72], [HOMBRO_C, INGLE_C, 0.72], [HOMBRO_L, INGLE_L, 0.72], [CUELLO, RODILLA_C, 0.42], [CUELLO, RODILLA_L, 0.42]]
const PASO := 1.0 / 90.0

var p := PackedVector3Array()
var a := PackedVector3Array() ## dónde estaban en el paso anterior
var quieto := false
var t := 0.0
var golpes := 0 ## cuántas veces pegó fuerte contra el piso, para el ruido
var _l: Array = []
var _tope: Array = []
var _resto := 0.0
var _calma := 0.0
var _mundo: Object
var _rep := PackedVector3Array() ## los mismos puntos, con el cuerpo parado
var _miembros: Array = [] ## los huesos largos: [nombre, desde, hasta, base]
var _sueltas := {} ## pies y manos, respecto del hueso del que cuelgan
var _suelo := 0.0
var firme := 0.0 ## cuánto le aguantan todavía las piernas, al principio

## Los puntos de un cuerpo de esas medidas, parado. En el espacio del modelo: x adelante, y arriba, el lado de cerca en z positivo.
static func puntos(m: Dictionary) -> PackedVector3Array:
	var h: float = m.ancho_h; var c: float = m.ancho_c; var codo: float = m.hombro - m.brazo
	return PackedVector3Array([Vector3(0, m.cadera, 0), Vector3(0, m.pecho, 0), Vector3(0, m.cuello, 0), Vector3(0.02, m.cuello + 0.22, 0), Vector3(0, m.hombro, h), Vector3(0, m.hombro, -h), Vector3(0, codo, h), Vector3(0, codo, -h), Vector3(0, codo - m.ante, h), Vector3(0, codo - m.ante, -h), Vector3(0, m.cadera, c), Vector3(0, m.cadera, -c), Vector3(0, m.rodilla, c), Vector3(0, m.rodilla, -c), Vector3(0, m.tobillo, c), Vector3(0, m.tobillo, -c)])

## huesos: la matriz de cada uno en el mundo. va: a cuánto venía.
func _init(mundo: Object, medidas: Dictionary, huesos: Dictionary, va: Vector3) -> void:
	_mundo = mundo; _rep = puntos(medidas)
	var de := ["pelvis", "pecho", "cabeza", "cabeza", "brazoc", "brazol", "antec", "antel", "manoc", "manol", "musloc", "muslol", "piernac", "piernal", "piec", "piel"]
	for i in 16: p.append(huesos[de[i]] * _rep[i])
	a = p.duplicate(); for i in 16: a[i] -= va * PASO
	for q in PALITOS: _l.append([q[0], q[1], _rep[q[0]].distance_to(_rep[q[1]])])
	for q in TOPES: _tope.append([q[0], q[1], _rep[q[0]].distance_to(_rep[q[1]]) * q[2]])
	for q in [["brazoc", HOMBRO_C, CODO_C], ["brazol", HOMBRO_L, CODO_L], ["antec", CODO_C, MANO_C], ["antel", CODO_L, MANO_L], ["musloc", INGLE_C, RODILLA_C], ["muslol", INGLE_L, RODILLA_L], ["piernac", RODILLA_C, PIE_C], ["piernal", RODILLA_L, PIE_L], ["cabeza", CUELLO, CABEZA]]:
		var d: Vector3 = (p[q[2]] - p[q[1]]).normalized(); _miembros.append([q[0], q[1], q[2], (huesos[q[0]] as Transform3D).basis, d])
	for q in [["manoc", "antec"], ["manol", "antel"], ["piec", "piernac"], ["piel", "piernal"], ["arma", "antec"]]: if huesos.has(q[0]): _sueltas[q[0]] = [q[1], (huesos[q[1]] as Transform3D).affine_inverse() * huesos[q[0]]]
	_suelo = p[PIE_C].y

## Un golpe en un punto: la velocidad que le suma. A los demás, menos cuanto más lejos.
func golpe(v: Vector3, donde := PECHO, todos := 0.35) -> void:
	for i in 16: var k := maxf(todos, 1.0 - p[i].distance_to(p[donde]) * 1.6); a[i] -= v * k * PASO
	quieto = false; _calma = 0.0

func avanza(dt: float) -> void:
	if quieto: return
	t += dt; _resto = minf(_resto + dt, 0.07)
	while _resto >= PASO: _resto -= PASO; _paso()

func _paso() -> void:
	var movio := 0.0; firme = maxf(0.0, firme - PASO)
	for i in 16:
		var v := (p[i] - a[i]) * 0.994; if v.length() > 0.16: v = v.normalized() * 0.16
		a[i] = p[i]; p[i] += v + Vector3(0, -9.8 * PASO * PASO, 0); movio = maxf(movio, v.length())
	if firme > 0.0: # todavía tira del cuerpo para arriba, cada vez menos
		for i in [PECHO, CUELLO, CABEZA]: p[i].y += 9.8 * PASO * PASO * minf(1.0, firme * 3.0)
	# las rodillas doblan para adelante, y los codos para atrás
	var ad := _adelante(CADERA, PECHO, INGLE_C, INGLE_L); for q in [[INGLE_C, RODILLA_C, PIE_C], [INGLE_L, RODILLA_L, PIE_L]]:
		var f: float = ((p[q[1]] - (p[q[0]] + p[q[2]]) * 0.5)).dot(ad); if f < 0.03: p[q[1]] += ad * (0.03 - f) * 0.35; p[q[2]] -= ad * (0.03 - f) * 0.15
	for v in 5:
		for q in _l: _estira(q[0], q[1], q[2], false)
		for q in _tope: _estira(q[0], q[1], q[2], true)
		for i in 16:
			var y: float = _mundo.piso(p[i].x, p[i].z) + RADIO[i]
			if p[i].y < y:
				if v == 0 and a[i].y - p[i].y > 0.022: golpes += 1
				p[i].y = y; var d := p[i] - a[i]; d.y = 0; a[i].x += d.x * 0.32; a[i].z += d.z * 0.32; a[i].y = lerpf(a[i].y, p[i].y, 0.75) # raspa, y rebota apenas
	for i in 16: var s := Vector2(p[i].x, p[i].z); var n: Vector2 = _mundo.saca(s, RADIO[i] * 0.8); if n != s: p[i].x = n.x; p[i].z = n.y; a[i] = a[i].lerp(p[i], 0.5)
	_calma = _calma + PASO if movio < 0.0035 else 0.0; if _calma > 0.3 or t > 6.0: quieto = true

func _estira(i: int, k: int, largo: float, solo_si_junta: bool) -> void:
	var d := p[k] - p[i]; var l := d.length(); if l < 0.0001 or (solo_si_junta and l >= largo): return
	d *= (l - largo) / l; var w: float = PESO[i] + PESO[k]; p[i] += d * (PESO[i] / w); p[k] -= d * (PESO[k] / w)

func _base(i: int, k: int, c: int, l: int) -> Basis:
	var y := (p[k] - p[i]).normalized(); var z := (p[c] - p[l]); z = (z - y * z.dot(y)).normalized(); return Basis(y.cross(z), y, z)
func _adelante(i: int, k: int, c: int, l: int) -> Vector3: return _base(i, k, c, l).x
static func arco(de: Vector3, a_: Vector3) -> Basis:
	var e := de.cross(a_); var s := e.length(); if s < 0.00001: return Basis()
	return Basis(e / s, atan2(s, de.dot(a_)))
## Si quedó boca arriba.
func boca_arriba() -> bool: return _adelante(PECHO, CUELLO, HOMBRO_C, HOMBRO_L).y > 0.0
func adonde_la_cabeza() -> Vector2: var d := p[CUELLO] - p[CADERA]; return Vector2(d.x, d.z).normalized()

## La matriz de cada hueso, en el mundo.
func huesos() -> Dictionary:
	var h := {}; var bp := _base(CADERA, PECHO, INGLE_C, INGLE_L); var bt := _base(PECHO, CUELLO, HOMBRO_C, HOMBRO_L)
	h.pelvis = Transform3D(bp, p[CADERA] - bp * _rep[CADERA]); var bl := Basis(bp.get_rotation_quaternion().slerp(bt.get_rotation_quaternion(), 0.45)); var ml := _rep[CADERA] + Vector3(0, 0.05, 0); h.lomo = Transform3D(bl, h.pelvis * ml - bl * ml); h.pecho = Transform3D(bt, p[CUELLO] - bt * _rep[CUELLO])
	for q in _miembros:
		var d := (p[q[2]] - p[q[1]]).normalized(); q[3] = (arco(q[4], d) * q[3]).orthonormalized(); q[4] = d; h[q[0]] = Transform3D(q[3], p[q[1]] - q[3] * _rep[q[1]])
	for n in _sueltas: h[n] = h[_sueltas[n][0]] * _sueltas[n][1]
	return h
