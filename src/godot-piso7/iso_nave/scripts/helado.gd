class_name IsoNHelado
extends Iso5Poseido
## Un poseído que quedó bajo la nieve. No se mueve hasta que alguien le pasa cerca; ahí se levanta. También los hay de pie, quietos como estacas.

var tapado := false ## está acostado, bajo la nieve
var _huella := Vector2(999, 999)
func pone(juego: Node, cual: String, p: Vector2, g: String) -> void:
	super.pone(juego, cual, p, g); ficha = ficha.duplicate(); ficha.vel *= IsoNAjustes.VEL_HELADO; ficha.corre *= IsoNAjustes.VEL_HELADO; vida *= IsoNAjustes.VIDA_HELADO; for m in mallas: m.set_instance_shader_parameter("helado", randf_range(0.7, 1.0)); m.set_instance_shader_parameter("tinte", Color.WHITE)
func entierra() -> void: tapado = true; estado = "helado"; anima("cae", 1.0, 0.0, true); ap.seek(dura("cae") - 0.02, true)
func manso() -> bool: return estado == "helado" or super.manso()
func parado() -> bool: return estado != "helado" and super.parado()
func despierta() -> void:
	if estado != "helado": return
	tapado = false; estado = "para"; t = 0.0; anima("para", 1.0, 0.1, true); sabe = true; blanco = j.presa(self); _busca = blanco.pos; alerta = 1.0; _signo = Iso5Ajustes.SIGNO; j.son.toca("bufido", 0.8, pos); j.son.toca("nieve", 0.9, pos); j.chispas.salta(position + Vector3(0, 0.4, 0), 22, Color("cfdaf0"), 2.6, Vector3.UP, 0.9, 2.6, 6.0)
func pega(danio: float, desde: Vector2, fuerte := false, bala := false) -> void:
	if estado == "helado": despierta(); return
	super.pega(danio, desde, fuerte, bala); j.chispas.salta(position + Vector3(0, 1.1, 0), 5, Color("dfe8f8"), 2.0, Vector3(desde.x, 0.4, desde.y), 0.8, 2.0)
func avanza(dt: float) -> void:
	if estado == "helado":
		t += dt; if pos.distance_to(j.tomero.pos) > 34.0: visible = false; return
		visible = true; position = Vector3(pos.x, j.mundo.alto(pos.x, pos.y) - 0.20 + (sin(t * 23.0) * 0.012 if pos.distance_to(j.tomero.pos) < 8.0 else 0.0), pos.y); encara(mira); ap.advance(0.0)
		if not j.historia.maneja() and ([j.tomero] + j.amigos()).any(func(q): return q.pos.distance_to(pos) < IsoNAjustes.DESPIERTA): despierta()
		return
	super.avanza(dt)
	if parado() and visible and _huella.distance_to(pos) > 0.34: j.mundo.pisa_nieve(pos, 0.15, 0.6); _huella = pos
