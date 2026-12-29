class_name Casa
extends Tunuyan
## La casa de los vecinos en Tunuyán: lo que queda de la tarde para juntar tablas, leña, comida y agua envasada; la cena; la noche con la manada
## afuera, donde aguanta lo que se tapó, y la mañana, con la radio y la nafta del fumigador. No alcanza el tiempo para todo: hay que elegir.
## Se lleva una cosa por vez. herramientas/modelar_tunuyan.py.
## En partida.c8: 10 llega, 11 la cena, 12 la manada, 13 amanece, 14 ya sabe dónde está la nafta. Lo juntado queda en partida.visto.tuCasa.

const PARTES := {"piso": Vector2(0, 760), "patio": Vector2(960, 2240)}
const ENTRADAS := [[92.0, "LA PIEZA"], [560.0, "LA COCINA"], [690.0, "LA PUERTA"]]
const PUERTA := 690.0
const HOGAR := 250.0
const MESA := 380.0
const ALMANAQUE := 440.0
const RADIO := 474.0
const DEJA := {"lena": 212.0, "agua": 526.0, "comida": 498.0} ## dónde se deja cada cosa
const AFUERA := 1060.0 ## la puerta, vista del patio
const LENA := 1300.0
const BOMBA := 1392.0
const AGUA := 1452.0
const COMIDA := 1520.0
const TABLAS := 1660.0
const BIDON := 1744.0
const CORRAL := 1950.0
const PORTON := 2126.0
const FONDO_Z := 100.0
const COMO_SE_LLAMA := {"tablas": "TABLAS", "lena": "LEÑA", "agua": "AGUA", "comida": "COMIDA", "nafta": "NAFTA"}
const A_QUE_ALTURA := {"tablas": 33.0, "lena": 32.0, "agua": 30.0, "comida": 32.0, "nafta": 29.0}

var vecino: Peleador
var vecina: Gente
var nene: Gente
var caballo: Gente
var _carga: Gente ## lo que lleva en brazos
var _tirada: Gente ## y lo que dejó en el piso
var _suelto := "" ## qué quedó tirado
var _tarde := 0.0 ## segundos que pasaron de la tarde
var _t := 0.0
var _cena_paso := 0
var _en_mesa := false ## ya están sentados
var _llamas: MeshInstance3D ## el fuego del hogar
var _aguanta := [1.0, 1.0, 1.0]
var _tope := [1.0, 1.0, 1.0]
var _le_dan := [false, false, false]
var _entra_t := [0.0, 0.0, 0.0]
var _golpe_t := 0.0
var _fuego := 1.0 ## cuánto queda prendido
var _se_van := -1.0
var _clava_t := 0.0 ## lo que falta para que el vecino clave otra
var _martilla := 0.0
var _bebio := 0 ## las raciones que ya usó en la noche

func _init() -> void:
	super()
	numero = CASA

func exterior() -> bool:
	return j != null and j.zona == "patio"

func camara() -> Vector2:
	var p: Vector2 = PARTES[j.zona]
	var falta := maxf(0.0, j.ancho - (p.y - p.x)) / 2.0
	return p + Vector2(-falta, falta)

func paredes() -> Vector2:
	return PARTES[j.zona]

func baja_ojo() -> float:
	return Negocios.OJO if j.zona == "piso" else 0.0

func limites() -> Vector2:
	return Vector2(6, 706) if j.zona == "piso" else Vector2(980, 2150)

func topes() -> Array:
	return [6, 754, 970, 2230]

## La ventana más cercana al medio de la pantalla: por ahí entra la luz.
func _ventana() -> float:
	return ENTRADAS[0][0] if j.cam_x + j.ancho / 2.0 < 326.0 else ENTRADAS[1][0]

func ventana() -> Vector4:
	return Vector4(_ventana() - 17.0, Datos.PISO - 80.0, 34.0, 36.0) if j.zona == "piso" else Vector4.ZERO

func musica() -> String:
	return "miedo" if va_por == 12 else ""

## Lo que se juntó: {"tapas": [la pieza, la cocina, la puerta], "lena", "agua", "comida"}
func junto() -> Dictionary:
	return j.partida.visto.get_or_add("tuCasa", {"tapas": [0, 0, 0], "lena": 0, "agua": 0, "comida": 0})

