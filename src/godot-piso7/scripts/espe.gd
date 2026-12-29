class_name Espe
extends SpriteMundo
## Espe, la nena del 5 A: sigue a Josefa de cerca, se agacha con ella y, si hay algo cerca, corre a esconderse. Los poseídos también
## van por ella: si la agarran forcejea, la muerden y al rato se suelta. Hay que defenderla: sin corazones, se vuelve a empezar.

const ESCONDITES := {"0piso": [300.0], "1piso": [230.0, 460.0], "5piso": [230.0, 460.0, 804.0], "5A": [1090.0, 1280.0], "6piso": [238.0, 570.0], "6A": [1260.0]}

var j: Juego
var prefijo := "espe_" ## cómo empiezan sus dibujos (Clara, en clara.gd, usa los suyos)
var nombre := "ESPE"
var ritmo := 1.0 ## qué tan rápido anda
var x := 0.0 ## el medio del cuerpo, en x del piso
var alto := 0.0 ## a cuánto está del piso: la levanta el tentáculo
var modo := "quieto"
var t := 0.0
var cara := 1
var vida := 3
var minimo := 0 ## con cuántos corazones queda, como poco
var golpe := 0.0
var quien: Enemigo ## el que la tiene agarrada
var en_el_aire := false ## la tiene el tentáculo: la mueve la planta baja
var pose := "" ## un dibujo suelto, en las escenas: va al lado de Josefa, a junto
var junto := 14.0
var refugio := INF ## se queda escondida ahí
var queda := "" ## en qué parte la dejó Josefa
var guia: Josefa ## a quién sigue, si no es al que se maneja (Cap. 7)
var _donde := "" ## en qué piso y parte está
var _miedo := 0.0
var _escondite := INF
var _de_verdad := false ## está escondida atrás de algo, y no solo agachada
var _dura := 0.0 ## cuánto más se queda dura del susto
var _susto := 0.0
var _libre := 0.0
var _mordida := 0.0
var _tiempo := 0.0
var _vy := 0.0
var _anda := false
var _trota := false ## viene corriendo a alcanzarla: no afloja hasta estar cerca
var _paso := 0.0

func esta() -> bool:
	return j.partida.espe

func _lider() -> Josefa:
	return guia if guia else j.josefa

func _lugar() -> String:
	return ("%dpiso" % j.planta.numero) if j.zona == "piso" else j.zona

func _a(m: String) -> void:
	if modo != m:
		modo = m
		t = 0.0

## Aparece al lado de Josefa: al entrar a una parte nueva o al volver a empezar.
func venir(entera := false) -> void:
	_donde = _lugar()
	if quien:
		_se_suelta()
	x = _lider().centro() - _lider().mirando * j.ajustes.e_detras if refugio == INF else refugio # si la mandó a esconderse, ya está ahí
	cara = _lider().mirando
	alto = 0.0
	_vy = 0.0
	en_el_aire = false
	pose = ""
	metido = 0.0 # si viene de subir a la iglesia: el centro se lo pone en cada cuadro
	baja = 0.0
	_miedo = 0.0
	_escondite = INF
	_susto = 0.0
	_libre = 0.0
	_anda = false
	_trota = false
	_a("quieto")
	if entera:
		vida = j.ajustes.e_vida

## Si la pueden ver y agarrar: escondida atrás de algo solo la encuentra el que pasa al lado.
func expuesta(q: Enemigo) -> bool:
	return esta() and not j.planta.escapan() and not en_el_aire and alto <= 0.0 and vida > 0 and _libre <= 0.0 and _donde == _lugar() and quien == null and not (modo == "esconde" and _de_verdad and absf(q.x - x) > 26.0)

