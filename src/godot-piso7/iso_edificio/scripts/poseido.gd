class_name IsoEPoseido
extends IsoECuerpo
## Los poseídos. En el 5: el gordo (aprieta), la esposa (en la espalda) y el marido (del cuello), que están en lo suyo hasta que alguien se arrima. En el 6: el hombre (agarra del cuello), la mujer (se cuelga de la espalda) y doña Nélida (agarra de la muñeca).
## Si oyen algo van a mirar ("?"); cuando la ven ("!") la siguen. Nélida está en su rincón, de cara a la pared, hasta que Josefa se le acerca.

signal desperto
signal murio
var j: Node
var tipo := ""
var ficha: Dictionary
var pos := Vector2.ZERO
var mira := Vector2.RIGHT
var vida := 1.0
var estado := "quieto" ## rincon, quieto, duda, busca, ataca, dolor, empujon, cae, piso, para, agarra, muerto
var t := 0.0
var alerta := 0.0
var oyo := 0.0
var sabe := false
var _signo := 0.0
var _mirando := 0.0
var _busca := Vector2.ZERO
var _olvida := 0.0
var _lado := 1.0
var _pego := false
var _empuje := Vector2.ZERO
var _pausa := 0.0
var _paso := 0.0

func pone(juego: Node, cual: String, p: Vector2, m: Vector2, rincon := false) -> void:
	j = juego; tipo = cual; ficha = IsoEAjustes.POSEIDO[cual]; vida = ficha.vida; pos = p; mira = m.normalized(); _lado = [-1.0, 1.0].pick_random(); estado = "rincon" if rincon else "quieto"
	carga(cual, ["quieto", "camina", "muerde"] + ({"mujer": ["cuelga"], "viejita": ["tironea"], "gordo": ["abraza"], "esposa": ["cuelga", "come"], "marido": ["tirado"]}.get(cual, []) as Array)); anima(ficha.get("duerme", "quieto") if rincon else "quieto"); ap.seek(randf() * 2.0, true); position = Vector3(p.x, 0, p.y); encara(mira)
func foto() -> Dictionary: return {"tipo": tipo, "pos": pos, "mira": mira, "vida": vida, "estado": estado if estado in ["muerto", "rincon"] else "quieto", "como": ahora if estado == "muerto" else ""}
func de_foto(f: Dictionary) -> void:
	vida = f.vida; estado = f.estado
	if estado == "muerto": anima(f.como); ap.seek(dura(f.como) - 0.01, true)
	elif estado == "quieto": anima("quieto")

func vivo() -> bool: return estado != "muerto"
func dormida() -> bool: return estado == "rincon"
func despierto() -> bool: return vivo() and not estado in ["rincon", "quieto"]
func arriba() -> bool: return false
func tirable() -> bool: return vivo() and not estado in ["piso"]
func pegable() -> bool: return vivo()
func en_el_piso() -> bool: return estado in ["rincon", "quieto", "duda", "busca", "ataca", "dolor", "agarra", "tiene", "levanta"]
func alto() -> float: return 2.15
func signo() -> String:
	if not vivo() or estado == "rincon": return ""
	return "!" if _signo > 0.0 else "?" if estado == "duda" or estado == "quieto" and maxf(alerta, oyo) > 0.35 else ""
func desde_el_signo() -> float: return IsoEAjustes.SIGNO - _signo if _signo > 0.0 else 9.0
func oye(donde: Vector2, radio: float) -> void:
	var d := pos.distance_to(donde); if d > radio or not vivo() or estado == "rincon": return
	if estado == "quieto": oyo += 1.2 if radio > 20.0 else (1.25 - d / radio) * 0.42
	if estado in ["quieto", "duda"]: _busca = donde; _mirando = 0.0
	elif estado == "busca" and not _ve(): _busca = donde; _olvida = IsoEAjustes.P_OLVIDA
