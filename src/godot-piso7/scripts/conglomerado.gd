class_name Conglomerado
extends Enemigo
## El jefe de la morgue (Cap. 5): los catorce cuerpos que faltan de los cajones, hechos uno. Tapa el paso a la farmacia de abajo y mira siempre a la puerta.
## Lo único que lo lastima de verdad son los forúnculos verdes, que son cinco grupos (GRUPOS) y se apagan de a uno. Ataca de tres maneras: el mazazo con las
## dos manos, que pasa por arriba si Tomero está agachado; la mano al ras del piso, que se salta, y si lo agarra lo arrastra contra la masa; y una vez, a
## mitad de la pelea, se le despegan tres (desprendido.gd). Lo modela y lo dibuja herramientas/conglomerado*.py; los números están en ajustes.gd.

const EJE := 146.0 ## dónde está el medio del cuerpo en el dibujo, que mira a la derecha
const SUELO := 183.0
const GRUPOS := {"pierna": [31, 32], "panza": [24, 25, 26, 27, 28, 29, 30, 33], "brazo": [19, 20, 21, 22, 23], "lomo": [13, 14, 15, 16, 17, 18, 34], "hombro": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]} ## qué forúnculos son de cada uno, de abajo para arriba
const MAZAZO := Vector2(0.66, 0.92) ## entre qué segundos barre
const CIERRA := 0.5 ## cuándo se cierra la mano al ras del piso
const SALEN := {"mujer": [-88.0, 1.0], "medio": [-63.0, 4.0], "parado": [55.0, 9.0]} ## de dónde sale cada uno y qué tan al fondo
const VUELVE_EL_BRAZO := 0.72 ## en la mano que barre el piso, desde cuándo arrastra

var j: Juego
var activo := false ## está peleando
var sueltos: Array[Desprendido] = []
var le_queda := {} ## cuánto aguanta cada grupo de forúnculos
var pegados := true ## los tres todavía son parte de él
var w := Vector2.ZERO ## entre qué lugares camina
var _casa := 0.0
var _capas: Array[SpriteMundo] = [] ## los tres que se despegan, encima del cuerpo mientras siguen pegados
var _espera := 1.0
var _pego := false
var _golpe := 0.0
var _ataques := 0
var _empuje := 0.0
var _pie := -1
var _nodos: Array = [] ## dónde está cada forúnculo en el dibujo que se ve
var _corre := Vector2.ZERO ## y cuánto está corrido ese dibujo en su hoja
var _aviso := false

## Se suma a la parte zona_ de una planta, en donde. piso: de dónde a dónde es la pelea.
func armar(planta: Planta, zona_: String, donde: float, piso: Vector2) -> void:
	j = planta.j
	name = "Conglomerado"
	_casa = donde
	w = Vector2(piso.x + 118.0, donde + 30.0)
	var hoja_: Texture2D = load("res://arte/conglomerado.png")
	var relieve: Texture2D = load("res://arte/conglomerado-n.png")
	preparar("conglomerado", hoja_, relieve, Color(1, 1, 0), j.vp_sil)
	zona = zona_
	hondo = 6.0
	planta._suma(self)
	sangra.connect(planta.manchas.salpica.bind("poseido"))
	set_meta("tanda", "")
	for i in 3:
		var c := SpriteMundo.new()
		c.preparar("conglomerado", hoja_, relieve, Color(1, 1, 0), j.vp_sil)
		c.silueta.visible = false
		c.hondo = 5.4 - i * 0.2
		c.top_level = true
		add_child(c)
		planta.materiales.append(c.material_override)
		_capas.append(c)
	for tipo: String in SALEN:
		var d := Desprendido.new()
		d.name = "Desprendido" + tipo.capitalize()
		d.tipo = tipo
		d.preparar("desprendidos", load("res://arte/desprendidos.png"), load("res://arte/desprendidos-n.png"), Color(1, 1, 0), j.vp_sil)
		d.zona = zona_
		planta._suma(d)
		d.sangra.connect(planta.manchas.salpica.bind("poseido"))
		d.set_meta("tanda", "")
		d.afuera()
		sueltos.append(d)
	reinicia(false)

## Como al principio, o ya tirado si la partida dice que se lo mató.
func reinicia(muerto: bool) -> void:
	x = _casa
	cara = -1
	activo = false
	pegados = not muerto
	_ataques = 0
	_empuje = 0.0
	_golpe = 0.0
	for g: String in GRUPOS:
		le_queda[g] = 0 if muerto else ajustes.cong_grupo
	vida = _suma_vida()
	for d in sueltos:
		d.afuera()
	visible = true
	_a("yace" if muerto else "quieto")

