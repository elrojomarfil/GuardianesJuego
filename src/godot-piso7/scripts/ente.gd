class_name Ente
extends Node3D
## El Ente del Cap. 1. El cuerpo sale de Blender (herramientas/ente.py); las patas y los brazos son tentáculos que se arman punto por
## punto. Camina despacio hacia el Tomero y ataca de cinco maneras: escupe ácido, tira el rayo por el piso (se salta) o alto (hay que
## agacharse), aplasta con un brazo, lo agarra del pie y lo arrastra a la boca, o lo levanta y lo estrella.
## Se le saca vida en el ojo (más mientras junta el rayo, y se lo corta), en el cuerpo, cortándole tentáculos y con la ola.

signal desperto
signal cayo ## murió y ya estalló

const PUNTOS := 14
const CUADRO := Vector2(26, 150) ## dónde está (x, piso) en el cuadro del cuerpo
const PATAS := [[44.0, 34.0, -5.0, 0.0], [72.0, 30.0, -6.0, 0.5], [100.0, 32.0, -5.0, 0.25], [58.0, 36.0, 9.0, 0.6], [88.0, 36.0, 10.0, 0.1], [116.0, 40.0, 8.0, 0.8]] ## x en el cuadro, alto, z, en qué parte del paso
const BRAZOS := [[56.0, 56.0, -7.0], [62.0, 60.0, 6.0], [112.0, 76.0, 9.0]]
const COLOR := Color(0.3, 1.0, 0.52)

## La punta de un tentáculo que lo tiene agarrado: para el resto del juego es un enemigo más que lo soltó o no.
class Zarpa extends Enemigo:
	var ente: Ente
	func empujar(_hacia: int, _cuanto: float) -> void:
		ente.se_zafo()
	func tiene(donde: float, _hacia: int) -> void:
		x = donde
	func suelta() -> void:
		ente.lo_suelta()

var j: Juego
var modo := "dormido" ## dormido, quieto, escupe, rayo, golpe, agarra, tiene, herido, muere, muerto
var t := 0.0
var x := 2040.0 ## el borde de adelante
var vida := 24.0
var mojado := false ## la ola le pega una sola vez en todo el juego
var bajo := false ## el rayo que viene: por el piso o alto
var patas: Array[Dictionary] = []
var brazos: Array[Dictionary] = []
var _dib := Dibujos.new()
var _zarpa := Zarpa.new()
var _cd := 1.2
var _golpe := 0.0
var _hizo := false ## el ataque de ahora ya llegó
var _anda := 0.0
var _paso_t := 0.0
var _mira_x := 0.0
var _rayo := [] ## de dónde a dónde, o vacío
var _acido: Array[Dictionary] = []
var _charcos: Array[Dictionary] = []
var _pedazos: Array[Dictionary] = []
var _charco_t := 0.0
var _pestania := 3.0
var _ojo_t := 0.0 ## el ojo lastimado
var _cerrado := 0.0 ## después de un tiro en el ojo lo tiene un rato cerrado: ahí pega en el párpado
var _brazo := -1 ## cuál usa ahora
var _alto_agarre := false
var _cuadro := "quieto_0"
var _sitio := [45.0, 56.0, 40.0, 98.0]
var _yaw := 3.0
var _pitch := 1.0
var _anterior := ""

func armar(juego: Juego) -> void:
	j = juego
	_dib.preparar("ente", load("res://arte/ente.png"), load("res://arte/ente-n.png"))
	add_child(_dib)
	_zarpa.ente = self
	_zarpa.visible = false
	add_child(_zarpa)
	reiniciar()

func material() -> ShaderMaterial:
	return _dib.material_override

## Entero y dormido, como la primera vez.
func reiniciar() -> void:
	vida = j.ajustes.ente_vida
	mojado = false
	x = j.ajustes.ente_x
	patas.clear()
	brazos.clear()
	for p: Array in PATAS:
		patas.append({"vida": j.ajustes.ente_pata, "viva": true, "pie": x + p[0] - CUADRO.x, "sube": 0.0, "de": 0.0, "a": 0.0, "k": 1.0, "golpe": 0.0, "corto": 0.0})
	for i in BRAZOS.size():
		brazos.append({"vida": j.ajustes.ente_brazo, "p": Vector2(x - 20.0, 130.0), "modo": "suelto", "t": 0.0, "fase": i * 2.1, "golpe": 0.0, "a": Vector2.ZERO, "abre": 0.0})
	_limpia()
	_pone("dormido")
	_cd = 1.2

## Ya lo mataron: no está.
func dejar_muerto() -> void:
	reiniciar()
	vida = 0.0
	_pone("muerto")

## El Tomero vuelve a empezar al lado: el Ente queda como estaba, lastimado y despierto.
func sigue_la_pelea() -> void:
	_limpia()
	x = j.ajustes.ente_x
	for i in patas.size():
		patas[i].pie = x + PATAS[i][0] - CUADRO.x
	_pone("quieto")
	_cd = 2.5

func _limpia() -> void:
	_rayo = []
	_acido.clear()
	_charcos.clear()
	_pedazos.clear()
	_brazo = -1
	for b in brazos:
		if b.modo != "cortado":
			b.modo = "suelto"
			b.t = 0.0

func vivo() -> bool:
	return modo not in ["muere", "muerto"]

func despierto() -> bool:
	return vivo() and modo != "dormido"

func _pone(m: String) -> void:
	modo = m
	t = 0.0
	_hizo = false

func _furia() -> float:
	return 0.55 + 0.45 * vida / j.ajustes.ente_vida

