class_name Poseido
extends Enemigo
## Un poseído del edificio: camina a los tirones hacia Josefa y la agarra a su manera (el hombre del cuello, la mujer se le cuelga de
## la espalda, el gordo la aprieta, doña Nélida le tira de la muñeca). Un tiro en la cabeza lo mata; en las piernas, le saca una y sigue rengo o arrastrándose.

signal perdio_pierna(donde: Vector2, hacia: int)

## come: el dibujo de cuando todavía no se levantó, y bucle, lo que se oye. duro: no pierde la cabeza ni las piernas, y pega.
## Cómo es cada uno: vida, velocidad, cómo agarra, su voz y a qué tono, y cuánto cuesta moverlo de un empujón (1: lo normal).
const TIPOS := {
	"poseido": {"vida": 3, "anda": 15.0, "agarre": "cuello", "voz": "grune", "tono": 1.0, "cede": 1.0},
	"mujer": {"vida": 2, "anda": 21.0, "agarre": "espalda", "voz": "grune", "tono": 1.3, "cede": 1.1},
	"viejita": {"vida": 3, "anda": 26.0, "agarre": "muneca", "voz": "nelida", "tono": 1.0, "cede": 1.2},
	"gordo": {"vida": 6, "anda": 10.0, "agarre": "abrazo", "voz": "gordo", "tono": 0.9, "cede": 0.55, "alcanza": 3.0},
	"esposa": {"vida": 3, "anda": 20.0, "agarre": "espalda", "voz": "grune", "tono": 1.3, "cede": 1.1, "come": "come", "bucle": "comiendo"},
	"marido": {"vida": 4, "anda": 15.0, "agarre": "cuello", "voz": "grune", "tono": 1.0, "cede": 1.0, "come": "tirado", "bucle": "marido"},
	"encargado": {"vida": 18, "anda": 13.0, "agarre": "", "voz": "gordo", "tono": 0.8, "cede": 0.3, "alcanza": 12.0, "duro": true, "alto": 54.0}}
const CABEZA := 37.0 ## alturas, desde el piso: de acá para arriba es la cabeza
const CABEZA_3D := 29.5 ## con los cuerpos en 3D la cabeza está donde se la ve (de ahí para arriba siempre que la tenga más baja: un tiro derecho da en el cuerpo)
const PIERNAS := 19.0 ## y de acá para abajo, las piernas
const HOJA_3D := {"poseido": "zombies3d", "mujer": "zombies3d", "gordo": "zombies3d", "viejita": "zombies3db", "esposa": "zombies3db", "marido": "zombies3db", "encargado": "zombies3db"} ## los cuerpos animados en 3D: en qué hoja está cada uno
const FRENA := 0.25 ## en cuánto se frena cuando lo empujan
const SE_DESHACE := 1.1
const GOLPEADO := 0.3 ## lo que tarda en reponerse de un golpe, si no pelean varios

static var _ultima_voz := -9.0 ## nunca gruñen dos a la vez

var tipo := "poseido"
var ficha: Dictionary = TIPOS.poseido
var casa := 0.0
var entre := Vector2.ZERO
var ve := 150.0
var piernas := 2
var despierta := true ## doña Nélida no: está quieta, de cara a la pared, hasta que Josefa se acerca
var vio := false
var se_levanta := 50.0 ## a qué distancia de Josefa se para el que estaba en el suelo
var lejos := 0.0 ## dónde está parado mientras no se entera, para el fondo
var llama := INF ## lo que oye y va a buscar, aunque tenga a alguien al lado
var mordido := "perropierna" ## de dónde lo tiene el perro
var grupo: Rodeo ## quien reparte los turnos cuando pelean varios juntos (rodeo.gd), o null
var lado := 1 ## de qué lado de Tomero le toca estar
var puesto := 0 ## qué lugar tiene en la fila de ese lado
var tuyo := false ## le toca atacar
var turno_t := 0.0
var fondo := 0.0 ## cuánto más al fondo espera el que no está primero, para que no queden en fila
var prisa := 1.0 ## camina más rápido o más despacio que los de su tipo
var _escucha := 0.0 ## cuánto más se queda escuchando
var _se_ira := false ## y si después se va para ahí
var rodea := false ## está dando la vuelta para el otro lado
var _cara0 := -1
var _pego := false
var _pinias := 0 ## las que lleva seguidas sin tirarse encima
var _espera := 0.0 ## hasta poder atacar de nuevo
var _sin_agarrar := 0.0
var _aturdido := 0.0
var _vx := 0.0
var _golpe := 0.0
var _muerte := ""
var _voz_t := 0.0
var _como := "cara" ## cómo reacciona al golpe, y cómo cayó (CAIDAS)
var _caida := "cae"
var manchas: Manchas ## las de donde está: el polvo que levanta al caer y el charco
var _gesto := "" ## al que le falta una pierna o las dos: cuando le pegan ("cara") o la pierde ("pierde"), lo muestra sin dejar de hacer lo que hacía
var _gesto_t := 0.0
static var _ultimas: Array[String] = [] ## las últimas caídas que se vieron, de cualquiera de ellos: no se repiten
var _de := 0.0
var _donde := 0.0
var _reloj := 0.0

