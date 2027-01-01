class_name Iso5HistoriaHospital
extends Iso5Historia
## El Hospital Central por dentro, lo mismo que el capítulo publicado: adentro no hay zombies; asusta por lo que se oye, lo que se apaga y lo que se mueve solo. Hay que juntar los insumos, en el armario, la farmacia y la otra, en el subsuelo, a la que se llega por la morgue. Al volver está Clara.
## va: 20 entra, 21 habló con el médico, 22 aparece Clara, 23 se va con ella. Los hechos, además de los diálogos: c5Abajo, c5Pelea2 y c5JefeMuerto.

const INSUMOS := ["c5Armario", "c5FarmaSuero", "c5FarmaVendas", "c5Estante", "c5Heladera"]
## Lo que se oye lejos, cada tanto: qué, a qué volumen, a qué velocidad.
const LEJOS := [["arrastre", 0.32, -0.2], ["portazo", 0.28, -0.3], ["pasos-escalera", 0.4, -0.1], ["hueco", 0.5, -0.3], ["solloza", 0.24, -0.15], ["rejilla", 0.4, -0.3]]
const SILLA := [Vector2(34.6, 9.7), Vector2(29.8, 9.7)] ## la silla de ruedas viene sola
const JEFE := Vector2(37.0, 24.0)
var medico: Iso5Companero
var enfermera: Iso5Companero
var ronda: Iso5Companero
var farma: Iso5Companero
var figura: Iso5Companero
var jefe: Iso5Forense
var _silla := 0.0
var _oscuro := -1.0 ## hace cuánto se cortó la luz
var _falta := 9.0 ## hasta el próximo ruido lejano
var _luz_t := 0.0
var _escena := false
var _vuelta := 0
var _cuantos_cajones := 0 ## cuántos se abrieron
var del_cajon: Array[IsoSDelCajon] = []
var cine: Iso5Cinematica
var _suenan_los_cajones := false ## de la cinemática a la pelea

func arma(juego: Node) -> void:
	j = juego; var uno := func(q: String, p: Vector2, m: Vector2, que := "quieto") -> Iso5Companero: var c := Iso5Companero.new(); j.vp.add_child(c); c.pone(j, q, p, m); c.planta(p, m, que); amigos.append(c); return c
	medico = uno.call("medico", Vector2(10.6, 9.4), Vector2(-1, 0.3)); uno.call("guardia", Vector2(3.0, 11.9), Vector2(1, -0.4)); enfermera = uno.call("enfermera", Vector2(10.6, 11.65), Vector2(0, 1), "atiende"); ronda = uno.call("enfermera", Vector2(12.8, 7.0), Vector2(1, 0), "lleva"); farma = uno.call("farmaceutica", Vector2(31.0, 3.7), Vector2(0, 1))
	uno.call("senior", Vector2(4.46, 9.62), Vector2(0, -1), "sentado"); uno.call("seniora", Vector2(0.6, 10.76), Vector2(1, 0), "sentado"); clara = uno.call("clara", Vector2(12.4, 10.6), Vector2(-1, 0)); figura = uno.call("enfermera", Vector2(45.3, 9.6), Vector2(-1, 0))
	var enfermo: Iso5Companero = uno.call("senior", Vector2(11.25, 12.3), Vector2(1, 0)); enfermo.tumbado = 0.86; cine = Iso5Cinematica.new(); add_child(cine); cine.arma(j)
func _tiene(k: String) -> bool: return j._hechos.has(k)
func _cuantos() -> int: return INSUMOS.filter(func(k): return _tiene(k)).size()

func desde(cual: int) -> Dictionary:
	var g := {"pos": [Vector2(4.95, 12.2), Vector2(1.9, 21.6), Vector2(27.2, 22.7), Vector2(19.5, 9.2)][cual], "va": 20 if cual == 0 else 21, "hechos": {}, "muertos": {}, "cartuchos": 22, "balas": 30}; for q in ["c5Choque", "c5Portero", "c5Quedate"]: g.hechos[q] = true
	if cual > 0: for q in ["c5Medico", "c5Armario", "c5Farma", "c5FarmaSuero", "c5FarmaVendas", "c5FarmaAbajo", "c5Abajo", "c5Silla", "c5Golpean", "c5Figura"]: g.hechos[q] = true
	if cual > 1: g.hechos.c5Cajon = true
	if cual > 2: for q in ["c5Pelea2", "c5Jefe", "c5JefeMuerto", "c5JefeCae", "c5Planilla", "c5Cargador", "c5Estante", "c5Heladera"]: g.hechos[q] = true
	return g
