class_name Clara
extends Espe
## La mamá de Espe. Acompaña a Tomero al Centro como Espe a Josefa (espe.gd), pero está herida: camina despacio y le cuesta correr.

func _init() -> void:
	prefijo = "clara_"
	nombre = "CLARA"
	ritmo = 0.86

const RECUPERA := 7.0 ## cada cuántos segundos tranquila se recupera un corazón
var _calma := 0.0

func paso(dt: float) -> void:
	super(dt)
	var antes := vida
	_calma = 0.0 if quien or golpe > 0.0 or vida <= 0 or _lider().quieta else _calma + dt
	if _calma > RECUPERA and antes < j.ajustes.e_vida:
		vida += 1
		_calma = 0.0

func esta() -> bool:
	return j.partida.clara
