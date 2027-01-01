class_name IsoHistoria
extends Node
## Lo que pasa en Tunuyán, igual que en el juego (pueblo.gd y casa.gd de src/godot-piso7, con los mismos diálogos), puesto en la vista isométrica.
## va: -1 aterriza, 0 el campo, 10 la tarde en la casa, 11 la cena, 12 la manada, 13 amanece, 14 ya sabe de la nafta, 15 vuelve con el bidón, 20 despega, 21 terminó.

const ENTRADAS := [{"n": "LA PIEZA", "adentro": Vector2(20.2, -31.7), "afuera": Vector2(20.3, -29.55)}, {"n": "LA COCINA", "adentro": Vector2(10.4, -31.7), "afuera": Vector2(10.4, -29.9)}, {"n": "LA PUERTA", "adentro": Vector2(12.6, -31.8), "afuera": Vector2(12.6, -29.95)}]
const AVION := Vector3(-34, 0, 82)
const HOGAR := Vector2(10.9, -36.3)
const ALACENA := Vector2(13.6, -36.5)
const RADIO := Vector2(19.0, -36.5)
const MESA := Vector2(13.9, -34.6)
const SILLAS := {"tomero": [Vector2(12.3, -35.3), Vector2(0, 1)], "vecino": [Vector2(11.25, -34.4), Vector2(1, 0)], "vecina": [Vector2(13.2, -33.6), Vector2(0, -1)], "nene": [Vector2(12.1, -33.55), Vector2(0, -1)]}
const TABLAS := Vector2(33.4, -39.5)
const LENA := Vector2(5.6, -29.7)
const AGUA := Vector2(32.6, -21.5)
const COMIDA := Vector2(35.0, -22.5)
const BIDON := Vector2(35.0, -35.6)
const CORRAL := Vector2(25.6, -21.4)
const PORTON := Vector2(20.0, -18.1)
const SECOS := [[Vector2(-27.5, 22.5), "vaca"], [Vector2(9.5, 12.4), "vaca"], [Vector2(33, 15), "vaca"], [Vector2(-24, 67), "vaca"], [Vector2(-58, 40), "vaca"], [Vector2(50, 12), "vaca"], [Vector2(70, -62), "vaca"], [Vector2(-8, 60), "oveja"], [Vector2(-9.6, 61.4), "oveja"], [Vector2(-40, 44), "oveja"], [Vector2(48, -20), "oveja"], [Vector2(34, 58), "oveja"]]
const COMIDAS := [Vector2(-45, 53), Vector2(50.5, -28), Vector2(76, -50)]
## Los lugares: dónde, desde cuán lejos se anuncia, el cartel, y dónde se vuelve a empezar.
const LUGARES := [[Vector2(2.4, 33), 6.0, "LA DIFUNTA CORREA", Vector2(0.5, 30.2)], [Vector2(-73, 27), 13.0, "EL PUESTO", Vector2(-62, 33)], [Vector2(68.5, 2), 11.0, "EL ALMACÉN", Vector2(60.5, 4.5)], [Vector2(80, 20), 12.5, "LA PLAZA", Vector2.ZERO], [Vector2(70, -62), 17.0, "LA TROPILLA", Vector2.ZERO], [Vector2(20, -17), 5.0, "LA CASA", Vector2(20, -13)]]
const TANDAS := [[0.32, ["poseido"]], [0.58, ["mujer", "poseido"]], [0.84, ["gordo", "poseido"]]]

var j: Node
var va := 0
var h := {"tapas": [0, 0, 0], "lena": 0, "agua": 0, "comida": 0} ## lo que se juntó
var tarde := 0.0
var fuego := 1.0
var aguanta := [1.0, 1.0, 1.0]
var tope := [1.0, 1.0, 1.0]
var le_dan := [false, false, false]
var vecino: IsoVecino
var vecina: IsoVecino
var nene: IsoVecino
var puestero: IsoVecino
var avioneta: IsoAvioneta
var tropilla: Array[IsoCaballo] = []
var mira_a: Variant = null ## la cámara va con esto en vez de con Tomero
var tiempo := 0.0
var _t := 0.0
var _suelto := ""
var _tirado: MeshInstance3D
var _tirado_en := Vector2.ZERO
var _cajones: Array = []
var _bebio := 0
var _paso_cena := 0
var _clava_t := 0.0
var _martilla := 0.0
var _golpe_t := 0.0
var _entra_t := [0.0, 0.0, 0.0]
var _se_van := -1.0
var _v := 0.0 ## la avioneta
var _suena := 0.0
var _humo := 0.0
var _hora := 0.0

func arma(juego: Node) -> void:
	j = juego; avioneta = IsoAvioneta.new(); j.vp.add_child(avioneta); avioneta.arma(j); var con := func(q: String, p: Vector2) -> IsoVecino: var g := IsoVecino.new(); j.vp.add_child(g); g.pone(j, q, p); return g
	vecino = con.call("vecino", Vector2(13, -33)); vecina = con.call("vecina", Vector2(14, -35)); nene = con.call("nene", Vector2(18, -34)); puestero = con.call("puestero", Vector2(-73.4, 23.6)); puestero.sube = 2.66
	for q in [Vector2(64, -58), Vector2(71, -55), Vector2(67, -66)]: var c := IsoCaballo.new(); c.j = j; j.vp.add_child(c); c.carga("zaino", IsoCaballo.REPITEN); c.casa = q; tropilla.append(c)
	for p: Vector2 in COMIDAS: var o: MeshInstance3D = j.mundo.cosa("cajon"); j.vp.add_child(o); o.position = Vector3(p.x, j.mundo.alto(p.x, p.y), p.y); _cajones.append(o)
	_tirado = MeshInstance3D.new(); _tirado.visible = false; j.vp.add_child(_tirado)

