class_name IsoMBlanco
extends Iso5Poseido
## Algo de la nave que se puede romper: un ancla de los escudos, una bomba de los tubos, un nido, un conducto o el ojo del núcleo. Cerrado no le entran los tiros.

var cual := 0
var n: MeshInstance3D
var parpado: MeshInstance3D
var abre := 1.0 ## 0 cerrado, 1 abierto
var _todo := 1.0
var _brillo := 1.0
func es(juego: Node, que: String, i: int, p: Vector2, abierto := true) -> void:
	j = juego; tipo = que; cual = i; pos = p; vida = IsoMAjustes.VIDA[que]; _todo = vida; ancho = {"nido": 0.95, "ojo": 1.25}.get(que, 0.62); estado = "abierto" if abierto else "cerrado"; abre = 1.0 if abierto else 0.0; position = Vector3(p.x, 0, p.y)
	n = j.mundo.copia("t_" + que, Vector3.ZERO, null, self); if que == "ojo": parpado = j.mundo.copia("t_parpado", Vector3.ZERO, null, self)
func roto() -> void: estado = "muerto"; vida = 0.0; abre = 0.0; _brillo = 0.0; n.scale = Vector3(1.05, 0.55 if tipo != "conducto" else 1.0, 1.05); n.set_instance_shader_parameter("vive", 0.0)
func vivo() -> bool: return estado != "muerto"
func parado() -> bool: return false
func manso() -> bool: return true
func signo() -> String: return ""
func oye(_a: Vector2, _b: float, _c: float) -> void: pass
func suelta(_d: Vector2) -> void: pass
func pone_abierto(si: bool) -> void:
	if vivo() and (estado == "abierto") != si: estado = "abierto" if si else "cerrado"; t = 0.0; j.son.toca("mec-abre", 0.5, pos)
func avanza(dt: float) -> void:
	t += dt; if not vivo(): return
	abre = move_toward(abre, 1.0 if estado == "abierto" else 0.0, dt * 3.0); var R: float = j.mundo.reloj; var falta := vida / _todo
	match tipo:
		"corazon": var k := pow(maxf(0.0, sin(R * 4.6 + cual)), 6.0) * 0.12; n.scale = Vector3(1.0 + k, 1.0 + k * 0.7, 1.0 + k)
		"nido": n.scale = Vector3(1.0, 0.72 + 0.30 * abre + sin(R * 2.0 + cual) * 0.02, 1.0)
		"ojo": parpado.scale = Vector3.ONE * lerpf(1.02, 0.86, abre); parpado.position = Vector3(-0.35, 0.35, -0.35) * abre; n.rotation.y = sin(R * 0.7) * 0.12
	_brillo = lerpf(_brillo, (0.12 + 0.88 * abre) * (0.75 + 0.25 * sin(R * (3.0 + 9.0 * (1.0 - falta)) + cual)), dt * 8.0); n.set_instance_shader_parameter("vive", _brillo)
func luz() -> Array:
	if not vivo(): return []
	var c: Color = {"corazon": Color(0.4, 1.0, 1.3), "ojo": Color(2.4, 1.2, 0.36)}.get(tipo, Color(2.0, 1.05, 0.34)); return [Vector3(pos.x, 1.3, pos.y) + (Vector3(0.9, 0, 0.9) if tipo == "ojo" else Vector3.ZERO), 8.0 if tipo == "ojo" else 4.6, c * _brillo, Rect2(Vector2.ZERO, IsoMMundo.TAM)]
func pega(danio: float, desde: Vector2, _fuerte := false, bala := false) -> void:
	if not vivo(): return
	var p := Vector3(pos.x - desde.x * ancho * 0.8, 1.2, pos.y - desde.y * ancho * 0.8)
	if estado == "cerrado": j.son.toca("mec-golpe", 0.5, pos); j.chispas.salta(p, 5, Color("d0c4b0"), 2.4, Vector3(-desde.x, 0.4, -desde.y), 0.3, 1.2); j.historia.cerrado(self); return
	vida -= danio; for m in [n, parpado]: if m: m.set_instance_shader_parameter("golpe", 1.0)
	j.despues(0.07, func(): for m in [n, parpado]: if is_instance_valid(m): m.set_instance_shader_parameter("golpe", 0.0))
	j.son.toca("impacto" if bala else "golpe", 0.7, pos); var c := Color("8adcf0") if tipo == "corazon" else Color("ffb04c"); j.chispas.salta(p, 10, c, 3.2, Vector3(-desde.x, 0.5, -desde.y), 0.6, 1.5)
	if vida <= 0.0:
		roto(); j.son.toca("revienta", 0.8, pos); j.son.toca("sordo", 0.9); j.sacude(6.0); j.destello(Vector3(pos.x, 1.4, pos.y), Color(1.2, 3.0, 3.6) if tipo == "corazon" else Color(3.6, 2.0, 0.7), 9.0, 0.7)
		j.chispas.salta(position + Vector3(0, 1.2, 0), 40, c, 6.0, Vector3.UP, 0.9, 1.9); j.chispas.salta(position + Vector3(0, 1.0, 0), 16, Color("4a4038"), 2.0, Vector3.UP, 1.6, 3.2, -0.3); j.murio(self)
