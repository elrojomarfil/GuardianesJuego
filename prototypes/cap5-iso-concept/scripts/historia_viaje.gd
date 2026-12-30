# PROTOTYPE - NOT FOR PRODUCTION
class_name HistoriaViaje
extends Historia
## La camioneta por la Costanera, del campamento al Centro: lo mismo que viaje.gd del capítulo publicado, manejando sobre el tramo real (565 metros de Brasil a Morón).
## La palanca: arriba y abajo la corre a lo ancho de la mano, adelante y atrás acelera y frena. TIRAR es el Tomero por la ventanilla; el soldado cuida el resto. Llegue como llegue, después viene el choque.

const SALE := 150.0
const EMPIEZA := 168.0 ## desde acá se maneja
const LLEGA := 742.0
const LADO := 2.55 ## del medio de la calle al medio de cada carril
const MEDIO := 2.25 ## medio largo de la camioneta
const HORDA := 636.0
## [a cuántos metros de empezar, en qué carril (0, el de acá; 1, el del canal), qué]. Siempre queda por dónde pasar, o a quién tirarle.
const RECORRIDO := [[42, 0, "mujer"], [58, 1, "auto-corola"], [74, 0, "poseido"], [78, 0, "mujer"], [96, 0, "contenedor"], [101, 1, "poseido"], [118, 1, "gomas"], [133, 0, "auto-doce"], [135, 1, "caja"],
	[154, 1, "bondi"], [151, 0, "gordo"], [166, 0, "poseido"], [182, 0, "valla"], [186, 0, "mujer"], [190, 1, "poseido"], [207, 1, "auto-clasico"], [221, 0, "tronco"], [236, 1, "poseido"], [239, 1, "gordo"], [243, 0, "gomas"],
	[263, 0, "bondi"], [261, 1, "mujer"], [266, 1, "poseido"], [271, 1, "mujer"], [289, 1, "auto-doce"], [291, 0, "caja"], [307, 0, "auto-etio"], [322, 1, "valla"], [324, 0, "poseido"], [328, 0, "mujer"], [331, 1, "poseido"],
	[349, 0, "contenedor"], [353, 1, "gordo"], [370, 1, "tronco"], [380, 0, "auto-clasico"], [387, 1, "poseido"], [406, 1, "bondi"], [405, 0, "valla"], [411, 0, "mujer"], [428, 0, "gomas"], [431, 1, "caja"], [447, 1, "auto-corola"],
	[468, 0, "poseido"], [469, 1, "mujer"], [472, 0, "gordo"], [475, 1, "poseido"], [478, 0, "mujer"], [480, 1, "poseido"], [482, 1, "viejita"], [500, 1, "contenedor"], [516, 0, "tronco"], [518, 1, "poseido"], [534, 1, "auto-etio"], [539, 0, "mujer"], [543, 0, "poseido"]]
## Cuánto rompe, medio largo, medio ancho, cuánto la frena, si sale despedido
const FICHA := {"auto": [3.0, 2.0, 0.85, 0.35, true], "contenedor": [2.0, 0.6, 1.0, 0.45, true], "bondi": [3.0, 5.5, 1.25, 0.3, false], "tronco": [3.0, 0.7, 1.9, 0.35, false], "gomas": [2.0, 0.8, 0.8, 0.7, true], "valla": [1.0, 0.3, 1.1, 0.8, true]}

var auto: Node3D
var x := SALE
var z := -LADO
var v := 6.0
var aguante := Ajustes.VIAJE_AGUANTE
var _vz := 0.0
var _salta := 0.0
var _sube := 0.0
var _golpe := 0.0
var _tiro := 0.0
var _tiro_soldado := 1.5
var _fin := -1.0
var _humo := 0.0
var _estorbos: Array = []
var _van: Array = []
var _faro: SpotLight3D
var _fogata: Array[OmniLight3D] = []
var _abordo := {}

