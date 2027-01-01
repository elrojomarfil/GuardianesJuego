class_name IsoEEspe
extends IsoECuerpo
## Espe, la nena del 5 A: sigue a Josefa de cerca, a su paso. Si hay algo despierto cerca se queda dura del susto y corre a esconderse. Los poseídos también van por ella: si la agarran forcejea, la muerden y al rato se suelta. Hay que defenderla.

const REPITEN := ["quieto", "camina", "corre", "asustada", "esconde", "forcejea", "agacha", "sentada"]
const ESCONDITES := {"piso0": [Vector2(4.1, 2.7), Vector2(3.4, 2.6)], "piso1": [Vector2(11.5, 8.9), Vector2(9.5, 2.6)], "piso5": [Vector2(12.7, 9.4), Vector2(20.55, 8.8), Vector2(13.6, 2.7), Vector2(11.5, 8.9), Vector2(8.2, 9.5), Vector2(5.9, 3.9), Vector2(7.2, 4.0)], "piso6": [Vector2(8.3, 9.4), Vector2(5.9, 3.9), Vector2(11.5, 9.0), Vector2(20.4, 9.2)], "piso7": [Vector2(8.3, 9.4), Vector2(5.9, 3.9), Vector2(11.5, 9.0), Vector2(20.4, 9.2)]}
var j: Node
var pos := Vector2.ZERO
var mira := Vector2.RIGHT
var vida := IsoEAjustes.E_VIDA
var modo := "nada" ## nada, placard, sigue, dura, huye, esconde, agarrada, caida, escalera
var t := 0.0
var quien: Node3D ## el que la tiene
var escondida := false ## atrás de algo, y no solo agachada
var _libre := 0.0
var _susto := 0.0
var _calma := 0.0
var _mordida := 0.0
var _anda := false
var _corre := false
var _meta := Vector2.ZERO
var _paso := 0.0
var _perdida := 0.0

func arma_() -> void: carga("espe", REPITEN); anima("quieto"); visible = false; for m in mallas: m.set_instance_shader_parameter("propio", 1.0)
func esta() -> bool: return j.historia.tiene.has("espe")
func _a(m: String) -> void: if modo != m: modo = m; t = 0.0
## Al lado de Josefa: al llegar a otro piso o al volver a empezar.
func venir() -> void:
	if not esta(): _a("nada"); visible = false; return
	_suelta(); pos = j.mundo.saca(j.josefa.pos - j.josefa.mira * 0.8, 0.2); mira = j.josefa.mira; _anda = false; _corre = false; _calma = 0.0; _libre = 0.5; _perdida = 0.0; escondida = false; visible = true; _a("sigue"); anima("quieto"); _acomoda()
func en_el_placard(p: Vector2) -> void: pos = p; mira = Vector2.RIGHT; _a("placard"); anima("sentada"); visible = true; position = Vector3(p.x, 0.08, p.y); encara(mira)
func en_escalera(p: Vector3, d: Vector2, dt: float, como := "camina") -> void: _a("escalera"); visible = true; pos = Vector2(p.x, p.z); mira = Vector2.from_angle(rotate_toward(mira.angle(), d.angle(), dt * 7.0)) if d.length() > 0.01 else mira; position = p; encara(mira); anima(como, {"camina": IsoEAjustes.E_CAMINA / 1.05, "corre": 1.15}.get(como, 1.0), 0.12); ap.advance(dt)
## Si la pueden ver y agarrar: escondida atrás de algo solo la encuentra el que pasa al lado.
func expuesta(q: Node3D) -> bool: return esta() and modo in ["sigue", "dura", "huye", "esconde"] and _libre <= 0.0 and not (escondida and modo == "esconde" and q.pos.distance_to(pos) > 0.9)
func agarrada(q: Node3D) -> void: quien = q; _mordida = IsoEAjustes.E_MORDIDA * 0.6; _susto = 1.5; _a("agarrada"); anima("forcejea", 1.0, 0.08); j.sacude(2.5); j.son.toca("grito-mujer", 0.5, pos, 0.45); j.hud.cartel("¡AGARRARON A ESPE!")
func alcanzable() -> bool: return esta() and modo in ["sigue", "dura", "huye", "esconde"] and _libre <= 0.0
func manotazo(z: IsoEPoseido) -> void: if expuesta(z): z.agarra_a_espe()
func _suelta() -> void: var q := quien; quien = null; _libre = IsoEAjustes.E_RESPIRO; _calma = IsoEAjustes.E_CALMA; if q and q.estado == "tiene": q.empujado((q.pos - pos).normalized())
func _hiere() -> void:
	vida -= 1; j.son.toca("muerde", 0.8, pos); j.son.toca("herida", 0.9, pos, 0.35); j.sacude(2.0); j.chispas.salta(position + Vector3(0, 0.8, 0), 7, Color("8a1818", 0.02), 1.6, Vector3.UP * 0.6, 6.0, 1.3)
	if vida <= 0: _suelta(); _a("caida"); anima("cae", 1.0, 0.08, true); j.perdio("ESPE NO LO LOGRÓ")