func ojo() -> Vector2:
	return Vector2(x - CUADRO.x + _sitio[0], Datos.PISO - CUADRO.y + _sitio[1])

func boca() -> Vector2:
	return Vector2(x - CUADRO.x + _sitio[2] - 4.0, Datos.PISO - CUADRO.y + _sitio[3])

func despertar() -> void:
	if modo != "dormido":
		return
	_pone("quieto")
	_cd = 2.2
	j.sonido.toca("ente-despierta")
	j.sacudir(1.2)
	desperto.emit()

# ---------- lo que le hacen ----------

func _verde(p: Vector2, n: int, sube := 1.0) -> void:
	for i in n:
		j.manchas.suelta(Vector3(p.x, p.y, randf_range(-6, 6)), Vector3(randf_range(-60, 60), -randf_range(30, 120) * sube, randf_range(-20, 20)), randf_range(1.0, 2.2), Color(0.35, 1.0, 0.51), randf_range(0.5, 1.3), 0.7, 0.8)

## Si la línea del tiro pasa por el ojo, por dónde. El ojo es más grande mientras junta el rayo.
func ojo_en_la_linea(desde: Vector2, dir: Vector2, alcance: float) -> Vector2:
	if not vivo():
		return Vector2.INF
	var o := ojo()
	var k := (o - desde).dot(dir)
	if k < 0.0 or k > alcance or (desde + dir * k).distance_to(o) > (19.0 if _juntando() else 15.0):
		return Vector2.INF
	return desde + dir * k

func _juntando() -> bool:
	return modo == "rayo" and t < j.ajustes.rayo_carga

## Un perdigón (o un golpe) en p. d: desde qué distancia. ojo_: ya se sabe que le da al ojo. ya: ese disparo ya le había dado.
func le_pega(p: Vector2, d: float, ojo_: bool, ya: bool, saca := 1.0) -> bool:
	if not vivo():
		return false
	var que := "ojo" if ojo_ or p.distance_to(ojo()) < 14.0 else ""
	var cual: Dictionary = {}
	if que == "ojo" and _cerrado > 0.0:
		que = "cuerpo"
	if que == "":
		for b in brazos:
			if b.modo != "cortado" and _toca(_curva_brazo(brazos.find(b)), p):
				que = "brazo"
				cual = b
				break
	if que == "":
		for i in patas.size():
			if patas[i].viva and _toca(_curva_pata(i), p):
				que = "pata"
				cual = patas[i]
				break
	if que == "" and (Vector2((p.x - x - 48.0) / 46.0, (p.y - (Datos.PISO - 72.0)) / 42.0)).length() < 1.0:
		que = "cuerpo"
	if que == "":
		return false
	if ya:
		return true
	despertar()
	var a := j.ajustes
	var antes := vida
	match que:
		"ojo":
			_ojo_t = 0.6
			_cerrado = a.ente_ojo_cierra
			if _juntando():
				vida -= a.ente_ojo_carga
				_pone("herido")
				_cd = a.ente_cd * 1.4
				_verde(p, 60)
				j.sonido.toca_en("revienta", p.x)
				j.sacudir(0.7)
				j.hud.avisar("¡LE REVENTASTE EL RAYO EN EL OJO!")
			else:
				vida -= a.ente_ojo * (1.0 if d < 50.0 else a.ente_ojo_lejos) * saca
				_verde(p, 34)
				j.sacudir(0.4)
			j.sonido.toca_en("ente-ruge", p.x)
		"cuerpo":
			vida -= a.ente_cuerpo * saca
			_verde(p, 8)
		_:
			cual.vida -= 1
			cual.golpe = 0.2
			_verde(p, 10)
			if cual.vida <= 0:
				_corta(cual, p, false)
	_golpe = 0.2
	j.sacudir(0.15)
	if modo == "quieto":
		_pone("herido")
	_se_cae_algo(antes)
	if vida <= 0.0:
		_muere()
	return true

func _toca(c: Array, p: Vector2) -> bool:
	for i in range(1, c.size()):
		if Vector2(c[i].x, c[i].y).distance_to(p) < c[i].w + 2.5:
			return true
	return false

## Cada tanto que pierde vida se le cae una pata.
func _se_cae_algo(antes: float) -> void:
	for corte: float in j.ajustes.ente_cortes:
		if antes > corte and vida <= corte:
			for i in patas.size():
				if patas[i].viva:
					_corta(patas[i], Vector2(patas[i].pie, Datos.PISO - 16.0), true)
					break

func _corta(q: Dictionary, p: Vector2, gratis: bool) -> void:
	if q.has("viva"):
		if not q.viva:
			return
		q.viva = false
	else:
		if q.modo == "cortado":
			return
		var lo_tenia: bool = q.modo in ["arrastra", "alza"]
		q.modo = "cortado"
		q.t = 0.0
		if lo_tenia:
			lo_suelta()
	if not gratis:
		vida -= j.ajustes.ente_corte
	for i in 3:
		_pedazos.append({"p": p + Vector2(randf_range(-6, 6), -4.0 * i), "v": Vector2(randf_range(-110, -20), randf_range(-190, -110)), "r": randi_range(4, 7), "vida": 3.0})
	_verde(p, 30)
	j.manchas.salpica(p.x, p.y, 14, 0.8, "poseido")
	j.sonido.toca_en("ente-ruge", x)
	j.sonido.toca_en("salpica", p.x)
	j.sacudir(0.45)