## Con sigilo se juega a pie o a caballo, en el campo y a la tarde en el patio. La noche de la casa no: ya saben que están adentro.
func hay_sigilo() -> bool: return va in [0, 10, 15]
## La primera vez que tiene uno cerca y todavía no lo vio: cómo se hace para que no lo vean.
func _explica() -> void:
	if hecho("sigilo") or not hay_sigilo() or j.tomero.montado or j.hud.hablando() or j.hud._ayuda_t > 0.0 or j.mundo.adentro(j.tomero.pos.x, j.tomero.pos.y): return
	if j.poseidos.any(func(z): return z.vivo() and not z.sabe and z.pos.distance_to(j.tomero.pos) < 13.0): j._hechos.sigilo = true; j.hud.ayuda(j.como_se_hace(), 11.0)
func hecho(k: String) -> bool: return j._hechos.has(k)
func sin_arma() -> bool: return va in [13, 14]
func quieta() -> bool: return va in [-1, 11, 20, 21] ## el jugador mira
func en_la_casa() -> bool: return va >= 10 and va <= 14
func di(k: String) -> Callable: return func() -> void: j.hud.decir(j.dialogos[k])

# ---------- por dónde va ----------
## Deja todo como corresponde a esa parte. Se usa al empezar, al volver de una derrota y al elegir en el menú.
func acomoda(cual: int) -> void:
	va = cual; _t = 0.0; _se_van = -1.0; _suelto = ""; _tirado.visible = false; _golpe_t = 0.0; _paso_cena = 0; _bebio = 0; fuego = 1.0; aguanta = [1.0, 1.0, 1.0]; tope = [1.0, 1.0, 1.0]; le_dan = [false, false, false]; _entra_t = [0.0, 0.0, 0.0]; mira_a = null; _clava_t = IsoAjustes.VECINO_CLAVA; _martilla = 0.0
	var M: IsoMundo = j.mundo; j.tomero.carga_cosa(""); j.tomero.visible = true
	for i in 3: tropilla[i].pos = tropilla[i].casa; tropilla[i].rumbo = 1.0 + i * 1.7; tropilla[i].v = 0.0; tropilla[i].visible = va < 10
	for i in 3: _cajones[i].visible = va < 10 and not hecho("comi%d" % i)
	avioneta.vueltas = 0.0; avioneta.cabeceo = IsoAvioneta.PARADA; avioneta.alabeo = 0.0; avioneta.piloto(false); avioneta.pone(AVION + Vector3(0, M.alto(AVION.x, AVION.z), 0)); _v = 0.0
	M.tranca("puerta", va < 13); M.tranca("porton", en_la_casa()); M.paso = Vector2(30.0, -17.4) if en_la_casa() else Vector2(20.0, -17.4)
	for g: IsoVecino in [vecino, vecina, nene]: g.visible = va < 15; g.pelea = false
	_hora = 0.0 if va < 11 else 2.0 if va < 13 else 3.0; j.son.para("fuego")
	match va:
		-1: j.tomero.visible = false; j.tomero.pos = Vector2(-33, 79); avioneta.piloto(true); avioneta.pone(Vector3(-90, 9, 82)); _v = 21.0; avioneta.cabeceo = 0.05
		10:
			tarde = minf(tarde, IsoAjustes.TARDE * 0.6); vecino.planta(Vector2(13.6, -32.6), Vector2(-1, 0)); vecina.planta(Vector2(14.6, -35.6), Vector2(-1, 0.4)); nene.planta(Vector2(18.9, -33.2), Vector2(0.3, 1), "caballito" if j.caballito else "quieto")
		11: _sienta()
		12: _a_aguantar(true); j.son.musica("res://musica/miedo.mp3", 0.4)
		13, 14: vecino.planta(Vector2(14.2, -32.0), Vector2(-0.6, -1)); vecina.planta(Vector2(14.7, -35.7), Vector2(-1, 0.4)); nene.planta(Vector2(18.9, -33.2), Vector2(0.3, 1)); j.despues(1.8, func(): if va == 13 and not hecho("tuRadio"): j._hechos.tuRadio = true; j.son.toca("radio", 0.6); di("tuRadio").call())
	if va in [-1, 0, 15, 20] : j.son.musica("res://musica/tunuyan.mp3", 0.32)
	elif va != 12: j.son.musica("", 0.0)
	_muestra()

## Las tablas, los vidrios, la puerta: según lo que se hizo.
func _muestra() -> void:
	var M: IsoMundo = j.mundo; var n := _hay_puerta_abierta(); M.muestra("puerta_abierta", n); M.muestra("puerta_cerrada", not n and aguanta[2] > 0.0); M.muestra("puerta_rota", aguanta[2] <= 0.0); M.muestra("mesada", h.tapas[2] > 0 and va in [11, 12] and aguanta[2] > 0.0); M.muestra("porton", en_la_casa()); M.muestra("bidon", not (j.tomero.lleva == "nafta" or _suelto == "nafta" or va >= 15))
	for i in 3:
		for k in 3: M.muestra("tapa%d%d" % [i, k], h.tapas[i] > k and aguanta[i] > 0.0 and va >= 10 and (i < 2 or va in [11, 12]))
		if i < 2: M.muestra("ventana%d" % i, aguanta[i] > 0.0); M.muestra("rota%d" % i, aguanta[i] <= 0.0)
func _hay_puerta_abierta() -> bool: return va >= 10 and aguanta[2] > 0.0 and not j.mundo.cerrada("puerta")

func guarda() -> void: j._guarda.va = va; j._guarda.h = h.duplicate(true); j._guarda.tarde = tarde; j.anota()