func _puebla() -> void:
	_pone_cielo(false, 640.0)
	vecino = _uno_que_pelea("tuvecino", 610, -1, false, 8.0, "VECINO")
	vecino.entre = Vector2(30, 730)
	vecina = _alguien("tuvecina", 530, -1, 22.0, "VECINA")
	nene = _alguien("tunene", 372, 1, 62.0, "NENE")
	caballo = _de_la_hoja_del_caballo("caballo", "quieto", CORRAL, 62.0, "patio")
	_carga = _de_la_hoja_del_caballo("cosa", "tablas", 0, -3.0)
	_carga.pie = 0.0
	_tirada = _de_la_hoja_del_caballo("cosa", "tablas", 0, 0.0)
	_llamas = MeshInstance3D.new()
	var cuadro := QuadMesh.new()
	cuadro.size = Vector2(38, 52)
	_llamas.mesh = cuadro
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fuego.gdshader")
	_llamas.material_override = m
	materiales.append(m)
	add_child(_llamas)
	for i in 12:
		_uno("manada%d" % i, ["poseido", "mujer", "marido", "poseido", "esposa", "gordo"][i % 6], 0, "manada", 1, 2000.0, "piso", Vector2(8, 752))
	for q: Array in [["tarde0", "poseido", "tarde1"], ["tarde1", "mujer", "tarde2"], ["tarde2", "gordo", "tarde2"], ["tarde3", "marido", "tarde3"], ["tarde4", "esposa", "tarde3"]]:
		_uno(q[0], q[1], 2230.0, q[2], -1, 1400.0, "patio", Vector2(966, 2236))

func se_ve(tipo: String) -> bool:
	if tipo == "patio":
		return j.zona == "patio"
	if tipo == "bidon":
		return j.zona == "patio" and va_por >= 13 and j.tomero.lleva != "cosa_nafta" and _suelto != "nafta"
	if j.zona != "piso":
		return false
	var de_dia := va_por < 11 or va_por >= 13
	var tapas: Array = junto().tapas
	match tipo:
		"piso": return true
		"almanaque12": return va_por < 13
		"almanaque13": return va_por >= 13
		"puerta2": return _aguanta[2] > 0.0
		"vencida2": return _aguanta[2] <= 0.0
		"trajolena": return junto().lena > 0
		"trajoagua": return junto().agua > 0
		"trajocomida": return junto().comida > 0
	if tipo.begins_with("v"): # v0dia, v1rota: la ventana de la pieza y la de la cocina
		var i := int(tipo[1])
		return tipo.ends_with("rota") if _aguanta[i] <= 0.0 else tipo.ends_with("dia") if de_dia else tipo.ends_with("noche")
	if tipo.begins_with("tapa"):
		var i := int(tipo[4])
		return tapas[i] >= int(tipo[5]) and _aguanta[i] > 0.0 and (i < 2 or va_por in [11, 12])
	return true

func mover_puertas(dt: float) -> void:
	super(dt)
	for g in _grupos: # lo que golpean, tiembla
		var tipo: String = g.tipo
		if tipo.begins_with("tapa") or tipo == "puerta2" or tipo.begins_with("v") and tipo.length() > 2 and tipo[1].is_valid_int():
			var i := 2 if tipo == "puerta2" else int(tipo[4]) if tipo.begins_with("tapa") else int(tipo[1])
			(g.nodo as Node3D).position = (g.pivote as Vector3) + (Vector3(randf_range(-1, 1), randf_range(-0.6, 0.6), randf_range(0, 1)) * maxf(0.0, _golpe_t) * 4.0 if _le_dan[i] else Vector3.ZERO)

# ---------- quién está y dónde ----------

func punto() -> Array:
	return ["piso", 640.0 if va_por < 12 else 470.0, -1]

func acomodar() -> void:
	if va_por == 11: # la cena no se repite por la mitad
		_cena_paso = 0
	if va_por == 12:
		j.partida.visto.erase("muertos%d" % numero)
		j.partida.visto.erase("tandas%d" % numero)
	super()

func vuelve_a_su_modo() -> bool:
	if va_por == 12: # la segunda vez la aguantan mejor
		var tapas: Array = junto().tapas
		tapas[tapas.find(tapas.min())] = mini(3, int(tapas.min()) + 1)
		junto().lena = maxi(1, junto().lena)
	return super()