func empieza() -> void:
	activo = true
	_aviso = false
	_espera = 1.2
	_a("grita")
	sonido.toca_en("ente-ruge", x, 1.0, 0.72)
	sonido.toca_en("grito-mujer", x, 0.5, 0.8)
	sonido.toca_en("grito-hombre", x, 0.6, 0.75)
	sacude.emit(0.9)

func _suma_vida() -> int:
	return le_queda.values().reduce(func(a: int, b: int) -> int: return a + b, 0)

func vivo() -> bool:
	return modo not in ["nada", "muere", "yace"]

func alerta(_jx: float) -> bool:
	return activo and vivo()

func medio() -> float:
	return 48.0

func por_pegar() -> bool:
	return modo in ["mazazo", "agarra"] and not _pego

## Los tiros se clavan adentro de la masa: a qué altura llegan dice a qué forúnculos les dan.
func caja() -> Rect2:
	return Rect2(x - 34.0, Datos.PISO - 142.0, 68, 142)

## Hasta dónde puede ir Tomero: no pasa por adentro del monstruo.
func tope() -> float:
	return x - 70.0 if vivo() else INF

func _a(m: String) -> void:
	modo = m
	t = 0.0

## Dónde está el forúnculo i, en el piso.
func nodo(i: int) -> Vector2:
	var n: Array = _nodos[i]
	return Vector2(x + (float(n[0]) - EJE) * cara, Datos.PISO + 2.0 - SUELO + float(n[1]))

func _grupo_a(alto: float, hasta: float) -> String:
	var mejor := ""
	var d := hasta
	for g: String in GRUPOS:
		if le_queda[g] <= 0:
			continue
		for i: int in GRUPOS[g]:
			var q := absf(nodo(i).y - alto)
			if q < d:
				d = q
				mejor = g
	return mejor

func herir(danio: int, donde: Vector2, _hacia: int, _voltea := false, tiro := false) -> void:
	if not vivo() or not activo:
		return
	_golpe = 0.12
	var g := _grupo_a(donde.y, ajustes.cong_punteria if tiro else INF)
	if g == "": # carne: casi no lo siente
		sangra.emit(donde.x, donde.y, 8, 0.6)
		danio = int(danio >= 3)
		g = _grupo_a(donde.y, INF)
		if danio == 0:
			return
	else:
		_verde(Vector2(donde.x, donde.y), 9)
	le_queda[g] = maxi(0, le_queda[g] - danio)
	vida = _suma_vida()
	if vida <= 0:
		_se_muere()
	elif le_queda[g] <= 0:
		_revienta(g)

func _revienta(g: String) -> void:
	for i: int in GRUPOS[g]:
		_verde(nodo(i), 7)
	sonido.toca_en("revienta", x, 0.9, 0.8)
	sonido.toca_en("ente-ruge", x, 0.6, 0.95)
	sacude.emit(0.25)
	_empuje = 95.0
	if modo in ["quieto", "camina", "grita", "agarra"] or modo == "mazazo" and t < MAZAZO.x - 0.1:
		_a("duele")

func _se_muere() -> void:
	if j.josefa.estado == "agarrada" and modo == "tiene":
		j.josefa.agarre.lleva = 999.0
	for g: String in GRUPOS:
		for i: int in GRUPOS[g]:
			_verde(nodo(i), 4)
	_a("muere")
	_pie = -1
	activo = false
	sonido.toca_en("ente-muere", x, 1.0, 0.8)
	for d in sueltos: # sin él no andan
		j.despues(randf_range(0.4, 1.4), d.cae)
	murio.emit()

func _verde(p: Vector2, n: int) -> void:
	for i in n:
		j.planta.manchas.suelta(Vector3(p.x, p.y, randf_range(-6, 4)), Vector3(randf_range(-60, 60), -randf_range(20, 110), randf_range(-20, 10)), randf_range(1.0, 2.0), Color(0.3, 0.9, 0.5), randf_range(0.5, 1.2), 0.8, 0.8)

func empujar(_dir: int, _cuanto: float) -> void:
	if modo == "tiene": # se lo sacó de encima
		_espera = ajustes.cong_pausa.y
		_a("duele")

func tiene(_donde: float, _hacia: int) -> void: # sigue el dibujo de la mano, que lo trae
	sonido.toca_en("ente-ruge", x, 0.5, 1.1)

func suelta() -> void:
	_espera = 1.5
	_a("quieto")

