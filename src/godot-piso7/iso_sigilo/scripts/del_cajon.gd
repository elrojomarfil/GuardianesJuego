class_name IsoSDelCajon
extends IsoSPoseido
## Uno de los que están adentro de los cajones de la morgue (pedido de Cris, 2027-01-01). Primero asoman las manos y los brazos, tanteando; después saca la cabeza, se arrastra, se cae de la pared y se levanta. De ahí en adelante es un poseído como los de la calle, que no pierde a Tomero.
## Estados que suma: asoma (solo los brazos) y sale (se arrastra). Si lo matan ahí, queda colgando del cajón.

const HOMBRO := 0.46 ## del origen del modelo a los hombros, acostado
const TIRONES := [[0.25, 0.7, 0.24], [0.8, 1.4, 0.44]] ## desde cuándo, hasta cuándo y cuánto avanza

## El piso para el que cae: la bandeja, mientras está adentro del cajón.
class Borde extends RefCounted:
	var mundo: Object
	var z := 0.0
	var alto := 0.0
	var larga := true ## lo que le queda adentro se va resbalando para afuera
	func piso(x: float, pz: float) -> float: return alto if pz < z else mundo.piso(x, pz)
	func saca(p: Vector2, r: float) -> Vector2:
		if p.y < z + r: return p + Vector2(0, 0.012) if larga else p
		return mundo.saca(p, r)

var cajon: Dictionary ## pieza, x, y, z, fila
var espera := 0.0 ## cuánto falta para que salga
var _bajo := false
var _rasguna := 0.0
var _borde: Borde

func sale_de(c: Dictionary, cuanto: float) -> void:
	cajon = c; espera = cuanto; estado = "asoma"; t = 0.0; grupo = "horda"; sabe = true; vida = IsoSAjustes.CAJON_VIDA; ancho = 0.3; mira = Vector2(0, 1); _bajo = c.fila == 0; _corre = false
	pos = Vector2(c.x, c.z); casa = pos; encara(mira); _recorta(c.z - 0.04); anima("cajon0" if _bajo else "cajon", randf_range(0.9, 1.25), 0.0); ap.seek(randf() * 2.5, true); _ubica(-0.55)
func de_la_pared() -> bool: return estado in ["asoma", "sale"]
func _recorta(z: float) -> void: for m in mallas: m.set_instance_shader_parameter("desde_z", z)
## adelante: a cuánto de la boca del cajón tiene los hombros.
func _ubica(adelante: float) -> void: position = Vector3(cajon.x, cajon.y + 0.06 - (2.0 if _bajo else 9.0) / 26.0, cajon.z - HOMBRO + adelante); pos = Vector2(cajon.x, maxf(cajon.z + 0.05, position.z))

func avanza(dt: float) -> void:
	if not de_la_pared():
		super.avanza(dt); if _borde and trapo == null: _borde = null; _recorta(-99.0)
		return
	t += dt; visible = true; blanco = j.tomero; _rasguna -= dt; ap.advance(dt)
	if estado == "asoma":
		_ubica(-0.55 + 0.20 * smoothstep(0.0, 0.25, t) + 0.14 * smoothstep(0.7, 0.9, t) + 0.14 * smoothstep(1.3, 1.55, t) + 0.02 * sin(t * 5.0)) # a los tirones: los dedos, el antebrazo, el brazo entero
		if fmod(t, 1.35) < dt: j.son.toca("hueco", 0.4, pos, -0.25)
		var d: Vector2 = j.tomero.pos - Vector2(cajon.x, cajon.z); if t > 1.5 and _rasguna <= 0.0 and absf(d.x) < 0.75 and d.y < 0.95 and j.tomero.alcanzable(): _rasguna = 2.2; j.tomero.revolea(1, Vector2(d.x * 0.5, 1.0).normalized() * 3.5); _voz(0.9)
		if not j.historia.quieta(): espera -= dt # mientras se mira la escena, no sale nadie
		if espera <= 0.0: estado = "sale"; t = 0.0; anima("cajon0_sale" if _bajo else "cajon_sale", 1.0, 0.2, true); _voz(1.0); j.son.toca("arrastre", 0.6, pos, -0.1)
	else:
		var a := -0.07 * (1.0 - smoothstep(0.25, 0.6, t)); for q in TIRONES: a += q[2] * smoothstep(q[0], q[1], t)
		_ubica(a); if t >= dura(ahora): _suelta_se(true)
## Lo que sigue es peso: el cuerpo se va por el borde.
func _suelta_se(vive: bool) -> void:
	force_update_transform(); _a_trapo(_ahora_en_el_mundo(), Vector3(randf_range(-0.3, 0.3), 0.2, 1.3) if vive else Vector3(0, -0.2, 0.3), 0.0); _antes_pos = pos; _borde = Borde.new(); _borde.mundo = j.mundo; _borde.z = cajon.z - 0.02; _borde.alto = cajon.y + 0.06; _borde.larga = vive; trapo._mundo = _borde
	estado = "trapo" if vive else "muerto"; t = 0.0; _espera_ = randf_range(1.7, 2.3)
func pega(danio: float, desde: Vector2, fuerte := false, bala := false) -> void:
	if not de_la_pared(): super.pega(danio, desde, fuerte, bala); return
	vida -= danio; brilla(1.0); j.despues(0.06, brilla.bind(0.0)); j.son.toca("impacto" if bala else "golpe", 0.8, pos); j.chispas.salta(Vector3(cajon.x, cajon.y + 0.3, cajon.z + 0.15), 12 if bala else 6, Color("7a1616"), 2.4, Vector3(0, 0.3, 1.0), 7.0, 1.6)
	if vida <= 0.0: j.murio(self); se_apaga()
## Cae donde esté: en la pared quedan los brazos colgando; en el piso, se desploma.
func se_apaga() -> void:
	if not vivo(): return
	vida = 0.0; j.son.muere(self, tipo, pos)
	if de_la_pared(): _suelta_se(false); return
	if estado == "agarra": j.tomero.lo_soltaron(self)
	if trapo == null: _a_trapo(_ahora_en_el_mundo(), Vector3(0, 0, 0), 0.5)
	estado = "muerto"; t = 0.0