func arma(juego: Node) -> void:
	j = juego; remate = "LA COSTANERA"; var M: Mundo = j.mundo; auto = Node3D.new(); M.add_child(auto); auto.add_child(M.modelo("camioneta-sana"))
	_faro = SpotLight3D.new(); _faro.light_color = Color("ffe4b0"); _faro.light_energy = 11.0; _faro.spot_range = 30.0; _faro.spot_angle = 27.0; _faro.spot_attenuation = 0.8; _faro.position = Vector3(2.0, 1.1, 0); _faro.rotation_degrees = Vector3(-7, -90, 0); auto.add_child(_faro)
	for i in 4: var l := OmniLight3D.new(); l.light_color = Color("ff8c3c"); l.omni_range = 8.0; l.visible = false; M.add_child(l); _fogata.append(l)
	_sienta("tomero", Vector3(0.05, 0.62, 0.80), 9.0, "apunta_adelante", "fal"); _sienta("soldado", Vector3(-1.3, 0.68, 0.76), 9.0, "apunta_adelante", "fal")
	for q in RECORRIDO:
		var p := Vector2(EMPIEZA + q[0], -LADO if q[1] == 1 else LADO); if not (FICHA.has(String(q[2]).get_slice("-", 0)) or q[2] == "caja"): _van.append({"casa": q, "p0": p, "c": null}); continue
		var n: Node3D
		if q[2].begins_with("auto-"): n = load("res://modelos/%s.glb" % q[2]).instantiate(); for o: MeshInstance3D in n.find_children("*", "MeshInstance3D"): o.material_override = _chapa()
		else: n = M.modelo("estorbo-" + q[2])
		M.add_child(n); _estorbos.append({"casa": q, "p0": p, "n": n, "f": String(q[2]).get_slice("-", 0)})
var _mc: ShaderMaterial
func _chapa() -> ShaderMaterial:
	if not _mc: _mc = ShaderMaterial.new(); _mc.shader = load("res://shaders/cuerpo.gdshader")
	return _mc
## Uno que asoma por la ventanilla, inclinado para afuera: las piernas quedan adentro de la carrocería.
func _sienta(cual: String, p: Vector3, inclina: float, a: String, lleva := "") -> void:
	var n := Node3D.new(); n.position = p; n.rotation_degrees.x = inclina; auto.add_child(n); var c := Cuerpo.new(); n.add_child(c); c.carga(cual, [a]); c.anima(a); for m in c.mallas: m.visible = String(m.name).begins_with("cuerpo") or lleva != "" and String(m.name).begins_with(lleva)
	_abordo[cual] = {"n": n, "c": c, "t": 9.0, "a": a}

func quieta() -> bool: return true
func maneja() -> bool: return _fin < 90.0
func falta() -> float: return clampf((x - EMPIEZA) / (LLEGA - EMPIEZA), 0.0, 1.0)
func sin_fal() -> bool: return false
func lugares() -> Array: return []
func tesoros() -> Array: return []
func llueve() -> float: return 0.35
func desde(_cual: int) -> Dictionary: return {"pos": Vector2(SALE, -LADO), "va": 0, "hechos": {}, "muertos": {}, "cartuchos": Ajustes.CARTUCHOS, "balas": Ajustes.BALAS_FAL}
func entra() -> void: super.entra(); j.tomero.visible = false
func sale() -> void: super.sale(); j.tomero.visible = true; for q in _van: _saca(q)
func acomoda(_donde: int) -> void:
	va = 0; _t = 0.0; pasea = []; guia = null; _quieta = true; x = SALE; z = -LADO; v = 7.0; _vz = 0.0; aguante = Ajustes.VIAJE_AGUANTE; _fin = -1.0; _golpe = 0.0; _tiro = 0.0; j.tomero.visible = false; j._hechos.erase("c5Rota")
	for o in _estorbos: o.merge({"p": o.p0, "v": Vector2.ZERO, "y": 0.0, "vy": 0.0, "g": 0.0, "a": deg_to_rad([176.0, 12.0, -9.0, 188.0][int(o.p0.x) % 4]) if o.f == "auto" else 0.0, "ya": false}, true); o.n.visible = true
	for q in _van: _saca(q); q.merge({"p": q.p0 + Vector2(0, [-0.5, 0.4, 0.0, 0.7][int(q.p0.x) % 4]), "vida": 2 if q.casa[2] == "gordo" else 1, "modo": "camina", "v": Vector3.ZERO, "y": 0.0, "t": 0.0}, true)
	_pose(0.0); mira_a = _mira()