func avanza(dt: float) -> void:
	tiempo += dt; _golpe_t = maxf(0.0, _golpe_t - dt); _suena -= dt; _humo -= dt
	for g: IsoVecino in [vecino, vecina, nene, puestero]: if g.visible and g.pos.distance_to(j.tomero.pos) < 34.0: g.avanza(dt)
	_explica(); _la_tropilla(dt); _la_avioneta(dt); var meta := _hora
	match va:
		0: _el_campo(dt)
		10: _la_tarde(dt); meta = pow(clampf(tarde / IsoAjustes.TARDE, 0.0, 1.0), 1.6) * 1.25
		11: _la_cena(dt); meta = 2.0
		12: _la_noche(dt); meta = 2.0
	_hora = meta; j.mundo.hora(_hora); j.mundo.casa_prendida(fuego if va in [11, 12] else 0.35)
	if va in [11, 12] and fuego > 0.0: j.son.sigue("fuego", 0.22 + 0.15 * fuego)
	if _humo < 0.0 and j.tomero.pos.distance_to(Vector2(11, -36)) < 26.0 and va < 15: _humo = 0.16; var q: Array = j.mundo.mapa.lugares.chimenea; j.chispas.salta(Vector3(q[0], q[1], q[2]), 1, Color("b8b0ac") if va < 11 or va > 12 else Color("6c7088"), 0.5, Vector3(0.7, 1.2, 0.1), 2.6, 3.2, -0.25)

# ---------- el campo ----------
func _el_campo(_dt: float) -> void:
	var p: Vector2 = j.tomero.pos
	for i in LUGARES.size():
		var q: Array = LUGARES[i]
		if p.distance_to(q[0]) < q[1] and not hecho("lugar%d" % i):
			j._hechos["lugar%d" % i] = true; j.hud.cartel(q[2])
			if q[3] != Vector2.ZERO: j._guarda.pos = q[3]; j._guarda.caballo = q[3] + Vector2(2.4, 1.5)
			if i == 5: j.tomero.vida = IsoAjustes.VIDAS; j.despues(3.0, j.hud.ayuda.bind("Golpeá la puerta.", 5.0))
	if not hecho("tuArriba") and p.distance_to(Vector2(-73, 25)) < 16.0: j._hechos.tuArriba = true; di("tuArriba").call()
	puestero.hace = "agita" if _hay_en_el_puesto() else "habla" if j.hud.quien() == "PUESTERO" else "quieto" if p.distance_to(puestero.pos) < 9.0 else "mirando"; if p.distance_to(puestero.pos) < 18.0: puestero.mirar(p)
	if not hecho("tuManada"):
		var z: IsoPoseido = j._cercano(17.0); if z and z.grupo in ["manada", "plaza"] and z.manso(): j.dice("tuManada"); j.despues(2.5, j.hud.ayuda.bind("Al paso no te oyen. El trote los despierta de a poco, y el galope enseguida.", 7.0))
	var b: Array = j.mundo.mapa.lugares.bebedero
	if j.tomero.montado and not hecho("tuHuele") and j.caballo.v < 0.1 and p.distance_to(Vector2(b[0], b[2])) < 3.0: j._hechos.tuHuele = true; j.caballo.haga("agacha"); j.despues(1.6, func(): j.caballo.haga("cabecea"); j.son.toca("bufido", 0.7); di("tuHuele").call())
func _hay_en_el_puesto() -> bool: return j.poseidos.any(func(z): return z.vivo() and z.pos.distance_to(puestero.pos) < 9.0)
func _los_siguen() -> bool: return j.poseidos.any(func(z): return z.vivo() and not z.manso() and z.pos.distance_to(j.tomero.pos) < 11.0)

func _la_tropilla(dt: float) -> void: ## pastan; si algo pasa corriendo cerca, corren un rato
	for c in tropilla:
		if not c.visible or c.pos.distance_to(j.tomero.pos) > 46.0: continue
		var d: Vector2 = c.pos - j.tomero.pos; var rapido: float = j.caballo.v if j.tomero.montado else j.tomero.v.length()
		if c.corre <= 0.0 and d.length() < 11.0 and rapido > 3.2: c.corre = randf_range(4.0, 6.5); c.huye = d.normalized().rotated(randf_range(-0.4, 0.4)); j.son.toca("relincho" if randf() < 0.4 else "bufido", 0.6, c.pos)
		c.corre -= dt; var lejos: Vector2 = c.casa - c.pos
		if c.corre > 0.0: # no se van del potrero
			var a: Vector2 = c.huye; var k := Vector2(clampf(c.pos.x, 52.0, 86.0), clampf(c.pos.y, -84.0, -46.0)); if k != c.pos: a = (Vector2(69, -65) - c.pos).normalized().rotated(0.6); c.huye = a
			c.manda(a, 2, dt)
		elif lejos.length() > 9.0: c.manda(lejos.normalized(), 0, dt)
		else: c.solo(dt)
		c.avanza(dt)

# ---------- la avioneta ----------
func _la_avioneta(dt: float) -> void:
	var y0: float = j.mundo.alto(clampf(avioneta.position.x, -92, 92), 82)
	if va == -1: # baja con el tanque seco: tose, se apaga y se queda
		_t += dt; var p := avioneta.position; var en_tierra := p.y - y0 < 0.05; _v = maxf(0.0, _v - dt * (7.2 if en_tierra else 0.4)) if p.x < AVION.x - 0.3 else 0.0
		if en_tierra: _v = maxf(_v, minf(6.0, (AVION.x - p.x) * 0.9 + 0.3)) if p.x < AVION.x - 0.1 else 0.0
		avioneta.vueltas = maxf(0.0, 40.0 - _t * 9.0); p.x = minf(AVION.x, p.x + _v * dt); p.y = maxf(y0, p.y - dt * clampf((p.y - y0) * 1.7, 0.7, 4.6)); avioneta.cabeceo = move_toward(avioneta.cabeceo, IsoAvioneta.PARADA, dt * 0.06) if en_tierra else 0.05; avioneta.pone(p); mira_a = p + Vector3(1.5, 0.6, 0)
		if _suena < 0.0 and _t < 4.0: _suena = 1.15; j.son.toca("avioneta-tose", 0.7)
		if p.x >= AVION.x - 0.12 and _t > 3.0 and not hecho("llego"): j._hechos.llego = true; j.despues(0.9, _baja)
		avioneta.avanza(dt, _v)
	elif va == 20:
		_t += dt; avioneta.vueltas = minf(62.0, _t * 16.0); if _t > 3.6: _v = minf(_v + 5.2 * dt, 24.0)
		var p := avioneta.position; p.x += _v * dt; var sube := maxf(0.0, _v - 17.5); p.y = maxf(p.y + sube * dt * 0.62, y0) if _v > 17.5 else y0; avioneta.cabeceo = lerpf(IsoAvioneta.PARADA, 0.0, smoothstep(6.0, 14.0, _v)) + 0.16 * smoothstep(17.0, 21.0, _v); avioneta.pone(p); mira_a = p + Vector3(1.5, 0.6, 0)
		j.son.sigue("avioneta-vuela", clampf(_t * 0.16, 0.0, 0.55)); avioneta.avanza(dt, _v)
		if p.x > 84.0 and va == 20: va = 21; j.fin()
	else:
		if va == 21: avioneta.position += Vector3(_v, 4.0, 0) * dt
		avioneta.avanza(dt, 0.0)