func _acomoda() -> void:
	_t = 0.0
	_en_mesa = va_por == 11
	_golpe_t = 0.0
	_fuego = 1.0
	_se_van = -1.0
	_bebio = 0
	_clava_t = j.ajustes.vecino_clava
	_martilla = 0.0
	_suelto = ""
	_aguanta = [1.0, 1.0, 1.0]
	_tope = [1.0, 1.0, 1.0]
	_le_dan = [false, false, false]
	_entra_t = [0.0, 0.0, 0.0]
	if va_por == 10:
		_tarde = minf(float(j.partida.visto.get("tuTarde", 0.0)), j.ajustes.tarde_dura * 0.6)
	_carga.visible = false
	_tirada.visible = false
	vecino.en_guardia = false
	vecino.hondo = 8.0
	vecino._hondo = 8.0
	caballo.visible = true
	caballo.planta_en(CORRAL, -1)
	caballo.hace("quieto")
	for g: Gente in [vecino, vecina, nene]:
		g.visible = true
		g.zona = "piso"
	if va_por == 10:
		vecino.planta_en(600, -1)
		vecina.planta_en(560, -1)
		nene.planta_en(300, 1)
		nene.hace("caballito")
	elif va_por == 11:
		_a_la_mesa()
	elif va_por == 12:
		_a_aguantar(true)
	else:
		vecino.planta_en(612, -1)
		vecina.planta_en(ALMANAQUE + 14.0, -1)
		nene.planta_en(300, 1)
		nene.hace("quieto")

func _a_la_mesa() -> void:
	vecina.planta_en(438, -1)
	vecina.hondo = 40.0
	vecina._hondo = 40.0
	vecina.hace("come")
	vecino.planta_en(MESA, 1)
	vecino.hondo = 66.0
	vecino._hondo = 66.0
	vecino.hace("come")
	nene.planta_en(350, 1)
	nene.hondo = 62.0
	nene._hondo = 62.0
	nene.hace("come")

func _a_aguantar(ya := false) -> void:
	vecino.aguanta = Peleador.VIDA
	if ya:
		vecino.planta_en(600, -1)
		vecina.planta_en(HOGAR + 74.0, -1)
		nene.planta_en(HOGAR + 96.0, -1)
		vecina.hace("tapa")
		nene.hace("tapa")
	else:
		vecino.va(600, true, Callable(), 8.0)
		vecina.va(HOGAR + 74.0, true, func() -> void: vecina.cara = -1; vecina.hace("tapa"), 74.0)
		nene.va(HOGAR + 96.0, true, func() -> void: nene.cara = -1; nene.hace("tapa"), 78.0)
	vecino.en_guardia = true

func pone_al_llegar() -> void:
	super()
	if va_por == 10 and not j.partida.visto.get("tuTardeDicha", false):
		j.partida.visto.tuTardeDicha = true
		j.despues(0.9, func() -> void:
			var sigue := func() -> void: j.hud.decir("tuTarde", func() -> void: j.hud.tutorial("tarde"))
			if j.historia().get("caballito", false):
				nene.cara = 1
				j.hud.decir("tuCaballito", sigue)
			else:
				sigue.call())

# ---------- la tarde ----------

func _carga_a() -> String:
	return j.tomero.lleva.trim_prefix("cosa_") if j.tomero.lleva.begins_with("cosa_") else ""

func _agarra(que: String) -> void:
	j.tomero.lleva = "cosa_" + que
	_suelto = ""
	_tirada.visible = false
	_carga.hace(que)
	j.sonido.toca_en("agarra", j.josefa.centro())

func _deja(que: String) -> void:
	j.tomero.lleva = ""
	if que == "tablas":
		return
	junto()[que] += 1
	j.sonido.toca_en("golpe" if que == "lena" else "agarra", j.josefa.centro(), 0.7)
	_cuenta()
	if que == "agua" and not j.partida.hecho.get("tuAgua", false):
		j.partida.hecho.tuAgua = true
		vecina.cara = 1 if j.josefa.centro() > vecina.x else -1
		j.despues(0.5, _di("tuAgua"))

## La tira al piso: hacen falta las manos.
func _suelta_la_carga() -> void:
	_suelto = _carga_a()
	if _suelto == "":
		return
	j.tomero.lleva = ""
	_tirada.x = j.josefa.centro() + j.josefa.mirando * 16.0
	_tirada.zona = j.zona
	_tirada.haciendo = _suelto
	_tirada.visible = true
	j.sonido.toca_en("golpe", _tirada.x, 0.6)

func _cuenta() -> void:
	var h := junto()
	j.hud.avisar("LEÑA %d · AGUA %d · COMIDA %d" % [h.lena, h.agua, h.comida])