func _mira() -> Vector3: return Vector3(x + 4.5 + v * 0.35, 0.8, z * 0.45 - 3.4)
func _saca(q: Dictionary) -> void: if q.get("c") != null: q.c.queue_free(); q.c = null

func avanza(dt: float) -> void:
	_t += dt; if _t < 0.05: return
	j.son.musica("", 0.0); _maneja(dt); _poseidos(dt); _contra_que(dt); _el_soldado(dt); _humea(dt); _pose(dt); mira_a = _mira()
	var T: Tomero = j.tomero; T.pos = Vector2(x, z); T.mira = Vector2.RIGHT; T.visible = false
	if not j._hechos.has("c5Llegamos") and _t > 0.7: j._hechos.c5Llegamos = true; j.hud.decir([{"who": "CHOFER", "text": "Por la Costanera llegamos. Agárrense."}])
	if not j._hechos.has("c5Manejo") and x > EMPIEZA + 14.0: j._hechos.c5Manejo = true; j.hud.ayuda("Palanca arriba y abajo: esquivar. Adelante y atrás: acelerar y frenar. TIRAR: Tomero le dispara al que tengan adelante." if j.controles.dedos else "W y S: esquivar. D y A: acelerar y frenar. Clic o ESPACIO: Tomero le dispara al que tengan adelante.", 8.0)
	if not j._hechos.has("c5NoFrenes") and x > HORDA - 17.0 and _fin < 0.0: j._hechos.c5NoFrenes = true; j.hud.decir([{"who": "SOLDADO", "text": "¡No frenes!"}]); j.son.toca("grito-lejos", 0.9)
	if (x > LLEGA and _fin < 0.0) or (_fin > 2.2 and _fin < 90.0): _llega()
func _llega() -> void:
	_fin = 90.0; var bien := aguante >= Ajustes.VIAJE_AGUANTE * 0.6; var T: Tomero = j.tomero
	if bien: T.balas += Ajustes.VIAJE_PREMIO
	elif aguante <= 0.0: T.vida = maxi(2, T.vida - 1)
	j.funde(func(): j.a_otra_parte(SIGUE); if bien: j.despues(1.6, func(): j.hud.cartel("LLEGARON ENTEROS · +%d BALAS DE FAL" % Ajustes.VIAJE_PREMIO)))
const SIGUE := 0

# ---------- manejar ----------
func _maneja(dt: float) -> void:
	var p: Vector2 = j.controles.mueve if x > EMPIEZA and _fin < 0.0 and j._negro < 0.5 else Vector2.ZERO; var A := Ajustes; if j.controles.apreta(): tira()
	var meta := A.VIAJE_VEL + (A.VIAJE_MAX - A.VIAJE_VEL) * clampf(p.x * 1.45, 0.0, 1.0) - (A.VIAJE_VEL - A.VIAJE_MIN) * clampf(-p.x * 1.45, 0.0, 1.0)
	if _fin >= 0.0: _fin += dt; meta = meta if aguante > 0.0 or _fin > 80.0 else 4.0
	v = move_toward(v, meta, dt * (A.VIAJE_FRENA if meta < v else A.VIAJE_ACELERA)); _vz = move_toward(_vz, clampf(p.y * 1.3, -1.0, 1.0) * A.VIAJE_DOBLA * clampf(v / 8.0, 0.4, 1.0), dt * 26.0)
	x += v * dt; z += _vz * dt; if absf(z) > 4.15: z = signf(z) * 4.15; _vz = 0.0
	_golpe = maxf(0.0, _golpe - dt); _tiro = maxf(0.0, _tiro - dt); _sube -= _salta * 260.0 * dt + _sube * 7.0 * dt; if randf() < dt * 2.2: _sube += randf_range(0.2, 0.5) # la calle está rota
	_salta += _sube * dt; j.son.sigue("auto-motor", 0.5, 0.78 + v / 26.0)
