class_name Iso7Gente
extends Iso6Companero
## Los voluntarios del Cap. 5 en la parte de Josefa, contra los drones. Como los de iso_sigilo/scripts/voluntario.gd, cada uno decide solo: a cuál tirarle, desde dónde, cuándo cargar y cuándo correrse de la luz roja. La voluntaria le lleva balas a Josefa si se queda sin. No se mueren.
## Estados que suma: recarga, da (le alcanza las balas).

static var _frases: Dictionary
static var _hablo := -99.0
static var _dijo := {}
var ficha: Dictionary
var cargadas := 0
var reserva := 0
var tiros := 0 ## para las pruebas
var bajas := 0
var corridas := 0
var dicho := "" ## lo que se lee arriba de la cabeza
var dicho_t := 0.0
var _armado := false
var _atras: Array[MeshInstance3D] = [] ## lo que lleva a la espalda
var _voy: Variant = null ## el lugar que eligió para tirar
var _elige_lugar := 0.0
var _esquivo: Iso7Dron ## el que le está apuntando, y si se va a correr
var _se_corre := false
var _golpes := 0
var _herido := 0.0
var _calma := 9.0
var _dadas := 0
var _reloj := 0.0

func carga(cual: String, repiten: Array, tinte := Color.WHITE) -> void:
	if not _mat: _mat = ShaderMaterial.new(); _mat.shader = load("res://iso_cap6/shaders/cuerpo.gdshader")
	var n: Node3D = load(Iso7Ajustes.modelo(cual, "iso_sigilo")).instantiate(); add_child(n); ap = n.find_children("*", "AnimationPlayer")[0]; esq = n.find_children("*", "Skeleton3D")[0]; ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for a in repiten + ["quietof", "caminaf", "corref", "apunta_adelante", "apunta_atras", "apunta_costado"]: if ap.has_animation(a): ap.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D"): m.material_override = _mat; m.layers = 3; m.extra_cull_margin = 2.0; m.set_instance_shader_parameter("tinte", tinte); m.set_instance_shader_parameter("golpe", 0.0); mallas.append(m)
	for b in ARRIBA: var i := esq.find_bone(b); if i >= 0: _arriba.append(i)
func pone(juego: Node, cual: String, p: Vector2, m := Vector2.RIGHT, l := Vector2.ZERO) -> void:
	ficha = IsoSAjustes.ARMAS[cual]; _hablo = -99.0; _dijo = {}; if _frases.is_empty(): _frases = JSON.parse_string(FileAccess.get_file_as_string("res://iso_sigilo/datos/voces.json"))
	super(juego, cual, p, m, l); for n: String in _m: if not n.begins_with("cuerpo") and not _es_fuego(n): _atras.append(IsoSVoluntario.a_la_espalda(_m[n], esq, _mat, 0.2)) # la maza, la pala o el caño
	armado(false)
func _es_fuego(n: String) -> bool: return n.begins_with("fuego") or n.begins_with("fal")
func armado(si: bool, _con := "") -> void:
	_armado = si; for n: String in _m: if not n.begins_with("cuerpo"): _m[n].visible = si and _es_fuego(n)
	for o in _atras: o.visible = si
func planta(p: Vector2, m := Vector2.RIGHT, que := "quieto") -> void: cargadas = ficha.entran; reserva = ficha.lleva; _voy = null; _esquivo = null; _golpes = 0; _herido = 0.0; _dadas = 0; dicho_t = 0.0; _calma = 9.0; super(p, m, que)
func anima(que: String, vel := 1.0, mezcla := 0.2, otra := false) -> void: super(que + "f" if _armado and que in ["quieto", "camina", "corre"] and ap.has_animation(que + "f") else que, vel, mezcla, otra)
func balas() -> int: return cargadas + reserva

## Una frase corta arriba de la cabeza, sin pisarse entre ellos ni repetir lo mismo enseguida.
func dice(clave: String, urgente := false) -> void:
	var r: float = j.mundo.reloj; if j.hud.hablando() or not visible or r - _hablo < (0.6 if urgente else IsoSAjustes.V_HABLA) or r - _dijo.get(clave, -99.0) < (4.0 if urgente else IsoSAjustes.V_REPITE): return
	_hablo = r; _dijo[clave] = r; dicho = _frases[clave].pick_random(); dicho_t = 1.3 + dicho.length() * 0.05
func manotazo(z: Iso6Poseido) -> void:
	super(z); if quien != "voluntaria": j.son.toca("grito-hombre", 0.3, pos)
	_golpes += 1; _voy = null; if _golpes >= 3: _golpes = 0; _herido = IsoSAjustes.V_HERIDO; dice("rozo")