func _baja() -> void:
	va = 0; j._guarda.va = 0; mira_a = null; avioneta.piloto(false); j.tomero.visible = true; j.tomero.pos = Vector2(-33, 79.4); j.son.toca("golpe", 0.4); j.tomero.mira = Vector2(0.3, 1); var falta: float = maxf(0.0, 5.4 - j.hud._cap_t); j.despues(falta, j.dice.bind("tuBaja")); j.despues(falta + 5.0, j._primera) # primero termina el título
func despega() -> void: j.caballo.pos = Vector2(-35.5, 73.5); j.caballo.rumbo = 1.2; j.caballo.v = 0.0; va = 20; _t = 0.0; _v = 0.0; j.tomero.visible = false; avioneta.piloto(true); j.son.toca("avioneta-arranca", 0.8); j.son.musica("res://musica/vuelo.mp3", 0.4)

# ---------- la tarde ----------
func _falta() -> bool: return h.tapas.any(func(n): return n < 3) or h.lena < 2 or h.agua < 2 or h.comida < 2
func cuenta() -> String: return "LEÑA %d · AGUA %d · COMIDA %d" % [h.lena, h.agua, h.comida]
func _agarra(que: String) -> void: j.tomero.hacer("agacha", 0.5, func(): j.tomero.carga_cosa(que); _suelto = ""; _tirado.visible = false; j.son.toca("agarra", 0.7); _muestra())
func _deja(que: String) -> void:
	j.tomero.carga_cosa(""); h[que] += 1; j.son.toca("golpe" if que == "lena" else "agarra", 0.6); j.hud.ayuda(cuenta(), 3.0); guarda()
	if que == "agua" and not hecho("tuAgua"): vecina.mirar(j.tomero.pos); j.despues(0.5, j.dice.bind("tuAgua"))
func se_le_cae() -> void:
	_suelto = j.tomero.lleva; if _suelto == "": return
	_tirado.mesh = j.mundo.cosa(_suelto).mesh; for i in _tirado.mesh.get_surface_count(): _tirado.set_surface_override_material(i, j.mundo.objetos["cosa_" + _suelto].get_surface_override_material(i))
	_tirado_en = j.tomero.pos + j.tomero.mira * 0.55; _tirado.position = Vector3(_tirado_en.x, j.mundo.piso(_tirado_en.x, _tirado_en.y) + 0.12, _tirado_en.y); _tirado.visible = true; j.tomero.carga_cosa(""); j.son.toca("golpe", 0.5)
func _tapia(i: int) -> void:
	j.tomero.carga_cosa("")
	if i == 2: h.tapas[2] += 1; j.son.toca("golpe", 0.7); j.hud.ayuda("PARA LA PUERTA · %d DE 3" % h.tapas[2], 3.0); guarda(); return
	j.tomero.mira = Vector2(0, 1); for k in 3: j.despues(0.2 + k * 0.62, func(): if j.tomero.ahora == "clava": j.son.toca("martillo", 0.7))
	j.tomero.hacer("clava", IsoAjustes.CLAVA, func(): h.tapas[i] = mini(3, h.tapas[i] + 1); aguanta[i] = minf(1.0, aguanta[i] + 0.3); j.hud.ayuda("%s · %d DE 3" % [ENTRADAS[i].n, h.tapas[i]], 3.0); guarda(); _muestra())

func _la_tarde(dt: float) -> void:
	if j.hud.hablando() and tarde <= 0.0: return
	var antes := tarde; tarde += dt; var a := IsoAjustes.TARDE
	for q in TANDAS: if antes < a * q[0] and tarde >= a * q[0]: _larga(q[1])
	if antes < a * 0.58 and tarde >= a * 0.58: j.hud.ayuda("BAJA EL SOL", 4.0); j.son.toca("grito-lejos", 0.6)
	if antes < a * 0.84 and tarde >= a * 0.84: j.hud.ayuda("QUEDA POCA LUZ", 4.0)
	_la_puerta(); _clava_el_vecino(dt)
	var hay: bool = j.mundo.adentro(j.tomero.pos.x, j.tomero.pos.y) != 1 and j.poseidos.any(func(z): return z.vivo() and z.pos.distance_to(j.tomero.pos) < 10.0)
	if tarde >= a or (not _falta() and not hay and j.tomero.lleva == "" and j.tomero.estado == "libre"):
		if j.tomero.estado == "agarrado": return
		va = 11; _t = 0.0; j.tomero.carga_cosa(""); j.hud.decir(j.dialogos["tuListo" if tarde < a else "tuAdentro"]); j.funde(_entra_la_noche)
func _larga(cuales: Array) -> void:
	for i in cuales.size(): var z := IsoPoseido.new(); j.vp.add_child(z); z.pone(j, cuales[i], Vector2(29.0 + i * 1.3, -8.0 - i * 1.6), "tarde"); j.poseidos.append(z); z._duda(); z._busca = Vector2(24, -26) + Vector2.from_angle(randf() * TAU) * 2.5 # oyeron los martillazos: vienen a ver, sin saber dónde está
	j.son.toca("grune", 0.7, Vector2(29, -14))