## Le tira al primero que tenga adelante.
func tira() -> void:
	if _tiro > 0.0 or _fin >= 0.0 or x < EMPIEZA: return
	_tiro = Ajustes.VIAJE_ESPERA; _dispara("tomero", _blanco(1.5, 17.0, z, 1.7), 0.7)
func _blanco(desde_: float, hasta_: float, en: float, ancho: float) -> Dictionary:
	var m := {}; for q in _van: var d: float = q.p.x - x; if q.modo == "camina" and q.c != null and d > desde_ and d < hasta_ and absf(q.p.y - en) < ancho and (m.is_empty() or absf(d) < absf(m.p.x - x)): m = q
	return m
func _dispara(quien: String, q: Dictionary, vol: float) -> void:
	var a: Dictionary = _abordo[quien]; a.t = 0.0; a.c.anima("tira", 1.5, 0.02, true); j.son.toca("fal", vol); var d: Vector2 = Vector2(14.0, 0.3) if q.is_empty() else q.p - Vector2(x + a.n.position.x, z + a.n.position.z); a.mira = d.normalized()
	var b: Vector3 = a.n.global_position + Vector3(d.normalized().x * 0.8, 1.05, d.normalized().y * 0.8 + 0.3); j.fogonazo(b); j.chispas.salta(b, 6, Color("ffe0a0"), 7.0, Vector3(d.normalized().x, 0.05, d.normalized().y), 0.07, 1.4, 0.0); j.traza(b, Vector3(x + d.x, 1.1, z + d.y)); j.sacude(0.8)
	if q.is_empty(): return
	q.vida -= 1; j.chispas.salta(Vector3(q.p.x, 1.2, q.p.y), 8, Color("6a1416"), 2.4, Vector3(d.normalized().x, 0.5, d.normalized().y), 0.6, 1.6); if q.vida <= 0: _baja(q, "cae", Vector3(d.normalized().x * 2.0, 0, d.normalized().y))
func _baja(q: Dictionary, como: String, vel: Vector3) -> void: q.modo = como; q.t = 0.0; q.v = vel; j.son.toca("muere", 0.6, q.p); if q.c: q.c.anima("vuela" if como == "vuela" else "cae", 1.0, 0.05, true)
func _rompe(cuanto: float) -> void:
	aguante = maxf(0.0, aguante - cuanto); if aguante <= 0.0 and _fin < 0.0: _fin = 0.0; j._hechos.c5Rota = true; j.hud.decir([{"who": "CHOFER", "text": "¡No responde!"}])

# ---------- lo que se cruza ----------
func _poseidos(dt: float) -> void:
	for q in _van:
		var d: float = q.p.x - x; if d > 42.0 or d < -24.0: _saca(q); continue
		if q.c == null and q.modo != "camina": continue
		if q.c == null: var c := Cuerpo.new(); j.mundo.add_child(c); c.carga(q.casa[2], ["camina"], Color.from_hsv(randf(), randf_range(0.0, 0.12), randf_range(0.9, 1.0)) * 1.35); c.anima("camina", 1.2); c.ap.seek(randf(), true); q.c = c
		q.t += dt
		if q.modo == "camina":
			var h: Vector2 = (Vector2(x, z) - q.p).normalized(); q.p += h * 0.75 * dt; q.c.encara(h); q.y = 0.0; if _fin < 90.0 and absf(d) < MEDIO + 0.25 and absf(q.p.y - z) < 1.25: _atropella(q)
		else:
			q.p += Vector2(q.v.x, q.v.z) * dt; q.v.y -= 14.0 * dt; q.y = maxf(0.0, q.y + q.v.y * dt); if q.y <= 0.0: q.v = q.v.move_toward(Vector3(0, q.v.y, 0), 11.0 * dt)
		q.c.position = Vector3(q.p.x, q.y, q.p.y); q.c.avanza(dt)