func _tapia(i: int) -> void:
	j.tomero.lleva = "" # las apoya y clava
	if i == 2:
		junto().tapas[2] += 1
		j.sonido.toca_en("golpe", PUERTA, 0.7)
		j.hud.avisar("PARA LA PUERTA · %d DE 3" % junto().tapas[2])
		return
	j.josefa.hacer("clava", j.ajustes.tabla_tarda, func() -> void:
		junto().tapas[i] = mini(3, junto().tapas[i] + 1)
		_aguanta[i] = minf(1.0, _aguanta[i] + 0.3)
		j.hud.avisar("%s · %d DE 3" % [ENTRADAS[i][1], junto().tapas[i]]), 1)

func _falta() -> bool:
	var h := junto()
	return (h.tapas as Array).any(func(n: int) -> bool: return n < 3) or h.lena < 2 or h.agua < 2 or h.comida < 2

func _pasa_la_tarde(dt: float) -> void:
	var antes_ := _tarde
	_tarde += dt
	j.partida.visto.tuTarde = _tarde
	var a: float = j.ajustes.tarde_dura
	if antes_ < a * 0.3 and _tarde >= a * 0.3:
		_larga("tarde1")
	if antes_ < a * 0.58 and _tarde >= a * 0.58:
		_larga("tarde2")
		j.hud.avisar("BAJA EL SOL")
		j.sonido.toca("grito-lejos", 0.6)
	if antes_ < a * 0.84 and _tarde >= a * 0.84:
		_larga("tarde3")
		j.hud.avisar("QUEDA POCA LUZ")
	_el_vecino_clava(dt)
	var hay_afuera := enemigos.any(func(e: Enemigo) -> bool: return e.vivo() and e.visible and e.zona == "patio" and absf(e.x - j.josefa.centro()) < 260.0) and j.zona == "patio"
	if _tarde >= a or not _falta() and not hay_afuera and _carga_a() == "":
		var listo := _tarde < a
		j.tomero.lleva = ""
		_sigue(11)
		j.hud.decir("tuListo" if listo else "tuAdentro", _entra_la_noche)

## Mientras tanto, él clava las suyas: donde menos haya.
func _el_vecino_clava(dt: float) -> void:
	var tapas: Array = junto().tapas
	if _martilla > 0.0:
		_martilla -= dt
		if fmod(_martilla, 0.62) < dt and j.zona == "piso":
			j.sonido.toca_en("martillo", vecino.x, 0.5)
		if _martilla <= 0.0:
			var i := 0 if vecino.x < 300.0 else 1
			tapas[i] = mini(3, tapas[i] + 1)
			vecino.hace("quieto")
		return
	_clava_t -= dt
	if _clava_t > 0.0 or vecino.yendo():
		return
	_clava_t = j.ajustes.vecino_clava
	var i := 0 if tapas[0] <= tapas[1] else 1
	if tapas[i] >= 3:
		return
	vecino.va(float(ENTRADAS[i][0]) - 14.0, false, func() -> void:
		vecino.cara = 1
		vecino.hace("martilla")
		_martilla = 3.6, 60.0)

func _entra_la_noche() -> void:
	j._negro_meta = 1.0
	j.luego(1.2, func() -> void:
		if j.planta != self:
			return
		for e in enemigos:
			e.modo = "nada"
			e.visible = false
		var tapas: Array = junto().tapas
		tapas[2] = maxi(1, tapas[2]) # el vecino cruza la mesada
		j.zona = "piso"
		acomodar()
		_sienta()
		j.cam_x = 200.0
		j._negro_meta = 0.0)

# ---------- la cena ----------

func _sienta() -> void:
	j.josefa.reiniciar(326.0 - 22.0)
	j.josefa.mirando = 1
	j.josefa.hacer("cena", 9999.0, Callable(), 1)

func mira() -> float:
	return MESA - 30.0 if _en_mesa else super()

func _cenan(dt: float) -> void:
	_t += dt
	j.josefa.hondo = 36.0
	if j.josefa.estado != "hace":
		_sienta()
	if j.hud.hablando():
		return
	if _t < 17.0 and fmod(_t, 5.6) < dt and _t > 1.0: # todavía se lo oye, afuera
		j.sonido.toca_en("bufido", 700.0, 0.28)
	var pasos := [[1.4, "tuCenaManso" if j.partida.hecho.get("tuManso", false) else "tuCena" if junto().comida > 0 else "tuCenaPoca"], [7.0, "tuMesa"], [13.0, "tuDuerme"], [20.0, "tuCallo"]]
	if _cena_paso < pasos.size() and _t > float(pasos[_cena_paso][0]):
		var k: String = pasos[_cena_paso][1]
		_cena_paso += 1
		if k == "tuMesa":
			nene.hace("caballito" if j.historia().get("caballito", false) else "quieto")
		if k == "tuDuerme":
			nene.hace("duerme")
			vecina.hace("mira")
		j.hud.decir(k)
	elif _cena_paso == pasos.size() and _t > 21.5:
		_cena_paso += 1
		_golpean(2, 1.0)
		j.despues(1.1, _empieza_la_manada)