func paso(dt: float, jx: float, j_alto: float, puede: bool) -> void:
	_golpe = maxf(0.0, _golpe - dt)
	visible = modo != "nada"
	if puede or not vivo() or not activo:
		t += dt
		x = clampf(x + _empuje * dt, w.x, w.y) if vivo() else x
		_empuje = move_toward(_empuje, 0.0, 240.0 * dt)
		_actua(dt, x - jx, j_alto)
	_dibuja()

func _termino() -> bool:
	var a: Array = Datos.cuadros.anims["cong_" + modo]
	return t >= a[0] / a[1]

## Está con la cabeza por debajo del mazazo.
func _agachado() -> bool:
	var q := j.josefa
	return q.estado == "agachado" or q.tirada() or q.estado in ["apunta", "dispara"] and q._pose == "agachada"

func _actua(dt: float, d: float, j_alto: float) -> void:
	var c := ajustes
	match modo:
		"quieto", "camina":
			if not activo:
				return
			_espera -= dt
			if pegados and vida <= c.cong_grupo * GRUPOS.size() * c.cong_suelta and _espera < 0.6:
				_a("suelta")
				sonido.toca_en("ente-ruge", x, 0.9, 0.8)
				sonido.toca_en("deshace", x, 0.8, 0.7)
				return
			if _espera <= 0.0 and d < c.cong_llega + 6.0:
				_ataques += 1
				_pego = false
				_a("agarra" if _ataques % 3 == 0 or _ataques > 2 and _agachado() and randf() < 0.6 else "mazazo")
				sonido.toca_en("monstruo" if modo == "mazazo" else "arrastre", x, 0.8, 0.8)
				if modo == "mazazo" and not _aviso:
					_aviso = true
					j.hud.avisar("JUNTA LAS MANOS: ¡AGACHATE!")
				return
			if d > c.cong_llega - 8.0 and x > w.x + 1.0:
				if modo != "camina":
					_a("camina")
				x = maxf(w.x, x - c.cong_paso * dt)
				var pie := int(t / 0.89) % 2
				if pie != _pie:
					_pie = pie
					sonido.toca_en("ente-pasos", x, 0.7, 0.8)
					sacude.emit(0.12)
			elif modo != "quieto":
				_a("quieto")
		"mazazo":
			if not _pego and t >= MAZAZO.x - 0.08 and _pie != 7:
				_pie = 7
				sonido.toca_en("aire", x - 60.0, 1.0, 0.5)
			if not _pego and t >= MAZAZO.x and t <= MAZAZO.y and d < c.cong_llega + 10.0 and not _agachado() and j.josefa.viva():
				var antes := j.partida.vida
				_pego = true
				pega_a_josefa.emit(c.cong_mazazo, x)
				if j.partida.vida < antes: # lo levanta por el aire
					j.josefa.impulso = -c.cong_revolea
					sonido.toca_en("golpe", x - d, 1.0, 0.6)
					sacude.emit(0.7)
			if _termino():
				_descansa()
		"agarra":
			if not _pego and t >= CIERRA:
				_pego = true
				sacude.emit(0.25)
				sonido.toca_en("golpe", x - 120.0, 0.7, 0.7)
				if d < c.cong_llega + 14.0 and j_alto < 10.0:
					agarra_a_josefa.emit("masa")
			if _lo_tiene():
				_trae(dt)
			if _termino():
				if _lo_tiene():
					_a("tiene")
				else:
					_descansa()
					_espera += 0.5 # le erró: queda estirado
		"tiene":
			_trae(dt)
			if not _lo_tiene() and j.josefa.estado != "zafa":
				suelta()
		"suelta":
			if fmod(t, 0.3) < dt:
				sacude.emit(0.18)
				_verde(Vector2(x + randf_range(-90, 60), Datos.PISO - randf_range(6, 40)), 5)
			if _termino():
				pegados = false
				for s in sueltos:
					var q: Array = SALEN[s.tipo]
					s.sale(x + q[0], q[1], Vector2(j.planta.limites().x, w.y + 60.0))
				sonido.toca_en("revienta", x, 0.8, 0.7)
				_espera = 2.2
				_a("quieto")
		"grita":
			if _termino():
				j.hud.avisar("TIRALE A LO VERDE")
				_a("quieto")
		"duele":
			if _termino():
				_a("quieto")
		"muere":
			if t > 1.15 and _pie != 9:
				_pie = 9
				sonido.toca_en("ente-pasos", x, 1.0, 0.6)
				sonido.toca_en("golpe", x, 1.0, 0.5)
				sacude.emit(1.0)
				empuja.emit(x, 120.0)
			if _termino():
				_a("yace")