func avanza(dt: float) -> void:
	_reloj += dt; dicho_t -= dt; _herido -= dt; _elige_lugar -= dt
	match estado:
		"recarga": if t > ficha.carga: var n := mini(ficha.entran - cargadas, reserva); cargadas += n; reserva -= n; estado = "libre"; j.son.toca("amartilla", 0.4, pos); if reserva == 0 and n > 0: dice("pocas")
		"da": if t > 0.5: estado = "libre"; if j.josefa.pos.distance_to(pos) < 1.8: _dadas += 1; j.josefa.balas38 += Iso7Ajustes.V_LE_DA; j.son.toca("casquillo", 0.7, pos); dice("balas", true)
	super(dt)
func _libre(dt: float, T: Iso6Josefa) -> void:
	if not sigue: super(dt, T); return
	if _esquiva(dt): return
	if _piensa <= 0.0: _piensa = randf_range(IsoSAjustes.V_PIENSA.x, IsoSAjustes.V_PIENSA.y); _elige(T)
	var hay: bool = _presa != null and is_instance_valid(_presa) and _presa.vivo(); _calma = 0.0 if hay else _calma + dt
	if _le_lleva_balas(dt, T, hay): return
	if hay: _pelea(dt, T); return
	_presa = null; _voy = null
	if cargadas < ficha.entran and reserva > 0 and _calma > 0.6: _recarga(); return
	var q: Vector2 = j.mundo.saca(hasta + (T.pos - hasta).limit_length(12.0) * 0.35, 0.35) if hasta != null else pos; _anda = pos.distance_to(q) > (0.3 if _anda else 1.0)
	if _anda: _camina(q, 1.9, dt)
	else: mira = mira.slerp(Vector2(0, 1).rotated(sin(_reloj * 0.5 + q.x * 2.0) * 1.4), minf(1.0, dt * 2.0)); anima("quieto", 1.0, 0.25) # vigilan la calle
func _recarga() -> void: estado = "recarga"; t = 0.0; anima("recarga", dura("recarga") / float(ficha.carga), 0.12, true); j.son.toca("amartilla", 0.35, pos)

## Primero el que le apunta a Josefa, después el que va por él; entre todos se los reparten.
func _elige(T: Iso6Josefa) -> void:
	var antes := _presa; _presa = null; var m := 1e9; var centro: Vector2 = hasta if hasta != null else pos
	for z: Iso6Poseido in j.poseidos:
		if not z.vivo() or z.manso() or z.pos.distance_to(centro) > 18.0: continue
		var p := z.pos.distance_to(pos); if z.blanco == T and z.estado in ["apunta", "baja"]: p -= 6.0
		if z.blanco == self: p -= 3.0
		if z == antes: p -= 1.5
		for o in j.amigos(): if o != self and o is Iso7Gente and o._presa == z: p += 2.5
		if p < m: m = p; _presa = z
		if z.blanco == T and z.estado == "apunta" and T.mira.dot((z.pos - T.pos).normalized()) < -0.2: dice("atras", true)
	if _presa and _calma > 3.0: dice("vienen")
func _pelea(dt: float, T: Iso6Josefa) -> void:
	var d := _presa.pos - pos; var l := d.length(); var n := d.normalized() if l > 0.05 else mira; var bajo: bool = _presa is Iso7Dron and _presa.alto < Iso7Ajustes.DRON_ALCANCE_MANO
	if l < 1.4 and bajo and _espera <= 0.0: mira = n; estado = "pega"; t = 0.0; _hecho = false; _espera = Iso6Ajustes.SIGUEN_CADA; anima("saca", 1.0, 0.08, true); return # bajó: un culatazo
	if cargadas <= 0 and reserva > 0: _recarga(); dice("recarga"); return
	if _elige_lugar <= 0.0: _elige_lugar = randf_range(0.7, 1.1); _voy = _mejor_lugar(T)
	var q: Vector2 = _voy if _voy != null else pos; var falta := pos.distance_to(q); if falta > 2.6: _camina(q, 3.4, dt); return
	mira = mira.slerp(n, minf(1.0, dt * 9.0))
	if falta > 0.3: # se acomoda sin dejar de apuntar
		var va_: Vector2 = (j.mundo.camino(pos, q, self) - pos).normalized(); pos = j.mundo.saca(pos + va_ * minf(1.3 * dt, falta), 0.26); var f := mira.dot(va_); anima("apunta_adelante" if f > 0.5 else "apunta_atras" if f < -0.5 else "apunta_costado", 1.3 / 0.88, 0.15)
	else: anima("apunta", 1.0, 0.15)
	if cargadas <= 0 or _espera > 0.0 or l > ficha.llega or mira.dot(n) < 0.97: return
	if not ([T] + j.amigos()).any(func(o): return o != self and _adelante(o.pos, n)): _dispara(l, falta > 0.3)
