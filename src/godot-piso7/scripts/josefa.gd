class_name Josefa
extends SpriteMundo
## Josefa: caminar, correr, saltar, agacharse, arrastrarse, pegar, y apuntar la linterna y la pistola con la palanca.

signal disparo(origen: Vector2, angulo: float)
signal golpea(desde: float, dir: int, golpe: Dictionary) ## el puño o la patada llega: el juego dice si pegó con acierto()
signal lastimada
signal cayo
signal empuja(dir: int, cuanto: float) ## el empujón llega
signal zafo(dir: int, cuanto: float) ## se sacó de encima al que la tenía
signal mordida
signal retrocede
signal piso(corriendo: bool) ## apoyó un pie
signal remato(con_tiro: bool)

## Cuadros y cuadros por segundo de cada pose.
const ANIM := {"linterna": [6, 5.0], "lcamina": [12, 12.0], "lpcamina": [12, 12.0], "lmira": [6, 5.0], "lmcamina": [12, 14.0], "quieto": [6, 5.0], "camina": [12, 14.0], "corre": [16, 20.0], "guardia": [4, 6.0],
	"golpeado": [3, 10.0], "cae": [5, 8.0], "jab": [5, 18.0], "gancho": [6, 18.0], "patada": [7, 16.0], "tierrasin": [4, 12.0], "reptasin": [8, 9.0],
	"pguardia": [10, 10.0], "pjab": [11, 26.0], "pgancho": [13, 26.0], "ppatada": [15, 26.0], "pgolpeado": [9, 20.0], "atras": [12, 26.0], "pempuja": [14, 26.0], "remate": [24, 20.0], "lremate": [22, 20.0],
	"ptiene0": [6, 10.0], "ptiene1": [6, 10.0], "ptiene2": [6, 10.0], "pabajo0": [6, 10.0], "pabajo1": [6, 10.0], "pabajo2": [6, 10.0], "ptumba": [6, 20.0], "ppatea": [10, 24.0], "plevanta": [15, 20.0],
	"agarrado": [6, 9.0], "empuja": [6, 14.0], "colgado": [8, 10.0], "sacude": [6, 12.0], "muneca": [8, 9.0], "abrazado": [8, 8.0], "zafa": [6, 13.0]}
const EMPUJA_PEGA := 5.0 / 26.0 ## cuándo llega el empujón y cuándo el remate, según el dibujo
const REMATE_PEGA := 13.0 / 20.0
const REMATE_LEJOS := 51.0 ## a esta distancia el pisotón le cae justo en la cabeza
const ANGULOS: Array[float] = [-0.45, -0.2, 0.0, 0.3, 0.6, 0.9, 1.2, 1.5]
const ANGULOS_AGACHADA: Array[float] = [-0.2, 0.0, 0.3, 0.6, 0.9, 1.2, 1.5]
const ANGULOS_TIERRA: Array[float] = [0.0, 0.18]
const PASA := 0.34 ## lo que tarda en tirarse al piso o levantarse

var ajustes: Ajustes
var sonido: Sonido
var partida: Partida
var px := 60.0 ## borde izquierdo de su cuadro de 46 px, en x del piso
var alto := 0.0
var vy := 0.0
var mirando := 1
var estado := "quieto"
var t := 0.0
var espera := 0.0
var inmune := 0.0
var apunta := false
var angulo := 0.0
var limites := Vector2(6, 426)
var quieta := false ## durante los diálogos
var lampara := Vector3.ZERO ## x, y (del piso) y ángulo del haz, ya espejado
var _pie := -1
var _abajo_t := 0.0
var _antes_abajo := false
var _antes_arriba := false
var _combo := -1
var _sigue := false
var _acerto := false
var _por_pegar := -1.0
var rival := INF ## dónde está el enemigo más cercano que anda por el piso; lo pone el juego
var agarre: Agarre ## quien la tiene agarrada, o null
var _lado := 1 ## de qué lado está
var aliento := 1.0
var _libre := 0.0 ## mientras retrocede o se zafa no la tocan
var _descansa := 0.0
var _va := Vector2.ZERO ## de dónde a dónde la llevan el paso atrás y el remate
var _con_tiro := false
var impulso := 0.0 ## lo que la lleva cuando la tiran, en px por segundo
var _en_el_piso := false ## cayó mientras la tenían volteada