## La ola le pega de lleno: le arranca dos patas.
func lo_agarra_la_ola() -> void:
	if mojado or not vivo():
		return
	mojado = true
	despertar()
	var antes := vida
	vida -= j.ajustes.ola_saca
	var n := 0
	for i in patas.size():
		if patas[i].viva and n < 2:
			n += 1
			_corta(patas[i], Vector2(patas[i].pie, Datos.PISO - 16.0), true)
	_golpe = 0.4
	j.sacudir(0.8)
	if modo in ["tiene", "agarra"]:
		lo_suelta()
	_pone("herido")
	_cd = 2.0
	_se_cae_algo(antes)
	if vida <= 0.0:
		_muere()

func _muere() -> void:
	if modo == "tiene":
		lo_suelta()
	vida = 0.0
	_pone("muere")
	_rayo = []
	_acido.clear()
	j.sonido.musica("")
	j.sonido.toca("ente-muere")
	j.sacudir(0.8)

# ---------- agarrar ----------

## Se lo sacó de encima: si tenía cartuchos, de un escopetazo a quemarropa; si no, a los tirones.
func se_zafo() -> void:
	if _brazo < 0:
		return
	var b := brazos[_brazo]
	var p := b.p as Vector2
	var q := j.partida
	if q.escopeta and q.cartuchos > 0:
		q.cartuchos -= 1
		j.fogonazo = 1.0
		j.sonido.toca_en("escopeta", p.x)
		_corta(b, p, false)
		if vida <= 0.0:
			_muere()
			return
	else:
		b.golpe = 0.3
		b.modo = "suelto"
		b.t = 0.0
		_verde(p, 8)
	_brazo = -1
	_pone("herido")
	_cd = j.ajustes.ente_cd * _furia() + 0.6

func lo_suelta() -> void:
	if _brazo >= 0 and brazos[_brazo].modo != "cortado":
		brazos[_brazo].modo = "suelto"
		brazos[_brazo].t = 0.0
	_brazo = -1
	if modo in ["tiene", "agarra"]:
		_pone("quieto")
		_cd = j.ajustes.ente_cd

## Los brazos enteros que puede usar.
func _brazo_libre() -> int:
	for i in brazos.size():
		if brazos[i].modo == "suelto":
			return i
	return -1

# ---------- un cuadro ----------

func paso(dt: float, activo: bool) -> void:
	_golpe = maxf(0.0, _golpe - dt)
	_ojo_t = maxf(0.0, _ojo_t - dt)
	_cerrado = 0.0 if modo == "rayo" else maxf(0.0, _cerrado - dt)
	for q: Dictionary in patas + brazos:
		q.golpe = maxf(0.0, q.golpe - dt)
	_mueve_lo_suelto(dt, activo)
	_rayo = []
	if modo != "muerto":
		t += dt
		match modo:
			"dormido":
				if activo and j.josefa.centro() > x - j.ajustes.ente_despierta:
					despertar()
			"muere": _agoniza()
			_:
				if activo or modo == "tiene":
					_actua(dt)
				else:
					t -= dt
	_mueve_patas(dt)
	_mueve_brazos(dt)
	_que_cuadro()
	_dibuja()

func _actua(dt: float) -> void:
	var a := j.ajustes
	var q := j.josefa
	var px := q.centro()
	var lejos := x - px
	match modo:
		"herido":
			if t > 0.35:
				_pone("quieto")
		"quieto":
			_cd -= dt
			var meta := clampf(px + a.ente_dist, a.ente_x - a.ente_max, a.ente_x)
			var d := meta - x
			if _cd > 0.55 and absf(d) > 2.0:
				x += signf(d) * minf(absf(d), a.ente_vel * dt)
				_paso_t -= dt
				if _paso_t <= 0.0:
					_paso_t = 1.55
					j.sonido.toca_en("ente-pasos", x + 40.0)
			if _cd <= 0.0 and lejos < a.ente_alcance and q.viva():
				_ataca(lejos)
		"escupe":
			if not _hizo and t > 0.42:
				_hizo = true
				_escupe(px)
			if t > 0.95:
				_termina()
		"rayo": _tira_rayo(px)
		"golpe": _aplasta()
		"agarra": _se_tira(dt)
		"tiene": _lo_tiene(dt)

func _termina() -> void:
	_pone("quieto")
	_cd = j.ajustes.ente_cd * _furia()

## Elige: de cerca usa los brazos; de lejos, el ácido o el rayo. No repite dos veces seguidas lo mismo.
func _ataca(lejos: float) -> void:
	var l := ["escupe", "bajo", "alto"]
	if _brazo_libre() >= 0 and j.josefa.agarrable() or _brazo_libre() >= 0 and j.josefa.inmune > 0.0:
		if lejos < j.ajustes.ente_agarra:
			l.append_array(["pie", "pie", "cintura", "cintura"])
		if lejos < 95.0:
			l.append_array(["golpe", "golpe"])
	l = l.filter(func(q: String) -> bool: return q != _anterior)
	var que: String = l.pick_random()
	_anterior = que
	ataca_con(que)

func ataca_con(que: String) -> void:
	match que:
		"escupe": _pone("escupe")
		"bajo", "alto":
			_pone("rayo")
			bajo = que == "bajo"
			j.sonido.toca_en("ente-carga", x)
		_:
			_brazo = _brazo_libre()
			var b := brazos[_brazo]
			b.t = 0.0
			b.a = Vector2(j.josefa.centro(), Datos.PISO - 4.0)
			_alto_agarre = que == "cintura"
			b.modo = "amaga" if que == "golpe" else "alto" if _alto_agarre else "bajo"
			_pone("golpe" if que == "golpe" else "agarra")