## Un tentáculo se la lleva por el aire.
func la_levantan() -> void: quien = null; escondida = false; _a("aire"); anima("forcejea", 1.2, .1)
func en_el_aire(p: Vector3) -> void: if modo == "aire": pos = Vector2(p.x, p.z); mira = mira.rotated(sin(t * 2.0) * .02); position = p + Vector3(0, -.62, 0); encara(mira)
func la_sueltan() -> void: if modo == "aire": _libre = 2.0; _a("vuela"); anima("asustada", 1.4, .1)
func alto() -> float: return 1.75
func signo() -> String: return "!" if visible and _susto > 0.0 and modo != "escalera" else ""
func desde_el_signo() -> float: return 9.0
## Lo que le da miedo, si está despierto y cerca de ella o de Josefa.
func _peligro() -> Node3D:
	var m: Node3D = null; var l := IsoEAjustes.E_PELIGRO * (1.6 if modo == "esconde" else 1.0)
	for z in j.enemigos:
		if z is IsoECarne:
			if z.vivo() and z is IsoEMasa and z.estado != "espera": return z
			continue
		if z is IsoERamirez:
			if z.vivo(): return z
		elif z.despierto() and z.estado != "duda": var d := minf(z.pos.distance_to(pos), z.pos.distance_to(j.josefa.pos) + 0.8); if d < l: l = d; m = z
	return m
func _elige(malo: Vector2) -> void:
	var m := pos; var k := 9.0; var de: float = pos.distance_to(malo); escondida = false
	for h: Vector2 in ESCONDITES.get(j.mundo.ahora, []): var d := h.distance_to(pos); if d < k and h.distance_to(malo) > maxf(2.2, minf(de, 4.0)) and _llega(h): k = d; m = h; escondida = true
	_meta = j.mundo.saca(m, 0.2)
## Que no haya que pasar por una puerta cerrada.
func _llega(h: Vector2) -> bool: var a: String = j.mundo.cuarto(pos); var b: String = j.mundo.cuarto(h); return a == b or j.mundo.sin_puerta(pos, h)