## Las caídas animadas en 3D: en qué segundo da contra el piso, a cuánto le queda el pecho (para adelante es más), con qué se levanta y cuándo quedó acostado. De "rodillas" y de "vuela" no se levanta nadie.
const CAIDAS := {"cae": [0.4, -8.0, "para", 0.47], "sienta": [0.3, -8.0, "para", 1.16], "tropieza": [0.88, -8.0, "para", 0.95], "vuela": [0.4, -22.0, "para", 0.45], "costado": [0.42, -8.0, "parac", 0.5], "gira": [0.46, -10.0, "parab", 0.5], "boca": [0.7, 10.0, "parab", 0.72], "bruces": [0.62, 10.0, "parab", 0.66], "rodillas": [1.32, 6.0, "parab", 1.36],
	"hunde": [0.42, 8.0, "", 0.44], "estira": [1.0, 8.0, "", 1.02], "vuelca": [0.46, 7.0, "", 0.5]}
## Cuáles pueden salir según qué lo tiró.
const POR := {"empujon": ["cae", "sienta", "tropieza", "costado", "gira"], "atras": ["boca", "bruces"], "muere": ["boca", "rodillas", "sienta", "costado", "cae"], "muere_fuerte": ["vuela", "gira", "costado", "tropieza", "cae"], "muere_atras": ["boca", "bruces", "rodillas"], "sincabeza": ["cae", "costado", "rodillas"], "sincabeza_atras": ["boca", "rodillas"],
	"1empujon": ["cae", "sienta", "costado", "gira"], "1atras": ["boca", "bruces"], "1muere": ["boca", "sienta", "costado", "cae"], "1muere_fuerte": ["vuela", "gira", "costado", "cae"], "1muere_atras": ["boca", "bruces"], "1sincabeza": ["cae", "costado", "boca"], "1sincabeza_atras": ["boca"],
	"0muere": ["hunde", "estira", "vuelca"]} # con 1 o 0 adelante, según las piernas que le quedan
const REPITE := ["quieto", "camina", "tiene", "tieneE", "mordido", "come", "tirado"]
const SALTA := Vector2(0.32, 0.7) ## el de una sola pierna: en qué parte de cada segundo está en el aire, que es cuando avanza
const TIRONES := [Vector2(0.14, 0.44), Vector2(0.72, 1.02)] ## y el que se arrastra, de cada 1,2 segundos: cuándo tira del cuerpo

func nacer(nombre: String, que: String, parte: String, donde: float, mira: int, limites: Vector2, vista: float) -> void:
	name = nombre
	tipo = que
	ficha = TIPOS[que]
	zona = parte
	casa = donde
	_cara0 = mira
	entre = limites
	ve = vista
	volver(true)

## A su lugar. entero: también se cura.
func volver(entero: bool) -> void:
	if entero:
		vida = ficha.vida
		piernas = 2
		vio = false
	modo = ficha.come if ficha.has("come") and not vio else "quieto"
	x = casa
	cara = _cara0
	t = randf() * 2.0
	_vx = 0.0
	_espera = 0.6
	_sin_agarrar = 0.0
	_deshecho(0.0)
	_escucha = 0.0
	_se_ira = false
	_gesto = ""
	deja_el_grupo()

func vivo() -> bool:
	return modo not in ["nada", "muere"]

func en_el_piso() -> bool:
	return vivo() and piernas > 0 and modo != "caido" and not (rodea and hondo > 12.0)

func mal_parado() -> bool:
	return modo in ["empujado", "mordido", "parando"]

func por_pegar() -> bool:
	return modo == "ataca" and t > 0.1 and not _pego

## Todavía no se levantó.
func en_el_suelo() -> bool:
	return modo in ["come", "tirado", "levanta"]

## Lo hace pararse ya.
func levantarse() -> void:
	if modo in ["come", "tirado"]:
		_a("levanta")
		desperto.emit()

