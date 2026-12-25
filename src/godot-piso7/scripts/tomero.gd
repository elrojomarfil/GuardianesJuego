class_name Tomero
extends Josefa
## El Tomero, en los Caps. 1 y 2. Se mueve y pelea igual que Josefa (josefa.gd); lo propio es la escopeta del abuelo, el volante de
## las compuertas, el bidón a la espalda y los dibujos.

signal gira(i: int, cuanto: float) ## el volante de la compuerta i, en radianes desde que empezó esta media vuelta
signal media_vuelta(i: int)
signal sin_cartuchos
signal cargo ## terminó de volcar el bidón en la avioneta

const SUYAS := {"salta": [6, 10.0], "tierra": [4, 12.0], "repta": [8, 9.0], "volante_toma": [4, 12.0], "volante": [8, 16.0], "volante_suelta": [6, 9.0], "carry": [12, 11.0], "carryq": [4, 3.0],
	"lleva": [12, 12.0], "llevaq": [6, 5.0], "fal_guardia": [4, 6.0], "fal_repta": [8, 9.0], "parrastra": [8, 10.0], "palza": [8, 9.0], "carga": [6, 6.0], "acaricia": [8, 9.0],
	"jadea": [10, 9.0], "pagitado": [10, 11.0], "pcansado": [16, 24.0], "sujeto": [8, 11.0], "pisa": [24, 24.0]}
const EN_EL_VOLANTE := ["vtoma", "volante", "vsuelta"]

var lleva := "" ## lo que lleva entre dos en el Cap. 5: "lona" o "camilla". Con eso solo se camina, y para adelante
var compuerta := -1 ## en cuál está
var quema := 0.0 ## cuánto falta para que deje de humear por el ácido
var cansa := false ## cada golpe y cada empujón le gastan aire de verdad (la prueba de pelea de la calle, rodeo.gd)
var _flojo := false ## este golpe le salió cansado
var _sin_parar := 0.0 ## cuánto falta para que empiece a recuperar el aire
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
	return ajustes.camina * ajustes.lleva_vel if lleva != "" else ajustes.camina * ajustes.bidon_vel if partida.bidon else super(aire)

func paso(dt: float, e: Dictionary) -> void:
	quema = maxf(0.0, quema - dt)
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
	if estado in ["jadea", "pisa"]:
		t += dt
		inmune = maxf(0.0, inmune - dt)
		_libre = maxf(0.0, _libre - dt)
		if estado == "jadea":
			aliento = minf(1.0, aliento + ajustes.cansa_jadea * dt)
			if aliento >= ajustes.cansa_repuesto:
				_pasa("guardia")
		else:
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
		e = e.merged({"palanca": Vector2(clampf((e.palanca as Vector2).x, 0.0, 0.7), 0), "salto": false, "corre": false, "empuja": false, "accion": false, "accion_toco": false}, true)
		mirando = 1
	super(dt, e)

# ---------- el cansancio (prueba de pelea, ajustes.gd "Rodeo") ----------

func cuesta(que: String) -> float:
	return ajustes.get("cansa_" + que) if cansa else super(que)

func golpe_de(i: int) -> Dictionary:
	return ajustes.golpe_cansado if _flojo else super(i)

func _respira(dt: float) -> void:
	if not cansa:
		super(dt)
		return
	if estado in ["ataque", "empuja", "atras", "agarrada", "zafa"]:
		_sin_parar = ajustes.cansa_pausa
	else:
		_sin_parar -= dt
		if _sin_parar <= 0.0:
			aliento = minf(1.0, aliento + ajustes.cansa_vuelve * (0.4 if estado == "corre" else 1.0) * dt)
	_jadea -= dt
	if agitada() and _jadea <= 0.0:
		_jadea = 2.0
		sonido.toca_en("respira", centro(), 4.0)

## Quiso seguir y no le da más el aire: se dobla, y por un momento no puede hacer nada.
func _sin_aire() -> bool:
	if not cansa or aliento > ajustes.cansa_nada:
		return false
	apunta = false
	_combo = -1
	_jadea = 1.6
	_pasa("jadea")
	sonido.toca_en("respira", centro(), 5.0, 0.9)
	return true

func _pega(i: int) -> void:
	_flojo = false
	if _sin_aire():
		return
	_flojo = cansa and agitada()
	super(0 if _flojo else i)
	if _flojo: # el dibujo ya es lento
		_lerdo = 1.0
		_por_pegar = golpe_de(0).pega

func _empuja_o_atras(e: Dictionary, dir: int) -> void:
	if e.get("empuja", false) and _descansa <= 0.0 and estado not in ["empuja", "atras"] and _sin_aire():
		return
	super(e, dir)

