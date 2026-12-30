class_name Iso5Asalto
extends RefCounted
## La llegada y el choque, todo seguido y sin cortes, con los tiempos de asalto.gd del capítulo publicado: bajan por Primitivo de la Reta, un cuadrúpedo les corre al lado por la vereda, se adelanta,
## vuelve y cruza; la camioneta lo atropella en Alem, el cuerpo rueda por el capó y el techo y cae atrás, y se dan contra un árbol de la plazoleta después de llevarse puesta la baranda.
## t es el tiempo de la grabación de Cris (sonidos/miedo-fx.ogg): las cuerdas pegan cuando aparece, y el choque, cuando terminan de subir. Después del choque se cuenta en u.

const EMPIEZA := -4.3
const CUERDAS := 0.85
const GOLPE := 5.9
const CAE := 6.95 ## cuándo el cuerpo toca el piso, atrás
const CHOCA := 7.35
const VEL := 9.0
const DESPACIO := 5.5 ## a cuánto viene antes de la música
const TIROS := [2.1, 2.6, 3.3]
const VALLA := 6.0 ## la z de las vallas que cortan Reta
## Por dónde viene. El último punto y el giro son los de la camioneta chocada (LUGAR de ciudad.py).
const CAMINO := [Vector2(-210.0, -62), Vector2(-208.6, -30), Vector2(-207.4, -4), Vector2(-206.6, 10), Vector2(-204.4, 18.4), Vector2(-198.8, 23.6), Vector2(-190.8, 26.2), Vector2(-185.8, 29.6), Vector2(-182.6, 38.7)]
## El cuadrúpedo: cuándo, dónde.
const CORRE := [[0.6, Vector2(-213.9, -19)], [0.85, Vector2(-213.9, -15)], [2.0, Vector2(-213.2, 3.4)], [2.65, Vector2(-208.6, 13)], [3.3, Vector2(-200.4, 16.6)], [4.0, Vector2(-189.6, 16.8)], [4.55, Vector2(-182.2, 16.6)], [4.95, Vector2(-179.8, 18.8)], [5.3, Vector2(-182.4, 22.4)]]
## La caída, pegada a la camioneta: cuánto pasó, dónde va a lo largo, a qué alto, cuánto dio de vuelta.
const VUELA := [[0.0, 2.7, 0.0, 0.0], [0.14, 1.9, 1.1, 0.7], [0.36, 0.6, 2.15, 2.4], [0.6, -1.0, 2.75, 4.3], [0.82, -2.6, 1.9, 5.6], [1.05, -4.4, 0.0, 6.28]]
const BAJAN := [["soldado", 1.9], ["pibe", 2.3], ["voluntaria", 2.7], ["chofer", 3.1]]
const BAJA_TOMERO := 3.7

var h: Iso5Historia
var j: Node
var t := EMPIEZA
var u := -1.0
var auto: Iso5Camioneta
var bicho: Iso5Cuerpo
var _curva := Curve2D.new()
var _vallas: Array = []
var _paso := 0.0
var _alto := 0.15 ## el piso que pisa el bicho, sin el hueco de las acequias
var _humo := 0.0

func _init(historia: Iso5Historia) -> void:
	h = historia; j = h.j; var M: Iso5Mundo = j.mundo; var n := CAMINO.size(); var fin := Vector2.from_angle(deg_to_rad(64))
	for i in n: var s: Vector2 = (CAMINO[mini(i + 1, n - 1)] - CAMINO[maxi(i - 1, 0)]) / 6.0; _curva.add_point(CAMINO[i], -s if i < n - 1 else -fin * 3.0, s)
	auto = Iso5Camioneta.new(); M.add_child(auto); auto.arma(j); bicho = Iso5Cuerpo.new(); M.add_child(bicho); bicho.carga("cuadrupedo", ["corre"]); bicho.scale = Vector3.ONE * 1.25
	for i in 7: var v := M.modelo("estorbo-valla"); M.add_child(v); _vallas.append({"n": v, "p0": Vector2(-212.65 + i * 2.35, VALLA + [0.2, -0.1, 0.3, 0.0, -0.3, 0.1, 0.4][i]), "a0": deg_to_rad(90 + [4, -6, 3, -8, 5, 9, -4][i])})
## Cuánto falta para el choque, por el camino.
func _falta(q: float) -> float:
	if q >= 0.0: return VEL * (CHOCA - q)
	var d := VEL * CHOCA; if q > -1.0: return d + VEL * -q - (VEL - DESPACIO) * q * q * 0.5
	return d + (VEL + DESPACIO) * 0.5 + DESPACIO * (-1.0 - q)