func _empieza_la_manada() -> void:
	_sigue(12)
	_en_mesa = false
	_t = 0.0
	j.josefa.hondo = 0.0
	j.partida.vida = minf(j.ajustes.vida, j.partida.vida + 2.0 * junto().comida)
	j.josefa.reiniciar(330.0 - 22.0)
	j.josefa.mirando = 1
	_a_aguantar()
	j.sonido.musica("miedo")
	j.sonido.toca("grito-lejos")
	j.hud.avisar("QUE NO ENTREN")

# ---------- la manada ----------

func _golpean(i: int, vol: float) -> void:
	_golpe_t = 0.35
	j.sonido.toca_en("portazos", ENTRADAS[i][0], vol)
	if absf(j.josefa.centro() - float(ENTRADAS[i][0])) < 260.0:
		j.sacudir(0.12 * vol)

func _golpeadas() -> Array:
	return [2] if _t < 13.0 else [0, 2] if _t < 30.0 else [1, 0] if _t < 48.0 else [1, 2] if _t < 62.0 else [0, 1, 2]

func _resisten(dt: float) -> void:
	var antes_ := _t
	_t += dt
	var c := j.ajustes
	var habia := _fuego > 0.0
	_fuego = maxf(0.0, _fuego - dt / c.fuego_dura)
	if habia and _fuego <= 0.0:
		j.hud.avisar("SE APAGÓ EL FUEGO")
	var ya := _golpeadas()
	var a_oscuras := 1.0 if _fuego > 0.0 else c.sin_fuego
	for i in 3:
		_le_dan[i] = i in ya and _aguanta[i] > 0.0
		if _le_dan[i]:
			_aguanta[i] = maxf(0.0, _aguanta[i] - dt * a_oscuras / (c.casa_aguanta + c.casa_tabla * junto().tapas[i]))
			if _aguanta[i] <= 0.0:
				_cede(i)
	if int(antes_ / 1.6) != int(_t / 1.6):
		var l := range(3).filter(func(i: int) -> bool: return _le_dan[i])
		if not l.is_empty():
			_golpean(l[int(_t / 1.6) % l.size()], 0.75)
	_entran(dt)
	for k: float in c.caballo_se_asusta: # afuera, en el corral
		if antes_ < k and _t >= k:
			j.sonido.toca_en("caballo-asustado", 720.0, 0.5, randf_range(0.96, 1.04))
	if _t >= c.manada_dura and _se_van < 0.0:
		_se_van = 0.0
		j.sonido.toca("trompeta", 0.7)
		j.sacudir(0.1)
		_le_dan = [false, false, false]

func _cede(i: int) -> void:
	_aguanta[i] = 0.0
	_le_dan[i] = false
	_entra_t[i] = 0.6
	j.sacudir(0.35)
	j.sonido.toca_en("madera" if i == 2 else "vidrio", ENTRADAS[i][0], 1.0)
	j.hud.avisar(["¡ENTRAN POR LA PIEZA!", "¡ENTRAN POR LA COCINA!", "¡CEDIÓ LA PUERTA!"][i])

func _entran(dt: float) -> void:
	for i in 3:
		if _aguanta[i] > 0.0:
			continue
		_entra_t[i] -= dt
		if _entra_t[i] > 0.0:
			continue
		var c := j.ajustes
		_entra_t[i] = c.casa_cada * randf_range(0.85, 1.15) * (1.0 if _fuego > 0.0 else 0.7)
		if enemigos.filter(func(e: Enemigo) -> bool: return e.vivo() and e.zona == "piso").size() < c.casa_juntos:
			_mete(ENTRADAS[i][0])

## Uno más: son siempre los mismos, que vuelven cuando ya nadie los mira.
func _mete(x: float) -> void:
	for e: Enemigo in _de("manada"):
		if e.modo == "nada":
			var z := e as Poseido
			z.casa = x
			z.volver(true)
			z.hondo = FONDO_Z - 14.0
			z.visible = true
			z.despertar()
			return

