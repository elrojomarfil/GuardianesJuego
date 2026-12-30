# PROTOTYPE - NOT FOR PRODUCTION
class_name Desprendido
extends Poseido
## Uno de los tres que se despegan del Conglomerado: dos se arrastran y uno camina. Van derecho a Tomero y pegan de cerca.

var _descansa := 0.0
func pone(juego: Node, cual: String, p: Vector2, g: String) -> void:
	j = juego; tipo = cual; ficha = Ajustes.SUELTO[cual]; vida = ficha.vida; pos = p; grupo = g; sabe = true; ancho = 0.34; estado = "sale"; carga("suelta_" + cual, ["anda"]); anima("sale"); position = Vector3(p.x, 0, p.y)
func parado() -> bool: return estado in ["anda", "ataca"]
func oye(_a: Vector2, _r: float, _d: float) -> void: pass
func signo() -> String: return ""
func suelta(d: Vector2) -> void: _empuje = d * 4.0; _descansa = 1.0; estado = "anda"
func avanza(dt: float) -> void:
	t += dt; _descansa -= dt; var T: Tomero = j.tomero; var d := T.pos - pos; var l := d.length(); pos = j.mundo.saca(pos + _empuje * dt, 0.25); _empuje = _empuje.move_toward(Vector2.ZERO, 9.0 * dt)
	match estado:
		"sale": if t > dura("sale"): estado = "anda"; t = 0.0
		"anda":
			mira = Vector2.from_angle(rotate_toward(mira.angle(), (j.mundo.camino(pos, T.pos, self) - pos).angle(), dt * 3.0))
			if l < 1.05 and _descansa <= 0.0 and T.alcanzable(): estado = "ataca"; t = 0.0; _pego = false; anima("ataca", 1.0, 0.1, true); j.son.toca("bufido", 0.6, pos)
			elif l > 0.85: pos = j.mundo.saca(pos + mira * ficha.vel * dt, 0.25); anima("anda", 1.0, 0.15)
		"ataca":
			if t > dura("ataca") * 0.5 and not _pego: _pego = true; if l < 1.25 and T.alcanzable(): T.revolea(1, d.normalized() * 1.5)
			if t > dura("ataca"): estado = "anda"; _descansa = 1.1
	position = Vector3(pos.x, 0, pos.y); encara(mira); ap.advance(dt)
func cae() -> void: if vivo(): estado = "muerto"; anima("muere", 1.0, 0.08, true); j.son.toca("muere", 0.6, pos)
func pega(danio: float, desde: Vector2, _fuerte := false, bala := false) -> void:
	if not vivo(): return
	vida -= danio; brilla(1.0); j.despues(0.06, brilla.bind(0.0)); _empuje = desde * 2.0; j.son.toca("impacto" if bala else "golpe", 0.8, pos); j.chispas.salta(position + Vector3(0, 0.7, 0), 10, Color("7a1616"), 2.4, Vector3(desde.x, 0.5, desde.y), 6.0, 1.7); if vida <= 0.0: cae()