func _lo_tiene() -> bool:
	return j.josefa.estado == "agarrada" and j.josefa.agarre.ficha == ajustes.agarres.masa

## La mano lo trae contra la masa y ahí lo aprieta.
func _trae(dt: float) -> void:
	if not _lo_tiene():
		return
	var q := j.josefa
	var u := 1.0 if modo == "tiene" else smoothstep(CIERRA + 0.05, 1.0, t)
	var meta := x - lerpf(134.0, 75.0, u) - 22.0
	q.px = move_toward(q.px, meta, 260.0 * dt)
	q.alto = move_toward(q.alto, 14.0 * u + (sin(t * 7.0) * 1.5 if modo == "tiene" else 0.0), 60.0 * dt)

func _descansa() -> void:
	_espera = randf_range(ajustes.cong_pausa.x, ajustes.cong_pausa.y)
	if sueltos.any(func(d: Desprendido) -> bool: return d.vivo()):
		_espera += ajustes.cong_acompanado
	_pie = -1
	_a("quieto")

# ---------- lo que se ve ----------

func _prende(g: String) -> float:
	return clampf(float(le_queda[g]) / ajustes.cong_grupo, 0.0, 1.0) if vivo() else 0.0

## Un halo por cada forúnculo grande que sigue prendido.
func brillos() -> Array:
	var l := []
	if not visible or not vivo():
		return l
	for g: String in GRUPOS:
		var k := _prende(g)
		if k <= 0.0:
			continue
		for i: int in GRUPOS[g]:
			var r: float = _nodos[i][2]
			if r > 2.4:
				l.append([nodo(i), r * 3.4, Color(0.05, 0.3, 0.15) * ((0.35 + 0.5 * k) * (0.85 + 0.15 * sin(j.tiempo * 3.0 + i)))])
	return l

## La luz verde que tira a lo que tiene alrededor.
func luces(pone: Callable) -> void:
	if j.zona == zona and activo: # para que a Tomero se lo vea al pelear
		pone.call(Vector3(j.josefa.centro() + 26.0, Datos.PISO - 62.0, 42), 120.0, Vector3(0.5, 0.86, 0.74) * 0.85, 0.2)
	if not vivo():
		return
	var k := (_prende("panza") + _prende("pierna")) / 2.0
	var h := (_prende("lomo") + _prende("hombro") + _prende("brazo")) / 3.0
	var late := 0.85 + 0.15 * sin(j.tiempo * 3.0)
	pone.call(Vector3(x - 14.0, Datos.PISO - 52.0, -26), 170.0, Vector3(0.22, 1.25, 0.6) * k * late, 0.4)
	pone.call(Vector3(x, Datos.PISO - 122.0, -22), 170.0, Vector3(0.18, 0.95, 0.46) * h * late, 0.3)

func _dibuja() -> void:
	var a: Array = Datos.cuadros.anims["cong_" + modo]
	var i := int(t * a[1])
	i = i % int(a[0]) if modo in ["quieto", "camina", "tiene", "yace"] else mini(int(a[0]) - 1, i)
	var k := "cong_%s_%d" % [modo, i]
	_nodos = Datos.conglomerado.nodos[k]
	_pone(self, k, true)
	var apagados := PackedVector3Array()
	for g: String in GRUPOS:
		if _prende(g) <= 0.0:
			for q: int in GRUPOS[g]:
				apagados.append(Vector3(_nodos[q][0] - _corre.x, _nodos[q][1] - _corre.y, _nodos[q][2]))
	var m := material_override as ShaderMaterial
	m.set_shader_parameter("uApagados", apagados.size())
	apagados.resize(35)
	m.set_shader_parameter("uApaga", apagados)
	m.set_shader_parameter("uVerde", 0.9 if vivo() else 0.0)
	for q in 3:
		_capas[q].visible = visible and pegados
		if pegados:
			_pone(_capas[q], "%s_p%d" % [k, q + 1], false)

func _pone(que: SpriteMundo, k: String, cuerpo: bool) -> void:
	var c := medida(k)
	if cuerpo:
		_corre = Vector2(c[4], c[5])
	que.poner(k, x - (c[2] - (EJE - c[4]) if cara < 0 else EJE - c[4]), Datos.PISO + 2.0 - SUELO + c[5], cara < 0, _golpe)
	if not cuerpo:
		que.acomodar_silueta(j.cam_x)
		que.silueta.visible = false
