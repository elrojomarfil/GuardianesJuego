## 
class_name IsoVPista
extends Node3D
## La pista de tierra del fumigador: la avioneta parada, la carga, el carreteo, la vuelta y el despegue para el lado de la cordillera (el oeste, como está la pista del mapa).
## Las fases son las del juego (src/godot-piso7/scripts/aerodromo.gd): parada, cabina, calienta, carreteo, giro, cabina otra vez, despegue.

const VUELTA := 9.5 ## radio de la vuelta: sale para el este y queda en la pista mirando al oeste
const DOBLA := -78.0 ## x donde empieza a doblar

var j: Node
var avioneta := IsoVAvioneta.new()
var fase := "parada"
var t := 0.0
var pos := Vector2.ZERO
var rumbo := 0.0 ## 0 mira al este
var v := 0.0
var sube := 0.0
var lado := 0
var _casa := Vector2.ZERO
var _g := 0.0
signal despego(lado: int)

func arma(juego: Node) -> void: j = juego; var p: Array = j.mundo.mapa.lugares.avion; _casa = Vector2(p[0], p[2]); add_child(avioneta); avioneta.arma(j); de_cero()
func de_cero() -> void: fase = "parada"; t = 0.0; pos = _casa; rumbo = 0.0; v = 0.0; sube = 0.0; avioneta.vueltas = 0.0; avioneta.cabeceo = IsoVAvioneta.PARADA; avioneta.alabeo = 0.0; avioneta.position.y = 0.0; avioneta.piloto(false); avioneta.visible = true; _pone(0.0)
func a_bordo() -> bool: return fase != "parada"
func pasa(f: String) -> void: fase = f; t = 0.0
func _pone(dt: float) -> void:
	avioneta.position = Vector3(pos.x, j.mundo.alto(pos.x, pos.y) * (1.0 if sube <= 0.0 else 0.0) + avioneta.position.y * (0.0 if sube <= 0.0 else 1.0) + sube * dt, pos.y); avioneta.avanza(dt, v); avioneta.basis = Basis(Vector3.UP, -rumbo) * avioneta.basis
func _dobla() -> float: return lado * IsoVAjustes.ESPEJO[2] ## en la pantalla dobla para el lado que se eligió en la cabina, aunque se vea espejada
func sale(l: int) -> void: lado = l; pasa("despegue"); v = 0.3
func avanza(dt: float) -> void:
	if Vector2(j.foco.x, j.foco.z).distance_to(pos) > 45.0 and fase == "parada": avioneta.visible = false; return
	avioneta.visible = true; if fase == "parada": return
	t += dt; var acel := 0.25
	match fase:
		"cabina", "quieta": v = 0.0; acel = 0.25 if fase == "quieta" else -0.87
		"calienta":
			if randf() < 0.4: j.chispas.salta(avioneta.position + Vector3(1.6, 0.9, 0.6), 1, Color(0.6, 0.6, 0.65), 0.8, Vector3(-0.6, 0.6, 0), 1.4, 3.5, -0.4)
			if t > 1.6: pasa("carreteo")
		"carreteo":
			acel = 0.4; v = minf(5.0, v + 2.2 * dt); pos.x += v * dt; if pos.x >= DOBLA: pos.x = DOBLA; _g = 0.0; pasa("giro")
		"giro": # media vuelta, apoyada en una rueda
			acel = 0.35; v = move_toward(v, 3.4, 1.4 * dt); _g = minf(PI, _g + v * dt / VUELTA); rumbo = _g; pos = Vector2(DOBLA + sin(_g) * VUELTA, _casa.y + (1.0 - cos(_g)) * VUELTA); if _g >= PI: pasa("quieta"); j.historia.en_la_pista()
		"despegue":
			var k := clampf(t / 3.0, 0.0, 1.0); acel = 0.75 + 0.5 * k; v += 3.6 * dt; pos += Vector2.from_angle(rumbo) * v * dt
			if v > 13.5: sube = minf(7.0, sube + 2.6 * dt); avioneta.alabeo = move_toward(avioneta.alabeo, -_dobla() * 0.40, 0.32 * dt) if avioneta.position.y > 2.0 else avioneta.alabeo; rumbo += _dobla() * 0.16 * dt * clampf(avioneta.position.y / 3.0, 0.0, 1.0); avioneta.cabeceo = lerpf(avioneta.cabeceo, 0.16, minf(1.0, dt * 2.0))
			else: avioneta.cabeceo = lerpf(avioneta.cabeceo, 0.0, minf(1.0, dt * 0.9)) # primero levanta la cola
			if t > 6.6: pasa("lejos"); despego.emit(lado)
	avioneta.vueltas = move_toward(avioneta.vueltas, maxf(0.0, 26.0 + 30.0 * acel), 30.0 * dt); _pone(dt); if acel > 0.0: j.son.sigue("avioneta-vuela", 0.65, 0.62 + 0.42 * acel)