func _en(q: float) -> Vector2: return _curva.sample_baked(maxf(0.0, _curva.get_baked_length() - _falta(minf(q, CHOCA))), true)
func _rumbo(q: float) -> Vector2: return (_en(minf(q, CHOCA) + 0.0) - _en(minf(q, CHOCA) - 0.05)).normalized()

func arranca() -> void:
	t = EMPIEZA; u = -1.0; _antes_del_choque(true); bicho.visible = false; auto.salta = 0.0; auto.sube = 0.0; auto.rotation = Vector3(0, -_rumbo(t).angle(), 0); auto.lleva(_v3(_en(t)), 0.0, 0.0)
	for v in _vallas: v.p = v.p0; v.a = v.a0; v.y = 0.0; v.v = Vector3.ZERO; v.g = 0.0; v.c = 0.0; _pone_valla(v)
	for c in h.amigos: if c != h.portero: c.visible = false
	j.tomero.visible = false
## Cómo queda todo si se empieza después: la camioneta contra el árbol, el bicho tirado en Alem y las vallas corridas.
func ya_paso() -> void:
	_antes_del_choque(false); t = CHOCA; u = 99.0; _cae(99.0, 0.0); bicho.anima("muere", 1.0, 0.0, true); bicho.avanza(9.0)
	for i in _vallas.size(): var v: Dictionary = _vallas[i]; var lejos := i in [1, 2, 3]; v.p = v.p0 + (Vector2(0.6 - i * 0.5, 3.0 + i) if lejos else Vector2.ZERO); v.a = v.a0 + (1.1 * i if lejos else 0.0); v.y = 0.0; v.c = PI / 2 if lejos else 0.0; _pone_valla(v)
func _antes_del_choque(si: bool) -> void: var M: Iso5Mundo = j.mundo; auto.visible = si; M.camioneta.visible = not si; M.objetos.baranda.visible = si; M.objetos.escombro.visible = not si
func _v3(p: Vector2) -> Vector3: return Vector3(p.x, 0.15 if t > CHOCA - 0.55 else 0.0, p.y)

## Abierta mientras vienen; en el golpe se cierra de un salto y así sigue hasta el árbol.
func ancha() -> bool: return u < 0.0 and t < GOLPE
func termino() -> bool: return u >= BAJA_TOMERO + 1.3
func mira() -> Vector3:
	if u >= 0.0: return Vector3(-181.0, 0.8, 38.4).lerp(Vector3(-177.0, 0.8, 40.4), smoothstep(2.4, 4.6, u))
	var p := _en(t); var r := _rumbo(t); var k := lerpf(5.0, 1.0, smoothstep(GOLPE - 0.9, GOLPE, t)); return Vector3(p.x + r.x * k + k * 0.2, 0.8, p.y + r.y * k)
func paso(dt: float) -> void:
	if u >= 0.0: var antes := u; u += dt; _despues(antes, dt)
	else: var antes := t; t += dt; _viaja(antes, dt)
	_corre_bicho(dt); _vuelan(dt)
func _pasa(antes: float, cuando: float, ahora: float) -> bool: return antes < cuando and ahora >= cuando

# ---------- hasta el choque ----------
func _viaja(antes: float, dt: float) -> void:
	var S: Iso5Sonidos = j.son; var p := _en(t); var r := _rumbo(t); var gira := angle_difference(auto.rotation.y, -r.angle())
	auto.rotation.y += gira * minf(1.0, dt * 14.0); auto.rotation.x = lerpf(auto.rotation.x, clampf(gira * 0.5, -0.09, 0.09), minf(1.0, dt * 8.0)); auto.lleva(_v3(p), 0.0, dt); j.tomero.pos = p
	S.sigue("auto-motor", 0.5 if t < 0.8 else 0.3, 1.0 + (0.12 * sin(t * 5.0) if t > GOLPE else 0.0))
	if _pasa(antes, EMPIEZA + 0.3, t): j._hechos.erase("c5Auto"); j.dice("c5Auto")
	if _pasa(antes, 0.0, t): S.toca("miedo-fx", 1.0)
	if _pasa(antes, CUERDAS, t): j.hud._dice = []; S.toca("mutado-pasos", 0.9)
	for q: float in TIROS: if _pasa(antes, q, t): auto.tira("soldado", Vector2(bicho.position.x, bicho.position.z) + Vector2(randf_range(-0.8, 0.8), randf_range(0.4, 1.6)) - p, 0.45); j.chispas.salta(bicho.position + Vector3(randf_range(-0.7, 0.7), 0.1, 0.8), 6, Color("c8b890"), 2.0, Vector3.UP, 0.4, 1.4)
	for v in _vallas: if v.v == Vector3.ZERO and v.c == 0.0 and p.y + r.y * 2.2 > v.p.y and absf(v.p.x - p.x) < 2.0: v.v = Vector3(signf(v.p.x - p.x) * 3.0, 4.0, 8.0); v.g = randf_range(-5, 5); v.c = 0.01; S.toca("golpe", 0.7); auto.sube += 0.5; j.sacude(2.5); j.chispas.salta(Vector3(v.p.x, 0.7, v.p.y), 10, Color("ffb050"), 3.5, Vector3(0, 0.6, 1), 0.4, 1.3)
	if _pasa(antes, 4.7, t): S.toca("mutado-pasos", 1.0)
	if _pasa(antes, GOLPE, t): _lo_agarra(p, r); j._mide_pantalla(); j.mira_golpe()
	if t > GOLPE:
		if randf() < dt * 6.0: auto.sube += randf_range(-0.6, 0.9)
		if randf() < dt * 40.0: j.chispas.salta(Vector3(p.x - r.x * 1.4, 0.15, p.y - r.y * 1.4), 1, Color("6a6a70"), 1.2, Vector3(-r.x, 0.5, -r.y), 0.7, 3.2, 0.2) # las gomas, de costado
	if _pasa(antes, CHOCA - 0.52, t): j.mundo.objetos.baranda.visible = false; j.mundo.objetos.escombro.visible = true; S.toca("choque", 0.5, null, 0.3); j.sacude(5.0); j.chispas.salta(Vector3(p.x + r.x * 2.0, 0.6, p.y + r.y * 2.0), 30, Color("d8d4c8"), 4.5, Vector3(r.x, 0.8, r.y), 0.8, 2.6)
	if t >= CHOCA: _choca()