func _escupe(px: float) -> void:
	j.sonido.toca_en("ente-escupe", x)
	var a := j.ajustes
	var n := 3 if vida < a.ente_vida * 0.5 else 2 if vida < a.ente_vida * 0.8 else 1
	var b := boca()
	for k in n:
		var tx := px + (k - (n - 1) / 2.0) * 26.0 + randf_range(-5, 5)
		var s := clampf(absf(tx - b.x) / 150.0, 0.6, 1.2)
		_acido.append({"p": b, "v": Vector2((tx - b.x) / s, (Datos.PISO - 18.0 - b.y) / s - 0.5 * a.acido_g * s)})

func _tira_rayo(px: float) -> void:
	var a := j.ajustes
	var o := ojo()
	if t < a.rayo_carga:
		if randf() < 0.8:
			var g := randf() * TAU
			var r := randf_range(22, 44)
			j.manchas.suelta(Vector3(o.x + cos(g) * r, o.y + sin(g) * r, -6), Vector3(-cos(g), -sin(g), 0) * r * 2.6, 1.0, Color(0.6, 1, 0.72), 0.36, 0.0, 1.0)
		_mira_x = minf(px, o.x - 40.0)
		return
	if t > a.rayo_carga + a.rayo_dura:
		if t > a.rayo_carga + a.rayo_dura + 0.35:
			_termina()
			_cd *= 1.1
		return
	if not _rayo_sono:
		_rayo_sono = true
		j.sonido.toca_en("ente-rayo", x)
	var k := (t - a.rayo_carga) / a.rayo_dura
	var fin: Vector2
	if bajo:
		fin = Vector2(x - 6.0 - a.rayo_barre * k, Datos.PISO - 2.0)
		for i in 2:
			j.manchas.suelta(Vector3(fin.x, fin.y, randf_range(-6, 6)), Vector3(randf_range(-40, 40), randf_range(-90, -30), 0), 1.2, Color(0.7, 1, 0.78), 0.45, 0.6, 0.9)
	else:
		fin = _fin_alto(o)
	_rayo = [o + Vector2(-8, 0), fin]
	j.sacudir(0.12)
	var q := j.josefa
	if _hizo or not q.viva():
		return
	var toca := false
	if bajo:
		toca = q.alto < 8.0 and absf(px - fin.x) < 9.0
	else:
		var y := lerpf(o.y, fin.y, (o.x - px) / (o.x - fin.x))
		toca = px < o.x and not q.tirada() and q.estado != "agachado" and not (q.apunta and q._pose != "parada") and y > Datos.PISO - 44.0 - q.alto and y < Datos.PISO - q.alto
	if toca:
		_hizo = true
		q.herir(a.rayo_saca, x)
		_quema(1.0)

var _rayo_sono := false

func _fin_alto(o: Vector2) -> Vector2:
	var baja := (Datos.PISO - 38.0 - o.y) / (o.x - _mira_x)
	return Vector2(o.x - 360.0, o.y + baja * 360.0)

func _quema(s: float) -> void:
	if j.josefa == j.tomero:
		j.tomero.quema = maxf(j.tomero.quema, s)

## Levanta un brazo y lo deja caer donde estaba.
func _aplasta() -> void:
	var b := brazos[_brazo] if _brazo >= 0 else {}
	if b.is_empty() or b.modo == "cortado":
		_brazo = -1
		_termina()
		return
	if b.modo == "amaga":
		b.a = Vector2(clampf(lerpf(b.a.x, j.josefa.centro(), 0.06), x - 100.0, x - 10.0), Datos.PISO - 4.0)
		if t > j.ajustes.ente_amaga * 0.8:
			b.modo = "cae"
			b.t = 0.0
			j.sonido.toca_en("aire", b.a.x)
	elif b.modo == "cae" and b.t > 0.13:
		b.modo = "clavado"
		b.t = 0.0
		j.sacudir(0.5)
		j.sonido.toca_en("golpe", b.a.x)
		for i in 18:
			j.manchas.suelta(Vector3(b.a.x + randf_range(-16, 16), Datos.PISO - 1.0, randf_range(-8, 8)), Vector3(randf_range(-40, 40), randf_range(-80, -20), 0), 1.6, Color8(120, 98, 74), 0.6)
		var q := j.josefa
		if absf(q.centro() - b.a.x) < 20.0 and q.alto < 20.0:
			q.herir(2, x)
	elif b.modo == "clavado" and b.t > 0.6: # mientras está clavado se lo puede cortar
		b.modo = "suelto"
		_brazo = -1
		_termina()

## Se tira a agarrarlo: del pie (se esquiva saltando) o de la cintura (agachándose). El paso atrás sirve para los dos.
func _se_tira(dt: float) -> void:
	var b := brazos[_brazo] if _brazo >= 0 else {}
	if b.is_empty() or b.modo == "cortado":
		_brazo = -1
		_termina()
		return
	var q := j.josefa
	if b.modo in ["bajo", "alto"]:
		b.a = Vector2(q.centro(), Datos.PISO - (30.0 if _alto_agarre else 5.0))
		if t > j.ajustes.ente_amaga:
			b.modo = "va"
			b.t = 0.0
			b.a.x = maxf(b.a.x - 14.0, x - j.ajustes.ente_agarra - 20.0)
			j.sonido.toca_en("aire", b.a.x)
	elif b.modo == "va":
		b.p = (b.p as Vector2).move_toward(b.a, 420.0 * dt)
		if absf(b.p.x - q.centro()) < 10.0 and not _hizo:
			var pasa: bool = q.alto > 9.0 if not _alto_agarre else q.tirada() or q.estado == "agachado" or (q.apunta and q._pose != "parada") or q.alto > 40.0
			if pasa or not q.agarrable():
				_hizo = true
			else:
				_lo_agarra(b)
				return
		if b.p.distance_to(b.a) < 1.0 and b.t > 0.25:
			b.modo = "clavado"
			b.t = 0.0
	elif b.modo == "clavado" and b.t > 0.45:
		b.modo = "suelto"
		_brazo = -1
		_termina()

