class_name Iso6Historia
extends Node
## Lo que comparten las tres partes del capítulo: quiénes están, por dónde va, qué mira la cámara y qué se puede tocar. Los diálogos son los del capítulo (datos/dialogos.json).

var j: Node
var va := 0
var amigos: Array[Iso6Companero] = [] ## todos los que no son zombies, también los que solo están
var espe: Iso6Companero
var mira_a: Variant = null
var guia: Variant = null ## Josefa camina sola hasta ahí
var apurada := false ## y corriendo
var remate := "SAN FRANCISCO" ## lo que dice al final
var pasea: Array = [] ## la cámara va de un punto a otro: desde, hasta, cuánto tarda, cuánto lleva
var _quieta := false ## se para todo
var _escena := false ## Josefa espera, pero los demás se siguen moviendo
var _t := 0.0
var _llamo := 0.0

func arma(juego: Node) -> void: j = juego
func _uno(cual: String, p := Vector2.ZERO, m := Vector2.RIGHT, l := Vector2.ZERO) -> Iso6Companero: var c := Iso6Companero.new(); j.vp.add_child(c); c.pone(j, cual, p, m, l); amigos.append(c); return c
func _espe() -> void: espe = _uno("espe", Vector2.ZERO, Vector2.RIGHT, Vector2(-1.15, 0.45)); espe.tope = Iso6Ajustes.ESPE_CORRE; espe.vida = Iso6Ajustes.ESPE_VIDAS
## Espe, al lado de Josefa.
func _con_espe() -> void: espe.visible = true; espe.vida = Iso6Ajustes.ESPE_VIDAS; espe.planta(j.mundo.saca(j.josefa.pos - j.josefa.mira * 1.1 + j.josefa.mira.orthogonal() * 0.4, 0.3), j.josefa.mira); espe.sigue = true
## A quién hay que cuidar: el dibujo muestra su vida.
func a_cuidar() -> Iso6Companero: return espe if espe and espe.sigue and espe.visible else null
func llueve() -> float: return 0.0
## Si acá se puede ir escondida, y cuánto aclaró, de 0 a 1.
func con_sigilo() -> bool: return false
func de_dia() -> float: return 0.0
func entra() -> void: for o in amigos: o.visible = true
func sale() -> void: for o in amigos: o.visible = false
## Lo que adentro cambia la luz: luces propias, la hora, cuánto se ve sin ninguna, cuánto se cierran los bordes y quiénes hacen sombra.
func luces() -> Array: return []
func hora() -> Dictionary: return {}
func noche() -> float: return 0.6
func miedo() -> float: return 0.0
func sombras() -> Array: return []
func desde(_cual: int) -> Dictionary: return {}
func acomoda(donde: int) -> void: va = donde; mira_a = null; pasea = []; guia = null; apurada = false; _quieta = false; _escena = false; _t = 0.0
func quieta() -> bool: return _quieta or _escena or j.hud.titula() or j.hud.foto_que.is_valid() or not j.hud.menu.is_empty()
func lugares() -> Array: return []
func avanza(dt: float) -> void: _t += dt; _llamo -= dt; _pasea(dt)
func _pasea(dt: float) -> void: if pasea: pasea[3] += dt; mira_a = pasea[0].lerp(pasea[1], smoothstep(0.0, 1.0, pasea[3] / pasea[2])); if pasea[3] > pasea[2] + 0.6: pasea = []
func _despiertos(r: float) -> int: return j.poseidos.filter(func(z): return z.vivo() and not z.manso() and z.pos.distance_to(j.josefa.pos) < r).size()
## Una escena: nadie la tiene agarrada ni la corre mientras hablan.
func _para() -> void: _quieta = true; j.josefa.suelto()
## Dos que se miran para hablar.
func _se_miran(o: Iso6Companero) -> void: j.josefa.mira = (o.pos - j.josefa.pos).normalized(); o.mira = -j.josefa.mira
## Habla con alguien: Josefa espera, el otro gesticula, y después sigue como estaba.
func _habla(o: Iso6Companero, k: String, luego := Callable(), una := false) -> void:
	_escena = true; _se_miran(o); var hacia := o.hace; if o.hace == "quieto": o.hace = "habla"
	j.dice(k, una); j.al_callar(func(): o.hace = hacia; _escena = false; if luego.is_valid(): luego.call())
func _hecho(k: String) -> bool: return j._hechos.has(k)
func _da(que: String, n: int, dice: String) -> void: j.josefa.set(que, j.josefa.get(que) + n); j.son.toca("agarra", 0.7); j.hud.cartel(dice)
## Si se adelanta mucho, la llama.
func _esperala() -> bool:
	var lejos: bool = espe.pos.distance_to(j.josefa.pos) > 14.0; if lejos and _llamo <= 0.0: _llamo = 9.0; j.hud.cartel("ESPERÁ A ESPE")
	return not lejos