func centro() -> float:
	return px + 22.0

func viva() -> bool:
	return estado != "cae"

func tirada() -> bool:
	return estado in ["tierra", "pecho", "repta", "levanta"] or (estado in ["apunta", "dispara"] and _pose == "tierra")

func con_pistola() -> bool:
	return partida.arma() and partida.armada

func con_revolver() -> bool:
	return con_pistola() and partida.revolver and (partida.con_revolver or not partida.pistola)

## Con la linterna en la mano, el brazo sigue a la palanca aunque no esté apuntando.
func alumbra_al_andar() -> bool:
	return true

## Cómo se la nombra en los diálogos.
func quien() -> String:
	return "JOSEFA"

## Las balas de lo que tiene en la mano.
func balas() -> int:
	return partida.balas38 if con_revolver() else partida.balas

## Cuánto le llega de cada golpe.
func aguanta() -> float:
	return 1.0

var _pose := "parada" ## cómo está apuntando: parada, agachada o tierra

var _obra := "" ## lo que está haciendo con las manos, y qué pasa al terminar
var _obra_dura := 0.0
var _obra_fin := Callable()

## Hace algo que lleva su tiempo (empujar un banco, tirar de la soga) y al terminar sigue. Si en el medio la golpean o la agarran, no lo termina.
func hacer(dibujo: String, dura: float, al_terminar := Callable(), hacia := 0) -> void:
	apunta = false
	_obra = dibujo
	_obra_dura = dura
	_obra_fin = al_terminar
	if hacia != 0:
		mirando = hacia
	_pasa("hace")

func _sigue_obra() -> void:
	if t < _obra_dura:
		return
	_pasa("quieto")
	if _obra_fin.is_valid():
		var f := _obra_fin
		_obra_fin = Callable()
		f.call()

func paso(dt: float, e: Dictionary) -> void:
	t += dt
	espera -= dt
	inmune = maxf(0.0, inmune - dt)
	_libre = maxf(0.0, _libre - dt)
	_descansa = maxf(0.0, _descansa - dt)
	_respira(dt)
	if not viva():
		_dibuja()
		return
	if estado == "hace":
		_sigue_obra()
		_dibuja()
		return
	if estado in ["vaarematar", "remate"]:
		_remata(dt)
		_dibuja()
		return
	if estado in ["agarrada", "zafa", "selevanta"]:
		_forcejea(dt, e)
		_dibuja()
		return
	var palanca: Vector2 = Vector2.ZERO if quieta else e.palanca
	var dir := signi(int(palanca.x > 0.25)) - signi(int(palanca.x < -0.25))
	var abajo := palanca.y > 0.5 and absf(palanca.x) < palanca.y * 0.9 # tolera que el pulgar se corra un poco de costado
	var toca_abajo := abajo and not _antes_abajo
	_antes_abajo = abajo
	var toca_arriba := palanca.y < -0.6 and not _antes_arriba # la palanca para arriba también levanta del piso
	_antes_arriba = palanca.y < -0.6
	_abajo_t = _abajo_t + dt if abajo else 0.0
	if abajo:
		dir = 0
	var aire := alto > 0.0 or vy < 0.0
	if estado == "tierra" and t >= PASA:
		_pasa("pecho")
	if estado == "levanta" and t >= PASA:
		_pasa("quieto")
	if estado == "dispara" and t >= 0.25:
		_pasa({"parada": "quieto", "agachada": "agachado", "tierra": "pecho"}[_pose])
	var en_piso := estado in ["pecho", "repta"]
	_sigue_combo(dt, e, aire)
	if not quieta and not aire and not tirada():
		_empuja_o_atras(e, dir)
	_sigue_empuje()
	var ocupada := estado in ["dispara", "tierra", "levanta", "ataque", "empuja", "atras"] or (estado == "golpeado" and t < 0.45)
	# la palanca inclinada sube o baja el haz, caminando o apuntando
	var meta := 0.0
	if (apunta or alumbra_al_andar()) and not abajo and palanca.length() > 0.35 and absf(palanca.y) > 0.2:
		meta = atan2(-palanca.y, maxf(0.05, absf(palanca.x)))
	var lista := ANGULOS_TIERRA if tirada() else ANGULOS_AGACHADA if estado == "agachado" or (apunta and _pose == "agachada") else ANGULOS
	if not apunta or palanca.length() > 0.3:
		angulo = lerpf(angulo, clampf(meta, lista[0], lista[-1]), minf(1.0, dt * 10.0))
	if quieta:
		apunta = false
		if estado == "apunta":
			_pasa("quieto")
	if apunta:
		if absf(palanca.x) > 0.2:
			mirando = signi(int(signf(palanca.x)))
		estado = "apunta"
		_gatillo(dt, e)
	elif ocupada or quieta and not aire:
		if quieta and not ocupada and estado != "agachado" and not en_piso:
			estado = "quieto"
	elif con_pistola() and e.accion and espera <= 0.0 and not aire:
		if balas() > 0:
			apunta = true
			_pose = "tierra" if en_piso else "agachada" if abajo else "parada"
			sonido.toca_en("amartilla", centro())
		elif e.accion_toco:
			sonido.toca_en("vacia", centro())
			espera = 0.3
			_sin_balas()
	elif not con_pistola() and e.accion_toco and not en_piso and espera <= 0.0:
		_pega(2 if aire else 0)
	elif en_piso:
		if e.salto or toca_abajo or toca_arriba:
			_pasa("levanta")
			sonido.toca_en("pisa", centro())
		elif dir != 0:
			mirando = dir
			if estado != "repta":
				_pasa("repta")
		else:
			estado = "pecho"
	elif e.salto and not aire:
		vy = -ajustes.salto
		_pasa("salta")
		sonido.toca_en("aire", centro())
	elif aire:
		estado = "salta"
	elif abajo:
		if _abajo_t > ajustes.para_tirarse:
			_pasa("tierra")
			sonido.toca_en("pisa", centro())
		else:
			estado = "agachado"
	elif dir != 0:
		mirando = dir
		estado = "corre" if absf(palanca.x) > 0.82 and absf(angulo) < 0.35 or e.corre else "camina"
	elif estado != "guardia" or t > 0.9:
		estado = "quieto"
	_mueve(dt, dir, aire)
	_dibuja()