## A quién va: a Espe, si está a la vista y más cerca.
var _por_espe := false
func _blanco() -> Vector2: return j.espe.pos if _por_espe else j.josefa.pos
func _elige() -> void: _por_espe = j.espe.expuesta(self) and pos.distance_to(j.espe.pos) < pos.distance_to(j.josefa.pos) - (0.0 if _por_espe else 0.5) and j.mundo.corta(pos, j.espe.pos, 1.0) >= 0.99
func _ve() -> bool:
	var o := _blanco(); var d := o - pos; var l := d.length(); if j.josefa.estado == "muerta": return false
	return l < ficha.ve * (1.5 if estado == "busca" else 1.0) and (l < 1.1 or absf(angle_difference(mira.angle(), d.angle())) < 1.1 or estado == "busca") and j.mundo.corta(pos, o, 1.4) >= 0.99

func avanza(dt: float) -> void:
	t += dt; _signo -= dt; _pausa -= dt; if estado in ["quieto", "duda", "busca"]: _elige()
	var J: IsoEJosefa = j.josefa; var o := _blanco() if estado != "agarra" else J.pos; var d := o - pos; var l := d.length(); if l > 0.02: d /= l
	if _empuje != Vector2.ZERO: pos = j.mundo.saca(pos + _empuje * dt, 0.28); _empuje = _empuje.move_toward(Vector2.ZERO, 9.0 * dt)
	match estado:
		"rincon": if J.pos.distance_to(pos) < ficha.get("siente", IsoEAjustes.NELIDA_SIENTE) and j.mundo.corta(pos, J.pos, 1.4) >= 0.99 and j.titulo <= 0.0: _despierta()
		"quieto":
			if _ve(): alerta += dt * 1.7; _busca = o
			else: alerta = maxf(0.0, alerta - dt * 0.15)
			oyo = maxf(0.0, oyo - dt * 0.13)
			if alerta > 1.0: _despierta()
			elif oyo > 1.0: _duda()
			elif maxf(alerta, oyo) > 0.35: mira = mira.slerp((_busca - pos).normalized(), minf(1.0, dt * 1.5)) if mira.dot((_busca - pos).normalized()) > -0.95 else mira.rotated(0.1)
		"duda": # va hasta donde sonó, mira para los dos lados y, si no hay nada, se queda ahí
			alerta = alerta + dt * 2.6 if _ve() else maxf(0.0, alerta - dt * 0.3)
			if alerta > 1.0 or l < 1.0: _busca = o; _despierta()
			elif pos.distance_to(_busca) < 0.9 or t > 14.0 or _mirando > 0.0:
				_mirando += dt; mira = mira.rotated(sin(_mirando * 2.6) * dt * 1.5); anima("quieto", 1.0, 0.3); if _mirando > IsoEAjustes.P_DUDA: estado = "quieto"; alerta = 0.0; oyo = 0.0
			else: _camina_a(ficha.vel * IsoEAjustes.P_DUDA_CAMINA, dt)
		"busca":
			var veo := _ve(); if veo: _busca = o; _olvida = IsoEAjustes.P_OLVIDA
			_olvida -= dt
			if J.estado == "muerta": anima("quieto", 1.0, 0.3)
			elif not veo and (pos.distance_to(_busca) < 0.7 or _olvida <= 0.0): _duda()
			elif veo and l < ficha.get("lejos", 1.1):
				mira = mira.slerp(d, minf(1.0, dt * 6.0)) if mira.dot(d) > -0.95 else mira.rotated(0.2)
				if _pausa <= 0.0 and (_por_espe or J.alcanzable()) and not j.enemigos.any(func(z): return z != self and z is IsoEPoseido and z.estado in ["agarra", "ataca"]): estado = "ataca"; t = 0.0; _pego = false; anima("ataca", 1.15, 0.1, true); if randf() < 0.6: _voz()
				else: anima("quieto", 1.0, 0.2)
			else: _camina_a(ficha.corre if l < 4.5 else ficha.vel, dt); if randf() < dt * 0.12: _voz(0.5)
		"ataca":
			if t < 0.5: mira = mira.slerp(d, minf(1.0, dt * 4.0)) if mira.dot(d) > -0.95 else mira
			if t > 0.62 and not _pego:
				_pego = true
				if _por_espe and l < 1.3 and j.espe.expuesta(self): estado = "tiene"; t = 0.0; anima("muerde", 1.0, 0.12, true); j.espe.agarrada(self); return
				if not _por_espe and l < ficha.get("lejos", 1.1) + 0.2 and J.alcanzable() and absf(angle_difference(mira.angle(), d.angle())) < 0.9:
					if randf() < ficha.agarra: _agarra(J); return
					J.manotazo()
				else: j.son.toca("aire", 0.4, pos)
			if t > 0.9: _sigue(0.7)
		"dolor", "empujon": if t > dura(ahora): _sigue(0.5)
		"levanta": if t > dura(ahora) - 0.05: _sigue(0.35)
		"tiene": if j.espe.pos.distance_to(pos) > 0.02: mira = (j.espe.pos - pos).normalized(); pos = pos.lerp(j.espe.pos - mira * 0.5, minf(1.0, dt * 10.0))
		"cae": if t > dura(ahora): estado = "piso"; t = 0.0
		"piso": if t > 0.9: estado = "para"; t = 0.0; anima("parab" if ahora == "boca" else "para", 1.0, 0.1)
		"para": if t > dura(ahora): _sigue(0.3)
		"agarra":
			var q := o - J.mira * 0.36 if ficha.agarre == "espalda" else o + J.mira * (0.92 if ficha.agarre == "muneca" else 0.56); pos = pos.lerp(q, minf(1.0, dt * 12.0)); mira = J.mira if ficha.agarre == "espalda" else -J.mira
			if randf() < dt * 0.5: _voz(0.6)
	if estado != "muerto" and estado != "agarra":
		pos = j.mundo.saca(pos, 0.27)
	position = Vector3(pos.x, 0.18 if estado == "agarra" and ficha.agarre == "espalda" else 0.0, pos.y); encara(mira); super.avanza(dt)

