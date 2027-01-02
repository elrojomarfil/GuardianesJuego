class_name IsoERamirez
extends IsoECuerpo
## Ramírez mutado. En el piso persigue, tira el manotazo o se prende; a veces trepa: arriba no se lo ve, se oye y cae revoque, y se tira encima. Si la pierde de vista ("?") va al último lugar donde supo de ella.

signal escapa(que: String) ## rejilla, arranca, fuera
var cuarto := "living7a" ## dónde trepa
var toda := IsoEAjustes.R_VIDA
var se_va := false ## el del 5: cuando le queda poca vida se escapa por el ducto
const DUCTO := Vector2(9.5, 4.95)

const REPITEN := ["quieto", "camina", "corre", "acecha", "agarra", "encima", "descoloca", "rendido"]
var j: Node
var pos := Vector2(19.8, 1.9)
var mira := Vector2.DOWN
var vida := IsoEAjustes.R_VIDA
var estado := "fuera" ## fuera, sale, piso, duda, ataca, salta, agarra, encima, golpeado, empujado, descoloca, sube, techo, acecha, cae, rendido, muere, cadaver
var t := 0.0
var sabe := false
var _signo := 0.0
var _busca := Vector2.ZERO
var _olvida := 0.0
var _pausa := 0.0
var _piso := 0.0 ## cuánto hace que anda por el piso
var _pego := false
var _subio := false ## una vez, a media pelea, trepa seguro
var _agarro := false
var _empuje := Vector2.ZERO
var _polvo := 0.0
var _paso := 0.0
var _golpes := 0
var _voz_t := 0.0

func arma_() -> void: carga("ramirez", REPITEN); _bulto(false); anima("quieto"); visible = false
func _bulto(roto: bool) -> void:
	for m in mallas:
		if m.name == "bulto": m.visible = not roto
		elif m.name == "roto": m.visible = roto
func fuera() -> void: estado = "fuera"; visible = false; vida = toda; rotation.x = 0.0; _piso = 0.0; _subio = false; sabe = false; _signo = 0.0; _bulto(false); position.y = 0.0; pos = Vector2(19.8, 1.9)
func deja_muerto(p: Vector2) -> void: estado = "cadaver"; visible = true; _bulto(true); pos = p; anima("muere"); ap.seek(1.09, true); position = Vector3(p.x, 0, p.y)
func vivo() -> bool: return not estado in ["fuera", "muere", "cadaver", "rendido", "huye", "ducto"]
func arriba() -> bool: return estado in ["techo", "acecha", "asoma"]
func tirable() -> bool: return vivo() and estado != "sale" or estado == "rendido"
func en_el_piso() -> bool: return estado in ["piso", "duda", "ataca", "salta", "golpeado", "empujado", "descoloca", "rendido"]
func mal_parado() -> bool: return estado in ["descoloca", "empujado"]
func _pone(e: String, a := "", vel := 1.0) -> void: estado = e; t = 0.0; _pego = false; if a: anima(a, vel, 0.08, true)
func _voz(q: String, vol := 0.8) -> void: j.son.toca("mutado-" + q, vol, pos)
func _anda() -> float: return lerpf(IsoEAjustes.R_RENGO, 1.0, clampf(vida / toda * 1.6, 0.0, 1.0))
func alto() -> float: return 1.75
func signo() -> String: return "" if not visible or not vivo() or arriba() else "!" if _signo > 0.0 else "?" if estado == "duda" else ""
func desde_el_signo() -> float: return IsoEAjustes.SIGNO - _signo if _signo > 0.0 else 9.0
func _ve() -> bool: return j.josefa.estado != "muerta" and j.mundo.corta(pos, j.josefa.pos, 2.2) >= 0.99
func _lo_vio() -> void: if not sabe: sabe = true; _signo = IsoEAjustes.SIGNO; _voz("chilla", 0.7)
func oye(p: Vector2, r: float) -> void: if vivo() and pos.distance_to(p) < r: _busca = p; _olvida = IsoEAjustes.R_OLVIDA; if estado == "duda": _pone("piso")

func sale() -> void: _pone("sale", "corre", 1.2); visible = true; pos = Vector2(19.65, 1.4); mira = Vector2.DOWN; _voz("ataca", 1.0)
## Aparece prendido del techo, cabeza abajo, y se queda ahí hasta que le digan.
## Arranca arriba, sobre ese punto, y se tira: es como sigue la cinemática.
func se_tira(p: Vector2) -> void: pos = p; mira = Vector2.UP; visible = false; sabe = true; _polvo = 0.0; _pone("acecha")
func asoma(p: Vector2) -> void: vida = toda; pos = p; mira = Vector2(-0.4, 1).normalized(); visible = true; sabe = true; _pone("asoma", "acecha"); _voz("ataca", 1.0)
func trepa() -> void: if estado == "asoma": _pone("techo"); visible = false; _polvo = 0.0; _voz("sisea", 0.9)
func _escapa() -> void:
	if estado in ["agarra", "encima"]: j.josefa.zafa = 9.0; j.josefa.forcejea()
	position.y = 0.0; _pone("huye"); _voz("chilla", 1.0)
