class_name Tomero
extends Josefa
## El Tomero, en los Caps. 1 y 2. Se mueve y pelea igual que Josefa (josefa.gd); lo propio es la escopeta del abuelo, el volante de
## las compuertas, el bidón a la espalda y los dibujos.

signal gira(i: int, cuanto: float) ## el volante de la compuerta i, en radianes desde que empezó esta media vuelta
signal media_vuelta(i: int)
signal sin_cartuchos
signal cargo ## terminó de volcar el bidón en la avioneta

const SUYAS := {"salta": [6, 10.0], "tierra": [4, 12.0], "repta": [8, 9.0], "volante_toma": [4, 12.0], "volante": [8, 16.0], "volante_suelta": [6, 9.0], "carry": [12, 11.0], "carryq": [4, 3.0],
	"lleva": [12, 12.0], "llevaq": [6, 5.0], "fal_guardia": [4, 6.0], "rec_guardia": [4, 6.0], "rec_repta": [8, 9.0], "rec_corta": [8, 12.0], "fal_repta": [8, 9.0], "parrastra": [8, 10.0], "palza": [8, 9.0], "carga": [6, 6.0], "acaricia": [8, 9.0], "clava": [8, 13.0], "aguanta": [8, 10.0], "cena": [12, 5.0], "trae": [12, 9.0], "traeq": [6, 5.0],
	"sujeto": [8, 11.0], "pisa": [24, 24.0]}
const EN_EL_VOLANTE := ["vtoma", "volante", "vsuelta"]

var lleva := "" ## lo que lleva entre dos en el Cap. 5, "lona" o "camilla": con eso solo se camina, y para adelante. O en brazos, en Tunuyán: "cosa_lena"
var compuerta := -1 ## en cuál está
var quema := 0.0 ## cuánto falta para que deje de humear por el ácido
var fresco := false ## no se cansa: en la pelea contra varios (rodeo.gd) lo difícil son ellos
var de_a_uno := false ## el fusil, sin ráfaga: el compañero del Cap. 7, que tiene balas de sobra
var _apretado := 0.0 ## cuánto hace que tiene apretado el gatillo del fusil
var _van := 0 ## los tiros que lleva esta ráfaga
var _otro := 0.0 ## cuánto falta para el próximo
var _de_atras := false ## el último golpe le vino por la espalda
var _pisado: Poseido
var _desde := 0.0
var _hasta := 0.0
var _girando := false
var _otra := 0 ## toques que quedaron en espera

func quien() -> String:
	return "TOMERO"

func alumbra_al_andar() -> bool:
	return false

func aguanta() -> float:
	return 1.0 - ajustes.campera if partida.campera else 1.0

## Lo que lleva lo lleva solo, contra el pecho.
func en_brazos() -> bool:
	return lleva.begins_with("cosa_")

func con_pistola() -> bool:
	return (partida.escopeta and partida.con_escopeta or con_fal()) and not partida.bidon and lleva == ""

## Tiene el fusil en la mano.
func con_fal() -> bool:
	return partida.fal and partida.con_fal and lleva == ""

func con_revolver() -> bool:
	return false

func balas() -> int:
	return partida.balas_fal if con_fal() else partida.cartuchos

func _paso_de(aire: bool) -> float:
	return ajustes.camina * (ajustes.brazos_vel if en_brazos() else ajustes.lleva_vel) if lleva != "" else ajustes.camina * ajustes.bidon_vel if partida.bidon else super(aire)

func paso(dt: float, e: Dictionary) -> void:
	quema = maxf(0.0, quema - dt)
	if not apunta:
		_apretado = 0.0
		_van = 0
	var al_volante := estado in EN_EL_VOLANTE
	hondo = move_toward(hondo, ajustes.carga_z if estado == "carga" else ajustes.volante_z if al_volante and estado != "vsuelta" else 0.0, ajustes.volante_va * dt)
	if estado == "carga":
		t += dt
		if t >= ajustes.carga:
			_pasa("quieto")
			cargo.emit()
		_dibuja()
		return
	if estado == "acaricia":
		t += dt
		inmune = maxf(0.0, inmune - dt)
		_libre = maxf(0.0, _libre - dt)
		if t > 2.8 or t > 0.4 and (absf((e.palanca as Vector2).x) > 0.4 or e.accion_toco or e.salto): # si hay apuro, lo deja
			_pasa("quieto")
		_dibuja()
		return
	if estado == "pisa":
		t += dt
		inmune = maxf(0.0, inmune - dt)
		_libre = maxf(0.0, _libre - dt)
		_pisando()
		_dibuja()
		return
	if al_volante:
		t += dt
		inmune = maxf(0.0, inmune - dt)
		_libre = maxf(0.0, _libre - dt)
		_en_el_volante(e)
		_dibuja()
		return
	if partida.bidon: # doblado por el peso: ni corre, ni salta, ni se tira al piso
		var p: Vector2 = e.palanca
		e = e.merged({"palanca": Vector2(clampf(p.x, -0.7, 0.7), minf(p.y, 0.4)), "salto": false, "corre": false}, true)
	if lleva != "":
		e = e.merged({"palanca": Vector2(clampf((e.palanca as Vector2).x, -0.7 if en_brazos() else 0.0, 0.7), 0), "salto": false, "corre": false, "empuja": false, "accion": false, "accion_toco": false}, true)
		if not en_brazos():
			mirando = 1
	super(dt, e)