## A qué velocidad va con lo que está haciendo.
func _paso_de(aire: bool) -> float:
	return ajustes.camina if estado == "camina" else ajustes.repta if estado == "repta" else ajustes.corre * (0.85 if aire else 1.0)

func _pasa(a: String) -> void:
	estado = a
	t = 0.0

func _mueve(dt: float, dir: int, aire: bool) -> void:
	if dir != 0 and (estado in ["camina", "corre", "salta", "repta"] or (estado == "ataque" and aire)):
		mirando = dir
		px += dir * _paso_de(aire) * dt
	if aire:
		vy += ajustes.gravedad * dt
		alto -= vy * dt
		if alto <= 0.0:
			alto = 0.0
			vy = 0.0
			sonido.toca_en("pisa", centro())
	if impulso != 0.0:
		px += impulso * dt
		impulso = move_toward(impulso, 0.0, 260.0 * dt)
	px = clampf(px, limites.x, limites.y)
	_pisadas()

## Una pisada cada vez que apoya un pie en el dibujo: al empezar el ciclo y en la mitad.
func _pisadas() -> void:
	if estado not in ["camina", "corre", "vaarematar"] or alto > 0.0:
		_pie = -1
		return
	var a: Array = ANIM["corre" if estado == "corre" else "camina" if estado == "vaarematar" or not alumbra_al_andar() else "lcamina" if con_pistola() else "camina"]
	var pie := int(t * a[1]) % int(a[0]) * 2 / int(a[0])
	if pie != _pie:
		_pie = pie
		sonido.toca_en("paso-corre" if estado == "corre" else "paso-camina", centro())
		piso.emit(estado == "corre")

# ---------- empujón, paso atrás y aire ----------

func _cansa(cuanto: float) -> void:
	aliento = maxf(0.0, aliento - cuanto)

func agitada() -> bool:
	return aliento < ajustes.aire_poco

var _jadea := 0.0