func alerta(jx: float) -> bool:
	return vivo() and vio and modo != "caido" and absf(x - jx) < 130.0

func medio() -> float:
	return 6.0

func caja() -> Rect2:
	if piernas == 0 or modo == "caido":
		return Rect2(x - 20.0, Datos.PISO - 12.0, 40, 12)
	if en_el_suelo():
		return Rect2(x - 20.0, Datos.PISO - 36.0, 40, 36)
	var alto: float = ficha.get("alto", 44.0) if piernas == 2 else 40.0
	return Rect2(x - 10.0, Datos.PISO - alto, 20, alto)

func ojos() -> Vector2:
	if not vivo() or not despierta or en_el_suelo() or modo in ["caido", "parando"]:
		return Vector2.INF
	var c := _cabeza()
	if c != Vector2.ZERO:
		return Vector2(x + cara * (c.x + 2.0), Datos.PISO - c.y)
	return Vector2(x + cara * (4.0 if piernas > 0 else 16.0), Datos.PISO - (39.0 if piernas == 2 else 35.0 if piernas == 1 else 9.0))

# ---------- lo que le hacen ----------

func herir(danio: int, donde: Vector2, hacia: int, voltea := false, tiro := false) -> void:
	if not vivo():
		return
	_golpe = 0.22
	if en_el_suelo():
		sangra.emit(donde.x, donde.y, 8, 0.6)
		vida -= danio
		if vida <= 0:
			var mira := cara
			var de_rodillas := modo == "come"
			_muere("repta_cae", hacia)
			if en_3d(): # ya estaba abajo
				cara = mira
				_caida = "boca" if de_rodillas else "cae"
				t = 0.6 if de_rodillas else float(CAIDAS.cae[3])
		else:
			levantarse()
		return
	if modo == "caido" or modo == "parando" and t < 0.8:
		sangra.emit(donde.x, donde.y, 10, 0.6)
		vida -= danio
		if vida <= 0:
			_muere("cae", -cara)
			t = _dura("cae") # ya estaba en el piso
			if en_3d(): # se sacude con el golpe, y ahí queda
				t = CAIDAS[_caida][3]
				manchas.charco_de(donde_pisar(), 9, 13.0)
		elif modo == "parando":
			tumba(-cara, 0.0)
		return
	_se_da_cuenta()
	var h := Datos.PISO - donde.y
	var baja := 4.0 if piernas == 1 else 0.0
	sangra.emit(donde.x, donde.y, 8, 0.6)
	if ficha.has("duro"):
		vida -= danio * (2 if tiro and h > (CABEZA + 6.0 if _cabeza() == Vector2.ZERO else maxf(CABEZA_3D + 2.0, _cabeza().y - 4.0)) else 1)
		x += hacia * 2.0
		if vida <= 0:
			_muere("cae", hacia)
		elif modo != "ataca" and randf() < 0.3:
			_como = _reaccion(hacia)
			_a("golpeado")
		return
	if tiro:
		golpe_de = ""
	var cab := _cabeza()
	if tiro and piernas > 0 and h > (CABEZA - baja if cab == Vector2.ZERO else maxf(CABEZA_3D, cab.y - 4.0)):
		sangra.emit(donde.x, donde.y, 26, 1.1)
		_muere("sincabeza", hacia)
		return
	if tiro and piernas > 0 and h < PIERNAS - baja:
		piernas -= 1
		vida = maxi(1, vida - 1)
		sangra.emit(donde.x, donde.y, 12, 0.8)
		perdio_pierna.emit(donde, hacia)
		_a("camina")
		_hace_gesto("pierde")
		_espera = 0.8
		return
	vida -= danio
	x += hacia * (10.0 if tiro or voltea else 5.0) * (0.3 if grupo and modo == "ataca" and not tiro else 1.0)
	if vida <= 0:
		_vx = hacia * (150.0 if tiro or voltea else 0.0)
		_muere("repta_cae" if piernas == 0 else "vuela" if tiro or voltea else "cae", hacia)
	elif grupo and piernas == 2 and not tiro and _aguanta_la_pinia():
		pass
	elif piernas == 2 and modo not in ["tiene", "mordido"]:
		_como = _reaccion(hacia)
		_a("golpeado")
	elif piernas < 2:
		_hace_gesto("cara")

## En grupo, un golpe lo frena; al siguiente ya no le importa y se tira encima. De ahí solo lo saca un empujón.
func _aguanta_la_pinia() -> bool:
	if modo == "ataca" and not _pego:
		return true
	if modo not in ["camina", "quieto", "golpeado"]:
		return false
	_pinias += 1
	if _pinias < ajustes.rodeo_aguanta:
		return false
	_pinias = 0
	rodea = false
	_a("ataca")
	_pego = false
	_espera = ajustes.p_pausa
	_grune()
	return true