# ---------- la pelea contra varios (rodeo.gd) ----------

func _cansa(cuanto: float) -> void:
	if not fresco:
		super(cuanto)

## En la pelea contra varios, sin arma de fuego en la mano, va con los dibujos animados en 3D.
func en_3d() -> bool:
	return fresco and partida.mochila and _hojas.has("pelea3d")

func _golpes() -> Array[Dictionary]:
	return ajustes.combo_barreta if partida.barreta and en_3d() else super()

func herir(danio: int, desde: float) -> void:
	_de_atras = (desde - centro()) * mirando < 0.0
	super(danio, desde)

## El cuadro que va de los animados en 3D, o "" si para eso siguen los de siempre.
func _clave_3d() -> String:
	var de: String = {"guardia": "pguardia", "golpeado": "pgolpeado_a" if _de_atras else "pgolpeado", "atras": "atras", "empuja": "pempuja", "pisa": "pisa", "ataque": _golpes()[_combo].pose if _combo >= 0 else ""}.get(estado, "")
	if de == "" or con_pistola() and estado not in ["empuja", "pisa", "ataque"] or alto > 0.0:
		return ""
	var k := _de_el() + "g_" + ("bar_" if partida.barreta else "") + de
	var a: Array = Datos.cuadros.anims[k]
	var i := int((t / _lerdo if estado == "ataque" else t) * a[1])
	return "%s_%d" % [k, i % int(a[0]) if estado == "guardia" else mini(int(a[0]) - 1, i)]

## Le pisa la cabeza a uno que está en el piso. Tarda, y mientras tanto no se cubre.
func pisar(z: Poseido) -> void:
	_pisado = z
	_acerto = false
	mirando = 1 if z.x > centro() else -1
	_va = Vector2(px, z.donde_pisar() - mirando * 15.0 - 22.0)
	_pasa("pisa")

func _pisando() -> void:
	px = clampf(lerpf(_va.x, _va.y, smoothstep(0.0, 0.35, t)), minf(limites.x, px), maxf(limites.y, px))
	if not _acerto and t >= 0.52:
		_acerto = true
		if _pisado.pisable() and absf(_pisado.x - centro()) < 34.0:
			_pisado.herir(ajustes.rodeo_pisa_saca, Vector2(_pisado.x, Datos.PISO - 6.0), mirando)
			sonido.toca_en("impacto", _pisado.x, 1.0, 0.8)
		sonido.toca_en("golpe", centro() + mirando * 14.0, 0.7)
	if t >= 0.95:
		_pasa("guardia")

## Otro lo muerde mientras lo tienen agarrado.
func lo_muerden(danio: int) -> void:
	if not viva():
		return
	sonido.toca_en("muerde", centro())
	mordida.emit()
	_pierde(danio)

# ---------- el volante de las compuertas ----------

## Se arrima al volante de la compuerta i, que está en x.
func tomar_volante(i: int, x: float) -> void:
	compuerta = i
	_desde = px
	_hasta = x - 25.0
	_girando = false
	_otra = 0
	mirando = 1
	apunta = false
	_combo = -1
	_pasa("vtoma")
	sonido.toca_en("pisa", centro())

## Se arrima a la avioneta y vuelca el bidón en el tanque.
func cargar() -> void:
	mirando = 1
	apunta = false
	_combo = -1
	_pasa("carga")

## Se agacha y acaricia al perro.
func acaricia() -> void:
	apunta = false
	_combo = -1
	_pasa("acaricia")

func soltar_volante() -> void:
	_pasa("vsuelta")

