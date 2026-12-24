class_name Paletas
extends RefCounted
## Qué paleta va en cada escena. Los colores están en datos/paletas.json y herramientas/paletas.py arma con ellos los cubos de arte/.

static var _cubos := {}

static func cubo(n: String) -> Texture2D:
	if not _cubos.has(n):
		_cubos[n] = load("res://arte/paleta-%s.png" % n)
	return _cubos[n]

## [de qué paleta, a cuál, cuánto pasó]. Vacío: la escena todavía no tiene la suya.
static func de(j: Juego) -> Array:
	if "sinpaleta" in OS.get_cmdline_user_args():
		return []
	if j.volando() and j.vuelo.destino == "N":
		var a: float = j.vuelo.alba
		return ["vuelo-noche", "vuelo-alba", smoothstep(0.18, 0.34, a)] if a < 0.5 else ["vuelo-alba", "vuelo-dia", smoothstep(0.62, 0.8, a)]
	if j.planta is Valle and not j.volando() and not j.pieza.abierta():
		return ["valle", "valle", 0.0]
	return []