## El paragolpes le da de lleno: se levanta la trompa, estalla el parabrisas y salpica.
func _lo_agarra(p: Vector2, r: Vector2) -> void:
	auto.sube -= 2.2; j.sacude(9.0); for q in [["choque", 0.6, 0.25], ["golpe", 1.0, -0.3], ["vidrio", 0.7, 0.0], ["mutado-ataca", 0.8, 0.15]]: j.son.toca(q[0], q[1], null, q[2])
	var a := Vector3(p.x + r.x * 2.2, 1.0, p.y + r.y * 2.2); j.chispas.salta(a, 26, Color("7a1616"), 4.6, Vector3(r.x * 0.4, 0.8, r.y * 0.4), 0.9, 2.0); _vidrios(18); bicho.anima("golpeado", 1.0, 0.03, true)
func _vidrios(n: int) -> void: var a := auto.to_global(Vector3(0.8, 1.6, 0)); j.chispas.salta(a, n, Color("b8d0e0"), 4.0, Vector3(0.2, 0.8, 0.2), 0.8, 1.1)
func _choca() -> void:
	t = CHOCA; u = 0.0; _antes_del_choque(false); j.sacude(12.0); j.son.para("auto-motor"); j.son.toca("choque", 1.0); j.son.toca("vidrio", 0.7); _vidrios(26)
	for i in 34: j.chispas.vuela(Vector3(-180.9 + randf_range(-2.2, 2.2), randf_range(3.2, 5.6), 42.1 + randf_range(-2, 2)), Vector3(randf_range(-0.8, 0.8), randf_range(-2.2, -0.8), randf_range(-0.8, 0.8)), [Color("8a6a34"), Color("6a6a34"), Color("566a38")][i % 3]) # las hojas
	j.chispas.salta(Vector3(-181.6, 0.9, 40.8), 18, Color("ffb850"), 4.5, Vector3(-0.3, 0.8, -0.5), 0.6, 1.4)

# ---------- después ----------
func _despues(antes: float, dt: float) -> void:
	humea(dt); var lado := Vector2(0.9, -0.44); var puerta := Vector2(-182.6, 38.7) + lado * 1.5; j.tomero.pos = puerta if u < BAJA_TOMERO else j.tomero.pos
	for q in BAJAN: if _pasa(antes, q[1], u):
		for c in h.amigos: if c.quien == q[0]: var va: Vector2 = j.mundo.saca(Vector2(-177.0, 40.4) + c.lugar, 0.35); c.planta(puerta + Vector2(0.44, 0.9) * (-1.2 if q[0] == "soldado" else 0.3), lado); c.position.y = 0.15; c.visible = true; c.apura = 2.4; c.anda(va); j.son.toca("puerta-abre", 0.35, c.pos)
	if _pasa(antes, BAJA_TOMERO, u): j.tomero.pos = puerta; j.tomero.position = Vector3(puerta.x, 0.15, puerta.y); j.tomero.visible = true; j.tomero.mira = lado; h.guia = Vector2(-177.0, 40.4)