## Un poseído la agarró.
func agarrada(q: Enemigo) -> void:
	quien = q
	_tiempo = 0.0
	_mordida = j.ajustes.e_mordida * 0.4
	_escondite = INF
	_susto = 1.5
	q.modo = "tieneE"
	q.t = 0.0
	q.cara = 1 if x > q.x else -1
	cara = -q.cara
	_a("forcejea")
	j.sacudir(0.25)
	j.hud.avisar("¡AGARRARON A %s!" % nombre)

func herir(danio: int) -> void:
	if vida <= 0 or _libre > 0.0:
		return
	vida = maxi(mini(minimo, vida), vida - danio)
	golpe = 0.5
	j.sacudir(0.3)
	j.sonido.toca_en("herida", x, 1.0, 1.35)
	if quien == null and not en_el_aire:
		_libre = j.ajustes.e_respiro * 0.6
		_escondite = INF
		_miedo = j.ajustes.e_calma
	if vida <= 0:
		j.perdio_a_espe()

func _se_suelta() -> void:
	var q := quien
	quien = null
	_libre = j.ajustes.e_respiro
	_escondite = INF
	_miedo = j.ajustes.e_calma
	_susto = 1.0
	if q and q.vivo() and q.modo == "tieneE":
		q.empujar(-q.cara, 22.0)

## La soltó el tentáculo: cae y corre a esconderse.
func cae() -> void:
	en_el_aire = false
	_vy = 0.0
	_libre = 2.0
	_escondite = INF
	_miedo = j.ajustes.e_calma

func paso(dt: float) -> void:
	visible = esta() and (_donde == _lugar() or not en_el_aire)
	if not visible:
		return
	if queda != "" and _lugar() != queda:
		visible = false
		return
	if pose != "" and _lider().estado in ["camina", "corre"] and not j.hud.hablando(): # la escena se cortó y Josefa ya se va: la sigue
		pose = ""
		_anda = true
	if pose != "":
		t += dt
		_susto = 0.0
		x = _lider().centro() + junto
		_dibuja()
		return
	if _donde != _lugar():
		venir()
	t += dt
	_susto = maxf(0.0, _susto - dt)
	_libre = maxf(0.0, _libre - dt)
	golpe = maxf(0.0, golpe - dt)
	if not (j.hud.hablando() and quien):
		_actua(dt)
	_dibuja()

func _actua(dt: float) -> void:
	var c := j.ajustes
	if vida <= 0:
		_a("esconde")
		return
	if en_el_aire:
		return
	if alto > 0.0:
		_vy += 520.0 * dt
		alto = maxf(0.0, alto - _vy * dt)
		_a("forcejea")
		if alto <= 0.0:
			j.sacudir(0.15)
			j.sonido.toca_en("golpe", x, 0.7)
		return
	if quien:
		if not quien.vivo() or quien.modo != "tieneE":
			_se_suelta()
			return
		_tiempo += dt
		quien.x += (x - quien.cara * 13.0 - quien.x) * minf(1.0, dt * 10.0)
		_mordida += dt
		if _mordida >= c.e_mordida:
			_mordida = 0.0
			j.sonido.toca_en("muerde", x)
			herir(1)
		if vida > 0 and _tiempo >= c.e_suelta:
			_se_suelta()
		_a("forcejea")
		return
	var lim := j.planta.limites() + Vector2(18, 26)
	var jx := _lider().centro()
	if refugio != INF:
		if absf(refugio - x) < 2.0:
			_de_verdad = true
			cara = 1 if jx > x else -1
			_a("esconde")
		else:
			_va(dt, signf(refugio - x), minf(absf(refugio - x), c.e_corre * ritmo * dt), true)
		return
	var malo := _peligro()
	if malo != INF:
		if _miedo <= 0.0:
			_susto = 1.2
			_dura = 0.0 if _libre > 0.0 else c.e_paraliza
		_miedo = c.e_calma
		if _dura > 0.0: # del susto se queda dura un momento
			_dura -= dt
			cara = 1 if malo > x else -1
			_a("asustada")
			return
		if _escondite == INF:
			_elige_escondite(malo, lim)
	elif _miedo > 0.0:
		_miedo -= dt
		if _miedo <= 0.0:
			_escondite = INF
	if _escondite != INF:
		var falta := _escondite - x
		if absf(falta) < 2.0:
			x = _escondite
			cara = 1 if jx > x else -1
			_a("esconde")
			return
		_va(dt, signf(falta), minf(absf(falta), c.e_corre * ritmo * dt), true)
		return
	var meta := clampf(jx - _lider().mirando * c.e_detras, lim.x, lim.y)
	var d := meta - x
	if not _anda and absf(d) > c.e_cerca:
		_anda = true
	if _anda and absf(d) < 2.0:
		_anda = false
	if _anda:
		_trota = absf(d) > (c.e_cerca if _trota else c.e_lejos) # sin este margen cambia de paso en cada cuadro y se desliza con los pies quietos
		var corre := _trota or _lider().estado == "corre"
		_va(dt, signf(d), minf(absf(d), (c.e_corre if corre else c.e_camina) * ritmo * dt), corre)
		return
	cara = 1 if jx > x else -1
	if _lider().estado == "agachado" or _lider().tirada():
		_a("agacha")
	else:
		_a("asustada" if _miedo > 0.0 else "quieto")