func suelta() -> void: if estado in ["agarra", "encima"]: position.y = 0.0; _al_piso(1.6)
func _al_piso(pausa: float) -> void: _pone("piso"); _pausa = pausa; position.y = 0.0

func empujado(d: Vector2, zafo := false) -> void:
	if not estado in ["piso", "duda", "ataca", "salta", "golpeado", "agarra", "encima", "descoloca", "empujado"]: return
	mira = -d; _empuje = d * (5.6 if zafo else 4.8); position.y = 0.0; _pone("empujado", "empujado"); _voz("chilla", 0.6)
func pegable() -> bool: return en_el_piso()
func pega(danio: float, d: Vector2, bala: bool, _fuerte := false) -> void:
	if estado == "rendido":
		if bala: t = IsoEAjustes.R_RENDIDO
		else: remate()
	if not vivo(): return
	vida -= danio * (IsoEAjustes.DANIO_MAL if mal_parado() else 1.0); _golpes += 1; brilla(1.0); j.despues(0.06, brilla.bind(0.0)); var y := 2.3 if arriba() else 0.75
	j.chispas.salta(Vector3(pos.x, y, pos.y), 14, Color("6a1c22", 0.02), 2.6, Vector3(d.x, 0.5, d.y), 6.0, 1.5); j.chispas.salta(Vector3(pos.x, y, pos.y), 5, Color(0.3, 0.8, 0.3, 0.3), 2.0, Vector3(d.x, 0.6, d.y), 4.0, 1.3); j.son.toca("impacto" if bala else "golpe", 0.8, pos); _empuje = d * 1.1; _busca = j.josefa.pos; _olvida = IsoEAjustes.R_OLVIDA; _lo_vio()
	if arriba(): _pone("cae", "cae"); _pego = true; vida = maxf(vida, 0.5); return # lo bajó de un tiro: cae mal
	if se_va and vida <= IsoEAjustes.R5_HUYE: _escapa(); return
	if vida <= 0.0: if estado in ["agarra", "encima"]: j.josefa.zafa = 9.0; j.josefa.forcejea()
	if vida <= 0.0: position.y = 0.0; _pone("rendido", "rendido"); _voz("sisea", 0.9); return
	if estado in ["piso", "duda", "golpeado", "salta"] and (not bala or _golpes % 3 == 0): _pone("golpeado", "golpeado"); if randf() < 0.5: _voz("chilla", 0.6)
	if estado == "golpeado": _pausa = maxf(_pausa, 0.25)
func remate() -> void: if estado == "rendido": _muere()
func _muere() -> void:
	_pone("muere", "muere"); _voz("muere", 1.0); j.despues(0.42, _revienta); j.historia.murio()
func _revienta() -> void:
	_bulto(true); j.son.toca("revienta", 1.0, pos); j.son.toca("salpica", 0.8, pos); j.sacude(5.0); var p := Vector3(pos.x, 0.8, pos.y)
	j.chispas.salta(p, 46, Color("8a2c34", 0.02), 4.2, Vector3.UP * 0.9, 9.0, 1.9); j.chispas.salta(p, 34, Color(0.3, 0.75, 0.28, 0.35), 4.6, Vector3.UP, 9.0, 1.7); j.destello(p, Color(0.3, 1.0, 0.45), 5.0, 0.5)