func avanza(dt: float) -> void:
	if modo in ["nada", "escalera"]: return
	t += dt; _susto -= dt; _libre -= dt; super.avanza(dt)
	if modo in ["placard", "caida", "aire"]: _nota(dt); return
	if modo == "vuela": # la soltaron
		position.y = maxf(0.0, position.y - (2.0 + t * 9.0) * dt); if position.y <= 0.0: j.son.toca("golpe", .6, pos); pos = j.mundo.saca(pos, .2); _a("dura"); anima("dolor", 1.0, .08, true); _susto = 1.0
		return
	var J: IsoEJosefa = j.josefa; var malo := _peligro()
	if modo == "agarrada":
		if quien == null or quien.estado != "tiene": _suelta(); _a("sigue")
		else:
			mira = mira.slerp((quien.pos - pos).normalized(), minf(1.0, dt * 8.0)) if mira.dot(quien.pos - pos) > -0.9 * mira.length() else -mira.rotated(0.2); _mordida -= dt
			if _mordida <= 0.0: _mordida = IsoEAjustes.E_MORDIDA; _hiere()
			if vida > 0 and t > IsoEAjustes.E_SUELTA: _suelta(); _a("sigue")
	elif malo:
		_calma = IsoEAjustes.E_CALMA
		if modo == "sigue": _susto = 1.2; _a("dura"); mira = (malo.pos - pos).normalized() if malo.pos.distance_to(pos) > 0.05 else mira
		if modo == "dura":
			anima("asustada", 1.0, 0.1); if t > (IsoEAjustes.E_PARALIZA if _libre <= 0.0 else 0.0): _elige(malo.pos); _a("huye")
		elif modo == "huye":
			if _va(_meta, true, dt) or t > 6.0: _a("esconde")
		elif modo == "esconde":
			anima("esconde", 1.0, 0.2); if not escondida and malo.pos.distance_to(pos) < 2.0 and t > 1.2: _elige(malo.pos); if _meta.distance_to(pos) > 0.6: _a("huye")
	elif modo != "sigue":
		_calma -= dt; anima("esconde" if modo == "esconde" else "asustada", 1.0, 0.2); if _calma <= 0.0: _a("sigue"); _anda = true
	else: _sigue(J, dt)
	_acomoda(); _nota(dt)
func _sigue(J: IsoEJosefa, dt: float) -> void:
	var l := pos.distance_to(J.pos); var p: Vector2 = j.mundo.saca(J.pos - J.mira * IsoEAjustes.E_DETRAS, 0.2)
	if not _anda and l > IsoEAjustes.E_DETRAS + 0.45: _anda = true
	if _anda and (l < 0.75 or pos.distance_to(p) < 0.16): _anda = false; _corre = false
	if _anda:
		_corre = l > (1.5 if _corre else 2.5) or J.ahora.begins_with("corre"); var antes := pos; _va(p, _corre, dt); _perdida = _perdida + dt if antes.distance_to(pos) < 0.3 * dt else maxf(0.0, _perdida - dt)
		if (_perdida > 2.5 or l > 9.0) and not j.se_ve(pos): venir()
	else:
		var d := J.pos - pos; if l > 0.05: mira = Vector2.from_angle(rotate_toward(mira.angle(), d.angle(), dt * 4.0))
		if l < 0.5 and l > 0.01: pos = j.mundo.saca(pos - d / l * (0.5 - l) * minf(1.0, dt * 10.0), 0.2)
		anima("agacha" if J.agachado else "quieto", 1.0, 0.18)
## Camina hacia p. Devuelve si llegó.
func _va(p: Vector2, corre: bool, dt: float) -> bool:
	if pos.distance_to(p) < 0.14: return true
	var vel := IsoEAjustes.E_CORRE if corre else IsoEAjustes.E_ANDA; var h: Vector2 = (j.mundo.camino(pos, p, self) - pos).normalized(); var antes := pos; mira = Vector2.from_angle(rotate_toward(mira.angle(), h.angle(), dt * 10.0)); pos = j.mundo.saca(pos + h * minf(vel * dt, pos.distance_to(p)), 0.18); var va_ := antes.distance_to(pos) / maxf(dt, 0.0001)
	anima("corre" if corre else "camina", maxf(0.4, va_ / (2.6 if corre else 1.05)), 0.12); _paso += antes.distance_to(pos)
	if _paso > (0.7 if corre else 0.45): _paso = 0.0; j.pisa(pos, corre, 0.45)
	return pos.distance_to(p) < 0.14
var _se_nota := 1.0
## Donde Josefa no la ve, casi no se la distingue.
func _nota(dt: float) -> void:
	var q := move_toward(_se_nota, 1.0 if j.mundo.corta(j.josefa.pos, pos, 2.3) > 0.95 else 0.12, dt * 4.0); if q != _se_nota: _se_nota = q; for m in mallas: m.set_instance_shader_parameter("propio", q)
func _acomoda() -> void: position = Vector3(pos.x, 0, pos.y); encara(mira)