func _muere(como: String, hacia: int) -> void:
	_muerte = como
	var de_atras := en_3d() and cara == hacia and modo not in ["caido", "parando"]
	if modo not in ["caido", "parando"]: # una piña le afloja las piernas; la patada y la barreta lo tiran
		var por := "muere"
		if como == "sincabeza":
			por = "sincabeza_atras" if de_atras else "sincabeza"
		elif de_atras and piernas > 0:
			por = "muere_atras"
		elif piernas > 0 and (como == "vuela" or grupo and grupo.j.partida.barreta):
			por = "muere_fuerte"
		_caida = _elige_caida(_faltan() + por, tipo) if en_3d() else "cae"
	if como != "sincabeza":
		sonido.toca_en("muere", x, 1.0, ficha.tono)
	cara = hacia if de_atras else -hacia
	_a("muere")
	murio.emit()

func empujar(hacia: int, cuanto: float) -> void:
	if en_el_suelo():
		return
	_se_da_cuenta()
	if modo in ["caido", "parando"]:
		tumba(hacia, hacia * cuanto)
		return
	if grupo and modo == "ataca" and not _pego and cuanto > ajustes.empujon * 0.8 and float(ficha.cede) > 0.7: # se le venía encima: justo ahí pierde el pie
		tumba(hacia, hacia * cuanto * 3.0)
		grupo.volteados += 1
		return
	var agarraba := modo in ["tiene", "tieneE"]
	_a("empujado")
	_pinias = 0
	cara = -hacia
	_vx = hacia * cuanto * float(ficha.cede) / FRENA
	_aturdido = 1.2 if agarraba else 0.7 # si se lo sacó de encima, tarda más en volver
	_espera = _aturdido + 0.4
	_sin_agarrar = _aturdido + (2.2 if agarraba else 1.0)

## Cómo cae esta vez: al azar entre las que pueden ser, sin repetir ninguna de las dos últimas que se vieron.
static func _elige_caida(por: String, que: String) -> String:
	var son: Array = POR[por].filter(func(c: String) -> bool: return Datos.cuadros.anims.has("%s_n_%s%s" % [que, por[0] if por[0] in "01" else "", c])) # el encargado, tan pesado, cae de menos maneras
	var hay := son.filter(func(c: String) -> bool: return c not in _ultimas)
	if hay.is_empty(): # la que hace más que no sale
		hay = [_ultimas.filter(func(c: String) -> bool: return c in son)[0]]
	var va: String = hay.pick_random()
	_ultimas.append(va)
	if _ultimas.size() > 2:
		_ultimas.pop_front()
	return va

## Cae, y tarda en levantarse. v: lo que lo lleva el envión.
func tumba(hacia: int, v: float) -> void:
	deja_el_grupo()
	_pinias = 0
	var de_atras := en_3d() and cara == hacia
	_caida = _elige_caida(_faltan() + ("atras" if de_atras else "empujon"), tipo) if en_3d() else "cae"
	if not de_atras:
		cara = -hacia
	_vx = v
	_aturdido = randf_range(ajustes.rodeo_caido.x, ajustes.rodeo_caido.y) / maxf(0.6, ficha.cede)
	_a("caido")

## Se lastimó al caer. Eso solo no lo mata.
func lastima(cuanto: int) -> void:
	vida = maxi(1, vida - cuanto)
	_golpe = 0.15

## Está en el piso, o empezando a levantarse: se lo puede pisar.
func pisable() -> bool:
	return modo == "caido" and t > (CAIDAS[_caida][3] if en_3d() else 0.35) or modo == "parando" and t < 0.6

## A qué velocidad lo lleva el empujón.
func va_a() -> float:
	return _vx

func deja_el_grupo() -> void:
	tuyo = false
	rodea = false

func descansa() -> bool:
	return _espera > 0.0

func ya_ataco() -> bool:
	return modo == "ataca" and _pego

## Le tocó: gruñe antes de tirarse.
func avisa() -> void:
	_ultima_voz = minf(_ultima_voz, _reloj - 0.8)
	_grune()

func tiene(donde: float, hacia: int) -> void:
	_de = x
	_donde = donde
	cara = hacia
	_a("tiene")
	_ultima_voz = -9.0
	_grune()

