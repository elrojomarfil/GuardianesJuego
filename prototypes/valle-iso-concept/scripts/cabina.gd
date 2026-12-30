## PROTOTYPE - NOT FOR PRODUCTION
class_name IsoCabina
extends RefCounted
## La cabina de la avioneta: lo único del Cap. 2 que va en primera persona, como pidió Cris. Dos momentos: "arranque" (poner el motor en marcha) y "pista" (la trompa derecha sobre la huella, y elegir para dónde).
## Los cuadros (arte/vistas) salen del juego publicado; lo que anda acá es igual a src/godot-piso7/scripts/cabina.gd.

## qué, cómo se llama, qué se hace, dónde está en el dibujo de 540 x 216
const COSAS := [["ckAcel", "ACELERADOR", "UN POQUITO", Rect2(116.2, 164.9, 46.4, 48.1)], ["ckLlave", "LLAVE Y MAGNETOS", "PRENDER", Rect2(168.4, 195.4, 55.5, 17.6)], ["ckNafta", "NAFTA", "MIRAR", Rect2(217.2, 164.7, 22.4, 22.2)], ["ckArranque", "ARRANQUE", "ARRANCAR", Rect2(233.0, 195.0, 38.0, 20.0)],
	["ckGps", "GPS", "PRENDER", Rect2(252.7, 126.3, 34.1, 19.9)], ["ckPista", "PISTA", "MIRAR", Rect2(209.9, 40.4, 120, 60)], ["ckCebador", "CEBADOR", "BOMBEAR", Rect2(304.0, 195.0, 40.0, 19.0)], ["ckMapa", "MAPA", "MIRAR", Rect2(387.8, 129.2, 40.3, 33)]]

var j: Node
var abierta := false
var fase := "arranque" ## arranque, pista, elige
var llave := false
var cebado := false
var acel := false
var motor := false
var intentos := 0
var manivela := 0.0
var corrida := 0.0 ## cuánto se fue la trompa de la huella
var derecha := 0.0 ## segundos que lleva bien puesta
var elegida := 1
var rumbo := 0 ## -1 sur, 1 norte
var listo: Callable
var t := 0.0
var _espera := -1.0 ## el arranque, mientras gira
var _toque := 0.0

func entra(cual: String, sigue: Callable) -> void:
	abierta = true; fase = cual; listo = sigue; t = 0.0; elegida = 1; rumbo = 0; _toque = 0.0; derecha = 0.0
	if cual == "pista": llave = true; cebado = true; acel = true; motor = true; corrida = randf_range(26.0, 40.0) * [-1.0, 1.0].pick_random(); j.otra("ckAlinear")
	else: llave = false; cebado = false; acel = false; motor = false; intentos = 0; manivela = 0.0; j.otra("cabina")
func cosas() -> Array: return COSAS.filter(func(c): return c[0] != "ckMapa" or j.tiene.mapa)

func avanza(dt: float) -> void:
	if not abierta: return
	t += dt; manivela = maxf(0.0, manivela - dt); if motor: j.son.sigue("avioneta-vuela", 0.6, 0.72)
	if _espera > 0.0: _espera -= dt; if _espera <= 0.0: _arranco()
	if fase != "pista" or j.hud.hablando(): return
	var va: float = j.controles.mueve.x; corrida += (sin(t * 0.9) * 7.0 + (signf(corrida) if corrida else 1.0) * 3.0) * dt - (signf(va) if absf(va) > 0.35 else 0.0) * 34.0 * dt; corrida = clampf(corrida, -60.0, 60.0)
	derecha = derecha + dt if absf(corrida) < 4.0 else 0.0
	if derecha > 1.0:
		derecha = 0.0; corrida = 0.0; j.otra("ckAlineado"); fase = "derecha"
		j.al_callar(func():
			if not j.historia.tomado.has("mapa"): _elige(1) # sin el mapa de los vecinos no sabe que hay otro lugar adonde ir
			else: j.otra("elegirRumbo"); j.al_callar(func(): fase = "elige"))
func _elige(lado: int) -> void: rumbo = lado; fase = "va"; j.son.toca("elige", 0.8); j.otra("rumboSur" if lado < 0 else "rumboNorte"); j.al_callar(func(): sale())
func sale() -> void: j.funde(func(): abierta = false; listo.call())

## Un toque (en píxeles del dibujo) o la tecla de acción (x negativa).
func toca(p: Vector2) -> void:
	if t < 0.5: return
	if fase == "pista":
		if p.x >= 0.0: corrida += -7.0 if p.x > 270.0 else 7.0
	elif fase == "elige":
		if p.x >= 0.0: _elige(-1 if p.x < 270.0 else 1)
		elif rumbo: _elige(rumbo)
	elif fase == "arranque":
		if p.x >= 0.0:
			var m := -1; var d := 14.0; var l := cosas(); for i in l.size(): var r: Rect2 = l[i][3]; var c := r.get_center(); var q := (((p - c).abs() - r.size / 2.0).max(Vector2.ZERO)).length() + p.distance_to(c) * 0.02; if q < d: d = q; m = i
			if m < 0: return
			elegida = m
		usa(cosas()[elegida][0])
func mueve(lado: int) -> void: ## con teclas
	if fase == "arranque": elegida = posmod(elegida + lado, cosas().size()); j.son.toca("elige", 0.25)
	elif fase == "elige": rumbo = lado; j.son.toca("elige", 0.25)
func que_hace(c: Array) -> String: return "APAGAR" if c[0] == "ckLlave" and llave else "EXAMINAR" if c[0] == "ckAcel" and acel else c[2]
func usa(c: String) -> void:
	if _espera > 0.0 or motor: return
	match c:
		"ckLlave": llave = not llave; j.son.toca("clic", 0.8); j.otra("ckMaster" if llave else "ckMasterOff")
		"ckCebador":
			if cebado: j.otra("ckCebarYa")
			else: cebado = true; j.son.toca("clic", 0.8); j.otra("ckCebar")
		"ckAcel":
			if acel: j.otra("ckCuadrante")
			else: acel = true; j.son.toca("clic", 0.8); j.otra("ckAcel")
		"ckGps": j.otra("ckGps" if llave else "ckGpsApagado")
		"ckMapa": j.son.toca("papel", 0.8); j.otra("mapaVer")
		"ckArranque": _arranca()
		_: j.otra(c)
## Sin cebar, la primera vez tose y se apaga; la segunda arranca de pura suerte.
func _arranca() -> void:
	if not llave: j.son.toca("clic", 0.8); j.otra("ckSinLlave"); return
	intentos += 1; manivela = 1.1; _espera = 0.9; j.son.toca("manivela", 0.9); j.son.toca("avioneta-tose" if not cebado and intentos < 2 else "avioneta-arranca", 1.0)
func _arranco() -> void:
	if not cebado and intentos < 2: j.otra("ckTose"); return
	motor = true; j.sacude(3.0); j.otra("ckArrancaBien" if cebado and acel else "ckArrancaSuerte"); fase = "anda"; j.al_callar(func(): sale())