func _lo_agarra(b: Dictionary) -> void:
	_zarpa.x = b.p.x + 1.0
	_zarpa.sonido = j.sonido
	b.modo = "alza" if _alto_agarre else "arrastra"
	b.t = 0.0
	_pone("tiene")
	j.la_agarra("tentaculo_alza" if _alto_agarre else "tentaculo_piso", _zarpa)
	j.sonido.toca_en("ente-ruge", x, 0.6)

## Lo tiene: lo arrastra hasta la boca o lo revolea en el aire.
func _lo_tiene(dt: float) -> void:
	var q := j.josefa
	var b := brazos[_brazo] if _brazo >= 0 else {}
	if b.is_empty() or q.estado != "agarrada":
		if q.estado != "zafa":
			lo_suelta()
		return
	var a := j.ajustes
	if b.modo == "arrastra":
		q.px += a.ente_arrastra * (0.6 + 0.6 * absf(sin(t * 4.0))) * (1.0 + 0.3 * (1.0 - _furia())) * dt # a los tirones
		if randf() < 0.4:
			j.manchas.suelta(Vector3(q.centro() - 14.0, Datos.PISO - 1.0, randf_range(-5, 5)), Vector3(randf_range(-20, 5), randf_range(-26, -8), 0), 1.2, Color8(120, 98, 74), 0.5)
		if q.centro() > x - 16.0:
			_lo_lastima(q, "muerde", -120.0, 90.0)
	else:
		var k := smoothstep(0.0, 0.7, t)
		q.alto = 38.0 * k + sin(t * 5.0) * 4.0 * k
		q.px += (x - 74.0 + sin(t * 2.3) * 22.0 - q.centro()) * minf(1.0, dt * 2.0)
		if t > a.ente_alza:
			_lo_lastima(q, "golpe", -150.0, -160.0)
	_zarpa.x = q.centro() + 6.0

func _lo_lastima(q: Josefa, ruido: String, hacia: float, sube: float) -> void:
	j.sonido.toca_en(ruido, q.centro())
	j.sacudir(0.5)
	j.manchas.salpica(q.centro(), Datos.PISO - 14.0 - q.alto, 12, 0.7, "josefa")
	brazos[_brazo].modo = "suelto"
	_brazo = -1
	j.se_solto()
	q.tirar(j.ajustes.ente_muerde, hacia, sube)
	_pone("escupe" if ruido == "muerde" else "quieto") # la boca, abierta
	_hizo = true
	_cd = j.ajustes.ente_cd

func _agoniza() -> void:
	if randf() < 0.8:
		_verde(Vector2(x + randf_range(0, 90), Datos.PISO - randf_range(20, 90)), 2)
	if t > 1.75 and not _hizo:
		_hizo = true
		for i in 50:
			var p := Vector2(x + randf_range(-4, 100), Datos.PISO - randf_range(4, 60))
			j.manchas.salpica(p.x, p.y, 1, 1.2, "poseido")
			_verde(p, 1, 1.6)
		for i in 9:
			_pedazos.append({"p": Vector2(x + randf_range(0, 90), Datos.PISO - 30.0), "v": Vector2(randf_range(-140, 140), randf_range(-230, -90)), "r": randi_range(4, 9), "vida": 3.4})
		j.sacudir(1.0)
		j.sonido.toca_en("revienta", x + 40.0)
		cayo.emit()
	if t > 2.7:
		_pone("muerto")

# ---------- lo que anda suelto: ácido, charcos y pedazos ----------

func _mueve_lo_suelto(dt: float, activo: bool) -> void:
	var a := j.ajustes
	var q := j.josefa
	_charco_t -= dt
	for g: Dictionary in _acido.duplicate():
		g.v.y += a.acido_g * dt
		g.p += g.v * dt
		if randf() < 0.7:
			j.manchas.suelta(Vector3(g.p.x, g.p.y, 0), Vector3(randf_range(-5, 5), 10, 0), 1.0, Color(0.35, 1, 0.51), 0.35, 0.3, 0.8)
		if activo and absf(g.p.x - q.centro()) < 9.0 and g.p.y > Datos.PISO - 44.0 - q.alto and g.p.y < Datos.PISO - q.alto and not (q.tirada() and g.p.y < Datos.PISO - 14.0):
			q.herir(1, g.p.x)
			_quema(a.acido_quema)
			_verde(g.p, 12)
			j.sonido.toca_en("quema", g.p.x)
			_acido.erase(g)
		elif g.p.y >= Datos.PISO - 1.0:
			_charcos.append({"x": g.p.x, "vida": a.acido_charco})
			_verde(Vector2(g.p.x, Datos.PISO - 2.0), 10, 0.6)
			j.sonido.toca_en("quema", g.p.x)
			_acido.erase(g)
	for c: Dictionary in _charcos.duplicate():
		c.vida -= dt
		if randf() < 0.3:
			_humo(c.x + randf_range(-7, 7), Datos.PISO - 2.0)
		if activo and q.alto < 3.0 and absf(q.centro() - c.x) < 11.0 and _charco_t <= 0.0:
			_charco_t = a.acido_cada
			q.herir(1, c.x)
			_quema(a.acido_quema)
		if c.vida <= 0.0:
			_charcos.erase(c)
	if j.josefa == j.tomero and j.tomero.quema > 0.0 and randf() < 0.5:
		_humo(q.centro() + randf_range(-6, 6), Datos.PISO - randf_range(10, 40) - q.alto)
	for g: Dictionary in _pedazos.duplicate():
		g.v.y += 420.0 * dt
		g.p += g.v * dt
		g.vida -= dt
		if g.p.y > Datos.PISO - g.r:
			g.p.y = Datos.PISO - g.r
			g.v = Vector2(g.v.x * 0.5, g.v.y * -0.3)
		if g.vida <= 0.0:
			_verde(g.p, 6, 0.5)
			_pedazos.erase(g)

