class_name Rodeo
extends RefCounted
## La pelea contra varios (prueba en la calle del Cap. 5, pedido de Cris del 2026-12-25): los poseídos se reparten a los dos lados de Tomero,
## se turnan para atacar y el que queda atrás lo agarra por la espalda. El que sale empujado y choca contra otro lo voltea, y caen los dos.
## Acá se decide quién hace qué; cómo se mueve cada uno está en poseido.gd, y el cansancio, en tomero.gd. Los números, en ajustes.gd ("Rodeo").

const ENTRAN := 230.0 ## a qué distancia de Tomero cuenta como parte del grupo
const AVISA := 110.0 ## el que lo ve despierta a los que tiene a esta distancia
const CUERPO := 11.0 ## no se puede pasar a través de uno que está parado
const DE_COSTADO := 24.0 ## cuánto se va para el fondo el que da la vuelta
const PISA_CERCA := 30.0

var j: Juego
var anda := true ## en falso, se pelea como en el resto del juego (para comparar en las pruebas)
var activo := false
var todos: Array[Poseido] = [] ## los que están en la pelea, del más cercano al más lejano
var choques := 0 ## cuántas veces uno volteó a otro
var volteados := 0 ## y cuántos cayeron porque los empujó justo cuando se tiraban
var aprovechados := 0 ## y las veces que uno lo mordió mientras otro lo tenía
var _turno := 0.6 ## cuánto falta para que ataque otro
var _cruza := 0.0 ## cuánto falta para que otro pueda dar la vuelta
var _lo_tenian := false

func _init(juego: Juego) -> void:
	j = juego

## Prende o apaga la pelea nueva para los que hay en la calle.
func prender(si: bool) -> void:
	si = si and anda
	j.tomero.fresco = si
	if si:
		j.tomero.aliento = 1.0
	if si == activo:
		return
	activo = si
	todos.clear()
	_turno = 0.6
	for e in j.planta.enemigos:
		var z := e as Poseido
		if z:
			z.deja_el_grupo()
			z.grupo = self if si and z.zona == "piso" and not z.get_meta("solo_a_ellos", false) else null
			if z.grupo and z.vida == int(z.ficha.vida):
				z.vida += j.ajustes.rodeo_vida

func paso(dt: float) -> void:
	if j.josefa.quieta or not j.josefa.viva():
		return
	var el := j.josefa.centro()
	_junta(el)
	_chocan()
	_acomoda_lados(dt, el)
	_da_turnos(dt, el)

## Quiénes pelean: los que ya lo vieron y están cerca. Uno que lo ve despierta a los de al lado.
func _junta(el: float) -> void:
	var antes := todos.duplicate()
	todos.clear()
	for e in j.rivales():
		var z := e as Poseido
		if z == null or z.grupo == null or not z.vivo() or z.rival or z.piernas < 2 or z.en_el_suelo():
			continue
		if not z.vio and antes.any(func(o: Poseido) -> bool: return absf(o.x - z.x) < AVISA):
			z.despertar()
		if z.vio and absf(z.x - el) < ENTRAN:
			todos.append(z)
	for z: Poseido in antes:
		if z not in todos:
			z.deja_el_grupo()
	if antes.size() < 2 and todos.size() > 1: # recién se juntan: el primero que da la vuelta tarda
		_cruza = j.ajustes.rodeo_cruza
	todos.sort_custom(func(a: Poseido, b: Poseido) -> bool: return absf(a.x - el) < absf(b.x - el))

func _parado(z: Poseido) -> bool:
	return z.modo not in ["caido", "parando", "muere", "nada"]

# ---------- quién va a qué lado ----------