func acomoda(donde: int) -> void:
	va = donde; mira_a = null; de_cerca = false; guia = null; _quieta = false; _escena = false; _suenan_los_cajones = false; _t = 0.0; _oscuro = -1.0; _falta = 9.0; _vuelta = 0; var W: Iso5Adentro = j.mundo
	for p in W.puertas: W.abre(p, false, true)
	del_cajon.clear(); _cuantos_cajones = 0; for i in W.cajones.size(): W.abre_cajon(i, _tiene("c5JefeMuerto"), true)
	if _tiene("c5Farma"): W.abre("farmacia", true, true)
	if _tiene("c5Pelea2"): for p in ["morgue1", "morgue2"]: W.abre(p, true, true)
	if _tiene("c5JefeMuerto"): W.abre("farmacia2", true, true)
	medico.planta(Vector2(10.6, 9.4), Vector2(-1, 0.3)); clara.sigue = donde == 23; clara.visible = donde >= 22; clara.planta(j.mundo.saca(j.tomero.pos + Vector2(1.0, 0.6), 0.3) if donde == 23 else Vector2(12.4, 10.6), Vector2(-1, 0)); figura.visible = not _tiene("c5Figura"); _silla = 1.0 if _tiene("c5Silla") else 0.0
	for k in INSUMOS + ["c5Cargador"]: var n: String = {"c5FarmaSuero": "c_suero", "c5FarmaVendas": "c_vendas", "c5Cargador": "c_cargador"}.get(k, ""); if W.piezas.has(n): W.piezas[n].visible = not _tiene(k)
	jefe = Iso5Forense.new(); j.vp.add_child(jefe); jefe.pone(j, "jefe", JEFE, "jefe"); j.poseidos.append(jefe); jefe.cayo.connect(_cayo_el_jefe); if _tiene("c5JefeMuerto"): jefe.yace()
	if _tiene("c5Pelea2") and not _tiene("c5JefeMuerto"): j.tomero.balas = maxi(j.tomero.balas, Iso5Ajustes.FORENSE_BALAS); j.tomero.con_fal = true
	if donde == 20: j.despues(0.8, func(): if j.parte == "hospital": j.hud.cartel("HOSPITAL CENTRAL"))
func en_cine() -> Iso5Cinematica: return cine
func quieta() -> bool: return _quieta or _escena or j.hud.foto_que.is_valid()