func _respira(dt: float) -> void:
	if estado not in ["ataque", "empuja", "atras", "agarrada", "zafa"]:
		aliento = minf(1.0, aliento + ajustes.aire_vuelve * dt)
	_jadea -= dt
	if agitada() and _jadea <= 0.0 and viva():
		_jadea = 2.6
		sonido.toca_en("respira", centro(), 4.0) # la grabación es muy bajita

## Un solo botón: empuja lo que tiene adelante, o da un paso atrás si la palanca va para el otro lado.
func _empuja_o_atras(e: Dictionary, dir: int) -> void:
	if not e.get("empuja", false) or _descansa > 0.0 or estado in ["empuja", "atras"] or (estado == "golpeado" and t < 0.25):
		return
	apunta = false
	if rival != INF:
		mirando = 1 if rival > centro() else -1
	if rival != INF and dir == -mirando:
		_libre = ajustes.atras_libre
		_va = Vector2(px, px - mirando * ajustes.atras)
		_cansa(ajustes.aire_atras)
		_pasa("atras")
		sonido.toca_en("paso-corre", centro())
		retrocede.emit()
		return
	if dir != 0:
		mirando = dir
	_con_fuerza = 0.55 if agitada() else 1.0
	_acerto = false
	_cansa(ajustes.aire_empuja)
	_pasa("empuja")
	sonido.toca_en("aire", centro(), 0.8, 0.8)

var _con_fuerza := 1.0

func _sigue_empuje() -> void:
	if estado == "empuja":
		if not _acerto and t >= EMPUJA_PEGA:
			_acerto = true
			empuja.emit(mirando, ajustes.empujon * _con_fuerza)
		if t >= 0.54:
			_descansa = ajustes.pausa
			_pasa("guardia")
	elif estado == "atras":
		var u := minf(1.0, t / 0.42)
		px = lerpf(_va.x, _va.y, smoothstep(0.0, 0.8, u))
		if u >= 1.0:
			_descansa = ajustes.pausa
			_pasa("guardia")

# ---------- cuando la agarran ----------

## Si en este momento la pueden agarrar.
func agarrable() -> bool:
	return viva() and _libre <= 0.0 and alto < 20.0 and estado not in ["agarrada", "zafa", "selevanta", "vaarematar", "remate"]

## Lo llama el juego: alguien que está en x la agarró. Devuelve dónde queda él, a la distancia que pide su ficha.
func agarrar(ficha: Dictionary, x: float) -> float:
	agarre = Agarre.new(ficha)
	_lado = 1 if x > centro() else -1
	mirando = -_lado if ficha.get("espalda", false) else _lado
	apunta = false
	alto = 0.0
	vy = 0.0
	_combo = -1
	if not ficha.get("viene", false):
		px = clampf(x - _lado * float(ficha.lejos) - 22.0, limites.x, limites.y)
	_pasa("agarrada")
	sonido.toca_en("herida", centro(), 0.8)
	lastimada.emit()
	return centro() + _lado * float(ficha.lejos)

func _forcejea(dt: float, e: Dictionary) -> void:
	var f := agarre.ficha
	match estado:
		"agarrada":
			if quieta:
				return
			match agarre.paso(dt, e, _lado, 0.75 if agitada() else 1.0):
				"zafa":
					_acerto = false
					_va.x = px
					_cansa(ajustes.aire_empuja)
					_pasa("zafa")
					sonido.toca_en("aire", centro(), 1.0, 0.8)
				"muerde":
					sonido.toca_en(f.get("duele", "muerde"), centro())
					mordida.emit()
					_pierde(f.danio)
		"zafa":
			if alto > 0.0: # la soltaron en el aire
				vy += ajustes.gravedad * dt
				alto = maxf(0.0, alto - vy * dt)
				if alto == 0.0:
					vy = 0.0
					sonido.toca_en("pisa", centro())
			if not _acerto and t >= f.pega:
				_acerto = true
				zafo.emit(_lado, f.fuerza)
			if f.has("atras"):
				px = clampf(_va.x - _lado * float(f.atras) * smoothstep(0.0, 0.3, t), limites.x, limites.y)
			if t >= f.dura:
				_libre = 0.7
				espera = 0.3 # que los toques del forcejeo no terminen en un tiro
				_pasa("selevanta" if f.levanta else "guardia")
				if not f.levanta:
					agarre = null
		"selevanta":
			_libre = 0.5
			if t >= 0.75:
				agarre = null
				_pasa("guardia")

