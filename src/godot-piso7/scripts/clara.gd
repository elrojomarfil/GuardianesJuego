class_name Clara
extends Espe
## La mamá de Espe. Acompaña a Tomero al Centro como Espe a Josefa (espe.gd), pero está herida: camina despacio y le cuesta correr.

func _init() -> void:
	prefijo = "clara_"
	nombre = "CLARA"
	ritmo = 0.86

func esta() -> bool:
	return j.partida.clara