## La puerta se abre cuando él se arrima y se cierra atrás suyo.
func _la_puerta() -> void:
	var c: bool = j.mundo.cerrada("puerta"); var cerca: bool = j.tomero.pos.distance_to(Vector2(12.6, -30.7)) < (1.35 if c else 1.9)
	if c == cerca: j.mundo.tranca("puerta", not cerca); j.son.toca("puerta-abre" if cerca else "puerta-cierra", 0.6, Vector2(12.6, -30.7)); _muestra()
func _clava_el_vecino(dt: float) -> void:
	if _martilla > 0.0:
		_martilla -= dt; if fmod(_martilla, 0.62) < dt: j.son.toca("martillo", 0.5, vecino.pos)
		if _martilla <= 0.0: var i := 0 if vecino.pos.x > 15.6 else 1; h.tapas[i] = mini(3, h.tapas[i] + 1); vecino.hace = "quieto"; _muestra()
		return
	_clava_t -= dt; if _clava_t > 0.0 or vecino.yendo(): return
	_clava_t = IsoAjustes.VECINO_CLAVA; var i := 0 if h.tapas[0] <= h.tapas[1] else 1; if h.tapas[i] >= 3: return
	vecino.anda(ENTRADAS[i].adentro + Vector2(0.4, 0.25), false, func(): vecino.mira = Vector2(0, 1); vecino.hace = "martilla"; _martilla = 3.6)

# ---------- la cena ----------
func _entra_la_noche() -> void:
	for z in j.poseidos: z.queue_free()
	j.poseidos.clear(); h.tapas[2] = maxi(1, h.tapas[2]); j._guarda.pos = Vector2(13.6, -33.0); acomoda(11); guarda() # el vecino cruza la mesada
func _sienta() -> void:
	for g: IsoVecino in [vecino, vecina, nene]: g.planta(SILLAS[g.quien][0], SILLAS[g.quien][1], "come")
	var T: IsoTomero = j.tomero; T.pos = SILLAS.tomero[0]; T.mira = SILLAS.tomero[1]; T.v = Vector2.ZERO; T.hacer("come", 9999.0)
func _la_cena(dt: float) -> void:
	_t += dt; if j._fundiendo or j.hud.hablando(): return
	if _t < 17.0 and _t > 1.0 and fmod(_t, 5.6) < dt: j.son.toca("bufido", 0.28) # todavía se lo oye, afuera
	var pasos := [[1.4, "tuCenaManso" if hecho("tuManso") else "tuCena" if h.comida > 0 else "tuCenaPoca"], [7.0, "tuMesa"], [13.0, "tuDuerme"], [20.0, "tuCallo"]]
	if _paso_cena < 4 and _t > pasos[_paso_cena][0]:
		var k: String = pasos[_paso_cena][1]; _paso_cena += 1; if k == "tuDuerme": nene.hace = "duerme"; vecina.hace = "sentado"
		di(k).call()
	elif _paso_cena == 4 and _t > 21.5: _paso_cena = 5; _golpean(2, 1.0); j.despues(1.1, _empieza_la_manada)

# ---------- la manada ----------
func _empieza_la_manada() -> void:
	va = 12; _t = 0.0; j.tomero.vida = mini(IsoAjustes.VIDAS, j.tomero.vida + 2 * h.comida); j.tomero.estado = "libre"; j.tomero._luego = Callable(); _a_aguantar(false); j.son.musica("res://musica/miedo.mp3", 0.4); j.son.toca("grito-lejos", 0.8); j.hud.cartel("QUE NO ENTREN"); j.hud.ayuda("Sostené las entradas con el cuerpo y no dejes que se apague el fuego.", 8.0); j._guarda.pos = Vector2(13.9, -33.2); guarda()
func _a_aguantar(ya: bool) -> void:
	if ya: vecino.planta(Vector2(13.4, -32.2)); vecina.planta(Vector2(14.9, -36.9), Vector2(-1, 0.6), "tapa"); nene.planta(Vector2(14.95, -36.1), Vector2(-1, 0.4), "tapa")
	else: vecino.anda(Vector2(13.4, -32.2), true); vecina.anda(Vector2(14.9, -36.9), true, func(): vecina.mira = Vector2(-1, 0.6)); vecina.hace = "tapa"; nene.anda(Vector2(14.95, -36.1), true, func(): nene.mira = Vector2(-1, 0.4)); nene.hace = "tapa"
	vecino.hace = "guardia"; vecino.pelea = true
func _golpean(i: int, vol: float) -> void: _golpe_t = 0.35; j.son.toca("portazos", vol, ENTRADAS[i].adentro); if j.tomero.pos.distance_to(ENTRADAS[i].adentro) < 6.0: j.sacude(1.6 * vol)
func _golpeadas() -> Array: return [2] if _t < 13.0 else [0, 2] if _t < 30.0 else [1, 0] if _t < 48.0 else [1, 2] if _t < 62.0 else [0, 1, 2]
func adentro() -> Array: return j.poseidos.filter(func(z): return z.vivo() and z.entrada < 0 and j.mundo.adentro(z.pos.x, z.pos.y) == 1)
func _la_noche(dt: float) -> void:
	if j._muerto > 0.0: return
	if _se_van >= 0.0: _se_van_yendo(dt); return
	var antes := _t; _t += dt; var habia := fuego > 0.0; fuego = maxf(0.0, fuego - dt / IsoAjustes.FUEGO); if habia and fuego <= 0.0: j.hud.ayuda("SE APAGÓ EL FUEGO", 4.0)
	var ya := _golpeadas(); var oscuro := 1.0 if fuego > 0.0 else IsoAjustes.SIN_FUEGO
	for i in 3:
		le_dan[i] = i in ya and aguanta[i] > 0.0
		if le_dan[i]: aguanta[i] = maxf(0.0, aguanta[i] - dt * oscuro / (IsoAjustes.AGUANTA + IsoAjustes.TABLA * h.tapas[i])); if aguanta[i] <= 0.0: _cede(i)
	if int(antes / 1.6) != int(_t / 1.6):
		var l := range(3).filter(func(i): return le_dan[i]); if not l.is_empty(): _golpean(l[int(_t / 1.6) % l.size()], 0.75)
	_afuera(); _entran(dt)
	if not vecino.pelea: vecino.pelea = true
	if not vecino.yendo() and vecino._pega < 0.0: # se pone contra la puerta mientras aguante
		var ahi: bool = le_dan[2]; vecino.hace = "aguanta" if ahi and vecino.pos.distance_to(Vector2(13.1, -31.6)) < 0.3 else "guardia"
		if ahi and vecino.pos.distance_to(Vector2(13.1, -31.6)) > 0.3: vecino.anda(Vector2(13.1, -31.6), true, func(): vecino.mira = Vector2(0, 1))
		elif not ahi and adentro().is_empty(): vecino.mira = Vector2(0, 1)
		elif not ahi: var z: IsoPoseido = adentro()[0]; if vecino.pos.distance_to(z.pos) > 1.5: vecino.anda(z.pos + (vecino.pos - z.pos).normalized() * 1.1, true)
	for k in IsoAjustes.SE_ASUSTA: if antes < k and _t >= k: j.son.toca("caballo-asustado", 0.5)
	if _t >= IsoAjustes.NOCHE: _se_van = 0.0; j.son.toca("trompeta", 0.7); j.sacude(1.5); le_dan = [false, false, false]