## La sueltan de golpe, después de lastimarla: sale despedida para hacia, y cae.
func tirar(danio: int, hacia: float, sube: float) -> void:
	agarre = null
	_libre = 0.9
	inmune = 1.1
	impulso = hacia
	vy = -sube
	alto = maxf(alto, 1.0)
	_pasa("golpeado")
	sonido.toca_en("herida", centro())
	_pierde(danio)

var minimo := 0.0 ## con cuánta vida queda, como poco (la horda del Cap. 5, asedio.gd)

func _pierde(danio: int) -> void:
	partida.vida = maxf(minf(minimo, partida.vida), partida.vida - danio * aguanta())
	lastimada.emit()
	if partida.vida <= 0:
		_en_el_piso = agarre != null and agarre.ficha.levanta
		alto = 0.0
		vy = 0.0
		_pasa("cae")
		cayo.emit()

# ---------- el remate ----------

## Lo llama el juego: va hasta x, mirando hacia hacia, y lo remata.
func rematar(x: float, hacia: int) -> void:
	apunta = false
	_con_tiro = con_pistola() and balas() > 0
	_va = Vector2(x - 22.0, hacia)
	_acerto = false
	_pasa("vaarematar")

func _remata(dt: float) -> void:
	if estado == "vaarematar":
		var falta := _va.x - px
		mirando = 1 if falta > 0.0 else -1
		px = move_toward(px, _va.x, ajustes.camina * 1.25 * dt)
		_pisadas()
		if absf(falta) < 1.0:
			mirando = int(_va.y)
			_pasa("remate")
		return
	if not _acerto and t >= REMATE_PEGA:
		_acerto = true
		if _con_tiro:
			_gasta_bala()
		remato.emit(_con_tiro)
	if t >= 1.15:
		_pasa("guardia")

## Apretó con el arma vacía.
func _sin_balas() -> void:
	pass

func _gasta_bala() -> void:
	if con_revolver(): # el revólver no tira el casquillo
		partida.balas38 -= 1
		sonido.toca_en("revolver", centro())
		return
	partida.balas -= 1
	sonido.toca_en("pistola", centro())
	get_tree().create_timer(0.38).timeout.connect(sonido.toca_en.bind("casquillo", centro()))

# ---------- golpes ----------

## Los golpes que encadena con lo que tiene en la mano.
func _golpes() -> Array[Dictionary]:
	return ajustes.combo

func _pega(i: int) -> void:
	if i == 0 and alto == 0.0 and absf(rival - centro()) < 50.0: # si lo tiene al lado, la piña sale para donde está él
		mirando = 1 if rival > centro() else -1
	_combo = i
	_sigue = false
	_acerto = false
	_lerdo = 1.2 if agitada() else 1.0
	_por_pegar = _golpes()[i].pega * _lerdo
	_cansa(ajustes.aire_pega)
	espera = 0.05
	_pasa("ataque")
	sonido.toca_en("aire", centro())

var _lerdo := 1.0 ## sin aire, todo le sale más lento

## Piña, gancho y patada se encadenan si el golpe anterior conectó y se vuelve a tocar (o se mantiene) ACCIÓN.
func _sigue_combo(dt: float, e: Dictionary, aire: bool) -> void:
	if estado != "ataque":
		_combo = -1
		return
	if t > 0.05 and (e.accion_toco or e.accion):
		_sigue = true
	if _por_pegar >= 0.0:
		_por_pegar -= dt
		if not aire and (rival - centro()) * mirando > 26.0: # pone el cuerpo en el golpe
			px += mirando * 42.0 * dt
		if _por_pegar < 0.0:
			golpea.emit(centro(), mirando, _golpes()[_combo])
	if t >= _golpes()[_combo].dura * _lerdo:
		if _sigue and not aire and not quieta:
			_pega(_combo + 1 if _acerto and _combo < ajustes.combo.size() - 1 else 0)
		else:
			_pasa("salta" if aire else "guardia")