func _humo(hx: float, y: float) -> void:
	j.manchas.suelta(Vector3(hx, y, randf_range(-4, 4)), Vector3(randf_range(-4, 4), randf_range(-22, -10), 0), 1.2, Color(0.36, 0.46, 0.38), 1.1, -0.02, 0.1)

# ---------- los tentáculos ----------

func _desde_el_cuerpo(p: Array) -> Vector2:
	var hunde: float = clampf((t - 0.4) / 1.35, 0.0, 1.0) if modo == "muere" else 0.0
	var b: float = 2.0 * sin(_anda * 0.25) if modo == "quieto" else 0.0
	return Vector2(x + p[0] - CUADRO.x, Datos.PISO - p[1] * (1.0 - 0.6 * hunde) + b)

## Cada pata deja el pie clavado y da el paso cuando el cuerpo se le aleja.
func _mueve_patas(dt: float) -> void:
	if modo == "muerto":
		return
	for i in patas.size():
		var q := patas[i]
		var casa: float = x + PATAS[i][0] - CUADRO.x + (-9.0 if i % 3 == 0 else 0.0 if i % 3 == 1 else 9.0)
		if q.k < 1.0:
			q.k = minf(1.0, q.k + dt / 0.42)
			q.pie = lerpf(q.de, q.a, smoothstep(0.0, 1.0, q.k))
			q.sube = sin(q.k * PI) * 9.0
			if q.k >= 1.0:
				q.sube = 0.0
				_anda += 1.0
		elif absf(q.pie - casa) > 11.0 and _otra_apoyada(i):
			q.k = 0.0
			q.de = q.pie
			q.a = casa + signf(casa - q.pie) * 8.0
		if not q.viva:
			q.corto = minf(1.0, q.corto + dt * 3.0)

func _otra_apoyada(i: int) -> bool:
	return patas[(i + 1) % 6].k >= 1.0 and patas[(i + 3) % 6].k >= 1.0

func _curva_pata(i: int) -> Array:
	var p: Array = PATAS[i]
	var q := patas[i]
	var a := _desde_el_cuerpo(p)
	var pie := Vector2(q.pie, Datos.PISO - 3.0 - q.sube)
	var rodilla := (a + pie) / 2.0 + Vector2(signf(pie.x - a.x + 0.1 * (i - 2.5)) * 13.0 + sin(j.tiempo * 1.7 + i) * 1.5, -6.0 - q.sube)
	var pts := []
	for n in PUNTOS + 1:
		var k := float(n) / PUNTOS
		var u := a.lerp(rodilla, k).lerp(rodilla.lerp(pie + Vector2(-5.0 * k * k, 0), k), k)
		pts.append(Vector4(u.x, u.y, p[2], lerpf(8.6, 3.6, k)))
	return pts

func _mueve_brazos(dt: float) -> void:
	for i in brazos.size():
		var b := brazos[i]
		b.t += dt
		var h := _desde_el_cuerpo(BRAZOS[i])
		var meta: Vector2 = b.p
		var k := 5.0
		var abre := 0.3
		match b.modo:
			"suelto":
				var s: float = j.tiempo * (1.1 if modo != "dormido" else 0.4) + b.fase
				meta = h + ([Vector2(-44, 22), Vector2(-60, 12), Vector2(34, -52)][i] as Vector2) + Vector2(sin(s) * 13.0, cos(s * 1.4) * 10.0)
				if modo == "dormido":
					meta = h + Vector2([-30, -22, 26][i], 40)
				if modo == "muere":
					meta = h + Vector2(sin(s * 7.0) * 50.0, cos(s * 6.0) * 40.0)
				k = 3.5
			"amaga":
				meta = Vector2(lerpf(b.a.x, h.x, 0.25), 58.0)
				abre = 1.0
			"bajo": # se enrosca contra el piso antes de salir
				meta = Vector2(x - 34.0 + sin(b.t * 26.0) * 1.5, Datos.PISO - 7.0)
				abre = 1.0
			"alto":
				meta = Vector2(x - 26.0 + sin(b.t * 26.0) * 1.5, Datos.PISO - 62.0)
				abre = 1.0
			"cae":
				meta = b.a
				k = 26.0
			"va":
				k = 0.0
				abre = 1.0
			"arrastra":
				b.p = Vector2(j.josefa.centro() + 15.0, Datos.PISO - 6.0)
				k = 0.0
				abre = 0.0
			"alza":
				b.p = Vector2(j.josefa.centro() + 3.0, Datos.PISO - 24.0 - j.josefa.alto)
				k = 0.0
				abre = 0.0
			"cortado":
				meta = h + Vector2(-14, 6)
				if b.t > j.ajustes.ente_brazo_vuelve and vivo():
					b.modo = "suelto"
					b.t = 0.0
					b.vida = j.ajustes.ente_brazo
		b.p = (b.p as Vector2).lerp(meta, minf(1.0, dt * k))
		b.abre = lerpf(b.abre, abre, minf(1.0, dt * 8.0))