func _empieza_a_girar() -> void:
	_girando = true
	t = 0.0
	sonido.toca_en("manivela", centro())

func _en_el_volante(e: Dictionary) -> void:
	match estado:
		"vtoma":
			px = lerpf(_desde, _hasta, minf(1.0, t / 0.33))
			if t >= 0.33:
				_pasa("volante")
				_empieza_a_girar()
		"volante":
			if e.accion_toco and _girando:
				_otra = mini(2, _otra + 1)
			if _girando:
				gira.emit(compuerta, ajustes.volante_paso * minf(1.0, t / (ajustes.volante_vuelta * 0.625)))
				if t >= ajustes.volante_vuelta:
					_girando = false
					t = 0.0
					media_vuelta.emit(compuerta)
					if estado == "volante" and _otra > 0:
						_otra -= 1
						_empieza_a_girar()
			elif e.accion_toco:
				_empieza_a_girar()
			elif absf((e.palanca as Vector2).x) > 0.4 or e.salto:
				_pasa("quieto")
		"vsuelta":
			if t >= 0.67:
				_pasa("quieto")

# ---------- la escopeta ----------

func _gasta_bala() -> void:
	if con_fal():
		partida.balas_fal -= 1
		if _van > 1:
			sonido.corta("fal")
		sonido.toca_en("fal", centro())
		return
	partida.cartuchos -= 1
	sonido.toca_en("escopeta", centro())
	get_tree().create_timer(0.3).timeout.connect(sonido.toca_en.bind("amartilla", centro()))

## Sin cartuchos guarda la escopeta y sigue a los puños; sin balas en el fusil, vuelve a la escopeta.
func _sin_balas() -> void:
	sin_cartuchos.emit()
	if con_fal():
		partida.con_fal = false
		partida.con_escopeta = partida.escopeta and partida.cartuchos > 0
		return
	partida.con_escopeta = false

func _tira() -> void:
	super()
	espera = ajustes.fal_espera if con_fal() else ajustes.escopeta_espera

func en_rafaga() -> bool:
	return _van > 0

## El fusil: un toque es un tiro, al soltar. Si se deja apretado, tira solo a la cadencia del FAL hasta que se suelta o se queda sin balas.
func _gatillo(dt: float, e: Dictionary) -> void:
	if not con_fal() or de_a_uno:
		super(dt, e)
		return
	if not e.accion:
		if _van == 0:
			super(dt, e)
		else:
			_termina_rafaga()
		return
	_apretado += dt
	if _apretado < ajustes.fal_sostiene:
		return
	_otro = 0.0 if _van == 0 else _otro - dt
	while _otro <= 0.0 and balas() > 0: # lo que sobra pasa al que sigue: la cadencia no depende de los cuadros por segundo
		_otro += 60.0 / ajustes.fal_cadencia
		_van += 1
		_gasta_bala()
		disparo.emit(boca(), angulo)
	if balas() <= 0:
		sonido.toca_en("vacia", centro())
		_termina_rafaga()

## Baja el arma sin tirar otra vez.
func _termina_rafaga() -> void:
	apunta = false
	_pasa("dispara")
	t = 0.1 # ya sin fogonazo
	espera = ajustes.fal_espera

## El fogonazo dura la mitad de lo que hay entre tiro y tiro: así se ve cada uno.
func _con_fogonazo() -> bool:
	return _van > 0 and _otro > 30.0 / ajustes.fal_cadencia

# ---------- qué cuadro va ----------

func _con_escopeta() -> bool:
	return con_pistola() and not con_fal()

func _de_el() -> String:
	return "tomero" + ("cuero" if partida.campera else "") + ("" if partida.mochila else "sin") + "_"

func _suelta(nombre: String, repite := true) -> String:
	var de := nombre if SUYAS.has(nombre) else nombre.trim_prefix("esc_").trim_prefix("rec_").trim_prefix("fal_") # con el arma en la mano, los cuadros son los mismos
	var a: Array = SUYAS.get(de, ANIM.get(de, [1, 1.0]))
	var i := int(t * a[1])
	return "%s%s_%d" % [_de_el(), nombre, i % int(a[0]) if repite else mini(int(a[0]) - 1, i)]

## Con la barreta de la ferretería, si la tiene.
func _con_barreta(k: String) -> String:
	return "bar_" + k if partida.barreta and Datos.cuadros.fal.has("tomero_bar_" + k) else k