# ---------- lo que se puede tocar ----------
func lugares() -> Array:
	var l := []; var pone := func(x: float, y: float, z: float, r: float, que: String, f: Callable): l.append([Vector3(x, y, z), r + (0.55 if r > 1.0 else 0.15), que, f])
	var W: Iso5Adentro = j.mundo; var D := func(k: String, una := false) -> Callable: return func(): j.dice(k, una)
	if clara.visible and va == 22: return l
	match W.cuarto(j.tomero.pos):
		"guardia":
			pone.call(4.95, 1.0, 12.8, 1.2, "SALIR", _sale); pone.call(5.2, 1.6, 5.3, 1.3, "RELOJ", D.call("c5Reloj")); pone.call(12.7, 1.0, 5.2, 1.2, "PUERTA", _cerrada)
			if va == 21: pone.call(medico.pos.x, 1.2, medico.pos.y, 1.5, "HABLAR", D.call("c5MedicoOtra"))
		"pasillo", "internacion", "esc1":
			pone.call(16.2, 1.0, 7.6, 1.1, "PUERTA", _cerrada); pone.call(23.6, 1.1, 7.9, 1.4, "ARMARIO", _saca_insumo.bind("c5Armario")); pone.call(26.6, 1.0, 7.6, 1.1, "RAYOS X", _cerrada); pone.call(36.6, 1.0, 7.6, 1.2, "PUERTA", _cerrada)
			if not W.puertas.farmacia.abierta: pone.call(30.67, 1.0, 7.5, 1.3, "FARMACIA", func(): W.abre("farmacia"); j.son.toca("puerta-abre", 0.7))
			pone.call(44.3, 0.6, 6.9, 1.3, "SUBSUELO", _baja)
		"farmacia":
			if _tiene("c5Farma"): pone.call(31.0, 1.2, 4.0, 1.5, "HABLAR", _habla_farma)
			if not _tiene("c5FarmaSuero"): pone.call(28.5, 1.0, 3.6, 1.1, "SUERO", _saca_insumo.bind("c5FarmaSuero"))
			if not _tiene("c5FarmaVendas"): pone.call(30.2, 1.8, 2.1, 1.2, "VENDAS", _saca_insumo.bind("c5FarmaVendas"))
			pone.call(29.6, 1.2, 4.6, 0.95, "CAJA", D.call("c5FarmaCaja")); pone.call(30.7, 1.1, 4.7, 0.8, "RECETAS", D.call("c5FarmaRecetas")); pone.call(33.5, 1.2, 2.6, 1.0, "HELADERA", D.call("c5FarmaHeladera")); pone.call(32.5, 1.5, 1.8, 0.9, "VENTANA", D.call("c5FarmaVentana"))
		"sub", "esc2":
			pone.call(1.9, 0.8, 20.6, 1.3, "SUBIR", _escalera.bind(Vector2(44.3, 7.9), Vector2(-0.3, 1))); for x in [6.4, 12.4, 18.0]: pone.call(x, 1.0, 21.3, 1.1, "PUERTA", _cerrada)
			if not W.puertas.morgue1.abierta: pone.call(26.0, 1.1, 22.7, 1.4, "MORGUE", _abre_morgue)
		"morgue":
			if jefe.activo: return l
			pone.call(27.3, 1.0, 20.9, 1.3, "PLANILLA", _planilla)
			if not W.puertas.farmacia2.abierta and _tiene("c5JefeMuerto"): pone.call(43.0, 1.0, 22.9, 1.3, "FARMACIA", func(): W.abre("farmacia2"); j.son.toca("puerta-abre", 0.7))
		"farmacia2": pone.call(45.75, 1.2, 20.6, 1.7, "ESTANTE", _saca_insumo.bind("c5Estante")); pone.call(48.35, 1.2, 20.8, 1.2, "HELADERA", _saca_insumo.bind("c5Heladera"))
	return l
func _baja() -> void:
	if _tiene("c5Abajo"): _escalera(Vector2(1.9, 21.7), Vector2(0, 1))
	else: j.dice("c5SubsueloNo", false)
func _abre_morgue() -> void:
	for p in ["morgue1", "morgue2"]: j.mundo.abre(p)
	j.son.toca("puerta-abre", 0.8, null, -0.2)
func tesoros() -> Array: return [] # el perro quedó afuera
func _cerrada() -> void: j.son.toca("puerta-cerrada", 0.7)
func _escalera(a: Vector2, m: Vector2) -> void:
	j.son.toca("pasos-escalera", 0.6); j.funde(func(): j.tomero.pos = a; j.tomero.position = Vector3(a.x, 0, a.y); j.tomero.mira = m.normalized(); j.tomero.v = Vector2.ZERO; _oscuro = -1.0; _falta = 5.0; if clara.sigue: clara.planta(j.mundo.saca(a + Vector2(0.6, 0.5), 0.3)))
func _saca_insumo(k: String) -> void:
	if _tiene(k): j.dice("c5Vacio", false); return
	j.dice(k); j.son.toca("agarra", 0.7); j.hud.cartel("INSUMOS · %d DE %d" % [_cuantos(), INSUMOS.size()]); var n: String = {"c5FarmaSuero": "c_suero", "c5FarmaVendas": "c_vendas"}.get(k, ""); if n: j.mundo.piezas[n].visible = false
	if k in ["c5Armario", "c5FarmaVendas"]: j.tomero.vida = mini(Iso5Ajustes.VIDAS, j.tomero.vida + 3) # las gasas y las vendas también le sirven a él
	j.guarda(va)
func _habla_farma() -> void:
	j.tomero.mira = (farma.pos - j.tomero.pos).normalized()
	if not _tiene("c5Abajo"): j.dice("c5FarmaAbajo"); j._hechos.c5Abajo = true; j.guarda(va)
	else: j.dice("c5FarmaOtra", false)