func _va(dt: float, hacia: float, cuanto: float, corre: bool) -> void:
	cara = int(hacia)
	x += hacia * cuanto
	_a("corre" if corre else "camina")
	_paso -= dt
	if _paso <= 0.0:
		_paso = 0.2 if corre else 0.32
		j.planta.pisa(x, corre, 0.5)

## Dónde está lo que le da miedo, o INF.
func _peligro() -> float:
	if j.planta.escapan():
		return INF
	var jx := _lider().centro()
	var mejor := INF
	var cerca := INF
	for q in j.rivales():
		if q.hondo < -20.0: # pasa por la calle, en otro plano, y va a lo suyo
			continue
		if not q.vivo() or not q.alerta(jx) and absf(q.x - x) > 60.0:
			continue
		var d := minf(absf(q.x - x), absf(q.x - jx) + 20.0)
		if d < j.ajustes.e_peligro * (1.3 if q is Ramirez else 1.0) and d < cerca:
			cerca = d
			mejor = q.x
	var otro := j.planta.miedo_de_espe()
	if otro != INF and absf(otro - x) < 330.0:
		return otro
	return mejor

func _elige_escondite(malo: float, lim: Vector2) -> void:
	_de_verdad = false
	var mejor := INF
	for h: float in ESCONDITES.get(_donde, []):
		var lejos := absf(h - malo) > maxf(50.0, absf(x - malo) - 15.0) and (_donde == "0piso" or signf(h - malo) == signf(x - malo))
		if h > lim.x and h < lim.y and lejos and absf(h - x) < 420.0 and absf(h - x) < absf(mejor - x):
			mejor = h
			_de_verdad = true
	if mejor == INF:
		mejor = clampf(x + (1.0 if x >= malo else -1.0) * j.ajustes.e_huye, lim.x, lim.y) if _libre > 0.0 else x
	_escondite = mejor

func _dibuja() -> void:
	if en_el_aire: # enroscada en el tentáculo: la dibuja la planta baja
		visible = false
		return
	var que := pose if pose != "" else prefijo + modo
	var a: Array = Datos.cuadros.anims[que]
	var i := int(t * a[1])
	i = mini(int(a[0]) - 1, i) if modo == "agacha" else i % int(a[0])
	var k := "%s_%d" % [que, i]
	var c := medida(k)
	poner(k, x - c[2] / 2.0, Datos.PISO + 2.0 - c[3] - alto, cara < 0, golpe)
	j.hud.susto = Vector2(x - j.cam_x, esquina.y - 6.0) if _susto > 0.0 else Vector2.INF