## El perro lo agarró de la pierna o del brazo: mientras lo tenga no camina ni agarra a nadie.
func lo_muerde(de: String, hacia: int) -> void:
	_se_da_cuenta()
	mordido = de
	cara = hacia
	_a("mordido")

func suelta() -> void:
	if modo == "tiene":
		_sin_agarrar = 2.2
		_a("camina")

# ---------- lo que hace ----------

## Lo que dura una animación de las de siempre, o la que le toca de las de 3D.
func _dura(n: String) -> float:
	var a: Array
	if en_3d():
		a = Datos.cuadros.anims["%s_n_%s" % [tipo, _faltan() + (_caida if n != "para" else String(CAIDAS[_caida][2]))]]
	else:
		a = Datos.cuadros.anims["%s_%s" % [tipo, n]]
	return float(a[0]) / a[1]

func _a(m: String) -> void:
	modo = m
	t = 0.0

func _grune() -> void:
	_voz_t = randf_range(ajustes.p_grune_cada.x, ajustes.p_grune_cada.y)
	if _reloj - _ultima_voz < 1.4 and _ultima_voz > 0.0:
		return
	_ultima_voz = _reloj
	sonido.toca_en(ficha.voz, x, clampf(1.0 - absf(x - sonido.centro) / 230.0, 0.12, 1.0), ficha.tono)

## La ve desde donde esté y sale a buscarla.
func despertar() -> void:
	vio = false
	_se_da_cuenta()
	_a("camina")

func _se_da_cuenta() -> void:
	if not despierta:
		despierta = true
		_espera = 0.5
		desperto.emit()
	if not vio:
		vio = true
		_grune()

func paso(dt: float, jx: float, j_alto: float, activo: bool) -> void:
	if rival and not presa:
		if rival.en_pie():
			jx = rival.x
			j_alto = 0.0
		else:
			rival = null
	_golpe = maxf(0.0, _golpe - dt)
	hondo = move_toward(hondo, lejos if modo == "quieto" and not vio or llama != INF else fondo if grupo and puesto > 0 and not tuyo else 0.0, dt * 55.0) if not rodea else hondo # si venía de más atrás, se acerca al camino
	_reloj = Time.get_ticks_msec() / 1000.0
	visible = modo != "nada"
	if not visible:
		return
	if activo or not vivo():
		t += dt
		_gesto_t += dt
		_espera -= dt
		_sin_agarrar = maxf(0.0, _sin_agarrar - dt)
		if llama != INF and modo not in ["muere", "tiene", "tieneE", "levanta", "empujado", "mordido", "caido", "parando"]:
			_va_a_lo_que_oye(dt)
		elif _escucha > 0.0 and modo in ["camina", "quieto"]:
			_presta_atencion(dt)
		else:
			_actua(dt, jx, j_alto)
		if modo != "tiene":
			x = clampf(x, entre.x, entre.y)
	if visible:
		_dibuja()