func _curva_brazo(i: int) -> Array:
	var b := brazos[i]
	var a := _desde_el_cuerpo(BRAZOS[i])
	var d: Vector2 = b.p - a
	var largo := maxf(1.0, d.length())
	var n := Vector2(-d.y, d.x) / largo
	var arco: float = {"bajo": 46.0, "alto": 30.0, "arrastra": 16.0, "va": 14.0, "alza": 24.0}.get(b.modo, minf(26.0, largo * 0.35))
	if i == 2:
		arco = -arco
	var pts := []
	for q in PUNTOS + 5:
		var k := float(q) / (PUNTOS + 4)
		var onda: float = sin(j.tiempo * 4.0 + b.fase - k * 5.5) * (1.5 + largo * 0.035) * sin(k * PI)
		var p := a + d * k + n * onda
		p.y = minf(Datos.PISO - 3.0, p.y - arco * sin(k * PI) * (1.0 - 0.4 * k))
		pts.append(Vector4(p.x, p.y, lerpf(BRAZOS[i][2], -1.0, minf(1.0, k * 2.0)), lerpf(7.4, 3.0, k)))
	return pts

# ---------- el dibujo ----------

func _que_cuadro() -> void:
	var c := ""
	match modo:
		"dormido": c = "quieto_%d" % (int(j.tiempo * 3.0) % 10)
		"escupe": c = "escupe_%d" % mini(6, int(t * 7.4))
		"herido": c = "herido_%d" % mini(3, int(t * 11.0))
		"rayo": c = "carga_%d" % (mini(3, int(t * 4.0)) if t < 1.0 else 4 + int(t * 10.0) % 4)
		"muere", "muerto": c = "muere_%d" % mini(13, int(t * 8.0))
		"tiene": c = "escupe_%d" % [2, 3, 4, 3][int(t * 5.0) % 4] if x - j.josefa.centro() < 70.0 else "quieto_%d" % (int(j.tiempo * 9.0) % 10)
		_: c = "quieto_%d" % (int(j.tiempo * 7.0) % 10)
	if modo != "rayo":
		_rayo_sono = false
	_cuadro = c
	_sitio = Datos.ente.sitio[c]

const LARGO := 320.0 ## hasta dónde llega estirado, y un poco más

func _dibuja() -> void:
	visible = modo != "muerto" or not _pedazos.is_empty() or not _charcos.is_empty()
	if _acido.is_empty() and _charcos.is_empty() and _pedazos.is_empty() and (x - LARGO > j.cam_x + j.ancho or x + LARGO < j.cam_x): # no entra en la pantalla
		return
	_dib.empezar()
	var e := Vector2(x - CUADRO.x, Datos.PISO - CUADRO.y)
	if modo != "muerto":
		var va := clampf((2.7 - t) / 0.9, 0.0, 1.0) if modo == "muere" else 1.0 # se deshace
		for i in patas.size():
			_dibuja_pata(i)
		for i in brazos.size():
			_dibuja_brazo(i)
		_dib.pone(_cuadro, e.x, e.y, 3.0, false, _golpe, 0.0, va)
		var pulso := 0.5 + 0.35 * sin(j.tiempo * 2.3) + (0.6 if modo in ["rayo", "muere"] else 0.0)
		_dib.pone("brilla_" + _cuadro, e.x, e.y, 2.8, false, 0.0, pulso, va)
		if modo != "muere":
			_dibuja_ojo()
	for g in _acido:
		_dib.pone("acido_%d" % (int(j.tiempo * 12.0) % 4), g.p.x - 5.0, g.p.y - 5.0, -1.0, false, 0.0, 0.9)
	for c in _charcos:
		_dib.pone("charco_%d" % (int(j.tiempo * 6.0) % 4), c.x - 11.0, Datos.PISO - 4.0, -4.0, false, 0.0, 0.5, clampf(c.vida, 0.0, 1.0))
	for g in _pedazos:
		_dib.pone("seg_%d" % g.r, g.p.x - g.r - 1.0, g.p.y - g.r - 1.0, -2.0, false, 0.0, 0.0, clampf(g.vida, 0.0, 1.0))
	_dib.listo()

func _dibuja_pata(i: int) -> void:
	var q := patas[i]
	if modo == "muere" and t > 1.75:
		return
	var c := _curva_pata(i)
	_dib.tentaculo_negro(c, c.size() if q.viva else 5 + int(6.0 * (1.0 - q.corto)), q.golpe)

func _dibuja_brazo(i: int) -> void:
	var b := brazos[i]
	if modo == "muere" and t > 1.75:
		return
	var c := _curva_brazo(i)
	var cortado: bool = b.modo == "cortado"
	_dib.tentaculo_negro(c, 6 if cortado else c.size(), b.golpe)
	if cortado:
		return
	var fin: Vector4 = c[-1]
	var antes: Vector4 = c[-3]
	if b.modo in ["arrastra", "alza"]: # la punta le da dos vueltas alrededor
		var ancho := 7.0 if b.modo == "alza" else 6.0
		for v in 9:
			var g := v / 8.0 * PI
			_dib.pone("seg_3" if v % 3 else "aro_3", b.p.x - 4.0 + cos(g) * ancho, b.p.y - 4.0 + sin(g) * 2.6 - 1.0, -2.0, false, b.golpe)
			_dib.pone("seg_3" if (v + 1) % 3 else "aro_3", b.p.x - 4.0 + cos(g) * ancho, b.p.y + 1.0 + sin(g) * 2.6 - 1.0, -2.2, false, b.golpe)
		return
	var d := posmod(roundi(Vector2(fin.x - antes.x, fin.y - antes.y).angle() / (PI / 8.0)), 16)
	_dib.pone("punta%d_%d" % [d, clampi(roundi(b.abre * 2.0), 0, 2)], fin.x - 20.0, fin.y - 20.0, fin.z - 0.5, false, b.golpe)