## Afuera siempre hay unos cuantos, repartidos en lo que golpean.
func _afuera() -> void:
	var l: Array = j.poseidos.filter(func(z): return z.vivo() and z.entrada >= 0); var ya := _golpeadas()
	for z in l: if not z.entrada in ya and aguanta[z.entrada] > 0.0 and z.estado in ["golpea", "va"]: var e: int = ya[randi() % ya.size()]; z.manda(ENTRADAS[e].afuera + Vector2(randf_range(-0.7, 0.7), randf_range(0.0, 0.7)), e)
	if l.size() < 7: var e: int = ya[randi() % ya.size()]; var z := IsoPoseido.new(); j.vp.add_child(z); var de := Vector2(randf_range(5.0, 25.0), randf_range(-23.5, -19.5)); z.pone(j, ["poseido", "mujer", "poseido", "gordo", "mujer", "viejita"].pick_random(), j.mundo.saca(de, 0.4), "horda"); z.manda(ENTRADAS[e].afuera + Vector2(randf_range(-0.7, 0.7), randf_range(0.0, 0.7)), e); j.poseidos.append(z)
	for z in j.poseidos.duplicate(): if not z.vivo() and z.t > 14.0: j.poseidos.erase(z); z.queue_free()
func _cede(i: int) -> void:
	aguanta[i] = 0.0; le_dan[i] = false; _entra_t[i] = 0.6; j.sacude(4.0); j.son.toca("madera" if i == 2 else "vidrio", 1.0, ENTRADAS[i].adentro); j.hud.ayuda(["¡ENTRAN POR LA PIEZA!", "¡ENTRAN POR LA COCINA!", "¡CEDIÓ LA PUERTA!"][i], 4.0); if i == 2: j.mundo.tranca("puerta", false)
	var p: Vector2 = ENTRADAS[i].adentro; j.chispas.salta(Vector3(p.x, 1.4, p.y + 0.8), 26, Color("a87c4c") if i == 2 else Color("a8c8d8"), 3.6, Vector3(0, 0.4, -1), 2.0, 1.6); _muestra()
func _entran(dt: float) -> void:
	for i in 3:
		if aguanta[i] > 0.0: continue
		_entra_t[i] -= dt; if _entra_t[i] > 0.0: continue
		_entra_t[i] = IsoAjustes.CADA * randf_range(0.85, 1.15) * (1.0 if fuego > 0.0 else 0.7); if adentro().size() >= IsoAjustes.JUNTOS: continue
		var l: Array = j.poseidos.filter(func(z): return z.vivo() and z.entrada == i and z.estado in ["golpea", "va"] and z.pos.distance_to(ENTRADAS[i].afuera) < 2.6)
		if not l.is_empty(): l[0].entra(); continue
		_entra_t[i] = 0.8; var f: Array = j.poseidos.filter(func(z): return z.vivo() and z.entrada >= 0 and z.estado in ["golpea", "va"])
		if not f.is_empty(): f[0].manda(ENTRADAS[i].afuera, i)
## Suena la trompeta, muy lejos, y se dan vuelta todos a la vez.
func _se_van_yendo(dt: float) -> void:
	var antes := _se_van; _se_van += dt
	if antes < 0.9 and _se_van >= 0.9:
		j.mundo.tranca("puerta", false); vecino.hace = "guardia"; vecino.pelea = false
		if j.tomero._agarra: j.tomero._agarra.suelta(-j.tomero.mira); j.tomero._agarra = null; j.tomero.estado = "libre"
		for z in j.poseidos: if z.vivo(): z.manda(Vector2(randf_range(27, 33), -6), -1)
	if antes < 7.0 and _se_van >= 7.0: j.funde(_amanece)
func se_fue(z: IsoPoseido) -> void: j.poseidos.erase(z); z.queue_free()
func _amanece() -> void:
	for z in j.poseidos: z.queue_free()
	j.poseidos.clear(); var rotas := aguanta.duplicate(); j.tomero.vida = maxi(j.tomero.vida, IsoAjustes.VIDAS - 2); j.tomero.estado = "libre"; j.tomero.pos = Vector2(13.4, -33.0); j.tomero.mira = Vector2(0.4, -1); acomoda(13); aguanta = rotas; aguanta[2] = 1.0; _muestra(); j._guarda.pos = j.tomero.pos; guarda()