func _actua(dt: float, jx: float, j_alto: float) -> void:
	var dx := jx - x
	var lejos := absf(dx)
	match modo:
		"muere":
			x += _vx * dt
			_vx *= exp(-3.5 * dt)
			if _muerte == "sincabeza" and t < 0.35 and randf() < 0.4:
				sangra.emit(x, Datos.PISO - 38.0, 1, 0.7)
			if en_3d():
				_da_en_el_piso(dt)
			var falta: float = t - _dura(_muerte) - (1.4 if en_3d() else 0.5) # el cuerpo queda un rato
			if falta > 0.0:
				if _deshace == 0.0:
					sonido.toca_en("deshace", x)
				_deshecho(minf(1.0, falta / SE_DESHACE))
			if falta > SE_DESHACE:
				modo = "nada"
				visible = false
		"come", "tirado":
			if lejos < se_levanta:
				levantarse()
		"levanta":
			var b: Array = Datos.cuadros.anims["%s_levanta" % tipo]
			if t >= b[0] / b[1]:
				_a("camina")
				_espera = 0.4
				_se_da_cuenta()
		"mordido": # lo tiene el perro (perro.gd)
			pass
		"tieneE": # a Espe o a uno que pelea: el resto lo llevan espe.gd y peleador.gd
			pass
		"tiene":
			x = lerpf(_de, _donde, minf(1.0, t / 0.16))
		"empujado":
			x += _vx * dt
			_vx *= exp(-dt / FRENA)
			if (x <= entre.x or x >= entre.y) and absf(_vx) > 60.0: # da contra la pared
				_vx = 0.0
				_aturdido += 0.4
				sonido.toca_en("golpe", x, 0.7)
				sacude.emit(0.1)
			empuja.emit(x, 12.0)
			if t > _aturdido:
				_a("camina")
		"caido":
			if en_3d():
				_da_en_el_piso(dt)
			x += _vx * dt
			_vx *= exp(-6.0 * dt)
			if t > maxf(_aturdido, _dura("cae") if en_3d() else 0.0):
				if _caida == "gira": # quedó mirando para el otro lado
					_caida = "boca"
					cara = -cara
				_a("parando")
				_grune()
		"parando":
			if t >= _dura("para"):
				_a("camina")
				_espera = 0.5
				_sin_agarrar = 0.4
		"golpeado":
			if t > (ajustes.rodeo_golpeado if grupo and en_3d() else GOLPEADO):
				_a("camina")
		"ataca":
			var pega: float = ajustes.rodeo_pega if grupo else ajustes.p_pega
			if grupo and not _pego and lejos > 15.0 and piernas == 2: # se le tira encima
				x += cara * ajustes.rodeo_se_tira * dt
			if not _pego and t >= pega:
				_pego = true
				if lejos < ajustes.p_alcance + 6.0 + float(ficha.get("alcanza", 0.0)) and dx * cara > -8.0 and j_alto < 14.0:
					if rival and not presa:
						if piernas == 2 and _sin_agarrar <= 0.0:
							rival.lo_agarra(self)
						else:
							rival.le_pega(1)
					elif grupo and grupo.golpea(self):
						pass
					elif piernas == 2 and _sin_agarrar <= 0.0 and ficha.agarre != "":
						if grupo:
							grupo.lo_sorprende()
						agarra_a_josefa.emit(grupo.agarre_de(self) if grupo else ficha.agarre)
					else:
						pega_a_josefa.emit(2 if ficha.has("duro") else 1, x)
			if modo == "ataca" and t > pega + 0.2:
				_a("camina")
		_: _busca(dt, dx, lejos)

func _busca(dt: float, dx: float, lejos: float) -> void:
	if lejos > (maxf(ve * oye, Rodeo.ENTRAN if grupo and vio else 0.0) if despierta else ajustes.nelida_ve):
		if despierta and absf(casa - x) > 4.0: # la perdió: vuelve despacio a su lugar
			_camina(dt, signi(int(signf(casa - x))), 0.5)
		elif modo != "quieto":
			_a("quieto")
			if despierta:
				cara = _cara0
		return
	if dx != 0.0:
		cara = 1 if dx > 0.0 else -1
	if not vio or not despierta:
		_se_da_cuenta()
	_voz_t -= dt
	if _voz_t <= 0.0:
		_grune()
	if grupo and piernas == 2 and not rival and _en_grupo(dt, dx, lejos):
		return
	if lejos > ajustes.p_alcance + float(ficha.get("alcanza", 0.0)):
		_camina(dt, cara, 1.0)
	elif _espera <= 0.0:
		_a("ataca")
		_pego = false
		_espera = ajustes.p_pausa
	elif modo != "quieto":
		_a("quieto")

## Lo que hace mientras espera el turno. Devuelve si ya se movió; si no, sigue como cuando está solo.
func _en_grupo(dt: float, dx: float, lejos: float) -> bool:
	if rodea: # da la vuelta por atrás, sin acercarse
		var va := dx + lado * 46.0 # cuánto le falta hasta el otro lado
		_camina(dt, 1 if va > 0.0 else -1, maxf(1.6, ajustes.rodeo_vel / float(ficha.anda)))
		hondo = move_toward(hondo, Rodeo.DE_COSTADO, dt * 45.0)
		return true
	if grupo.le_toca(self):
		if tuyo and lejos > ajustes.p_alcance + float(ficha.get("alcanza", 0.0)):
			_camina(dt, cara, maxf(1.5, ajustes.rodeo_vel / float(ficha.anda)))
			return true
		return false
	var falta := lejos - grupo.espera_a(self)
	if falta > 4.0:
		_camina(dt, cara, 1.0)
	elif falta < -7.0: # retrocede sin darle la espalda
		var mira := cara
		_camina(dt, -cara, 0.6)
		cara = mira
	elif modo != "quieto" and falta < 1.0:
		_a("quieto")
	elif modo == "camina":
		_camina(dt, cara, 0.5)
	return true

## Oye algo a la derecha: se queda quieto un momento, mirando para ahí. se_va: después deja todo y se va.
func escucha(cuanto: float, se_va: bool) -> void:
	_escucha = cuanto
	_se_ira = se_va
	tuyo = false
	rodea = false
	if se_va:
		grupo = null