func _planilla() -> void:
	j.son.toca("papel", 0.7); j.dice("c5Planilla", false); if not _tiene("c5Cargador"): j.al_callar(func(): j.dice("c5Cargador"); j.tomero.balas += Iso5Ajustes.FORENSE_CARGADOR; j.son.toca("agarra", 0.7); j.mundo.piezas.c_cargador.visible = false; j.hud.cartel("%d BALAS" % Iso5Ajustes.FORENSE_CARGADOR); j.despues(1.6, _golpea_un_cajon.bind(3)))
func _sale() -> void:
	if va < 23: j.dice("c5Falta", false); return
	_escena = true; for p in ["salida1", "salida2"]: j.mundo.abre(p)
	j.son.toca("puerta-abre", 0.8); j.despues(0.8, _afuera)
func _afuera() -> void: j.funde(func(): j.a_otra_parte(5))

# ---------- la historia ----------
func avanza(dt: float) -> void:
	_t += dt; if j._muerto > 0.0 or j.acaba > 0.0: return
	var T: Iso5Tomero = j.tomero; var W: Iso5Adentro = j.mundo; var x := T.pos.x; var c := W.cuarto(T.pos)
	if jefe.activo or _suenan_los_cajones: j.son.musica("res://musica/%s.ogg" % ("forense" if jefe.activo else "cajones"), Iso5Ajustes.FORENSE_MUSICA)
	else: j.son.musica("" if c in ["sub", "esc2", "morgue"] else "res://musica/hospital.mp3", 0.34)
	if jefe.activo and _cuantos_cajones == 3 and jefe.queda() <= IsoSAjustes.CAJON_OTROS: _cuantos_cajones += 10; _los_otros()
	_rondas(dt); _lo_raro(dt, x, c); j.hud.jefe = jefe.queda() if jefe.activo else -1.0
	if _escena or j.hud.hablando() or j._fundiendo: return
	if va == 20 and x > 7.6: va = 21; medico.mira = (T.pos - medico.pos).normalized(); T.mira = -medico.mira; j.dice("c5Medico"); j.al_callar(func(): j.guarda(21); j.hud.ayuda("Hay que juntar los insumos: el armario del pasillo y la farmacia, por la derecha.", 8.0))
	if c == "farmacia" and not _tiene("c5Farma"): farma.mira = (T.pos - farma.pos).normalized(); j.dice("c5Farma")
	if c == "farmacia" and _tiene("c5FarmaSuero") and _tiene("c5FarmaVendas") and not _tiene("c5Abajo"): _habla_farma()
	if c == "morgue" and not _tiene("c5JefeMuerto") and not jefe.activo and x > 29.0 and jefe.vivo(): _despierta_el_jefe()
	if va == 21 and _cuantos() == INSUMOS.size() and x < 24.0 and c in ["pasillo", "guardia"]: va = 22; clara.visible = true; clara.planta(Vector2(12.4, 9.0), Vector2(1, 0)); medico.planta(Vector2(11.2, 9.3), Vector2(1, 0))
	if va == 22 and T.pos.distance_to(clara.pos) < 5.4: _aparece_clara()
func _despierta_el_jefe() -> void:
	_escena = true; j.tomero.suelto(); mira_a = Vector3(JEFE.x - 1.0, 1.0, JEFE.y); for p in ["morgue1", "morgue2"]: j.mundo.abre(p, false)
	j.son.toca("portazo", 0.9, null, -0.2); var habla := func(): j.dice("c5Jefe", false); j.al_callar(_empieza_la_pelea if _tiene("c5Manos") else _asoman_las_manos)
	if _tiene("c5Manos") or not cine.hay(): j.despues(0.5, habla) # si ya la vio, va directo
	else: j.despues(0.5, cine.empieza.bind(func(): _suenan_los_cajones = true; j.son.musica("res://musica/cajones.ogg", Iso5Ajustes.FORENSE_MUSICA); habla.call()))