func _echa() -> void: h.lena -= 1; j.tomero.mira = Vector2(-0.3, -1); j.tomero.hacer("agacha", 0.7, func(): fuego = 1.0; j.son.toca("golpe", 0.6); j.chispas.salta(Vector3(10.7, 1.0, -36.6), 16, Color("ffa040"), 1.6, Vector3(0, 1.6, 0.4), 0.8, 1.0, -0.4))
func _toma() -> void: _bebio += 1; j.tomero.vida = mini(IsoAjustes.VIDAS, j.tomero.vida + 2); j.son.toca("agarra", 0.7)
func raciones() -> int: return h.agua + h.comida - _bebio
## Pone el cuerpo contra la entrada: aguanta un rato más, pero cada vez menos.
func _sostiene(i: int) -> void: j.son.toca("golpe", 0.5); j.tomero.mira = Vector2(0, 1); j.tomero.hacer("aguanta", 1.0, func(): if aguanta[i] > 0.0: tope[i] = maxf(0.3, tope[i] - IsoAjustes.CEDE); aguanta[i] = clampf(aguanta[i] + IsoAjustes.SOSTIENE, 0.0, tope[i]))

# ---------- lo que se puede hacer: [dónde se escribe, desde cuán cerca, qué dice, qué pasa] ----------
func _p(q: Vector2, y := 1.6) -> Vector3: return Vector3(q.x, j.mundo.piso(q.x, q.y) + y, q.y)
func _una(k: String, si: Callable) -> Callable: return func() -> void: j._hechos[k] = true; si.call()
func lugares() -> Array:
	var T: IsoTomero = j.tomero; var l := []; var q: Dictionary = j.mundo.mapa.lugares; var que := T.lleva
	if quieta() or _se_van >= 0.0: return l
	if T.montado: return [] if j.caballo.v > 0.6 else ([[_p(Vector2(AVION.x, 79.6), 2.4), 4.5, "CARGAR NAFTA", _carga_nafta]] if va == 15 and T.pos.distance_to(Vector2(AVION.x, 80)) < 5.5 else [[j.caballo.position + Vector3(0, 2.6, 0), 9.0, "BAJAR", j.boton.bind("monta")]])
	if va == 0 or va == 15:
		l.append([j.caballo.position + Vector3(0, 2.2, 0), 2.1, "MONTAR", j.boton.bind("monta")]); l.append([_p(Vector2(AVION.x, 79.8), 2.2), 3.2, "CARGAR NAFTA" if va == 15 else "AVIONETA", _carga_nafta if va == 15 else di("tuAvioneta")])
		l.append([Vector3(q.difunta[0], q.difunta[1] + 2.3, q.difunta[2]), 2.5, "MIRAR", func(): di("tuErmitaOtra" if hecho("tuErmita") else "tuErmita").call(); if not hecho("tuErmita"): j._hechos.tuErmita = true; T.vida = mini(IsoAjustes.VIDAS, T.vida + 2)])
		l.append([Vector3(q.bebedero[0], q.bebedero[1] + 1.0, q.bebedero[2]), 1.9, "MIRAR", di("tuBebedero")])
		for s in SECOS: l.append([_p(s[0], 1.0), 1.8, "MIRAR", di("tuOveja") if s[1] == "oveja" else func(): di("tuVacaOtra" if hecho("tuVaca") else "tuVaca").call(); j._hechos.tuVaca = true])
	if va == 0:
		l.append([_p(Vector2(68.5, -2.7), 2.4), 1.9, "GOLPEAR", _el_almacen])
		if not hecho("tuCajones"): l.append([_p(Vector2(65.4, 10.5)), 2.2, "REVISAR", func(): j.dice("tuCajones"); T.vida = mini(IsoAjustes.VIDAS, T.vida + 2); j.son.toca("agarra", 0.7)])
		if not hecho("tuCarro"): l.append([_p(Vector2(83.6, 8.8)), 2.5, "REVISAR", func(): j._hechos.tuCarro = true; di("tuCajones").call(); T.cartuchos += 6; j.botiquines += 1; j.son.toca("casquillo", 0.7); j.hud.ayuda("+6 CARTUCHOS Y UN BOTIQUÍN", 4.0)])
		for i in 3: if not hecho("comi%d" % i): l.append([_p(COMIDAS[i], 1.2), 1.6, "COMER", _una("comi%d" % i, func(): _cajones[i].visible = false; T.vida = mini(IsoAjustes.VIDAS, T.vida + 2); j.son.toca("agarra", 0.7))])
		if not _hay_en_el_puesto(): l.append([puestero.position + Vector3(0, 2.2, 0), 5.0, "HABLAR", _el_puestero])
		if T.pos.y < -17.4: l.append([_p(Vector2(12.6, -30.3), 2.3), 1.7, "GOLPEAR", _golpea_la_puerta])
		return l
	var libre_ := que == ""; if _suelto and libre_: l.append([_tirado.position + Vector3(0, 0.8, 0), 1.3, "LEVANTAR", _agarra.bind(_suelto)])
	match va:
		10:
			if que == "tablas": for i in 3: if h.tapas[i] < 3: l.append([_p(ENTRADAS[i].adentro, 2.0), 1.35 if i != 2 else 0.95, "DEJAR" if i == 2 else "CLAVAR", _tapia.bind(i)])
			if que in ["lena", "agua", "comida"]: l.append([_p(HOGAR if que == "lena" else ALACENA, 1.9), 2.1, "DEJAR", _deja.bind(que)])
			if libre_:
				l.append([_p(ALACENA, 2.2), 0.9, "ALMANAQUE", di("tuAlmanaque")]); l.append([_p(RADIO, 1.5), 1.4, "RADIO", func(): j.son.toca("radio", 0.5); di("tuRadioMuda").call()]); l.append([vecina.position + Vector3(0, 2, 0), 1.3, "HABLAR", di("tuVecina")]); l.append([_p(Vector2(9.2, -22.6)), 1.6, "BOMBA", func(): j.son.toca("chapoteo", 0.8); di("tuBomba").call()]); l.append([_p(PORTON), 1.6, "PORTÓN", di("tuPorton")])
				for e in [[LENA, "lena", "LEÑA"], [AGUA, "agua", "AGUA"], [COMIDA, "comida", "COMIDA"]]: if h[e[1]] < 2 and _suelto != e[1]: l.append([_p(e[0]), 1.5, e[2], _agarra.bind(e[1])])
				if h.tapas.any(func(n): return n < 3) and _suelto != "tablas": l.append([_p(TABLAS), 2.4, "TABLAS", _agarra.bind("tablas")])
		12:
			for i in 3: if aguanta[i] > 0.0 and aguanta[i] < tope[i] - 0.05: l.append([_p(ENTRADAS[i].adentro, 2.0), 1.5, "SOSTENER", _sostiene.bind(i)])
			if fuego < 0.7: l.append([_p(HOGAR, 2.0), 2.1, "ECHAR LEÑA" if h.lena > 0 else "HOGAR", _echa if h.lena > 0 else di("tuSinLena")])
			if raciones() > 0 and T.vida < IsoAjustes.VIDAS: l.append([_p(MESA, 1.6), 1.2, "TOMAR ALGO", _toma])
		13, 14:
			if que == "nafta": l.append([j.caballo.position + Vector3(0, 2.2, 0), 2.3, "MONTAR", _monta_con_nafta]); return l
			l.append([vecino.position + Vector3(0, 2.1, 0), 1.5, "HABLAR", _nafta]); l.append([_p(ALACENA, 2.2), 0.9, "ALMANAQUE", di("tuAlmanaqueOtro")]); l.append([_p(RADIO, 1.5), 1.4, "RADIO", di("tuRadioOtra")]); l.append([j.caballo.position + Vector3(0, 2.2, 0), 2.1, "CABALLO", di("tuNaftaOtra" if va == 14 else "tuAvioneta")])
			if not hecho("tuRegalo"): l.append([vecina.position + Vector3(0, 2, 0), 1.4, "HABLAR", _regalo])
			if va == 14 and _suelto != "nafta": l.append([_p(BIDON, 1.1), 1.6, "LLEVAR", _agarra.bind("nafta")])
	return l