## Le pisa la cabeza a uno que está en el piso. Tarda, y mientras tanto no se cubre.
func pisar(z: Poseido) -> void:
	if _sin_aire():
		return
	_pisado = z
	_acerto = false
	mirando = 1 if z.x > centro() else -1
	_va = Vector2(px, z.x - mirando * 15.0 - 22.0)
	_cansa(cuesta("pisa"))
	_pasa("pisa")

func _pisando() -> void:
	px = clampf(lerpf(_va.x, _va.y, smoothstep(0.0, 0.35, t)), minf(limites.x, px), maxf(limites.y, px))
	if not _acerto and t >= 0.52:
		_acerto = true
		if _pisado.pisable() and absf(_pisado.x - centro()) < 34.0:
			_pisado.herir(ajustes.cansa_pisa_saca, Vector2(_pisado.x, Datos.PISO - 6.0), mirando)
			sonido.toca_en("impacto", _pisado.x, 1.0, 0.8)
		sonido.toca_en("golpe", centro() + mirando * 14.0, 0.7)
	if t >= 0.95:
		_sin_parar = ajustes.cansa_pausa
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

# ---------- qué cuadro va ----------

func _con_escopeta() -> bool:
	return con_pistola() and not con_fal()

func _de_el() -> String:
	return "tomero" + ("cuero" if partida.campera else "") + ("" if partida.mochila else "sin") + "_"

func _suelta(nombre: String, repite := true) -> String:
	var a: Array = SUYAS.get(nombre, ANIM.get(nombre, [1, 1.0]))
	var i := int(t * a[1])
	return "%s%s_%d" % [_de_el(), nombre, i % int(a[0]) if repite else mini(int(a[0]) - 1, i)]

## Con la barreta de la ferretería, si la tiene.
func _con_barreta(k: String) -> String:
	return "bar_" + k if partida.barreta and Datos.cuadros.fal.has("tomero_bar_" + k) else k

func _con_ropa(nombre: String, repite := true) -> String:
	var a: Array = SUYAS[nombre]
	var i := int(t * a[1])
	return _de_el() + _con_barreta("%s_%d" % [nombre, i % int(a[0]) if repite else mini(int(a[0]) - 1, i)])

func _clave_apunta() -> String:
	var con := "fal_" if con_fal() else ""
	match _pose:
		"agachada": return con + "agapunta%d" % _indice(ANGULOS_AGACHADA)
		"tierra": return con + "tierrapunta%d" % _indice(ANGULOS_TIERRA)
	return con + "apunta%d" % _indice(ANGULOS)

func clave() -> String:
	var yo := _de_el()
	match estado:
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
		"corre": return _suelta("corre")
		"jadea", "pisa": return _suelta(estado, estado == "jadea")
		"guardia": return _con_ropa("pagitado") if cansa and agitada() and not con_pistola() else _suelta("fal_guardia") if con_fal() else yo + "escopeta_5" if con_pistola() else yo + _con_barreta("pguardia_%d" % _cuadro("pguardia", t)) # la 5 es firme, sin fogonazo
		"ataque": return _con_ropa("pcansado", false) if _flojo else yo + _con_barreta("%s_%d" % [ajustes.combo[_combo].pose, _cuadro(ajustes.combo[_combo].pose, t / _lerdo, false)])
		"tierra": return _suelta("tierra" if _con_escopeta() else "tierrasin", false)
		"levanta": return "%s%s_%d" % [yo, "tierra" if _con_escopeta() else "tierrasin", maxi(0, 3 - _cuadro("tierrasin", t, false))]
		"pecho": return yo + ("fal_tierrapunta0_0" if con_fal() else "tierrapunta0_0" if con_pistola() else "pecho_0")
		"repta": return _suelta("fal_repta" if con_fal() else "repta" if con_pistola() else "reptasin")
		"agachado": return yo + "agachado_0"
		"salta": return "%ssalta_%d" % [yo, 1 if t < 0.08 else 2 if vy < -60.0 else 3 if vy < 60.0 else 4]
		"apunta": return yo + _clave_apunta() + "_0"
		"dispara": return yo + _clave_apunta() + ("_1" if t < 0.08 else "_0")
		"camina": return _suelta("lleva" if lleva != "" else "carry" if partida.bidon else "camina")
		"carga": # lo levanta y después lo tiene volcado
			var i := int(t * 6.0)
			return "%scarga_%d" % [yo, i if i < 2 else 2 + (i - 2) % 4]
		"acaricia": return _suelta("acaricia")
		"vtoma": return _suelta("volante_toma", false)
		"volante": return _suelta("volante", false) if _girando else yo + "volante_0"
		"vsuelta": return _suelta("volante_suelta", false)
	if cansa and agitada() and not con_pistola():
		return _con_ropa("pagitado")
	return _suelta("llevaq" if lleva != "" else "carryq" if partida.bidon else "quieto")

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