## La primera vez, antes de pelear: la cámara va a la pared de los cajones. Golpean de adentro, se abren tres y salen los brazos.
func _asoman_las_manos() -> void:
	mira_a = Vector3(35.4, 0.8, 18.3); de_cerca = true; for i in 3: j.despues(0.6 + i * 0.45, _golpea_un_cajon.bind([1, 0, 2][i])); j.despues(2.3 + i * 0.5, _abre_cajon.bind([1, 0, 2][i], IsoSAjustes.CAJON_BRAZOS[i]))
	j.despues(5.6, func(): j.dice("c5Manos"); j.al_callar(_empieza_la_pelea))
func _empieza_la_pelea() -> void:
	mira_a = null; de_cerca = false; _escena = false; j._hechos.c5Pelea2 = true; var p: Vector2 = j.tomero.pos; j.tomero.pos = Vector2(28.4, 22.7); j.guarda(21); j.tomero.pos = p; jefe.empieza(); _suenan_los_cajones = false
	if _cuantos_cajones == 0: for i in 3: j.despues(0.8 + i * 0.5, _abre_cajon.bind([1, 0, 2][i], IsoSAjustes.CAJON_BRAZOS[i])) # ya los conoce
func _golpea_un_cajon(i: int) -> void:
	var q: Dictionary = j.mundo.cajones[i]; if q.abierto: return
	q.tiembla = 1.0; j.son.toca("portazo", 0.75, Vector2(q.x, q.z), 0.35); j.sacude(0.8)
func _abre_cajon(i: int, cuanto: float) -> void:
	if _tiene("c5JefeMuerto"): return
	var q: Dictionary = j.mundo.cajones[i]; j.mundo.abre_cajon(i); _cuantos_cajones += 1; j.son.toca("golpe", 0.9, Vector2(q.x, q.z), 0.3); j.son.toca("rejilla-tira", 0.7, Vector2(q.x, q.z), -0.2); j.sacude(1.5)
	var z := IsoSDelCajon.new(); j.vp.add_child(z); z.pone(j, ["viejita", "poseido", "mujer", "poseido", "mujer", "gordo"][i], Vector2(q.x, q.z), "horda"); z.sale_de(q, cuanto); j.poseidos.append(z); del_cajon.append(z)
## A mitad de la pelea, los otros tres.
func _los_otros() -> void: for i in 3: var c := i + 3; j.despues(i * 0.5, _golpea_un_cajon.bind(c)); j.despues(1.3 + i * 0.6, _abre_cajon.bind(c, IsoSAjustes.CAJON_BRAZOS[i]))
func _cayo_el_jefe() -> void:
	j._hechos.c5JefeMuerto = true; for z in del_cajon: if is_instance_valid(z): j.despues(randf_range(0.5, 1.6), z.se_apaga) # sin él no andan, igual que los que se le despegan
	j.despues(3.2, _ya_esta)
func _ya_esta() -> void:
	if j._muerto > 0.0: return
	j.dice("c5JefeCae"); j.guarda(21); _abre_morgue()
func _aparece_clara() -> void:
	_escena = true; j.tomero.suelto(); clara.mira = (medico.pos - clara.pos).normalized(); j.dice("c5Clara"); mira_a = Vector3(clara.pos.x + 0.8, 1.0, clara.pos.y)
	j.al_callar(func():
		clara.mira = (j.tomero.pos - clara.pos).normalized(); clara.hace = "foto"; j.tomero.mira = -clara.mira
		j.despues(0.9, func(): j.hud.mostrar_foto(func():
			j.dice("c5ClaraSigue"); j.al_callar(func(): clara.hace = "quieto"; clara.sigue = true; mira_a = null; _escena = false; va = 23; medico.anda(Vector2(10.6, 9.4)); j.guarda(23); j.hud.cartel("CLARA VA CON VOS · CUIDALA")))))