func _atropella(q: Dictionary) -> void:
	var l := 1.0 if q.p.y > z else -1.0; q.c.encara(Vector2(-1, 0)); _baja(q, "vuela", Vector3(v * 1.02 + 1.0, 2.6 + v * 0.16, l * 2.6)); j.chispas.salta(Vector3(q.p.x, 1.0, q.p.y), 24, Color("6a1416"), 4.0, Vector3(1, 0.6, l * 0.4), 0.8, 1.9)
	j.son.toca("golpe", 0.9); j.sacude(3.0); _sube += 0.6; v *= 0.72 if q.casa[2] == "gordo" else 0.86; _rompe(2.0 if q.casa[2] == "gordo" else 1.0)
func _contra_que(dt: float) -> void:
	var f_ := 0; for l in _fogata: l.visible = false
	for o in _estorbos:
		var d: float = o.p.x - x; o.n.visible = absf(d) < 60.0 and not (o.f == "caja" and o.ya); if absf(d) > 60.0: continue
		if o.ya and o.f != "caja" and FICHA[o.f][4]: o.p += o.v * dt; o.a += o.g * dt; o.vy -= 14.0 * dt; o.y = maxf(0.0, o.y + o.vy * dt); if o.y <= 0.0: o.v = o.v.move_toward(Vector2.ZERO, 9.0 * dt); o.g = move_toward(o.g, 0.0, 2.6 * dt)
		o.n.position = Vector3(o.p.x, o.y + (0.12 + 0.1 * sin(_t * 4.0) if o.f == "caja" else 0.0), o.p.y); o.n.rotation.y = o.a + (_t * 1.4 if o.f == "caja" else 0.0)
		if o.f == "gomas":
			if f_ < 4: _fogata[f_].visible = true; _fogata[f_].position = Vector3(o.p.x, o.y + 1.5, o.p.y); _fogata[f_].light_energy = 3.4 * (0.86 + 0.14 * sin(_t * 11.0 + o.p.x)); f_ += 1
			if absf(d) < 34.0 and randf() < dt * 34.0: j.chispas.salta(Vector3(o.p.x + randf_range(-0.5, 0.5), o.y + 0.7, o.p.y + randf_range(-0.5, 0.5)), 1, [Color("ff9a3c"), Color("ffd070"), Color("e8541c")].pick_random(), 1.8, Vector3(-0.2, 1.4, 0), 0.6, 3.4, -1.0); if randf() < 0.4: j.chispas.salta(Vector3(o.p.x, o.y + 1.7, o.p.y), 1, Color("2a2628"), 1.2, Vector3(0.3, 1.5, 0), 1.6, 4.0, -0.6)
		if (o.f == "bondi" or o.f == "tronco") and o.ya and absf(d) < MEDIO + FICHA[o.f][1] and absf(o.p.y - z) < 0.86 + FICHA[o.f][2]: z = move_toward(z, -signf(o.p.y) * LADO, dt * 9.0); _vz = 0.0 # ya le pegó: lo va raspando, sin romperse más
		if o.ya or _fin >= 0.0: continue
		if o.f == "caja":
			if absf(d) < MEDIO + 0.6 and absf(o.p.y - z) < 1.9: o.ya = true; aguante = minf(Ajustes.VIAJE_AGUANTE, aguante + Ajustes.VIAJE_ARREGLA); j.son.toca("agarra", 0.9); j.hud.decir([{"who": "PIBE", "text": "¡La agarré! Hay alambre y cinta."}])
			continue
		var f: Array = FICHA[o.f]; if absf(d) < MEDIO + f[1] and absf(o.p.y - z) < 0.86 + f[2]: _choca(o, f)
