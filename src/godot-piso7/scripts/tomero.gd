class_name Tomero
extends Josefa
## El Tomero, en los Caps. 1 y 2. Se mueve y pelea igual que Josefa (josefa.gd); lo propio es la escopeta del abuelo, el volante de
## las compuertas, el bidón a la espalda y los dibujos.

signal gira(i: int, cuanto: float) ## el volante de la compuerta i, en radianes desde que empezó esta media vuelta
signal media_vuelta(i: int)
signal sin_cartuchos
signal cargo ## terminó de volcar el bidón en la avioneta

const SUYAS := {"escopeta": [6, 5.0], "salta": [6, 10.0], "tierra": [4, 12.0], "repta": [8, 9.0], "volante_toma": [4, 12.0], "volante": [8, 16.0], "volante_suelta": [6, 9.0], "carry": [12, 11.0], "carryq": [4, 3.0],
	"parrastra": [8, 10.0], "palza": [8, 9.0], "carga": [6, 6.0]}
const EN_EL_VOLANTE := ["vtoma", "volante", "vsuelta"]

var compuerta := -1 ## en cuál está
var quema := 0.0 ## cuánto falta para que deje de humear por el ácido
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
	return partida.escopeta and partida.con_escopeta and not partida.bidon

func con_revolver() -> bool:
	return false

func balas() -> int:
	return partida.cartuchos

func _paso_de(aire: bool) -> float:
	return ajustes.camina * ajustes.bidon_vel if partida.bidon else super(aire)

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
	super(dt, e)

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
	partida.cartuchos -= 1
	sonido.toca_en("escopeta", centro())
	get_tree().create_timer(0.3).timeout.connect(sonido.toca_en.bind("amartilla", centro()))

## Sin cartuchos guarda la escopeta y sigue a los puños.
func _sin_balas() -> void:
	partida.con_escopeta = false
	sin_cartuchos.emit()

func _tira() -> void:
	super()
	espera = ajustes.escopeta_espera

# ---------- qué cuadro va ----------

func _de_el() -> String:
	return "tomero" + ("cuero" if partida.campera else "") + ("" if partida.mochila else "sin") + "_"

func _suelta(nombre: String, repite := true) -> String:
	var a: Array = SUYAS.get(nombre, ANIM.get(nombre, [1, 1.0]))
	var i := int(t * a[1])
	return "%s%s_%d" % [_de_el(), nombre, i % int(a[0]) if repite else mini(int(a[0]) - 1, i)]

func _clave_apunta() -> String:
	match _pose:
		"agachada": return "agapunta%d" % _indice(ANGULOS_AGACHADA)
		"tierra": return "tierrapunta%d" % _indice(ANGULOS_TIERRA)
	return "apunta%d" % _indice(ANGULOS)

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
		"guardia": return _suelta("escopeta" if con_pistola() else "pguardia")
		"ataque": return "%s%s_%d" % [yo, ajustes.combo[_combo].pose, _cuadro(ajustes.combo[_combo].pose, t / _lerdo, false)]
		"tierra": return _suelta("tierra" if con_pistola() else "tierrasin", false)
		"levanta": return "%s%s_%d" % [yo, "tierra" if con_pistola() else "tierrasin", maxi(0, 3 - _cuadro("tierrasin", t, false))]
		"pecho": return yo + ("tierrapunta0_0" if con_pistola() else "pecho_0")
		"repta": return _suelta("repta" if con_pistola() else "reptasin")
		"agachado": return yo + "agachado_0"
		"salta": return "%ssalta_%d" % [yo, 1 if t < 0.08 else 2 if vy < -60.0 else 3 if vy < 60.0 else 4]
		"apunta": return yo + _clave_apunta() + "_0"
		"dispara": return yo + _clave_apunta() + ("_1" if t < 0.08 else "_0")
		"camina": return _suelta("carry" if partida.bidon else "camina")
		"carga": # lo levanta y después lo tiene volcado
			var i := int(t * 6.0)
			return "%scarga_%d" % [yo, i if i < 2 else 2 + (i - 2) % 4]
		"vtoma": return _suelta("volante_toma", false)
		"volante": return _suelta("volante", false) if _girando else yo + "volante_0"
		"vsuelta": return _suelta("volante_suelta", false)
	return _suelta("carryq" if partida.bidon else "escopeta" if con_pistola() else "quieto")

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