## Suena la trompeta, muy lejos, y se dan vuelta todos a la vez.
func _se_van_yendo(dt: float) -> void:
	var antes_ := _se_van
	_se_van += dt
	for e in enemigos:
		var z := e as Poseido
		if z.vivo() and z.modo not in ["tiene", "tieneE"]:
			z.llama = 748.0 if z.x > 300.0 else 12.0
			if (z.x > 736.0 or z.x < 26.0) and _se_van > 1.0:
				z.modo = "nada"
				z.visible = false
	if antes_ < 6.0 and _se_van >= 6.0:
		_sigue(13)
		j._negro_meta = 1.0
		j.sonido.musica("")
		j.luego(1.4, func() -> void:
			if j.planta != self:
				return
			acomodar()
			j.partida.vida = maxf(j.partida.vida, j.ajustes.vida - 2.0)
			j.josefa.reiniciar(344.0 - 22.0)
			j.josefa.mirando = 1
			j.cam_x = 230.0
			j._negro_meta = 0.0
			j.despues(1.6, _la_radio))

func _echa_lena() -> void:
	junto().lena -= 1
	j.josefa.hacer("traeq", 0.7, func() -> void:
		_fuego = 1.0
		j.sonido.toca_en("golpe", HOGAR, 0.6)
		for i in 16:
			manchas.suelta(Vector3(HOGAR + 16.0 + randf_range(-14, 14), Datos.PISO - 14.0, 84.0), Vector3(randf_range(-26, 26), randf_range(-150, -50), randf_range(-30, 0)), randf_range(1.0, 2.0), Color(1.0, 0.6, 0.2), 0.8, 0.2, 1.6), -1)

func _toma_algo() -> void:
	_bebio += 1
	j.partida.vida = minf(j.ajustes.vida, j.partida.vida + 2.0)
	j.sonido.toca("agarra")

func _raciones() -> int:
	return junto().agua + junto().comida - _bebio

## Pone el cuerpo contra la entrada: aguanta un rato más, pero cada vez menos.
func _sostiene(i: int) -> void:
	j.sonido.toca_en("golpe", ENTRADAS[i][0], 0.5)
	j.josefa.hacer("aguanta", 1.0, func() -> void:
		if _aguanta[i] > 0.0:
			_tope[i] = maxf(0.3, _tope[i] - j.ajustes.entrada_cede)
			_aguanta[i] = clampf(_aguanta[i] + j.ajustes.entrada_sostiene, 0.0, _tope[i]), 1)

# ---------- la mañana ----------

func _la_radio() -> void:
	j.partida.hecho.tuRadio = true
	j.hud.decir("tuRadio")

func _regalo() -> void:
	vecina.cara = 1 if j.josefa.centro() > vecina.x else -1
	vecina.hace("da", true, func() -> void: vecina.hace("quieto"))
	j.partida.hecho.tuRegalo = true
	j.partida.cartuchos += j.ajustes.tunuyan_cartuchos
	j.partida.botiquines += 1
	j.sonido.toca("agarra")
	j.hud.decir("tuRegalo", func() -> void: j.hud.avisar("+%d CARTUCHOS · +1 BOTIQUÍN" % j.ajustes.tunuyan_cartuchos))

func _nafta() -> void:
	if va_por >= 14:
		j.hud.decir("tuNaftaOtra")
		return
	vecino.hace("senala")
	j.hud.decir("tuNafta", func() -> void:
		vecino.hace("quieto")
		_sigue(14))

func _montar() -> void:
	j.tomero.lleva = ""
	nene.zona = "patio"
	nene.visible = true
	nene.hondo = 12.0
	nene._hondo = 12.0
	nene.planta_en(j.josefa.centro() - 150.0, 1)
	j.josefa.mirando = -1
	nene.va(j.josefa.centro() - 40.0, true, func() -> void:
		nene.cara = 1
		j.hud.decir("tuChau", func() -> void: j.va_a_cap5(PUEBLO, 20)))

# ---------- lo que pasa ----------

