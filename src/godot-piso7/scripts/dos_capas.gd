class_name DosCapas
extends RefCounted
## Las piernas por un lado y los brazos por el otro: el que anda sigue dando los pasos mientras tira, apunta o carga el arma.
## El AnimationPlayer del cuerpo lleva lo de arriba (tira, apunta, recarga); esto le pone encima las piernas de otra animación, a su ritmo y
## torcidas hacia donde va. Todos los huesos de los modelos cuelgan sueltos del origen (herramientas/pasa.py), así que cada pose se puede tomar tal cual.

const PIERNAS := ["pelvis", "musloc", "muslol", "piernac", "piernal", "piec", "piel"]
const CINTURA := Vector3(0, 0.77, 0) ## por dónde se une la pelvis con el lomo, en reposo
const FUNDE := 0.12 ## lo que tarda en pasar de unas piernas a otras
const CAMINA := 1.2 ## desde esta velocidad, pasos de caminar; por debajo, los cortos de apuntar
const CORRE := 2.0 ## y desde esta, de correr
const TUERCE := 1.25 ## lo más que se tuercen las piernas respecto del pecho, en radianes

var fase := 0.0 ## por dónde va el paso, de 0 a 1
var _ap: AnimationPlayer
var _esq: Skeleton3D
var _arriba: PackedInt32Array
var _huesos := PackedInt32Array()
var _lomo := -1
var _pistas := {} ## por animación: [pista de lugar, pista de giro] de cada hueso
var _cual := ""
var _vel := 0.0
var _giro := 0.0
var _va_giro := 0.0
var _atras := false
var _puesta := false
var _peso := 0.0
var _cambio := 1.0
var _sale: Array[Transform3D] = []
var _van: Array[Transform3D] = []
var _era := {} ## por hueso: [la pose del AnimationPlayer, la que quedó puesta]

func _init(ap: AnimationPlayer, esq: Skeleton3D, arriba: PackedInt32Array) -> void:
	_ap = ap; _esq = esq; _arriba = arriba; _lomo = esq.find_bone("lomo")
	for b in PIERNAS: _huesos.append(esq.find_bone(b))

## Las piernas que tocan. v: hacia dónde va, en el suelo; va: a qué velocidad se movió de verdad; mira: hacia dónde da el pecho; nombres: cómo se llaman en su modelo.
func anda(v: Vector2, va: float, mira: Vector2, agachado := false, nombres := {}) -> void:
	va = minf(va, v.length() * 1.1) # si un choque lo corre de golpe, los pies no se aceleran
	if agachado: _pone("agachado_camina" if va >= 0.15 else "agachado", va / 0.83 if va >= 0.15 else 1.0); _tuerce(v, mira, va >= 0.15); return
	if va < 0.15: suelta(); return
	if va < CAMINA:
		var f := mira.dot(v.normalized()); _va_giro = 0.0; _atras = false; _pone("apunta_adelante" if f > 0.5 else "apunta_atras" if f < -0.5 else "apunta_costado", va / 0.84); return
	if va < CORRE: _pone(nombres.get("camina", "camina"), va / 1.4)
	else: _pone(nombres.get("corre", "corre"), va / 3.0) # al trote el paso es más corto que a la carrera
	_tuerce(v, mira, true)
## Vuelve a mandar en las piernas la animación del cuerpo. sigue: si esa también camina, retoma el paso donde estaba.
func suelta(sigue := false) -> void:
	if _puesta and sigue: _ap.seek(fase * _ap.current_animation_length)
	_puesta = false

## Cómo van ahora las piernas, y repetirlo en otro cuerpo igual (las copias de Tomero).
func como() -> Array: return [_cual, _vel, _va_giro] if _puesta else []
func repite(q: Array) -> void:
	if q.is_empty(): suelta(_ap.is_playing() and _ap.get_animation(_ap.current_animation).loop_mode != Animation.LOOP_NONE)
	else: _pone(q[0], q[1]); _va_giro = q[2]

func _pone(a: String, vel: float) -> void:
	if not _ap.has_animation(a): suelta(); return
	if not _puesta and _peso <= 0.0: # arranca con el pie que venía
		_giro = 0.0; _cambio = 1.0
		if _ap.is_playing() and _ap.get_animation(_ap.current_animation).loop_mode != Animation.LOOP_NONE: fase = _ap.current_animation_position / _ap.current_animation_length
	elif a != _cual and _van: _sale = _van.duplicate(); _cambio = 0.0
	_puesta = true; _cual = a; _vel = vel