func avanza(dt: float) -> void:
	if estado in ["fuera"]: return
	t += dt; _signo -= dt; _pausa -= dt; _voz_t -= dt; var J: IsoEJosefa = j.josefa; var o := J.pos; var d := o - pos; var l := d.length(); var y := 0.0
	if _empuje != Vector2.ZERO and not arriba():
		var q: Vector2 = j.mundo.saca(pos + _empuje * dt, 0.34); if estado == "empujado" and q.distance_to(pos) < _empuje.length() * dt * 0.45 and _empuje.length() > 1.6: _empuje = Vector2.ZERO; vida = maxf(0.5, vida - 0.6); j.son.toca("golpe", 0.9, pos); j.sacude(2.0); j.chispas.salta(Vector3(pos.x, 1.0, pos.y), 10, Color("b0a890", 0.02), 1.4, Vector3.UP, 0.9, 1.3); _pone("descoloca", "descoloca")
		pos = q; _empuje = _empuje.move_toward(Vector2.ZERO, 11.0 * dt)
	match estado:
		"sale": _hacia(Vector2(19.6, 4.9), IsoEAjustes.R_PISO * 1.25, dt); if pos.y > 4.4 or t > 2.0: _busca = o; _al_piso(0.5); _lo_vio()
		"asoma": y = 2.5; _cae_polvo(dt, 0.2, false)
		"huye": _hacia(DUCTO, IsoEAjustes.R_PISO * 1.3, dt); if pos.distance_to(DUCTO) < 0.3 or t > 7.0: _pone("ducto", "salta"); escapa.emit("rejilla")
		"ducto": # trepa por la pared, arranca la rejilla y se mete
			mira = Vector2.LEFT; pos = Vector2(lerpf(pos.x, 9.36, minf(1.0, dt * 8.0)) if t < 1.15 else 9.36 - (t - 1.15) * 2.4, lerpf(pos.y, DUCTO.y, minf(1.0, dt * 8.0))); y = smoothstep(0.05, 0.5, t) * 1.5 + (sin(t * 42.0) * 0.03 if t > 0.5 and t < 1.0 else 0.0)
			if t > 1.0 and not _pego: _pego = true; anima("corre", 1.4, 0.1); escapa.emit("arranca")
			if t > 1.75: fuera(); escapa.emit("fuera"); return
		"piso":
			if se_va and vida <= IsoEAjustes.R5_HUYE: _escapa()
			else: _persigue(dt, d, l)
		"duda":
			anima("quieto", 1.3, 0.2); mira = mira.rotated(sin(t * 3.0) * dt * 1.8); if _ve() and (l < 5.0 or absf(angle_difference(mira.angle(), d.angle())) < 1.2): _lo_vio(); _al_piso(0.3)
			elif t > 2.4: _busca = j.mundo.saca(o + Vector2.from_angle(randf() * TAU) * 1.8, 0.35); _olvida = 5.0; _pone("piso") # la huele: se acerca, sin saber bien dónde está
		"ataca":
			if t < 0.35: mira = mira.slerp(d.normalized(), minf(1.0, dt * 7.0)) if l > 0.05 else mira
			elif t < 0.55: pos = j.mundo.saca(pos + mira * 2.2 * dt, 0.34)
			if t > 0.48 and not _pego:
				_pego = true; if l < IsoEAjustes.R_ALCANZA + 0.15 and absf(angle_difference(mira.angle(), d.angle())) < 0.8 and J.alcanzable(): J.manotazo()
				else: j.son.toca("aire", 0.5, pos)
			if t > 1.0: _al_piso(IsoEAjustes.R_PAUSA)
		"salta":
			if t < 0.2 and l > 0.05: mira = mira.slerp(d.normalized(), minf(1.0, dt * 9.0))
			elif l > 0.6: pos = j.mundo.saca(pos + mira * 4.4 * dt, 0.34)
			if t > 0.24 and l < 0.85 and J.alcanzable(): _pone("agarra", "agarra"); J.la_agarra(self, "frente"); _voz("chilla", 0.7)
			elif t > 0.5: _pone("descoloca", "descoloca"); j.son.toca("aire", 0.5, pos)
		"agarra": pos = pos.lerp(o - J.mira * -0.62, minf(1.0, dt * 12.0)); mira = d.normalized() if l > 0.05 else mira
		"encima": pos = o - J.mira * 0.30; mira = J.mira; y = 0.55
		"golpeado": if t > 0.34: estado = "piso"
		"empujado": if t > 0.62: _al_piso(IsoEAjustes.R_TRAS_EMPUJON)
		"descoloca": if t > IsoEAjustes.R_DESCOLOCA: _al_piso(0.3)
		"sube": y = smoothstep(0.1, 0.55, t) * 2.7; if t > 0.55: _pone("techo"); visible = false; _polvo = 0.0
		"techo": _por_el_techo(dt, o, l)
		"acecha":
			_cae_polvo(dt, 0.05, true); if t > IsoEAjustes.R_ACECHA: _pone("cae", "cae"); visible = true; _voz("ataca", 0.9)
		"cae":
			visible = true; y = maxf(0.0, 2.5 - 32.0 * t * t); if t > 0.28 and y <= 0.0 and not _pego:
				_pego = true; j.sacude(3.0); j.son.toca("golpe", 1.0, pos); if l < 0.75 and J.alcanzable(): _pone("encima", "encima"); J.la_agarra(self, "encima"); return
			if t > 0.4 and _pego: position.y = 0.0; _pone("descoloca", "descoloca")
		"rendido": if t > IsoEAjustes.R_RENDIDO: _muere()
		"muere": if t > 1.15: estado = "cadaver"
	rotation.x = PI if estado == "asoma" else 0.0; position = Vector3(pos.x, y, pos.y); encara(mira); super.avanza(dt)

