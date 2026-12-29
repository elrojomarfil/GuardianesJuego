class_name Enemigo
extends SpriteMundo
## Lo que el juego necesita saber de cualquiera que pelee con Josefa: dónde está, si se le puede pegar, empujar o disparar,
## y cómo avisa lo que hace. Ramírez (ramirez.gd) y los poseídos (poseido.gd) son los dos que hay.

signal pega_a_josefa(danio: int, desde: float)
signal agarra_a_josefa(como: String) ## la alcanzó con las manos; como es la ficha de ajustes.agarres
signal sacude(cuanto: float)
signal empuja(x: float, fuerza: float) ## mueve lo que tiene cerca (lámparas, objetos)
signal sangra(x: float, y: float, n: int, fuerza: float)
signal murio
signal desperto

var ajustes: Ajustes
var sonido: Sonido
var oye := 1.0 ## cuánto de más lejos la oye (corriendo por el agua)
var zona := "" ## en qué parte del piso está ("piso", "7A", "6A")
var modo := "nada"
var x := 0.0 ## el medio del cuerpo, en x del piso
var t := 0.0
var cara := -1
var vida := 1
var de_relleno := false ## llena el fondo: no pelea ni se lo puede alcanzar
var rival: Peleador ## otro que pelea y que tiene más a mano que a Josefa (Cap. 5; lo decide cap5.gd)
var presa: Espe ## va por Espe y no por Josefa; lo decide el juego en cada cuadro
var golpe_de := "" ## con qué pose le pegaron recién: según eso reacciona y cae (poseido.gd)
var forcejeo := "" ## qué dibujo va mientras la tiene; lo pone el juego según cómo viene el forcejeo

func vivo() -> bool:
	return false

## Está al alcance de las manos: ni trepado ni cayendo.
func en_el_piso() -> bool:
	return vivo()

## Anda atrás de ella (que está en jx): la pelea ya empezó.
func alerta(_jx: float) -> bool:
	return vivo()

## Cuánto más cerca se le llega por lo ancho que es.
func medio() -> float:
	return 24.0

## Quedó mal parado: los golpes le entran mejor.
func mal_parado() -> bool:
	return false

## En pleno manotazo: es el momento de correrse o empujarlo.
func por_pegar() -> bool:
	return false

## La caja que recibe los tiros, en x del piso.
func caja() -> Rect2:
	return Rect2(x - 12.0, Datos.PISO - 44.0, 24, 44)

## Un golpe o un tiro que entró en donde. voltea: la patada, que corta lo que estaba haciendo. tiro: fue una bala.
func herir(_danio: int, _donde: Vector2, _hacia: int, _voltea := false, _tiro := false) -> void:
	pass

func empujar(_hacia: int, _cuanto: float) -> void:
	pass

## La tiene agarrada, parado en donde y mirando hacia hacia.
func tiene(_donde: float, _hacia: int) -> void:
	pass

## La suelta sin que lo empujen (ella cayó).
func suelta() -> void:
	pass

## Un cuadro: ve a Josefa en jx (alto: cuánto saltó). activo: el juego no está esperando un diálogo.
func paso(_dt: float, _jx: float, _j_alto: float, _activo: bool) -> void:
	pass

## Dónde le brillan los ojos, o INF si no le brillan.
func ojos() -> Vector2:
	return Vector2.INF