## Las piernas apuntan hacia donde va. Si va para atrás dan los pasos al revés; de costado exacto se queda como estaba, para que no titubee.
func _tuerce(v: Vector2, mira: Vector2, anda_: bool) -> void:
	if not anda_: _va_giro = 0.0; return
	var g := -mira.angle_to(v); if absf(g) > (1.4 if _atras else 1.75): _atras = true
	else: _atras = false
	if _atras: g = wrapf(g + PI, -PI, PI); _vel = -_vel
	_va_giro = clampf(g, -TUERCE, TUERCE)

## Va justo después de que el AnimationPlayer puso su pose.
func aplica(dt: float) -> void:
	_peso = move_toward(_peso, 1.0 if _puesta else 0.0, dt / FUNDE); _devuelve()
	if _peso <= 0.0: _van.clear(); return
	var an := _ap.get_animation(_cual); fase = fposmod(fase + dt * _vel / an.length, 1.0); _cambio = minf(1.0, _cambio + dt / FUNDE); _giro = lerpf(_giro, _va_giro, 1.0 - exp(-dt * 16.0))
	if not _pistas.has(_cual): _pistas[_cual] = _busca(an)
	var P: Array = _pistas[_cual]; var r := Transform3D(Basis(Vector3.UP, _giro), Vector3.ZERO); var s := smoothstep(0.0, 1.0, _peso); var antes := _cintura(_huesos[0]); _van.resize(_huesos.size())
	for i in _huesos.size():
		var h := _huesos[i]; var p := _esq.get_bone_rest(h); var q: Array = P[i]
		if q[0] >= 0: p.origin = an.position_track_interpolate(q[0], fase * an.length)
		if q[1] >= 0: p.basis = Basis(an.rotation_track_interpolate(q[1], fase * an.length))
		p = r * p; if _cambio < 1.0: p = _sale[i].interpolate_with(p, _cambio)
		_van[i] = p; _esq.set_bone_pose(h, _esq.get_bone_pose(h).interpolate_with(p, s))
	# lo de arriba va montado en la cadera nueva; la cintura reparte la torsión
	var corre := Transform3D(Basis.IDENTITY, _cintura(_huesos[0]) - antes)
	for h in _arriba: _esq.set_bone_pose(h, corre * _esq.get_bone_pose(h))
	if _lomo >= 0: var l := _esq.get_bone_pose(_lomo); var c := _cintura(_lomo); _esq.set_bone_pose(_lomo, Transform3D(Basis(Vector3.UP, _giro * 0.5 * s), Vector3.ZERO).translated(c).translated_local(-c) * l)
	for h in _era: _era[h][1] = _esq.get_bone_pose(h)
## Dónde quedó la cintura según un hueso: la pose lleva adentro la de reposo.
func _cintura(h: int) -> Vector3: return _esq.get_bone_pose(h) * (_esq.get_bone_rest(h).affine_inverse() * CINTURA)
## El AnimationPlayer no vuelve a escribir un hueso si la animación terminó o no lo mueve: ahí queda lo que se le puso acá, y hay que sacárselo antes de sumar de nuevo.
func _devuelve() -> void:
	for h in _era: if _esq.get_bone_pose(h) == _era[h][1]: _esq.set_bone_pose(h, _era[h][0])
	_era.clear(); if _peso <= 0.0: return
	for h in _huesos: _era[h] = [_esq.get_bone_pose(h), null]
	for h in _arriba: _era[h] = [_esq.get_bone_pose(h), null]
func _busca(an: Animation) -> Array:
	var l := []
	for h in _huesos:
		var q := [-1, -1]; var n := _esq.get_bone_name(h)
		for t in an.get_track_count():
			if String(an.track_get_path(t).get_concatenated_subnames()) != n: continue
			if an.track_get_type(t) == Animation.TYPE_POSITION_3D: q[0] = t
			elif an.track_get_type(t) == Animation.TYPE_ROTATION_3D: q[1] = t
		l.append(q)
	return l