## El ojo sigue al Tomero, y parpadea. Dormido lo tiene cerrado.
func _dibuja_ojo() -> void:
	var o := ojo()
	var h := Vector2(j.josefa.centro(), Datos.PISO - 30.0 - j.josefa.alto) - o
	var yaw := rad_to_deg(atan2(-h.x, 80.0))
	var pitch := rad_to_deg(atan2(h.y, Vector2(h.x, 80.0).length()))
	_yaw = lerpf(_yaw, clampf((yaw + 20.0) / 16.0, 0.0, 5.0), 0.12)
	_pitch = lerpf(_pitch, clampf((pitch + 26.0) / 20.0, 0.0, 3.0), 0.12)
	var k := "ojo_%d_%d" % [roundi(_yaw), roundi(_pitch)]
	var carga := clampf(t / j.ajustes.rayo_carga, 0.0, 1.0) if modo == "rayo" else 0.0
	_dib.pone(k, o.x - 20.0, o.y - 20.0, 2.6, false, _golpe + _ojo_t, carga * 0.3)
	_dib.pone("brilla_" + k, o.x - 20.0, o.y - 20.0, 2.4, false, _ojo_t, 0.35 + carga * 1.4)
	_pestania -= get_process_delta_time()
	if _pestania < -0.22:
		_pestania = randf_range(2.0, 5.5)
	var p: int = 3 if modo == "dormido" else 3 if _cerrado > 0.25 else 2 if _cerrado > 0.0 or modo == "herido" else 0 if modo == "rayo" else [1, 2, 3, 2, 1][clampi(int(-_pestania / 0.045), 0, 4)] if _pestania < 0.0 else 0
	_dib.pone("parpado_%d" % p, o.x - 22.0, o.y - 22.0, 2.2, false, _golpe)

## Lo que brilla solo: [lugar, radio, color], y los rayos [desde, hasta, color, ancho].
func brillos() -> Array:
	var l := []
	for g in _acido:
		l.append([g.p, 9.0, COLOR * 0.5])
	for c in _charcos:
		l.append([Vector2(c.x, Datos.PISO - 2.0), 13.0, COLOR * 0.22 * clampf(c.vida, 0.0, 1.0)])
	if modo in ["dormido", "muere", "muerto"]:
		return l
	var o := ojo()
	var carga := clampf(t / j.ajustes.rayo_carga, 0.0, 1.0) if modo == "rayo" else 0.0
	l.append([o + Vector2(-5, 2), 14.0 + carga * 30.0, COLOR * (0.2 + 0.05 * sin(j.tiempo * 3.0) + carga * 0.55)])
	if modo == "escupe" and t < 0.7:
		l.append([boca(), 18.0, COLOR * 0.5])
	for b in brazos: # el aviso: la punta que está por salir
		if b.modo in ["amaga", "bajo", "alto"]:
			l.append([b.p, 12.0, Color(1.0, 0.47, 0.35) * (0.4 + 0.25 * sin(j.tiempo * 22.0))])
	if _juntando(): # por dónde va a pasar el rayo
		var k := (0.12 + 0.3 * carga * (1.0 if sin(j.tiempo * 30.0) > 0.0 else 0.5))
		if bajo:
			var n := x - 6.0
			while n > x - 6.0 - j.ajustes.rayo_barre:
				l.append([Vector2(n, Datos.PISO - 2.0), 1.5, COLOR * k])
				n -= 5.0
		else:
			var f := _fin_alto(o)
			for i in range(4, 60):
				l.append([o.lerp(f, i / 60.0), 1.5, COLOR * k])
	if not _rayo.is_empty():
		l.append([_rayo[0], _rayo[1], COLOR * (0.85 + 0.15 * sin(j.tiempo * 60.0)), 4.0])
		l.append([_rayo[1], 20.0, COLOR])
	return l

func luces(pone: Callable) -> void:
	if modo in ["muerto", "dormido"]:
		return
	var o := ojo()
	var c := Vector3(0.35, 1.25, 0.62)
	var carga := clampf(t / j.ajustes.rayo_carga, 0.0, 1.0) if modo == "rayo" else 0.0
	if modo != "muere":
		pone.call(Vector3(o.x - 16.0, o.y, -26), 130.0 + 90.0 * carga, c * (0.7 + carga * 1.8), 0.4)
	else:
		pone.call(Vector3(x + 30.0, Datos.PISO - 40.0, -26), 200.0, c * (1.5 + sin(j.tiempo * 30.0)), 0.5)
	if not _rayo.is_empty():
		pone.call(Vector3(_rayo[1].x if bajo else j.josefa.centro(), Datos.PISO - 14.0, -8), 170.0, c * 3.0, 0.6)
	elif not _acido.is_empty():
		pone.call(Vector3(_acido[0].p.x, _acido[0].p.y, -6), 90.0, c * 1.2, 0.2)