func _acomoda_lados(dt: float, el: float) -> void:
	_cruza -= dt
	var de := {-1: [], 1: []}
	var cruzando := false
	for z in todos:
		if not z.rodea:
			z.lado = 1 if z.x > el else -1
		elif (z.x - el) * z.lado > 32.0 or z.modo not in ["camina", "quieto"]: # llegó, o lo cortaron
			z.rodea = false
			_cruza = minf(_cruza, j.ajustes.rodeo_cruza * 0.5)
		cruzando = cruzando or z.rodea
		if _parado(z):
			z.puesto = de[z.lado].size()
			de[z.lado].append(z)
	if cruzando or _cruza > 0.0:
		return
	for s: int in [-1, 1]:
		if de[s].size() < 2 or not de[-s].is_empty(): # solo si le queda la espalda libre
			continue
		for i in range(1, de[s].size()): # el primero se queda dándole pelea; da la vuelta uno de los que vienen atrás
			var z: Poseido = de[s][i]
			if z.modo in ["camina", "quieto"] and absf(z.x - el) < 130.0 and z.hondo < 30.0:
				z.rodea = true
				z.tuyo = false
				z.lado = -s
				_cruza = j.ajustes.rodeo_cruza
				return

# ---------- a quién le toca atacar ----------

func _da_turnos(dt: float, el: float) -> void:
	var lo_tienen := j.josefa.estado in ["agarrada", "zafa"]
	if lo_tienen and not _lo_tenian: # los otros tardan un momento en aprovechar
		_turno = j.ajustes.rodeo_aprovecha
	elif _lo_tenian and not lo_tienen: # y cuando se suelta, tiene un respiro
		_turno = maxf(_turno, j.ajustes.rodeo_respiro)
	_lo_tenian = lo_tienen
	var hay := false
	for z in todos:
		if z.tuyo:
			z.turno_t += dt
			if z.turno_t > 2.6 or z.modo not in ["camina", "quieto", "ataca"] or z.ya_ataco():
				z.tuyo = false
			else:
				hay = true
				if _por_la_espalda(z):
					j.hud.susto = Vector2(z.x - j.cam_x, Datos.PISO - 52.0)
	_turno -= dt
	if hay or _turno > 0.0:
		return
	var va: Poseido = null
	var mejor := INF
	for z in todos:
		if z.puesto > 0 or z.rodea or z.hondo > 8.0 or z.modo not in ["camina", "quieto"] or z.descansa():
			continue
		var d := absf(z.x - el) - (45.0 if _por_la_espalda(z) and _distraido() else 0.0) + randf() * 14.0
		if d < mejor and absf(z.x - el) < 80.0:
			mejor = d
			va = z
	if va:
		va.tuyo = true
		va.turno_t = 0.0
		va.avisa()
		var n := todos.filter(_parado).size()
		_turno = j.ajustes.rodeo_turno.x if n < 3 or lo_tienen else j.ajustes.rodeo_turno.y

func _por_la_espalda(z: Poseido) -> bool:
	return (z.x - j.josefa.centro()) * j.josefa.mirando < 0.0

func _distraido() -> bool:
	return j.josefa.estado in ["ataque", "empuja", "apunta", "dispara", "pisa", "agarrada", "golpeado"]

## Si está solo ataca como siempre; si son varios, espera el turno.
func le_toca(z: Poseido) -> bool:
	return z.tuyo or todos.size() < 2

## A qué distancia se planta el que espera: el primero casi al alcance de la mano, los demás en fila atrás de él.
func espera_a(z: Poseido) -> float:
	return j.ajustes.rodeo_espera + z.puesto * j.ajustes.rodeo_fila + 3.0 * sin(j.tiempo * 1.7 + z.casa)

## Cómo lo agarra: de atrás le traba los brazos (la mujer se le cuelga, como siempre).
func agarre_de(z: Poseido) -> String:
	return "sujeta" if _por_la_espalda(z) and z.ficha.agarre in ["cuello", "abrazo"] else z.ficha.agarre

## Lo agarra a mitad de un golpe: ya entra mordiendo. Por eso no conviene seguir pegando cuando uno se tira.
func lo_sorprende() -> void:
	if j.josefa.estado == "ataque" and j.josefa.inmune <= 0.0:
		j.tomero.lo_muerden(1)