func _camina_a(vel: float, dt: float) -> void:
	var h: Vector2 = (j.mundo.camino(pos, _busca, self) - pos).normalized()
	for z in j.enemigos: if z != self and z.en_el_piso(): var e: Vector2 = pos - z.pos; var q := e.length(); if q < 0.9 and q > 0.01: h += e / q * (0.9 - q) * 1.6
	var antes := pos; h = h.normalized(); mira = Vector2.from_angle(rotate_toward(mira.angle(), h.angle(), dt * 5.0)); pos = j.mundo.saca(pos + h * vel * dt, 0.27)
	if antes.distance_to(pos) < vel * dt * 0.45: pos = j.mundo.saca(pos + Vector2(-h.y, h.x) * _lado * vel * dt, 0.27); if randf() < dt * 0.35: _lado = -_lado
	anima("camina", vel / 0.62 * 0.72, 0.2); _paso += antes.distance_to(pos); if _paso > 0.7: _paso = 0.0; j.son.toca("paso-camina", 0.22, pos, -0.2)
func _voz(vol := 0.75) -> void: j.son.toca("nelida" if tipo == "viejita" else ficha.get("voz", "bufido"), vol, pos, 0.18 if tipo in ["mujer", "esposa"] else 0.0)
func _duda() -> void: estado = "duda"; t = 0.0; sabe = false; alerta = 0.0; oyo = 0.0; _mirando = 0.0; _voz(0.35)
## Lo despertó el otro.
func se_levanta() -> void: if estado == "rincon": _despierta()
func _despierta() -> void:
	var dormia := estado == "rincon"; if not sabe: sabe = true; _signo = IsoEAjustes.SIGNO
	if dormia and ficha.has("duerme"): estado = "levanta"; t = 0.0; alerta = 1.0; anima("levanta", 1.0, 0.1, true); _voz(0.95); desperto.emit(); return
	estado = "busca"; _busca = _blanco(); _olvida = IsoEAjustes.P_OLVIDA; _voz(0.95); if dormia: _pausa = 0.7; desperto.emit()
	for z in j.enemigos: if z != self and z.pos.distance_to(pos) < 4.0 and z.estado == "quieto": z.oyo += 0.6; z._busca = _busca