## Ya dejó todo: se está yendo para donde suena.
func se_va() -> bool:
	return _se_ira

func _presta_atencion(dt: float) -> void:
	_escucha -= dt
	cara = 1
	if modo != "quieto":
		_a("quieto")
	if _escucha <= 0.0 and _se_ira:
		llama = 9000.0

func _va_a_lo_que_oye(dt: float) -> void:
	if en_el_suelo():
		levantarse()
		return
	if absf(llama - x) < 3.0: # llegó, y no puede pasar
		if modo != "quieto":
			_a("quieto")
		return
	_camina(dt, 1 if llama > x else -1, 1.6)

func _camina(dt: float, hacia: int, cuanto: float) -> void:
	if modo != "camina":
		_a("camina")
	cara = hacia
	var v: float = ficha.anda * cuanto
	match piernas:
		2: v *= 1.3 if sin(t * 5.0) > -0.2 else 0.2 # a los tirones
		1: v *= 0.6
		0: v *= 0.45
	if piernas < 2 and en_3d(): # va lo mismo de rápido, pero avanza cuando salta o cuando tira del cuerpo
		if _en_gesto():
			v *= 0.15
		elif piernas == 1:
			v *= 1.0 / (SALTA.y - SALTA.x) if fmod(t, 1.0) >= SALTA.x and fmod(t, 1.0) < SALTA.y else 0.0
		else:
			var u := fmod(t, 1.2)
			v *= 1.6 if TIRONES.any(func(q: Vector2) -> bool: return u >= q.x and u < q.y) else 0.4
	v *= prisa
	if presa and piernas == 2 and llama == INF: # a Espe se le tiran encima
		v = ajustes.e_embiste if absf(presa.x - x) < ajustes.e_salto else v * ajustes.e_ganas
	x += hacia * v * dt

# ---------- qué cuadro va ----------

## Con los cuerpos animados en 3D (herramientas/pelea3d_anda.py).
func en_3d() -> bool:
	return _hojas.has(HOJA_3D[tipo])

## Le suma a un dibujo la hoja con los cuerpos en 3D de ese tipo.
static func viste_3d(s: SpriteMundo, que: String) -> void:
	var h: String = HOJA_3D[que]
	s.sumar_hoja(h, load("res://arte/%s.png" % h), load("res://arte/%s-n.png" % h))

## El cuadro de uno que no es un Poseido, como los que se cruzan de lejos o en el camino. modo: "camina", "quieto", "vuela" o "sincabeza". vuelta: en cuánto da los dos pasos.
static func cuadro_suelto(que: String, m: String, seg: float, cual := 0, vuelta := 1.0) -> String:
	var n: String = "sc_" + String(POR.sincabeza[cual % 3]) if m == "sincabeza" else m
	var a: Array = Datos.cuadros.anims["%s_n_%s" % [que, n]]
	var i := int(seg * a[1] / (vuelta if m == "camina" else 1.0))
	return "%s_n_%s_%d" % [que, n, i % int(a[0]) if m in ["camina", "quieto"] else mini(int(a[0]) - 1, i)]

## Cómo empieza el nombre de sus animaciones, según las piernas que le quedan.
func _faltan() -> String:
	return "" if piernas == 2 else str(piernas)

func _hace_gesto(cual: String) -> void:
	if cual == "cara" and _gesto == "pierde" and _en_gesto(): # todavía está haciendo pie
		return
	_gesto = cual
	_gesto_t = 0.0

func _en_gesto() -> bool:
	if _gesto == "" or modo not in ["camina", "quieto"] or not en_3d():
		return false
	var a: Array = Datos.cuadros.anims["%s_n_%s%s" % [tipo, _faltan(), _gesto]]
	return _gesto_t < float(a[0]) / a[1]

## Cómo reacciona: depende de con qué le pegaron, y de qué lado.
func _reaccion(hacia: int) -> String:
	return "nuca" if cara == hacia else {"pgancho": "cruza", "ppatada": "panza"}.get(golpe_de, "cara")

## Dónde tiene la cabeza en este cuadro: cuánto adelante del medio y a qué altura del piso. ZERO si no va con los de 3D o está en el piso.
func _cabeza() -> Vector2:
	if not en_3d():
		return Vector2.ZERO
	var k := _clave_3d()
	var l: Array = Datos.pelea3d.cabezas.get(k.get_slice("_", 0) + "_n_" + k.get_slice("_", 2), [])
	if l.is_empty() or k == "":
		return Vector2.ZERO
	var c: Array = l[int(k.get_slice("_", 3))]
	return Vector2(c[0], c[1])

