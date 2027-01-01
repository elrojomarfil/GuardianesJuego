class_name IsoMEco
extends Iso5Poseido
## Una copia de Tomero. Repite lo que hizo el jugador un rato antes, paso por paso. No se le gana a los tiros: lo que le tiran, después lo tira él.
## Cada tanto una se suelta y lo viene a buscar. Ésa se deshace si toca a otra copia que está repitiendo.

var ecos: IsoMEcos
var atras := 4.0 ## cuántos segundos después repite
var falta := 0.0 ## cuánto le falta al cuerpo: 0 entero, 1 nada
var _arma: MeshInstance3D
var _fal: MeshInstance3D
var _suelto := 0.0 ## cuánto hace que anda suelto
var _v := Vector2.ZERO
var _tiro := 0.0 ## hasta qué momento del rastro ya tiró
var _aviso := 0.0

func nace(e: IsoMEcos, cuanto: float) -> void:
	ecos = e; j = e.j; atras = cuanto; tipo = "eco"; ancho = 0.3; vida = 1.0; carga("../../iso_nave/modelos/tomero", Iso5Tomero.REPITEN); _arma = mallas.filter(func(q): return String(q.name).begins_with("escopeta"))[0]; _fal = mallas.filter(func(q): return String(q.name).begins_with("fal"))[0]; _fal.visible = false
	for m in mallas: m.set_instance_shader_parameter("tinte", Color(0.72, 0.84, 1.0))
	anima("quieto"); _borra(0.0)
func planta(p: Vector2, m: Vector2) -> void: estado = "quieto"; pos = p; mira = m; falta = 0.0; visible = true; _pone()
func vivo() -> bool: return estado in ["copia", "avisa", "suelto", "agarra", "dolor"]
func despierto() -> bool: return estado in ["avisa", "suelto"] or estado in ["agarra", "dolor"] and _suelto > 0.0
func repite() -> bool: return estado == "copia" and falta < 0.4
func parado() -> bool: return estado in ["avisa", "suelto", "agarra", "dolor"]
func manso() -> bool: return false
func signo() -> String: return ""
func oye(_a: Vector2, _b: float, _c: float) -> void: pass
func _que(e: String) -> void: estado = e; t = 0.0

## Se borra, y al rato vuelve a estar donde le toca.
func _borra(cuanto: float) -> void: _que("borrado"); _aviso = cuanto; _suelto = 0.0
func deshace(ceniza := true) -> void:
	if ceniza: j.chispas.salta(position + Vector3(0, 1.0, 0), 34, Color("a8b8c8"), 1.8, Vector3.UP, 1.2, 2.6, -0.15); j.son.toca("sordo", 0.7, pos)
	_borra(1.0)
func termina() -> void: _que("fin"); j.chispas.salta(position + Vector3(0, 1.0, 0), 46, Color("a8b8c8"), 1.6, Vector3.UP, 1.4, 3.4, -0.15); j.son.toca("cae", 0.4, pos)
func frena() -> void: _que("frenado"); visible = true; anima("quieto", 1.0, 0.4)
func despierta() -> void: if estado == "copia" and falta < 0.4: _que("avisa"); _suelto = 0.01; anima("quieto", 1.0, 0.25); j.son.toca("cruje", 0.7, pos)
func suelta(d: Vector2) -> void: _que("dolor"); _empuje = d * 4.6; anima("empujado" if ap.has_animation("empujado") else "golpeado", 1.0, 0.06, true)
func _sigue() -> void: _que("dolor")
func pega(_danio: float, desde: Vector2, _fuerte := false, bala := false) -> void:
	if not vivo(): return
	brilla(0.7); j.despues(0.06, func(): if is_instance_valid(self): brilla(0.0)); j.son.toca("impacto" if bala else "golpe", 0.5, pos); j.chispas.salta(position + Vector3(0, 1.2, 0), 8, Color("a8b8c8"), 2.0, Vector3(desde.x, 0.5, desde.y), 1.0, 1.8)
	if estado == "copia": despierta()
	elif estado != "agarra": suelta(desde * 0.7)

