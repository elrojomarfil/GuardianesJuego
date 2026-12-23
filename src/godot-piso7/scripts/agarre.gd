class_name Agarre
extends RefCounted
## Un enemigo que la tiene agarrada, y ella que forcejea. Sirve para cualquier enemigo: cada uno trae su ficha (ajustes.agarres),
## con lo que pide para soltarla, cada cuánto muerde y qué dibujos usan los dos. Acá no se sabe quién es: solo cómo va.
##
## La ficha: pide ("toques": ACCIÓN varias veces, y ayuda tirar la palanca para atrás; "lados": la palanca de un lado al otro;
## "tiron": la palanca para el lado contrario, a los tirones),
## cuanto (cuántos hacen falta), afloja (cuántos se pierden por segundo si se queda quieta), primera y cada (cuándo muerde), danio,
## lejos (a qué distancia quedan), ella / el (dibujos del forcejeo: el nombre más 0, 1 o 2 según cómo va), cae (cómo la voltea, o ""),
## suelta (el dibujo con que se lo saca), pega (en qué segundo de ese dibujo lo aparta), dura, fuerza (cuánto lo aparta), levanta,
## espalda (la agarra de atrás), viene (el que se acerca es él) y atras (cuánto retrocede ella al soltarse). Si niveles es false, el
## forcejeo tiene un solo dibujo. quita: qué parte de lo hecho se pierde cuando muerde. duele: el sonido, si no es una mordida.

var ficha: Dictionary
var t := 0.0
var lleva := 0.0 ## cuánto lleva del forcejeo
var _muerde := 0.0
var _lado := 0

func _init(f: Dictionary) -> void:
	ficha = f
	_muerde = f.primera

## 0: la va ganando él. 1: parejo. 2: se lo está por sacar.
func nivel() -> int:
	return clampi(int(lleva / float(ficha.cuanto) * 3.0), 0, 2)

## El dibujo que va, de ella o de él.
func dibujo(de: String) -> String:
	return ficha[de] + (str(nivel()) if ficha.get("niveles", true) else "")

## Un cuadro de forcejeo. contra: para qué lado está él (1 o -1). fuerza: cuánto le rinde cada intento (menos, si está sin aire).
## Devuelve "zafa", "muerde" o "".
func paso(dt: float, e: Dictionary, contra: int, fuerza: float) -> String:
	t += dt
	var x: float = (e.palanca as Vector2).x
	lleva = maxf(0.0, lleva - ficha.afloja * dt)
	if ficha.pide == "lados":
		var l := signi(int(x > 0.45)) - signi(int(x < -0.45))
		if l != 0 and l != _lado:
			lleva += fuerza
			_lado = l
		if e.accion_toco:
			lleva += 0.5 * fuerza
	elif ficha.pide == "tiron":
		var l := signi(int(x > 0.45)) - signi(int(x < -0.45))
		if l != _lado:
			_lado = l
			if l == -contra:
				lleva += fuerza
		if e.accion_toco:
			lleva += 0.35 * fuerza
	else:
		if e.accion_toco:
			lleva += fuerza
		if x * contra < -0.35:
			lleva += 0.7 * fuerza * dt
	if lleva >= ficha.cuanto:
		return "zafa"
	_muerde -= dt
	if _muerde <= 0.0:
		_muerde = ficha.cada
		lleva *= 1.0 - float(ficha.get("quita", 0.0))
		return "muerde"
	return ""