func _sigue(pausa: float) -> void: estado = "busca"; t = 0.0; _pausa = pausa; _busca = _blanco(); _olvida = IsoEAjustes.P_OLVIDA; if not sabe: sabe = true; _signo = IsoEAjustes.SIGNO
func _agarra(J: IsoEJosefa) -> void: estado = "agarra"; t = 0.0; anima({"cuello": "muerde", "espalda": "cuelga", "muneca": "tironea", "abrazo": "abraza"}[ficha.agarre], 1.0, 0.12, true); J.la_agarra(self, ficha.agarre); _voz(0.9)
## Josefa cayó: la suelta.
func suelta() -> void: if estado == "agarra": _sigue(1.6)
func empujado(d: Vector2, zafo := false) -> void:
	if not en_el_piso(): return
	if estado == "rincon": _despierta(); if ficha.has("duerme"): return
	mira = -d; _empuje = d * (3.6 if zafo else 3.0); t = 0.0; alerta = 1.0; _voz(0.5)
	if zafo and not tipo in ["poseido", "gordo"]: estado = "cae"; anima("cae", 1.0, 0.06, true)
	else: estado = "empujon"; anima("empujado", 1.0, 0.06, true)
func pega(danio: float, d: Vector2, bala: bool, fuerte := false) -> void:
	if not vivo(): return
	var J: IsoEJosefa = j.josefa; if estado == "agarra": J.zafa = 9.0; J.forcejea(); if not vivo(): return
	var dormia := estado == "rincon"; vida -= danio; var de_frente := mira.dot(d) < 0.0; brilla(0.4); j.despues(0.06, brilla.bind(0.0)); fuerte = fuerte or bala and danio > 1.5
	j.chispas.salta(position + Vector3(0, 1.2 if en_el_piso() else 0.3, 0), 16 if bala else 9, Color("7a1616", 0.02), 2.6, Vector3(d.x, 0.5, d.y), 7.0, 1.6); j.son.toca("impacto" if bala else "golpe", 0.85, pos); _empuje = d * (2.4 if fuerte else 1.2)
	if vida <= 0.0:
		var caido: bool = estado in ["cae", "piso", "para"] or dormia and tipo == "marido"; estado = "muerto"; j.son.toca("muere", 0.6, pos); j.chispas.salta(Vector3(pos.x, 0.2, pos.y), 10, Color("5a1012", 0.02), 1.2, Vector3.UP * 0.4, 8.0, 1.4)
		if not caido or ahora in ["para", "parab"]: anima(["cae", "rodillas"].pick_random() if de_frente else "boca", 1.0, 0.05, true)
		murio.emit(); return
	if dormia: _despierta(); if ficha.has("duerme"): return
	alerta = 1.0; sabe = true
	if estado in ["cae", "piso", "para"]: estado = "piso" if ahora not in ["para", "parab"] else estado; t = 0.0 if estado == "piso" else t; return
	if estado == "levanta" or (tipo == "gordo" or ficha.has("duro")) and not fuerte and randf() < 0.6: return
	if bala and not fuerte and estado == "busca" and randf() < 0.45: return # le entra y sigue viniendo
	t = 0.0
	if fuerte: estado = "cae"; mira = -d if de_frente else d; anima("cae" if de_frente else "boca", 1.0, 0.05, true)
	else: estado = "dolor"; anima(["cara", "panza"].pick_random() if de_frente else "nuca", 1.0, 0.05, true)