## Llega el manotazo de z. Si otro ya lo tiene agarrado, aprovecha y lo muerde. Devuelve si pasó eso.
func golpea(z: Poseido) -> bool:
	if j.josefa.estado != "agarrada":
		return false
	j.tomero.lo_muerden(1)
	aprovechados += 1
	j.sacudir(0.15)
	z.empuja.emit(z.x, 6.0)
	return true

# ---------- los que chocan ----------

func _chocan() -> void:
	var chocaron: Array[Poseido] = [] # los que caen por otro no voltean a un tercero
	for z in todos:
		if not (z.modo == "empujado" or z.modo == "caido" and z.t < 0.3 and z not in chocaron) or absf(z.va_a()) < j.ajustes.rodeo_voltea:
			continue
		var dir := signi(int(z.va_a()))
		for o in todos:
			var d := (o.x - z.x) * dir
			if o == z or d < -4.0 or d > 15.0 or o.hondo > 14.0 or o.modo in ["caido", "tiene", "muere"]:
				continue
			var v := z.va_a()
			choques += 1
			chocaron.append(o)
			if float(o.ficha.cede) < 0.7: # al gordo lo mueve, pero no lo tira
				o.empujar(dir, 16.0)
			else:
				o.tumba(dir, v * 0.7)
				o.lastima(j.ajustes.rodeo_choque_saca)
			if z.modo == "empujado":
				z.tumba(dir, v * 0.3)
			z.lastima(j.ajustes.rodeo_choque_saca)
			j.sonido.toca_en("golpe", z.x)
			j.sonido.toca_en("impacto", o.x, 0.7, 0.8)
			j.sacudir(0.2)
			break

## Entre qué paredes se puede mover Tomero: los que están parados le tapan el paso.
func limites(r: Vector2) -> Vector2:
	if not activo:
		return r
	var el := j.josefa.centro()
	for z in todos:
		if z.hondo > 10.0 or z.modo in ["caido", "empujado", "tiene", "muere", "nada"] or z.modo == "parando" and z.t < 0.7:
			continue
		if z.x > el:
			r.y = minf(r.y, z.x - CUERPO - 22.0)
		else:
			r.x = maxf(r.x, z.x + CUERPO - 22.0)
	return Vector2(minf(r.x, j.josefa.px), maxf(r.y, j.josefa.px))

# ---------- lo que hace Tomero ----------

## Antes de que se mueva: a cuál mira (la palanca elige el lado) y si tiene a uno en el piso para pisar.
func antes(e: Dictionary) -> void:
	var q := j.tomero
	if q.quieta or not q.viva() or q.estado in ["agarrada", "zafa"]:
		return
	var el := q.centro()
	var x: float = (e.palanca as Vector2).x
	var para := signi(int(x > 0.25)) - signi(int(x < -0.25))
	var mira: Poseido = null
	for z in todos: # van del más cercano al más lejano
		if not _parado(z) or z.hondo > 12.0:
			continue
		if para != 0 and (z.x - el) * para > 0.0 and absf(z.x - el) < 60.0:
			mira = z
			break
		if mira == null or para == 0 and z.por_pegar() and not mira.por_pegar():
			mira = z
	if mira:
		q.rival = mira.x
		j.hud.pelea = true
		j.hud.atras = para != 0 and (mira.x - el) * para < 0.0
	if q.con_pistola() or q.estado not in ["quieto", "guardia", "camina", "corre"] or mira and absf(mira.x - el) < 34.0 and (mira.x - el) * (para if para != 0 else q.mirando) > 0.0:
		return
	for z in todos:
		if absf(z.x - el) < PISA_CERCA and z.pisable():
			j.hud.puede = "PISAR"
			j.hud.marca_x = z.x - j.cam_x
			if e.accion_toco:
				e.accion_toco = false
				e.accion = false
				q.pisar(z)
			return