func _historia(dt: float) -> void:
	if va_por == 10 or va_por == 13:
		_se_entretiene(caballo, dt)
	_golpe_t = maxf(0.0, _golpe_t - dt)
	_lleva()
	_llamas.visible = j.zona == "piso" and _fuego > 0.0
	_llamas.scale = Vector3.ONE * (lerpf(0.28, 0.66, sqrt(_fuego)) if va_por in [11, 12] else 0.36)
	_llamas.position = Datos.p3(HOGAR + 16.0, Datos.PISO - 5.0 - 26.0 * _llamas.scale.y, 86.0)
	if j.zona == "piso" and _fuego > 0.0 and (va_por in [11, 12] or junto().lena > 0):
		j.sonido.sigue("fuego", HOGAR, 0.4 + 0.2 * _fuego)
	if _en_mesa:
		_cenan(dt)
		return
	if j.josefa.quieta or not j.josefa.viva():
		return
	match va_por:
		10: _pasa_la_tarde(dt)
		12:
			if _se_van >= 0.0:
				_se_van_yendo(dt)
			else:
				_resisten(dt)
		13:
			if not j.partida.hecho.get("tuRadio", false):
				_t += dt
				if _t > 2.4:
					_la_radio()

func _lleva() -> void:
	var que := _carga_a()
	_carga.visible = que != ""
	if que == "":
		return
	var t := j.tomero
	if t.estado in ["agarrada", "golpeado", "cae"]:
		_suelta_la_carga()
		_carga.visible = false
		return
	_carga.haciendo = que
	_carga.zona = j.zona
	_carga.cara = t.mirando
	_carga.x = t.centro() + t.mirando * 13.0
	_carga.alto = float(A_QUE_ALTURA[que]) - 8.0 + (1.0 if t.estado == "camina" and fmod(t.t * 12.0, 6.0) < 3.0 else 0.0)

func antes(e: Dictionary) -> void:
	if _carga_a() != "" and e.accion_toco and not j.josefa.quieta:
		e.accion_toco = false
		e.accion = false
		_suelta_la_carga()

func paso(dt: float) -> void:
	super(dt)
	if va_por == 12 and not j.josefa.quieta and _se_van < 0.0:
		for i in 3:
			var x: float = ENTRADAS[i][0]
			j.hud.entradas.append([ENTRADAS[i][1], _aguanta[i], _le_dan[i], -1 if x < j.cam_x else 1 if x > j.cam_x + j.ancho else 0])
		j.hud.entradas.append(["FUEGO", _fuego, _fuego < 0.2 and _fuego > 0.0, 0])
	elif va_por == 10 and not j.josefa.quieta:
		j.hud.entradas.append(["LUZ", maxf(0.01, 1.0 - _tarde / j.ajustes.tarde_dura), false, 0])

# ---------- lo que se puede usar ----------

func _ir(a: String, x: float, cara: int) -> Callable:
	return func() -> void: j.cambiar_zona(a, x, cara)

func lugares() -> Array:
	var que := _carga_a()
	var l := _lo_de_adentro(que) if j.zona == "piso" else _lo_de_afuera(que)
	if _suelto != "" and _tirada.zona == j.zona and que == "":
		l.append([_tirada.x, "LEVANTAR", _agarra.bind(_suelto)])
	return l

func _lo_de_adentro(que: String) -> Array:
	var salir := [PUERTA, "SALIR", _ir("patio", AFUERA, 1)]
	match va_por:
		10:
			if que == "tablas":
				return range(3).filter(func(i: int) -> bool: return junto().tapas[i] < 3).map(func(i: int) -> Array: return [ENTRADAS[i][0] + (-28.0 if i == 2 else 0.0), "DEJAR PARA LA PUERTA" if i == 2 else "CLAVAR", _tapia.bind(i)]) + [salir]
			if que != "":
				return [[DEJA[que], "DEJAR " + COMO_SE_LLAMA[que], _deja.bind(que)], salir]
			return [salir, [ALMANAQUE, "ALMANAQUE", _di("tuAlmanaque")], [RADIO, "RADIO", _di("tuRadioMuda")]] + ([[vecina.x, "HABLAR", _di("tuVecina")]] if not vecina.yendo() else [])
		12:
			if _se_van >= 0.0:
				return []
			var l := range(3).filter(func(i: int) -> bool: return _aguanta[i] > 0.0 and _aguanta[i] < _tope[i] - 0.05).map(func(i: int) -> Array: return [ENTRADAS[i][0], "SOSTENER", _sostiene.bind(i)])
			if _fuego < 0.7:
				l.append([HOGAR, "ECHAR LEÑA · %d" % junto().lena, _echa_lena] if junto().lena > 0 else [HOGAR, "HOGAR", _di("tuSinLena")])
			if _raciones() > 0 and j.partida.vida < j.ajustes.vida:
				l.append([MESA, "TOMAR ALGO · %d" % _raciones(), _toma_algo])
			return l
		13, 14:
			var l := [[vecino.x, "HABLAR", _nafta], [ALMANAQUE - 8.0, "ALMANAQUE", _di("tuAlmanaqueOtro")], [RADIO + 6.0, "RADIO", _di("tuRadioOtra")], salir]
			if not j.partida.hecho.get("tuRegalo", false):
				l.append([vecina.x + 8.0, "HABLAR", _regalo])
			return l
	return []