func _hacia(p: Vector2, vel: float, dt: float) -> void:
	var h: Vector2 = j.mundo.camino(pos, p, self) - pos; if h.length() < 0.03: return
	h = h.normalized(); mira = Vector2.from_angle(rotate_toward(mira.angle(), h.angle(), dt * 8.0)); var antes := pos; pos = j.mundo.saca(pos + h * vel * dt, 0.28); anima("corre" if vel > 1.7 else "camina", vel / 2.6 if vel > 1.7 else vel / 1.2, 0.12)
	_paso += antes.distance_to(pos); if _paso > 0.55: _paso = 0.0; _voz("paso", 0.75)
func _persigue(dt: float, d: Vector2, l: float) -> void:
	var J: IsoEJosefa = j.josefa; _piso += dt; var veo := _ve()
	if veo: _busca = J.pos; _olvida = IsoEAjustes.R_OLVIDA; _lo_vio()
	_olvida -= dt; if _voz_t < 0.0: _voz_t = randf_range(2.0, 4.5); _voz("sisea", 0.6)
	if J.estado == "muerta": anima("quieto", 1.0, 0.2); return
	if not veo and (pos.distance_to(_busca) < 0.5 or _olvida < 0.0): sabe = false; _pone("duda"); _voz("sisea", 0.5); return
	if veo and (_piso > IsoEAjustes.R_SUBE and l > 1.6 or not _subio and vida < toda * 0.6) and _hay_techo(pos) and _hay_techo(J.pos): _piso = 0.0; _subio = true; _pone("sube", "salta"); _voz("chilla", 0.8); return
	if _pausa > 0.0: # la rodea, sin entrar
		if veo and l < 2.6: mira = mira.slerp(d.normalized(), minf(1.0, dt * 6.0)); anima("acecha", 1.0, 0.15); if l < 1.5: pos = j.mundo.saca(pos - d.normalized() * 0.8 * dt, 0.3)
		else: _hacia(_busca, IsoEAjustes.R_PISO * 0.55, dt)
		return
	if veo and l < IsoEAjustes.R_ALCANZA and J.alcanzable(): _agarro = not _agarro and randf() < IsoEAjustes.R_AGARRA; _pone("salta" if _agarro else "ataca", "salta" if _agarro else "ataca"); _voz("ataca", 0.7); return
	if veo and l < 1.0: mira = mira.slerp(d.normalized(), minf(1.0, dt * 6.0)); anima("acecha", 1.0, 0.15); return
	_hacia(_busca, IsoEAjustes.R_PISO * _anda(), dt)

## Solo trepa donde hay lugar: el living del 7 A y el pasillo del 5.
func _hay_techo(p: Vector2) -> bool: return (j.mundo.cuartos[cuarto] as Rect2).grow(-0.3).has_point(p)
func _por_el_techo(dt: float, o: Vector2, l: float) -> void:
	_cae_polvo(dt, 0.13, false); var va := o - pos
	if not _hay_techo(o): if t > 1.2: _pone("cae", "cae"); return
	if l > 0.3: pos += va.normalized() * minf(l, IsoEAjustes.R_TECHO * dt)
	_paso += IsoEAjustes.R_TECHO * dt; if _paso > 0.6: _paso = 0.0; _voz("paso", 0.9)
	if t > 1.0 and l < 0.35 or t > 9.0: _pone("acecha"); _voz("sisea", 1.0)
## Lo único que lo delata cuando está arriba: el revoque que cae y las gotas verdes.
func _cae_polvo(dt: float, cada: float, mucho: bool) -> void:
	_polvo -= dt; if _polvo > 0.0: return
	_polvo = cada; var p := Vector3(pos.x + randf_range(-0.35, 0.35), 2.35, pos.y + randf_range(-0.35, 0.35)); j.chispas.salta(p, 2 if mucho else 1, Color(0.82, 0.78, 0.68, 0.10), 0.3, Vector3.DOWN, 2.2, 1.4, 6.0); if randf() < (0.6 if mucho else 0.25): j.chispas.salta(p, 1, Color(0.3, 0.85, 0.35, 0.4), 0.3, Vector3.DOWN, 3.0, 1.5, 8.0)