## El motor queda largando vapor.
func humea(dt: float) -> void:
	_humo -= dt; if _humo > 0.0: return
	_humo = 0.09; var g := randf_range(0.42, 0.58); j.chispas.salta(Vector3(-181.9 + randf_range(-0.3, 0.3), 1.5, 40.2 + randf_range(-0.3, 0.3)), 1, Color(g, g, g * 1.06), 1.2, Vector3(0.1, 1.5, 0), 1.5, 3.4, -0.3)

# ---------- el cuadrúpedo ----------
func _corre_bicho(dt: float) -> void:
	if t < CORRE[0][0]: return
	bicho.visible = true
	if t >= GOLPE: if u < 90.0: _cae(t - GOLPE if u < 0.0 else CHOCA - GOLPE + u, dt); return
	var p := _donde(t); var d := (_donde(t + 0.05) - p); _alto = move_toward(_alto, maxf(0.0, j.mundo.piso(p.x, p.y)), dt * 2.0); bicho.position = Vector3(p.x, _alto + 0.12 * absf(sin(t * 12.0)), p.y); bicho.rotation = Vector3(0, lerp_angle(bicho.rotation.y, atan2(-d.y, d.x), minf(1.0, dt * 14.0)) if bicho.ahora == "corre" else atan2(-d.y, d.x), 0); bicho.anima("corre", clampf(d.length() / 0.05 / 7.0, 1.0, 2.2)); bicho.avanza(dt)
	_paso -= dt; if _paso <= 0.0: _paso = 0.16; j.chispas.salta(Vector3(p.x, 0.15, p.y), 2, Color("8a8478"), 1.2, Vector3(-d.normalized().x, 0.6, -d.normalized().y), 0.4, 1.8)
func _donde(q: float) -> Vector2:
	var l: Array = CORRE + [[GOLPE, _en(GOLPE) + _rumbo(GOLPE) * 2.7]]; q = clampf(q, l[0][0], GOLPE); var i := 0; while i < l.size() - 2 and q > l[i + 1][0]: i += 1
	var a: Array = l[i]; var b: Array = l[i + 1]; var w: float = (q - a[0]) / (b[0] - a[0]); var pre: Array = l[maxi(i - 1, 0)]; var pos: Array = l[mini(i + 2, l.size() - 1)]
	return (a[1] as Vector2).cubic_interpolate_in_time(b[1], pre[1] if i > 0 else a[1] * 2.0 - b[1], pos[1] if i < l.size() - 2 else b[1] * 2.0 - a[1], w, b[0] - a[0], pre[0] - a[0] if i > 0 else a[0] - b[0], pos[0] - a[0] if i < l.size() - 2 else 2.0 * (b[0] - a[0]))
## s: hace cuánto lo tocó. Rueda por arriba y queda tirado atrás.
func _cae(s: float, dt: float) -> void:
	var i := 0; while i < VUELA.size() - 2 and s > VUELA[i + 1][0]: i += 1
	var a: Array = VUELA[i]; var b: Array = VUELA[i + 1]; var k := clampf((s - a[0]) / (b[0] - a[0]), 0.0, 1.0); var q := minf(GOLPE + s, CAE); var p := _en(q) + _rumbo(GOLPE).slerp(_rumbo(q), 0.5) * lerpf(a[1], b[1], k); var r := _rumbo(GOLPE)
	p += r * 1.4 * (1.0 - exp(-maxf(0.0, s - 1.05) * 4.0)); bicho.position = Vector3(p.x, lerpf(a[2], b[2], smoothstep(0.0, 1.0, k)) + 0.02, p.y); bicho.rotation = Vector3(0, atan2(r.y, -r.x), 0); bicho.rotate_object_local(Vector3.BACK, lerpf(a[3], b[3], k)); bicho.avanza(dt)
	if s >= 1.05 and bicho.ahora != "muere": bicho.anima("muere", 2.0, 0.05, true); j.son.toca("golpe", 0.8, p); j.chispas.salta(Vector3(p.x, 0.2, p.y), 12, Color("8a8478"), 2.0, Vector3(r.x, 0.6, r.y), 0.6, 2.4)
func _vuelan(dt: float) -> void:
	for v in _vallas:
		if v.v == Vector3.ZERO: continue
		v.v.y -= 14.0 * dt; v.p += Vector2(v.v.x, v.v.z) * dt; v.y = maxf(0.0, v.y + v.v.y * dt); v.a += v.g * dt; v.c = minf(PI / 2, v.c + dt * 5.0); if v.y <= 0.0: v.v = v.v.move_toward(Vector3.ZERO, 16.0 * dt); v.g = move_toward(v.g, 0.0, 12.0 * dt)
		_pone_valla(v)
func _pone_valla(v: Dictionary) -> void: v.n.position = Vector3(v.p.x, v.y + (0.1 if v.c > 0.5 else 0.0), v.p.y); v.n.rotation = Vector3(0, v.a, 0); v.n.rotate_object_local(Vector3.BACK, v.c)