# ---------- lo que asusta ----------
func _corta() -> void: _oscuro = 0.0; j.son.toca("apagon", 0.7)
func _hay_luz() -> float: return 1.0 if _oscuro < 0.0 else 0.03 if _oscuro < 0.9 else 0.4 + 0.6 * float(sin(_t * 50.0) > 0.0)
func _lo_raro(dt: float, x: float, c: String) -> void:
	var W: Iso5Adentro = j.mundo; if _oscuro >= 0.0: _oscuro += dt
	if _oscuro > 1.3: _oscuro = -1.0
	W.corte = _hay_luz(); var s: MeshInstance3D = W.piezas.silla
	if _tiene("c5Silla") and _silla < 1.0: var antes := _silla; _silla = move_toward(_silla, 1.0, dt * clampf((1.0 - _silla) * 0.55, 0.03, 0.3)); if antes == 0.0: j.son.toca("rejilla", 0.9, SILLA[0], -0.4)
	var p: Vector2 = SILLA[0].lerp(SILLA[1], _silla); s.position = Vector3(p.x, 0, p.y); s.rotation.y = PI + 0.25 * _silla
	if _quieta or _escena: return
	_falta -= dt; if _falta <= 0.0 and c != "farmacia2" and not jefe.activo: _falta = randf_range(8.0, 17.0); var q: Array = LEJOS.pick_random(); j.son.toca(q[0], q[1], j.tomero.pos + Vector2.from_angle(randf() * TAU) * randf_range(7, 12), q[2])
	match c:
		"pasillo":
			if x > 26.6 and not _tiene("c5Silla"): j._hechos.c5Silla = true; j.despues(2.6, func(): j.dice("c5Silla", false))
			if x > 35.0 and not _tiene("c5Golpean"): j._hechos.c5Golpean = true; for i in 3: j.despues(0.2 + i * 0.42, func(): j.son.toca("portazo", 0.9, Vector2(36.6, 7.4), 0.5); j.sacude(1.2))
			if figura.visible and x > 39.6 and _oscuro < 0.0: _corta()
			elif figura.visible and _oscuro > 0.5: figura.visible = false; j._hechos.c5Figura = true
		"sub": if x > 19.0 and not _tiene("c5Cajon"): j._hechos.c5Cajon = true; j.son.toca("portazo", 1.0, Vector2(26, 22.7), -0.4); j.sacude(2.0); _corta(); for m in ["morgue1", "morgue2"]: W.puertas[m].tiembla = 3.0
## La enfermera que va y viene con una caja.
const VUELTAS := [Vector2(12.9, 9.2), Vector2(18.6, 9.0), Vector2(12.9, 9.2), Vector2(4.6, 8.4)]
func _rondas(_dt: float) -> void: if ronda._va == null: ronda.anda(VUELTAS[_vuelta % 4]); _vuelta += 1

# ---------- la luz ----------
func luces() -> Array:
	var l := []; var morgue: Rect2 = (j.mundo as Iso5Adentro).cuartos.morgue; if j.tomero.pos.distance_to(jefe.pos) > 14.0: return l
	if jefe.activo or jefe.vivo(): l.append([jefe.position + Vector3(0, 2.6, 0), 3.6, Color(0.7, 1.05, 0.75) * (0.7 + 0.5 * jefe.queda()), morgue])
	if _cuantos_cajones > 0: for x in [33.4, 37.6]: l.append([Vector3(x, 1.5, 19.7), 4.2, Color(0.70, 0.90, 1.0) * 1.7, morgue]) # el frío que sale de los cajones
	return l
func noche() -> float: var p: Vector2 = j.tomero.pos; var k: float = {"sub": 0.34, "esc2": 0.34, "morgue": 0.5, "internacion": 0.42, "pasillo": lerpf(0.55, 0.38, smoothstep(16.0, 26.0, p.x))}.get((j.mundo as Iso5Adentro).cuarto(p), 0.6); return k * maxf(_hay_luz(), 0.3)
func miedo() -> float: return {"sub": 0.9, "esc2": 0.7, "morgue": 0.6, "pasillo": 0.35, "internacion": 0.6}.get((j.mundo as Iso5Adentro).cuarto(j.tomero.pos), 0.0)
func sombras() -> Array:
	var l := []; if jefe.vivo() and jefe.pos.distance_to(j.tomero.pos) < 12.0: l.append(Vector4(jefe.pos.x, jefe.pos.y, 0.7, 1.9))
	var m: Iso5Companero = null; var d := 9.0; for o in amigos: if o.visible and o.tumbado == 0.0 and o.pos.distance_to(j.tomero.pos) < d: d = o.pos.distance_to(j.tomero.pos); m = o
	if m: l.append(Vector4(m.pos.x, m.pos.y, 0.21, 1.6))
	return l
