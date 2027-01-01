class_name IsoMCompanero
extends IsoSVoluntario
## Los del escuadrón que entra con Tomero. Deciden como en iso_sigilo/scripts/voluntario.gd, con la ropa y las armas de la nieve (iso_nave/modelos). Acá los enemigos son drones: no los agarran, les tiran, y a veces se corren de la raya.
## A las anclas no les tiran: eso es de Tomero, ellos lo cubren.

var _esquivo: Iso5Poseido ## el dron que le está apuntando, y si se va a correr
var _se_corre := false

func _modelos() -> String: return "res://iso_nave/modelos/"
func _espalda() -> float: return 0.34 if quien == "voluntaria" or quien == "pibe" else 0.24 # arriba de la mochila
func pone(juego: Node, cual: String, p: Vector2, m: Vector2, l := Vector2.ZERO) -> void:
	super.pone(juego, cual, p, m, l)
	if cual == "soldado": for o in mallas: o.set_instance_shader_parameter("tinte", Color(0.24, 0.36, 0.26)) # el camuflaje blanco, con la luz naranja de la nave, parecía piel
func _no_se_entero(z: Iso5Poseido) -> bool: return z is IsoMDron and z.estado == "ronda"
func _a_que_alto(z: Iso5Poseido) -> float: return z.position.y
func _despierto(z: Iso5Poseido) -> bool: return not z is IsoMBlanco and z.vivo() and not z.manso()
func _busca_caido(_T: Iso5Tomero) -> void: pass # un dron no lleva cartuchos
func sufre(d: Vector2) -> void:
	_golpes += 1; _voy = null; estado = "sufre"; t = 0.0; mira = -d; anima("sufre", 1.0, 0.06, true); j.son.toca("golpe", 0.5, pos); j.chispas.salta(position + Vector3(0, 1.2, 0), 4, Color("8a1818"), 1.6)
	if _golpes >= 3: _golpes = 0; _herido = IsoSAjustes.V_HERIDO; dice("rozo")
func _libre(dt: float, T: Iso5Tomero) -> void:
	if not _esquiva(dt): super._libre(dt, T)
## Si un dron le apunta, se corre al costado de la raya sin dejar de mirarlo.
func _esquiva(dt: float) -> bool:
	var z: Iso5Poseido = null; for q: Iso5Poseido in j.poseidos: if q is IsoMDron and q.estado == "avisa" and q.blanco == self: z = q
	if z == null: _esquivo = null; return false
	if z != _esquivo: _esquivo = z; _se_corre = randf() < IsoMAjustes.V_ESQUIVA
	if not _se_corre or z.t < 0.4: return false
	var c := Vector2(-z._apunto.y, z._apunto.x); var k := (pos - z.pos).dot(c); if absf(k) > 0.8: return false
	c *= signf(k) if absf(k) > 0.02 else signf(lugar.y + 0.01); var q: Vector2 = j.mundo.saca(pos + c * 2.6 * dt, 0.28); if q.distance_to(pos) < 1.0 * dt: return false
	pos = q; mira = mira.slerp((z.pos - pos).normalized(), minf(1.0, dt * 9.0)); anima("apunta_costado" if _fuego else "camina", 2.6 / 0.88 if _fuego else 2.0, 0.12); return true