## Lo llama el juego cuando el golpe le dio a algo.
func acierto() -> void:
	_acerto = true

## Con el arma levantada: tira al soltar ACCIÓN.
func _gatillo(_dt: float, e: Dictionary) -> void:
	if not e.accion:
		apunta = false
		_tira()

func _tira() -> void:
	_gasta_bala()
	_pasa("dispara")
	espera = ajustes.revolver_espera if con_revolver() else ajustes.espera_tiro
	disparo.emit(boca(), angulo)

func herir(danio: int, desde: float) -> void:
	if inmune > 0.0 or _libre > 0.0 or not viva() or estado in ["agarrada", "zafa", "vaarematar", "remate"]:
		return
	inmune = 1.1
	apunta = false
	_pasa("golpeado")
	px = clampf(px + signf(centro() - desde) * 10.0, limites.x, limites.y)
	sonido.toca_en("herida", centro())
	_pierde(danio)

# ---------- qué cuadro va ----------

func _indice(lista: Array[float]) -> int:
	var mejor := 0
	for i in lista.size():
		if absf(lista[i] - angulo) < absf(lista[mejor] - angulo):
			mejor = i
	return mejor

func _clave_apunta() -> String:
	match _pose:
		"agachada": return "josefa_lagapunta%d" % _indice(ANGULOS_AGACHADA)
		"tierra": return "josefa_ptierrapunta%d" % _indice(ANGULOS_TIERRA)
	return "josefa_lapunta%d" % _indice(ANGULOS)

static func _cuadro(nombre: String, tiempo: float, repite := true) -> int:
	var a: Array = ANIM[nombre]
	var i := int(tiempo * a[1])
	return i % int(a[0]) if repite else mini(a[0] - 1, i)

## Una pose sin pistola: con la barreta si la tiene, y si no, con la linterna sola.
func _suelta(nombre: String, repite := true) -> String:
	var k := "%s_%d" % [nombre, _cuadro(nombre, t, repite)]
	return ("josefab_" if partida.barreta and Datos.cuadros.josefa.has("josefab_" + k) else "josefal_") + k

func clave() -> String:
	var k := _clave_pistola()
	if con_revolver() and k.begins_with("josefa_") and Datos.cuadros.josefa.has("josefar_" + k.substr(7)):
		return "josefar_" + k.substr(7)
	return k

## Va de la mano con Espe: guardó la linterna.
func de_la_mano() -> bool:
	return estado == "hace" and _obra.begins_with("josefa6_mano")

func _clave_pistola() -> String:
	var mira := absf(angulo) > 0.15
	match estado:
		"hace":
			var a: Array = Datos.cuadros.anims.get(_obra, ANIM.get(_obra.get_slice("_", 1), [1, 1.0]))
			return "%s_%d" % [_obra, int(t * a[1]) % int(a[0])]
		"cae": return _suelta("pabajo0", false) if _en_el_piso else _suelta("cae", false)
		"golpeado": return _suelta("pgolpeado", false)
		"atras": return _suelta("atras", false)
		"empuja": return _suelta("pempuja", false)
		"agarrada":
			if agarre.ficha.cae != "" and t < 0.3:
				return _suelta(agarre.ficha.cae, false)
			return _suelta(agarre.dibujo("ella"))
		"zafa": return _suelta(agarre.ficha.suelta, false)
		"selevanta": return _suelta("plevanta", false)
		"remate": return "josefa_lremate_%d" % _cuadro("lremate", t, false) if _con_tiro else _suelta("remate", false)
		"vaarematar": return _suelta("camina")
		"corre": return _suelta("corre")
		"guardia": return _suelta("pguardia") if not con_pistola() else "josefa_linterna_%d" % _cuadro("linterna", t)
		"ataque": return ("josefab_" if partida.barreta else "josefal_") + "%s_%d" % [ajustes.combo[_combo].pose, _cuadro(ajustes.combo[_combo].pose, t / _lerdo, false)]
		"tierra": return _suelta("tierrasin", false)
		"levanta": return "josefal_tierrasin_%d" % maxi(0, 3 - _cuadro("tierrasin", t, false))
		"pecho": return "josefal_pecho_0"
		"repta": return _suelta("reptasin")
		"agachado": return "josefa_lagapunta%d_0" % _indice(ANGULOS_AGACHADA) if con_pistola() else "josefal_agachado_0"
		"salta": return "josefal_salta_%d" % (1 if t < 0.08 else 2 if vy < -60.0 else 3 if vy < 60.0 else 4)
		"apunta": return _clave_apunta() + "_0"
		"dispara": return _clave_apunta() + ("_1" if t < 0.08 else "_0")
		"camina":
			if mira:
				return ("josefa_lpcamina%d_%d" % [_indice(ANGULOS), _cuadro("lpcamina", t)]) if con_pistola() else "josefa_lmcamina%d_%d" % [_indice(ANGULOS), _cuadro("lmcamina", t)]
			return "josefa_lcamina_%d" % _cuadro("lcamina", t) if con_pistola() else _suelta("camina")
	if mira:
		return ("josefa_lapunta%d_0" % _indice(ANGULOS)) if con_pistola() else "josefa_lmira%d_%d" % [_indice(ANGULOS), _cuadro("lmira", t)]
	return "josefa_linterna_%d" % _cuadro("linterna", t) if con_pistola() else _suelta("quieto")