## El cuadro que va de los animados en 3D, o "" si para eso siguen los de siempre.
func _clave_3d() -> String:
	var gesto := piernas < 2 and _en_gesto()
	var n: String = _gesto if gesto else {"quieto": "quieto", "camina": "camina", "ataca": "ataca", "golpeado": _como, "empujado": "empujado", "caido": _caida, "parando": CAIDAS[_caida][2], "muere": _caida, "tiene": forcejeo, "tieneE": "muerde", "mordido": mordido, "come": "come", "tirado": "tirado", "levanta": "levanta"}.get(modo, "")
	if n == "":
		return ""
	n = ("sc_" if modo == "muere" and _muerte == "sincabeza" else "") + _faltan() + n
	if not Datos.cuadros.anims.has("%s_n_%s" % [tipo, n]):
		return ""
	var a: Array = Datos.cuadros.anims["%s_n_%s" % [tipo, n]]
	var u := _gesto_t if gesto else t * 0.74 / (ajustes.rodeo_pega if grupo else ajustes.p_pega) if modo == "ataca" else t * 0.42 / GOLPEADO if modo == "golpeado" and not grupo else t
	var i := int(u * a[1])
	return "%s_n_%s_%d" % [tipo, n, i % int(a[0]) if modo in REPITE and not gesto else mini(int(a[0]) - 1, i)]

## El cuerpo da contra el piso: suena, tiembla apenas y levanta polvo.
func _da_en_el_piso(dt: float) -> void:
	var cuando: float = CAIDAS[_caida][0]
	if t < cuando or t - dt >= cuando:
		return
	sonido.toca_en("golpe", x, 0.75, 0.75 / float(ficha.cede) if float(ficha.cede) > 0.7 else 0.6)
	sacude.emit(0.07 if float(ficha.cede) > 0.7 else 0.14)
	for i in 7:
		manchas.suelta(Vector3(x + randf_range(-16, 16), Datos.PISO - 1.0, randf_range(-6, 6)), Vector3(randf_range(-22, 22), randf_range(-26, -8), 0), 1.2, Color(0.42, 0.42, 0.4), randf_range(0.25, 0.5), 0.35)
	if modo == "muere":
		manchas.charco_de(donde_pisar(), 9, 13.0)

## Dónde le queda el pecho cuando está tirado.
func donde_pisar() -> float:
	return x + cara * CAIDAS[_caida][1] if en_3d() else x

var _deshace := 0.0

func _deshecho(k: float) -> void:
	_deshace = k
	if material_override:
		(material_override as ShaderMaterial).set_shader_parameter("uDeshace", k)

func _dibuja() -> void:
	if en_3d():
		(material_override as ShaderMaterial).set_shader_parameter("uDestello", ajustes.rodeo_destello if _golpe > 0.17 else 0.0)
	var k3 := _clave_3d() if en_3d() else ""
	if k3 != "":
		var c3 := medida(k3)
		poner(k3, x - c3[2] / 2.0, Datos.PISO + 2.0 - c3[3], cara < 0, _golpe * 0.5)
		return
	var n := modo
	var fijo := modo in ["ataca", "golpeado", "empujado", "muere", "levanta", "caido", "parando"]
	if modo == "muere":
		n = _muerte
	elif modo == "tiene":
		n = forcejeo
	elif modo == "mordido":
		n = mordido
	elif modo == "caido":
		n = "cae"
	elif modo == "parando":
		n = "para"
	elif modo == "tieneE":
		n = "muerde"
	elif piernas == 1:
		n = "cojo_ataca" if modo == "ataca" else "cojo_camina"
	elif piernas == 0:
		n = "repta_ataca" if modo == "ataca" else "repta"
	var a: Array = Datos.cuadros.anims["%s_%s" % [tipo, n]]
	var i := int(t * a[1])
	i = mini(int(a[0]) - 1, i) if fijo else i % int(a[0])
	if modo == "ataca" and grupo and piernas == 2: # levanta los brazos y se queda un momento así: ahí se lo puede empujar
		i = mini(1, int(t * a[1])) if t < ajustes.rodeo_pega - 0.08 else mini(int(a[0]) - 1, 2 + int((t - ajustes.rodeo_pega + 0.08) * a[1]))
	if modo == "quieto" and piernas < 2:
		i = 0
	var k := "%s_%s_%d" % [tipo, n, i]
	var c := medida(k)
	poner(k, x - c[2] / 2.0, Datos.PISO + 2.0 - c[3], cara < 0, _golpe)
