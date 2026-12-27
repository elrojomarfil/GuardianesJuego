class_name Paletas
extends RefCounted
## Qué paleta va en cada escena. Los colores están en datos/paletas.json y herramientas/paletas.py arma con ellos los cubos de arte/.

static var _cubos := {}

static func cubo(n: String) -> Texture2D:
	if not _cubos.has(n):
		_cubos[n] = load("res://arte/paleta-%s.png" % n)
	return _cubos[n]

const VUELOS := {
	"N": ["vuelo-noche", "vuelo-alba", "vuelo-dia", 0.18, 0.34, 0.62, 0.8],
	"S": ["vuelo-sur-noche", "vuelo-sur-alba", "vuelo-sur-dia", 0.16, 0.34, 0.5, 0.68],
}
const PORTADA := {"torre": "portada", "ventana": "portada", "finca": "valle", "pista": "pista", "hall": "hall", "cancha": "campamento", "iglesia": "centro", "esquina": "encuentro", "sur": "tunuyan-dia"}
const PISOS := {7: "piso7", 6: "piso6", 5: "piso5", 1: "piso1", 0: "hall", Valle.NUMERO: "valle", Cap5.CALLE: "calle", Cap5.VIAJE: "costanera", Cap5.HOSPITAL: "hospital", Cap6.CENTRO: "centro", Encuentro.NUMERO: "encuentro"}

## [de qué paleta, a cuál, cuánto pasó]. Vacío: sin paleta.
static func de(j: Juego) -> Array:
	if "sinpaleta" in OS.get_cmdline_user_args():
		return []
	if j.volando():
		var v: Array = VUELOS[j.vuelo.destino]
		var a: float = j.vuelo.alba # de la noche al alba y del alba al día se pasa de a poco
		return [v[0], v[1], smoothstep(v[3], v[4], a)] if a < v[4] else [v[1], v[2], smoothstep(v[5], v[6], a)]
	var n := ""
	if j.en_portada():
		n = PORTADA.get(j.portada.puesta(), "portada")
	elif j.pieza.abierta():
		n = "hospital" if j.pieza.cual == "farmacia" else j.pieza.cual
	elif j.escalera and j.escalera.visible or j.bajada and j.bajada.visible:
		n = "escalera"
	elif j.planta is Campamento:
		if j.zona == "carpa":
			return ["carpa", "carpa", 0.0]
		return ["campamento-tarde", "campamento", smoothstep(0.34, 0.16, (j.planta as Campamento)._alba)]
	elif j.planta is Pueblo:
		n = "tunuyan-alba" if (j.planta as Pueblo).va_por == 20 else "tunuyan-dia"
	elif j.planta is Casa:
		if j.zona == "patio":
			return ["tunuyan-alba", "tunuyan-dia", smoothstep(0.62, 0.86, (j.planta as Casa)._alba())]
		n = "casa"
	elif j.planta is Basilica:
		n = "centro" if j.zona == "patio" else "basilica"
	elif j.planta is Calle and j.zona != "piso":
		n = "negocios"
	elif j.planta:
		n = "pista" if j.planta is Valle and (j.planta as Valle).capitulo == 2 else PISOS.get(j.planta.numero, "")
	return [n, n, 0.0] if n != "" else []