func _choca(o: Dictionary, f: Array) -> void:
	var l := signf(o.p.y - z) if absf(o.p.y - z) > 0.2 else signf(o.p.y)
	if f[4]: o.ya = true; o.v = Vector2(v * 1.05 + 1.5, l * (1.6 if o.f == "auto" else 2.6)); o.g = -l * randf_range(1.2, 2.4); o.vy = 1.6 if o.f == "auto" else 4.4
	else: z = move_toward(z, -signf(o.p.y) * LADO, 1.1); _vz = -signf(o.p.y) * 6.0; o.ya = true # a eso no lo mueve: rebota al otro carril
	j.sacude(3.0 if f[0] == 1.0 else 6.0); j.son.toca("choque" if f[0] > 1.0 else "golpe", 0.55); j.chispas.salta(Vector3(x + MEDIO, 0.8, z + randf_range(-0.6, 0.6)), 16, Color("ffb050"), 5.0, Vector3(0.6, 0.8, 0), 0.5, 1.4)
	_sube += 0.8; v *= f[3]; _golpe = 0.8; _rompe(f[0])
func _el_soldado(dt: float) -> void:
	_tiro_soldado -= dt; if _tiro_soldado > 0.0 or x < EMPIEZA or _fin >= 90.0: return
	var q := _blanco(-11.0, 11.0, -z * 0.8, 2.2); if q.is_empty(): return
	_tiro_soldado = randf_range(1.5, 2.6); _dispara("soldado", q, 0.35)
## El polvo de las ruedas, y el humo del motor cuando está muy golpeada.
func _humea(dt: float) -> void:
	_humo -= dt; if _humo > 0.0: return
	_humo = 0.05; j.chispas.salta(Vector3(x - 1.7, 0.1, z + randf_range(-0.9, 0.9)), 1, Color("4a4848"), 0.9, Vector3(0.6, 0.4, 0), 0.6, 2.4, 0.2); var r := 1.0 - aguante / Ajustes.VIAJE_AGUANTE
	if r > 0.45 and randf() < r: var g := randf_range(0.12, 0.3); j.chispas.salta(Vector3(x + 1.5, 1.3, z + randf_range(-0.5, 0.5)), 1, Color(g, g, g), 1.6, Vector3(v * 0.25, 1.4, 0), 1.1, 3.6, -0.6)
func _pose(dt: float) -> void:
	auto.position = Vector3(x, _salta * 0.12, z); var k := minf(1.0, dt * 12.0) if dt > 0.0 else 1.0; auto.rotation.y = lerp_angle(auto.rotation.y, -atan2(_vz, maxf(v, 3.0)) * 0.75, k); auto.rotation.x = lerpf(auto.rotation.x, _vz * 0.012, k); auto.rotation.z = clampf((Ajustes.VIAJE_VEL - v) * -0.004 + _salta * 0.03, -0.05, 0.05)
	for n in _abordo: # apuntan para adelante; al tirar, giran hacia el que cae
		var a: Dictionary = _abordo[n]; a.t += dt; if a.t > 0.35 and a.c.ahora != a.a: a.c.anima(a.a, 1.0, 0.1)
		var m: Vector2 = a.get("mira", Vector2.RIGHT) if a.t < 0.8 else Vector2.RIGHT; a.c.rotation.y = lerp_angle(a.c.rotation.y, atan2(-m.y, m.x) - auto.rotation.y, minf(1.0, dt * 16.0)); a.c.avanza(dt)
