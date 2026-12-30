# PROTOTYPE - NOT FOR PRODUCTION
class_name Camioneta
extends Node3D
## La camioneta de los voluntarios andando: los faros, los barquinazos y los que asoman por la ventanilla. La llevan el viaje (historia_viaje.gd) y el choque (asalto.gd).

var j: Node
var salta := 0.0
var sube := 0.0 ## a qué velocidad salta
var _faro: SpotLight3D
var _abordo := {}

func arma(juego: Node) -> void:
	j = juego; add_child(j.mundo.modelo("camioneta-sana")); _faro = SpotLight3D.new(); _faro.light_color = Color("ffe4b0"); _faro.light_energy = 11.0; _faro.spot_range = 30.0; _faro.spot_angle = 27.0; _faro.spot_attenuation = 0.8; _faro.position = Vector3(2.0, 1.1, 0); _faro.rotation_degrees = Vector3(-7, -90, 0); add_child(_faro)
	_sienta("tomero", Vector3(0.05, 0.62, 0.80), 9.0); _sienta("soldado", Vector3(-1.3, 0.68, 0.76), 9.0)
## Uno que asoma por la ventanilla con el FAL, inclinado para afuera: las piernas quedan adentro de la carrocería.
func _sienta(cual: String, p: Vector3, inclina: float) -> void:
	var n := Node3D.new(); n.position = p; n.rotation_degrees.x = inclina; add_child(n); var c := Cuerpo.new(); n.add_child(c); c.carga(cual, ["apunta_adelante"]); c.anima("apunta_adelante"); for m in c.mallas: m.visible = String(m.name).begins_with("cuerpo") or String(m.name).begins_with("fal")
	_abordo[cual] = {"n": n, "c": c, "t": 9.0, "mira": Vector2.RIGHT}
## d: hacia dónde, en el suelo, desde el medio de la camioneta.
func tira(quien: String, d: Vector2, vol: float) -> void:
	var a: Dictionary = _abordo[quien]; a.t = 0.0; a.c.anima("tira", 1.5, 0.02, true); j.son.toca("fal", vol); var o: Vector3 = a.n.global_position; var h := (Vector2(position.x, position.z) + d - Vector2(o.x, o.z)).normalized(); a.mira = h
	var b := o + Vector3(h.x * 0.8, 1.05, h.y * 0.8); j.fogonazo(b); j.chispas.salta(b, 6, Color("ffe0a0"), 7.0, Vector3(h.x, 0.05, h.y), 0.07, 1.4, 0.0); j.traza(b, Vector3(position.x + d.x, 1.1, position.z + d.y)); j.sacude(0.8)
func lleva(p: Vector3, cabecea: float, dt: float) -> void:
	sube -= salta * 260.0 * dt + sube * 7.0 * dt; if randf() < dt * 2.2: sube += randf_range(0.2, 0.5) # la calle está rota
	salta += sube * dt; position = p + Vector3(0, maxf(-0.05, salta) * 0.8, 0); rotation.z = clampf(cabecea + salta * 0.12, -0.12, 0.12)
	for n in _abordo: # apuntan para adelante; al tirar, giran hacia el que cae
		var a: Dictionary = _abordo[n]; a.t += dt; if a.t > 0.35 and a.c.ahora != "apunta_adelante": a.c.anima("apunta_adelante", 1.0, 0.1)
		var g: float = atan2(-a.mira.y, a.mira.x) - rotation.y if a.t < 0.8 else 0.0; a.c.rotation.y = lerp_angle(a.c.rotation.y, g, minf(1.0, dt * 16.0)); a.c.avanza(dt)