## Como tira para arriba, estorba solo el que está pegado adelante.
func _adelante(p: Vector2, n: Vector2) -> bool: var e := p - pos; var k := e.dot(n); return k > 0.1 and k < 2.4 and absf(e.cross(n)) < 0.45
func _dispara(l: float, andando: bool) -> void:
	cargadas -= 1; tiros += 1; estado = "tira"; t = 0.0; _espera = ficha.cada * randf_range(0.85, 1.3); anima("tira", 1.0, 0.04, true); var k := clampf(l / ficha.llega, 0.0, 1.0); var n := Vector3(mira.x, 0, mira.y)
	var boca := Vector3(pos.x, position.y + 1.3, pos.y) + n * (0.62 if ficha.arma == "revolver" else 0.95); j.fogonazo(boca); j.son.toca(ficha.suena, 0.4, pos); j.chispas.salta(boca, 6, Color("ffe0a0"), 6.0, n + Vector3(0, 0.3, 0), 0.07, 1.4, 0.0)
	var bien: bool = randf() < lerpf(ficha.da.x, ficha.da.y, k) * Iso7Ajustes.V_VOLANDO * (0.75 if andando else 1.0); var fin := _presa.position + Vector3(0, 0.0 if _presa is Iso7Dron else 1.2, 0); if not bien: fin += Vector3(randf_range(-0.9, 0.9), randf_range(0.3, 1.0), randf_range(-0.9, 0.9))
	j.traza(boca, fin); if bien: _presa.pega(lerpf(ficha.danio.x, ficha.danio.y, k), mira, false, true); if not _presa.vivo(): bajas += 1
	if balas() == 0: dice("sin", true)
## A tiro del dron, cerca del auto, separado de los demás (el rayo agarra a los que están juntos) y afuera de la línea de fuego de Josefa.
func _mejor_lugar(T: Iso6Josefa) -> Variant:
	var m := _puntos(pos, T) - 0.8; var r: Variant = null; var g := randf() * TAU
	for i in 7: var q: Vector2 = j.mundo.saca(pos + Vector2.from_angle(g + i * TAU / 7.0) * randf_range(1.2, 2.8), 0.35); var p := _puntos(q, T) + (0.0 if j.mundo.despejado(pos, q, 0.28) else 1.5); if p < m: m = p; r = q
	return r
## Entre el auto y Josefa: la cubren sin dejar solo al auto.
func _centro(T: Iso6Josefa) -> Vector2: return hasta + (T.pos - hasta).limit_length(12.0) * 0.5 if hasta != null else T.pos
func _puntos(q: Vector2, T: Iso6Josefa) -> float:
	var centro := _centro(T); var p := absf(q.distance_to(_presa.pos) - ficha.comodo - (3.0 if _herido > 0.0 else 0.0)) * 0.5 + maxf(0.0, q.distance_to(centro) - Iso7Ajustes.V_LEJOS) * 1.5 + pos.distance_to(q) * 0.15
	if T.apunta: var e := q - T.pos; var k := e.dot(T.mira); if k > 0.0 and k < 6.0 and absf(e.cross(T.mira)) < 0.7: p += 6.0
	for o in j.amigos() + [T]: if o != self: p += maxf(0.0, 2.2 - o.pos.distance_to(q)) * 2.5
	return p

## La luz roja avisa dónde va a caer el rayo o el dron: a veces se corren a tiempo.
func _esquiva(dt: float) -> bool:
	var z: Iso7Dron = null; for q: Iso6Poseido in j.poseidos: if q is Iso7Dron and q.estado in ["apunta", "baja"] and q.foco.distance_to(pos) < 1.7: z = q
	if z == null: _esquivo = null; return false
	if z != _esquivo: _esquivo = z; _se_corre = randf() < Iso7Ajustes.V_ESQUIVA; if _se_corre: corridas += 1
	if not _se_corre or z.estado == "apunta" and z.t < Iso7Ajustes.DRON_APUNTA * 0.45: return false
	var c := pos - z.foco; c = c.normalized() if c.length() > 0.15 else Vector2(-mira.y, mira.x); var mejor := pos; var m := -1.0
	for a in [0.0, 0.9, -0.9]: var q: Vector2 = j.mundo.saca(pos + c.rotated(a) * 3.6 * dt, 0.26); if q.distance_to(z.foco) > m: m = q.distance_to(z.foco); mejor = q
	if mejor.distance_to(pos) < 1.0 * dt: return false
	mira = mira.slerp((mejor - pos).normalized(), minf(1.0, dt * 12.0)); pos = mejor; anima("corre", 3.6 / 3.4, 0.1); return true
func _le_lleva_balas(dt: float, T: Iso6Josefa, hay: bool) -> bool:
	if quien != "voluntaria" or _dadas >= Iso7Ajustes.V_VECES or T.estado == "muerto" or T.tambor + T.balas38 > Iso7Ajustes.V_POCAS38 + (0 if hay else 4): return false
	if pos.distance_to(T.pos) > 1.2: _camina(T.pos, 3.4, dt); return true
	mira = (T.pos - pos).normalized(); estado = "da"; t = 0.0; anima("quieto", 1.0, 0.15); return true