func _esquina_de(k: String) -> Vector2:
	var c: Array = medida(k)
	return Vector2(px - (c[2] - 46.0) / 2.0, Datos.PISO - 50.0 - (c[3] - 52.0) - alto)

func boca() -> Vector2:
	var k := _clave_apunta()
	var e := _esquina_de(k + "_0")
	var m: Array = Datos.cuadros.boca.get("josefar_" + k.substr(7) if con_revolver() else k, Datos.cuadros.boca[k])
	var w: float = medida(k + "_0")[2]
	return e + Vector2(w - m[0] if mirando < 0 else m[0], m[1])

func _dibuja() -> void:
	var k := clave()
	var e := _esquina_de(k)
	if estado == "dispara" and t < 0.1:
		e.x -= mirando
	poner(k, e.x, e.y, mirando < 0)
	visible = true
	var c: Array = medida(k)
	var l: Variant = Datos.cuadros.lamp.get(k)
	if estado == "hace" and _obra in ["josefa6_banco", "josefa6_aguanta"]: # con las dos manos ocupadas, la linterna va enganchada en el cinturón
		lampara = Vector3(centro() - mirando * 4.0, Datos.PISO - 17.0, PI + 0.06 if mirando < 0 else -0.06)
	elif l:
		var a: float = l[2]
		if estado in ["ataque", "empuja", "remate", "zafa"]: # al pegar el brazo baja, pero la luz sigue en lo que tiene adelante
			a = -0.14
		elif estado in ["agarrada", "selevanta"]: # la mano se sacude, pero el haz no se le va del todo de encima al que la tiene
			a = lerpf(0.3, a, 0.2) if estado == "agarrada" and agarre.ficha.levanta else clampf(lerpf(-0.14, a, 0.35), -0.35, 0.35)
		lampara = Vector3(esquina.x + (c[2] - 1.0 - l[0] if mirando < 0 else l[0]), minf(esquina.y + l[1], Datos.PISO - 4.0), PI - a if mirando < 0 else a)
	else: # cuerpo a tierra con la pistola: la linterna va pegada al caño
		lampara = Vector3(centro() + mirando * 16.0, Datos.PISO - 10.0 - alto, PI - angulo if mirando < 0 else angulo)

## La pone en un lugar fijo, con el dibujo que se pida: en las escenas que se miran.
func poner_en(k: String, x: float, y: float, cara: int) -> void:
	mirando = cara
	poner(k, x, y, cara < 0)
	var l: Variant = Datos.cuadros.lamp.get(k)
	if l:
		lampara = Vector3(esquina.x + (medida(k)[2] - 1.0 - l[0] if cara < 0 else l[0]), esquina.y + l[1], PI - l[2] if cara < 0 else l[2])

func reiniciar(x: float) -> void:
	px = x
	inmune = 1.0
	alto = 0.0
	vy = 0.0
	apunta = false
	_combo = -1
	_libre = 0.0
	impulso = 0.0
	_descansa = 0.0
	aliento = 1.0
	agarre = null
	_en_el_piso = false
	_pasa("quieto")