func _el_almacen() -> void: j.son.toca("portazo", 0.4); var otra := hecho("tuAlmacen"); j._hechos.tuAlmacen = true; j.despues(0.8, di("tuAlmacenOtra" if otra else "tuAlmacen"))
func _el_puestero() -> void:
	if hecho("tuManso"): di("tuPuesteroOtra").call(); return
	j._hechos.tuManso = true; di("tuPuestero").call(); j.al_callar(func(): j.tomero.cartuchos += 6; j.son.toca("agarra", 0.7); j.hud.ayuda("+6 CARTUCHOS", 4.0))
func _golpea_la_puerta() -> void:
	if _los_siguen(): j.hud.ayuda("Con ellos atrás, no van a abrir.", 4.0); return
	j.son.toca("portazo", 0.5); j.tomero.mira = Vector2(0, -1)
	j.despues(0.9, func(): j.mundo.tranca("puerta", false); va = 10; _muestra(); vecino.planta(Vector2(12.6, -31.6)); j.son.toca("puerta-abre", 0.8); di("tuPuerta").call(); j.al_callar(func(): j.funde(empieza_la_tarde)))
func empieza_la_tarde() -> void:
	for z in j.poseidos: z.queue_free()
	j.poseidos.clear(); tarde = 0.0; h = {"tapas": [0, 0, 0], "lena": 0, "agua": 0, "comida": 0}; if j.tomero.montado: j.tomero.monta(false)
	j.caballo.pos = CORRAL; j.caballo.rumbo = 0.6; j.caballo.v = 0.0; j.caballo.viene = false; j.tomero.pos = Vector2(12.8, -33.0); j.tomero.mira = Vector2(0.7, 0.5); j.tomero.vida = IsoAjustes.VIDAS; acomoda(10); j._guarda = {"pos": j.tomero.pos, "caballo": CORRAL}; guarda()
	j.despues(1.4, func(): j.hud.decir((j.dialogos.tuCaballito if j.caballito else []) + j.dialogos.tuTarde); j.al_callar(func(): j.hud.cartel("ANTES DE QUE CAIGA EL SOL"); j.hud.ayuda("Afuera hay tablas en el galpón, leña contra la casa, y agua y comida en la rural. Se lleva una cosa por vez, y no alcanza el tiempo para todo.", 11.0)))
func _regalo() -> void: vecina.mirar(j.tomero.pos); vecina.anima("da", 1.0, 0.1, true); j._hechos.tuRegalo = true; j.tomero.cartuchos += 6; j.botiquines += 1; j.son.toca("agarra", 0.7); di("tuRegalo").call(); j.al_callar(j.hud.ayuda.bind("+6 CARTUCHOS Y UN BOTIQUÍN", 4.0))
func _nafta() -> void:
	vecino.mirar(j.tomero.pos); if va == 14: di("tuNaftaOtra").call(); return
	vecino.mira = Vector2(1, -0.4); vecino.hace = "senala"; di("tuNafta").call(); j.al_callar(func(): vecino.hace = "quieto"; va = 14; guarda(); _muestra())
func _monta_con_nafta() -> void:
	j.tomero.carga_cosa(""); va = 15; j.mundo.tranca("porton", false); j.mundo.paso = Vector2(20, -17.4); _muestra(); j.tomero.monta(true); nene.planta(Vector2(18.0, -25.5), Vector2(1, 0.6)); nene.anda(j.caballo.pos + Vector2(-1.9, -0.6), true, func(): nene.mirar(j.tomero.pos); nene.hace = "saluda"; di("tuChau").call(); j.al_callar(func(): j.son.musica("res://musica/tunuyan.mp3", 0.32); j.hud.ayuda("Volvé a la avioneta.", 6.0)))
	j._guarda.pos = CORRAL + Vector2(-1.6, 0); j._guarda.caballo = CORRAL; guarda()
func _carga_nafta() -> void:
	if j.tomero.montado: j.tomero.monta(false)
	j.tomero.pos = Vector2(AVION.x - 0.2, 79.7); j.tomero.mira = Vector2(0, 1); j.son.toca("nafta", 0.8); j.tomero.hacer("aguanta", 2.6, func(): j.funde(despega))