func avanza(dt: float) -> void:
	t += dt; var T: Iso5Tomero = j.tomero; var hora: float = ecos.hora - atras
	match estado:
		"borrado":
			falta = move_toward(falta, 1.0, dt * 3.0); visible = falta < 0.98
			if t > _aviso and falta >= 1.0 and ecos.anda and hora > ecos.desde(): _que("copia"); _tiro = hora; _pega_a(hora)
		"copia":
			falta = move_toward(falta, 0.0, dt * 1.4); visible = true; _pega_a(hora); _los_tiros(hora)
			if ecos.muerde() and falta < 0.2 and T.alcanzable() and pos.distance_to(T.pos) < 0.55: T.lo_agarra(self)
		"avisa":
			mira = Vector2.from_angle(rotate_toward(mira.angle(), (T.pos - pos).angle(), dt * 4.0)); if t > IsoMAjustes.ECO.avisa: _que("suelto")
		"suelto":
			_suelto += dt; var d := T.pos - pos; var a: Vector2 = d if j.mundo.corta(pos, T.pos, 0.4) > 0.98 else j.mundo.camino(pos, T.pos, self) - pos; _v = _v.move_toward(a.normalized() * IsoMAjustes.ECO.corre, dt * 9.0)
			if _v.length() > 0.2: mira = Vector2.from_angle(rotate_toward(mira.angle(), _v.angle(), dt * 7.0))
			var antes := pos; pos = j.mundo.saca(pos + _v * dt, 0.3); var v := antes.distance_to(pos) / maxf(dt, 0.001); anima("corre" if v > 2.0 else "camina" if v > 0.2 else "quieto", v / (3.6 if v > 2.0 else 1.38) if v > 0.2 else 1.0, 0.15)
			if d.length() < 0.7 and T.alcanzable(): T.lo_agarra(self)
			elif _suelto > IsoMAjustes.ECO.cansa: deshace()
		"agarra": mira = (T.pos - pos).normalized(); anima("empuja", 0.35, 0.1); if T._agarra != self: _que("dolor")
		"dolor":
			pos = j.mundo.saca(pos + _empuje * dt, 0.3); _empuje = _empuje.move_toward(Vector2.ZERO, dt * 9.0)
			if t > 0.9 and _suelto > 0.0: _que("suelto"); _v = Vector2.ZERO
			elif t > 0.9: deshace()
		"frenado": falta = move_toward(falta, 0.0, dt * 2.0); mira = Vector2.from_angle(rotate_toward(mira.angle(), (T.pos - pos).angle(), dt * 1.6))
		"fin": falta = move_toward(falta, 1.0, dt * 0.8); visible = falta < 0.98
	_pone()
	if capas and estado != "copia": capas.suelta()
	if visible:
		ap.advance(dt)
		if capas: capas.aplica(dt)
func _pone() -> void: position = Vector3(pos.x, 0, pos.y); encara(mira); for m in mallas: m.set_instance_shader_parameter("deshace", clampf(0.10 + falta + (0.22 * absf(sin(t * 23.0)) if estado == "avisa" else 0.0), 0.0, 1.0)); m.set_instance_shader_parameter("mojado", 0.7 if despierto() else 0.0)
func _pega_a(h: float) -> void:
	var q: Array = ecos.donde(h); pos = q[1]; mira = q[2]; _arma.visible = not q[5]; _fal.visible = q[5]; if ap.has_animation(q[3]): anima(q[3], q[4], 0.1); piernas().repite(q[6])
## Lo que tiró el jugador, a la misma hora y para el mismo lado. Avisa con la raya un rato antes.
func _los_tiros(h: float) -> void:
	for q in ecos.tiros:
		if q[0] > h + 0.7 - 0.05 and q[0] <= h + 0.7 and not q[4].has(-atras): q[4].append(-atras); var a: Vector2 = q[1] + q[2] * 0.9; j.balas.avisa(a, a + q[2] * 9.0 * j.mundo.corta(a, a + q[2] * 9.0, 1.3), 0.7, Color(1.0, 0.86, 0.6), 1.22, 0.02)
		if q[0] <= h and q[0] > _tiro: _tira(q)
	_tiro = h
func _tira(q: Array) -> void:
	var m: Vector2 = q[2]; var b := Vector3(pos.x + m.x, 1.22, pos.y + m.y); j.son.toca("fal" if q[3] else "escopeta", 0.8, pos); j.fogonazo(b); j.chispas.salta(b, 8, Color("ffd890"), 7.0, Vector3(m.x, 0.05, m.y), 0.09, 1.5, 0.0); var hasta: float = 9.0 * j.mundo.corta(pos, pos + m * 9.0, 1.25)
	for z in [j.tomero] + ecos.copias:
		var d: Vector2 = z.pos - pos; var l := d.length(); if z == self or l > hasta or absf(angle_difference(m.angle(), d.angle())) > 0.10 + atan2(0.28, l): continue
		if z is IsoMEco:
			if z.despierto(): z.deshace(); ecos.aprendio()
		elif z.alcanzable(): z.revolea(1, m * 3.0)