## Qué arma larga se le dibuja: el fusil, la recortada o la escopeta entera, que va sin nada adelante.
func _con_que() -> String:
	return "fal_" if con_fal() else "rec_" if partida.recortada else ""

## Lo mismo, con el arma en las manos mientras anda (hoja armas). Sin arma, o antes de que se baje la hoja, va sin nada.
func _anda(k: String) -> String:
	return ("esc_" if _con_escopeta() and not partida.recortada else _con_que()) + k if con_pistola() and _hojas.has("armas") else k

func _clave_apunta() -> String:
	var con := _con_que()
	match _pose:
		"agachada": return con + "agapunta%d" % _indice(ANGULOS_AGACHADA)
		"tierra": return con + "tierrapunta%d" % _indice(ANGULOS_TIERRA)
	return con + "apunta%d" % _indice(ANGULOS)

func clave() -> String:
	var yo := _de_el()
	if en_3d():
		var k3 := _clave_3d()
		if k3 != "":
			return k3
	match estado:
		"hace": # una pose suelta, en las escenas: va sin prefijo, "fal_apunta2"
			var a: Array = SUYAS.get(_obra, ANIM.get(_obra, [1, 1.0]))
			return "%s%s_%d" % [yo, _obra, int(t * a[1]) % int(a[0])]
		"cae": return _suelta("pabajo0", false) if _en_el_piso else _suelta("cae", false)
		"golpeado": return _suelta(_anda("pgolpeado"), false)
		"atras": return _suelta(_anda("atras"), false)
		"empuja": return _suelta("pempuja", false)
		"agarrada":
			if agarre.ficha.cae != "" and t < 0.3:
				return _suelta(agarre.ficha.cae, false)
			return _suelta(agarre.dibujo("ella"))
		"zafa": return _suelta(agarre.ficha.suelta, false)
		"selevanta": return _suelta("plevanta", false)
		"corre": return _suelta(_anda("corre"))
		"pisa": return _suelta("pisa", false)
		"guardia": return _suelta(_con_que() + "guardia") if con_pistola() and _con_que() != "" else yo + "escopeta_5" if con_pistola() else yo + _con_barreta("pguardia_%d" % _cuadro("pguardia", t)) # la 5 es firme, sin fogonazo
		"ataque": return yo + _con_barreta("%s_%d" % [ajustes.combo[_combo].pose, _cuadro(ajustes.combo[_combo].pose, t / _lerdo, false)])
		"tierra": return _suelta("tierra" if _con_escopeta() else "tierrasin", false)
		"levanta": return "%s%s_%d" % [yo, "tierra" if _con_escopeta() else "tierrasin", maxi(0, 3 - _cuadro("tierrasin", t, false))]
		"pecho": return yo + (_con_que() + "tierrapunta0_0" if con_pistola() else "pecho_0")
		"repta": return _suelta(_con_que() + "repta" if con_pistola() else "reptasin")
		"agachado": return yo + _anda("agachado_0")
		"salta": return "%s%s_%d" % [yo, _anda("salta"), 1 if t < 0.08 else 2 if vy < -60.0 else 3 if vy < 60.0 else 4]
		"apunta": return yo + _clave_apunta() + ("_1" if _con_fogonazo() else "_0")
		"dispara": return yo + _clave_apunta() + ("_1" if t < 0.08 else "_0")
		"camina": return _suelta("trae" if en_brazos() else "lleva" if lleva != "" else "carry" if partida.bidon else _anda("camina"))
		"carga": # lo levanta y después lo tiene volcado
			var i := int(t * 6.0)
			return "%scarga_%d" % [yo, i if i < 2 else 2 + (i - 2) % 4]
		"acaricia": return _suelta("acaricia")
		"vtoma": return _suelta("volante_toma", false)
		"volante": return _suelta("volante", false) if _girando else yo + "volante_0"
		"vsuelta": return _suelta("volante_suelta", false)
	return _suelta("traeq" if en_brazos() else "llevaq" if lleva != "" else "carryq" if partida.bidon else _anda("quieto"))

func boca() -> Vector2:
	var k := _clave_apunta()
	var e := _esquina_de(_de_el() + k + "_0")
	var m: Array = Datos.cuadros.boca["tomero_" + k]
	var w: float = medida(_de_el() + k + "_0")[2]
	return e + Vector2(w - m[0] if mirando < 0 else m[0], m[1])

func reiniciar(x: float) -> void:
	super(x)
	hondo = 0.0
	quema = 0.0
	compuerta = -1
