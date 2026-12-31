class_name IsoNHelado
extends IsoSPoseido
## Un poseído que quedó bajo la nieve, con el cuerpo y el sigilo de iso_sigilo/. No se mueve hasta que alguien le pasa cerca caminando o hace mucho ruido; ahí se levanta. Agachado se puede pasar al lado. También los hay de pie, quietos como estacas o dando vueltas.

var tapado := false ## está acostado, bajo la nieve
var _huella := Vector2(999, 999)
func pone(juego: Node, cual: String, p: Vector2, g: String) -> void:
	super.pone(juego, cual, p, g); ficha = ficha.duplicate(); ficha.vel *= IsoNAjustes.VEL_HELADO; ficha.corre *= IsoNAjustes.VEL_HELADO; vida *= IsoNAjustes.VIDA_HELADO; for m in mallas: m.set_instance_shader_parameter("helado", randf_range(0.7, 1.0)); m.set_instance_shader_parameter("tinte", Color.WHITE)
func entierra() -> void: tapado = true; estado = "helado"; anima("para", 0.0, 0.0, true); ap.advance(0.0)
func manso() -> bool: return estado == "helado" or super.manso()
func parado() -> bool: return estado != "helado" and super.parado()
func despierta() -> void:
	if estado != "helado": return
	tapado = false; estado = "para"; t = 0.0; anima("para", 1.0, 0.1, true); sabe = true; blanco = j.presa(self); _busca = blanco.pos; alerta = 1.0; _signo = Iso5Ajustes.SIGNO; j.son.toca("bufido", 0.8, pos); j.son.toca("nieve", 0.9, pos); j.chispas.salta(position + Vector3(0, 0.4, 0), 22, Color("cfdaf0"), 2.6, Vector3.UP, 0.9, 2.6, 6.0)
func pega(danio: float, desde: Vector2, fuerte := false, bala := false) -> void:
	if estado == "helado": despierta(); return
	super.pega(danio, desde, fuerte, bala); j.chispas.salta(position + Vector3(0, 1.1, 0), 5, Color("dfe8f8"), 2.0, Vector3(desde.x, 0.4, desde.y), 0.8, 2.0)
## Lo llevó por delante la camioneta: sale volando para donde iba.
func atropella(v: Vector2) -> void: if trapo: trapo.golpe(Vector3(v.x, 1.8, v.y) * IsoNAjustes.VUELAN, IsoSTrapo.PECHO, 0.7)
## Bajo la nieve solo llegan los ruidos fuertes, y de cerca.
func oye(donde: Vector2, radio: float, dt: float) -> void:
	if estado != "helado": super.oye(donde, radio, dt); return
	var r := radio * IsoNAjustes.OYE_TAPADO; var d := pos.distance_to(donde); if radio < 12.0 or d > r: return
	oyo += (1.25 - d / r) * dt * 1.3; if oyo > 1.0: despierta()
## A la camioneta la ven y la oyen de lejos; en el viento blanco no se ve nada.
func cuanto_ve(o: Vector2) -> float:
	var l := o.distance_to(pos); if j.historia.maneja(): return 2.5 if l < IsoNAjustes.VEN_CAMIONETA and estado != "atrapado" else 0.0
	return 0.0 if l > lerpf(IsoSAjustes.VE, IsoNAjustes.VEN_BLANCO, j._blanco) else super.cuanto_ve(o)
## Alguien caminando cerca. A los que van agachados con Tomero no los siente.
func _lo_pisan() -> bool:
	if j.historia.maneja(): return false
	if j.tomero.agachado: return j.tomero.pos.distance_to(pos) < IsoNAjustes.DESPIERTA_AGACHADO
	return ([j.tomero] + j.amigos()).any(func(q): return q.pos.distance_to(pos) < IsoNAjustes.DESPIERTA)
func avanza(dt: float) -> void:
	if estado == "helado":
		t += dt; oyo = maxf(0.0, oyo - dt * 0.05); if pos.distance_to(j.tomero.pos) > 34.0: visible = false; return
		visible = true; position = Vector3(pos.x, j.mundo.alto(pos.x, pos.y) - 0.20 + (sin(t * 23.0) * 0.012 if pos.distance_to(j.tomero.pos) < 8.0 else 0.0), pos.y); encara(mira); ap.advance(0.0)
		if _lo_pisan(): despierta()
		return
	super.avanza(dt)
	if parado() and visible and _huella.distance_to(pos) > 0.34: j.mundo.pisa_nieve(pos, 0.15, 0.6); _huella = pos