func _lo_de_afuera(que: String) -> Array:
	var entrar := [AFUERA, "ENTRAR", _ir("piso", PUERTA, -1)]
	if va_por >= 13:
		if que == "nafta":
			return [[CORRAL - 26.0, "MONTAR", _montar]]
		return [entrar, [CORRAL, "CABALLO", _di("tuNaftaOtra" if va_por >= 14 else "tuAvioneta")]] + ([[BIDON, "LLEVAR", _agarra.bind("nafta")]] if va_por >= 14 and _suelto != "nafta" else [])
	if que != "":
		return [entrar]
	var l := [entrar, [BOMBA, "BOMBA", _bomba], [PORTON, "PORTÓN", _di("tuPorton")]]
	var h := junto()
	for q: Array in [[LENA, "lena", 2], [AGUA, "agua", 2], [COMIDA, "comida", 2]]:
		if h[q[1]] < q[2] and _suelto != q[1]:
			l.append([q[0], COMO_SE_LLAMA[q[1]], _agarra.bind(q[1])])
	if (h.tapas as Array).any(func(n: int) -> bool: return n < 3) and _suelto != "tablas":
		l.append([TABLAS, "TABLAS", _agarra.bind("tablas")])
	return l

func _bomba() -> void:
	j.sonido.toca_en("chapoteo", BOMBA, 0.8)
	j.hud.decir("tuBomba")

# ---------- la luz ----------

func _llama(i: int) -> float:
	return 0.86 + 0.09 * sin(j.tiempo * 9.0 + i * 4.0) + 0.06 * sin(j.tiempo * 23.0 + i * 2.0)

func _alba() -> float:
	return lerpf(1.0, 0.2, pow(clampf(_tarde / j.ajustes.tarde_dura, 0.0, 1.0), 1.3)) if va_por == 10 else 0.0 if va_por < 13 else 0.62

func luces(pone: Callable) -> void:
	if j.zona == "patio":
		if va_por == 10 and _alba() < 0.6:
			pone.call(Vector3(AFUERA, Datos.PISO - 46.0, 66), 170.0, Vector3(2.2, 1.4, 0.6) * _llama(1) * (0.6 - _alba()) * 2.0, 0.4)
		return
	var de_noche := va_por in [11, 12]
	var hogar := _fuego if de_noche else 0.3
	pone.call(Vector3(HOGAR + 16.0, Datos.PISO - 16.0, 74), 330.0, Vector3(3.4, 1.7, 0.6) * _llama(0) * (0.12 + 0.88 * smoothstep(0.0, 0.35, hogar)), 0.7)
	if de_noche:
		pone.call(Vector3(MESA, 108, 30), 210.0, Vector3(1.5, 1.0, 0.46) * _llama(3) * (1.0 if _fuego > 0.0 else 0.45), 0.4) # la vela de la mesa
		pone.call(Vector3(566, 106, 60), 160.0, Vector3(1.0, 0.66, 0.3) * _llama(5) * (1.0 if _fuego > 0.0 else 0.4), 0.3)

func luz() -> Dictionary:
	var a := _alba()
	if j.zona == "patio":
		return _luz_del_campo(a, 100.0).merged({"uTarde": 1.0 if va_por == 10 else 0.0})
	var entra := smoothstep(150.0, 60.0, absf(_ventana() - j.cam_x - j.ancho / 2.0))
	var i := 0 if _ventana() < 300.0 else 1
	entra *= 1.0 - 0.24 * junto().tapas[i] # lo que se tapa, deja de alumbrar
	return {"uLunaD": Vector3(-30, 92, -140), "uLunaC": Vector3(0.24, 0.34, 0.66).lerp(Vector3(1.5, 1.12, 0.78), a) * entra, "uVol": Vector4(lerpf(0.0014, 0.004, a) * entra, 0, 0, 0.1),
		"uAmb": Vector3(0.125, 0.13, 0.19).lerp(Vector3(0.34, 0.3, 0.27), a), "TECHO": Negocios.TECHO, "uZF": 108.0, "uNiebla": Vector4(0.0005, 90.0, 60.0, 0.0002)}
