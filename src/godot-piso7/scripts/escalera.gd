class_name Escalera
extends Node3D
## La escalera de emergencia, vista de costado y sin control: Josefa pasa de un piso a otro mientras se carga el que sigue.
## Un toque la saltea. Medidas: x desde el centro del hueco, y hacia abajo; el palier i está en ARRIBA + 100 · i y cada tramo
## son 10 pisadas en diagonal (8 de pisada, 5 de alto). Modelada en Blender: herramientas/escalera.py.

signal llego

const LUGAR := 6000.0 ## dónde está el centro del hueco, lejos de los pisos
const ARRIBA := 72.0
const FONDO := 40.0
const X0 := -122.0
const X1 := 122.0
const LUNA_DIR := Vector3(30, 52, -70)
const PUERTA_X := 90.0
const NUMEROS := ["7", "6", "5", "4", "3", "2", "1", "PB"]

var j: Juego
var pisos: Array = ["7", "6"]
var sube := false
var t := 0.0 ## desde que empezó
var va := 0.0 ## por dónde va el recorrido (en la bajada se frena mientras apunta)
var cam_y := 0.0
var materiales: Array[ShaderMaterial] = []
var _mutado := Dibujos.new() ## el cuerpo de Ramírez en el tramo del 1º; en la bajada, él
var _tramos: Array[Dictionary] = [] ## dura, y lugar(s) -> {x, y, cara, clave, oy, s}
var _grupos: Array[Dictionary] = []
var _paso := -1
var _cerro := false
var _abrio := false

func armar(juego: Juego, malla: String) -> void:
	j = juego
	position.x = LUGAR
	visible = false
	var piso: Piso = load("res://datos/%s.res" % malla)
	var atlas: Texture2D = load("res://arte/atlas-%s.png" % malla)
	var m := j.material_de(atlas)
	m.set_shader_parameter("uLuz", load("res://arte/luz-%s.png" % malla))
	materiales.append(m)
	var g := j.guia_de(atlas)
	for d: Dictionary in piso.grupos:
		d = d.duplicate()
		var eje := Node3D.new()
		eje.position = d.pivote
		add_child(eje)
		for par: Array in [[m, 1], [g, 2]]:
			var n := MeshInstance3D.new()
			n.mesh = d.malla
			n.material_override = par[0]
			n.layers = par[1]
			eje.add_child(n)
		d.nodo = eje
		_grupos.append(d)
	_mutado.preparar("mutado", preload("res://arte/mutado.png"), preload("res://arte/mutado-n.png"))
	add_child(_mutado)
	materiales.append(_mutado.material_override)

func palier(i: int) -> float:
	return ARRIBA + 100.0 * i

func empezar(cuales: Array, para_arriba: bool) -> void:
	pisos = cuales
	sube = para_arriba
	t = 0.0
	va = 0.0
	_paso = -1
	_cerro = false
	_abrio = false
	visible = true
	_tramos = []
	_arma_camino()
	for g in _grupos:
		var tipo: String = g.tipo
		if tipo.begins_with("num"): # el número pintado que toca en cada palier
			g.nodo.visible = NUMEROS[int(tipo.get_slice("-", 1))] == pisos[int(tipo.substr(3, 1))]
		elif tipo.begins_with("puerta"):
			(g.nodo as Node3D).rotation.y = -1.95 if _abierta(int(tipo.substr(6))) else 0.0

func terminar() -> void:
	visible = false
	llego.emit()

# ---------- el recorrido ----------

func _cuadro(pose: String, cuadros: int, fps: float, s: float) -> String:
	return "josefal_%s_%d" % [pose, int(s * fps) % cuadros]

func _camina(a: float, b: float, y: float) -> void:
	var cara := 1 if b >= a else -1
	var v: float = j.ajustes.escalera_camina
	_tramos.append({"dura": absf(b - a) / v, "lugar": func(s: float) -> Dictionary: return {"x": a + cara * v * s, "y": y, "cara": cara, "clave": _cuadro("camina", 12, 14.0, s), "oy": 47}})

func _para(dura: float, x: float, y: float, antes: int, despues: int) -> void:
	_tramos.append({"dura": dura, "lugar": func(s: float) -> Dictionary: return {"x": x, "y": y, "cara": antes if s < dura / 2.0 else despues, "clave": _cuadro("quieto", 6, 5.0, s), "oy": 47}})

func _tramo(x: float, y: float, cara: int, arriba: bool) -> void:
	var ritmo: float = j.ajustes.escalera_pasos
	_tramos.append({"dura": 10.0 / ritmo, "tramo": true, "lugar": func(s: float) -> Dictionary:
		var k := minf(10.0, s * ritmo)
		return {"x": x + cara * 8.0 * k, "y": y + (-5.0 if arriba else 5.0) * k, "cara": cara, "clave": "josefal_%s_%d" % ["sube" if arriba else "baja", int(k * 4.0) % 8], "oy": 41 if arriba else 46, "s": k}})

func _arma_camino() -> void:
	var y := ARRIBA
	if sube:
		_camina(84, 44, y + 100)
		_tramo(44, y + 100, -1, true)
		_camina(-36, -60, y + 50)
		_para(0.35, -60, y + 50, -1, 1)
		_camina(-60, -44, y + 50)
		_tramo(-44, y + 50, 1, true)
		_camina(36, 84, y)
		_para(0.8, 84, y, 1, 1)
	else:
		_camina(84, 36, y)
		_tramo(36, y, -1, false)
		_camina(-44, -60, y + 50)
		_para(0.35, -60, y + 50, -1, 1)
		_camina(-60, -36, y + 50)
		_tramo(-36, y + 50, 1, false)
		_camina(44, 84, y + 100)
		_para(0.8, 84, y + 100, 1, 1)

## Dónde está quien hace este recorrido a los s segundos: el lugar, el número de tramo y cuánto lleva en él.
static func en(tramos: Array[Dictionary], s: float) -> Dictionary:
	var a := 0.0
	for i in tramos.size():
		var q := tramos[i]
		if s < a + q.dura or i == tramos.size() - 1:
			var r: Dictionary = (q.lugar as Callable).call(minf(q.dura, s - a))
			r.i = i
			r.lleva = s - a
			r.tramo = q.has("tramo")
			return r
		a += q.dura
	return {}

static func dura(tramos: Array[Dictionary]) -> float:
	var a := 0.0
	for q in tramos:
		a += q.dura
	return a

func _abierta(i: int) -> bool:
	var fin: bool = en(_tramos, va).i == _tramos.size() - 1
	return (t < 0.9) if (i == 0) != sube else fin

# ---------- un cuadro ----------

func paso(dt: float, saltea: bool) -> void:
	t += dt
	va += dt
	var p := en(_tramos, va)
	if not _cerro and t > 0.9:
		_cerro = true
		j.sonido.toca("puerta-cierra")
	_pisa(p, dt, 0.36)
	if not _abrio and p.i == _tramos.size() - 1:
		_abrio = true
		j.sonido.toca("puerta-abre")
	cam_y = clampf(p.y - (ARRIBA + 50.0), 0.0, 100.0 * (pisos.size() - 2))
	position.y = cam_y
	_puertas(dt)
	_pone_a_josefa(p)
	_pone_a_espe(0.75)
	_mutado.empezar()
	_mutado_tirado()
	_mutado.listo()
	if va >= dura(_tramos) or (saltea and t > 1.0):
		terminar()

## Una pisada por escalón, y en los palieres cada tanto.
func _pisa(p: Dictionary, dt: float, cada: float) -> void:
	if p.tramo:
		if int(p.s) != _paso and p.s < 10.0:
			_paso = int(p.s)
			j.sonido.toca("pasos-escalera")
	else:
		_paso = -1
		if p.i < _tramos.size() - 1 and floorf(p.lleva / cada) != floorf((p.lleva - dt) / cada):
			j.sonido.toca("pasos-escalera")

func _puertas(dt: float) -> void:
	for g in _grupos:
		if (g.tipo as String).begins_with("puerta"):
			var n: Node3D = g.nodo
			n.rotation.y += ((-1.95 if _abierta(int((g.tipo as String).substr(6))) else 0.0) - n.rotation.y) * minf(1.0, dt * 9.0)

func _pone_a_josefa(p: Dictionary) -> void:
	j.josefa.visible = true
	j.josefa.poner_en(p.clave, LUGAR + p.x - (23.0 if p.cara > 0 else 22.0), p.y - cam_y - p.oy, p.cara)

## Espe viene un poco atrás por el mismo camino.
func _pone_a_espe(atras: float, quieta := false) -> void:
	var e := j.espe
	e.visible = j.partida.espe
	if not e.visible:
		return
	var q := en(_tramos, maxf(0.0, va - atras))
	quieta = quieta or "quieto" in q.clave
	var clave := "espe_quieto_%d" % (int(t * 5.0) % 6) if quieta else "espe_corre_%d" % (int(t * 18.0) % 12) if "corre" in q.clave else "espe_camina_%d" % (int(t * 15.0) % 12)
	var m := e.medida(clave)
	e.poner(clave, LUGAR + q.x - m[2] / 2.0, q.y - cam_y - m[3] + 4.0, q.cara < 0)

func toque(_e: Dictionary) -> void:
	pass

## Cuánto hace que Ramírez terminó de caer.
func _desde_que_murio() -> float:
	return 99.0

## Su cuerpo queda tirado en el tramo del 1º, con un brazo colgando.
func _mutado_tirado() -> void:
	var i := pisos.find("1")
	var s := _desde_que_murio()
	if not j.partida.hecho.get("ramirezMuerto", false) or i < 0 or i + 1 >= pisos.size() or s < 0.0:
		return
	_mutado.pone("mutado_escalera_%d" % mini(13, int(s * 10.0)), 36.0 - 85.0, palier(i) - 12.0, 2.0, false, 0.0, 0.0, minf(1.0, s / 0.4))

func cuanta_luz() -> float:
	return 1.0

func brillos() -> Array:
	return []

# ---------- la luz ----------

func ventana() -> Vector4:
	var i := clampi(int(roundf(cam_y / 100.0)), 0, pisos.size() - 2)
	return Vector4(LUGAR - 104.0, palier(i) + 4.0 - cam_y, 26, 32)

func luces(pone: Callable) -> void:
	for i in pisos.size():
		var y := palier(i) - 54.0 - cam_y
		if y > -60.0 and y < Datos.ALTO + 50.0:
			pone.call(Vector3(LUGAR + PUERTA_X, y, FONDO - 16.0), 92.0, Vector3(0.14, 0.78, 0.4) * j.ajustes.cartel_salida * 1.6, 0.4)

## Losas y tramos que cortan el haz, los más cercanos a la linterna primero. En x de la pantalla.
func losas(cam_x: float) -> PackedVector4Array:
	var s: Array[Vector4] = []
	for i in pisos.size():
		var y := palier(i)
		s.append(Vector4(32, y + 5, X1, y + 5))
		if i < pisos.size() - 1:
			s.append_array([Vector4(X0, y + 55, -32, y + 55), Vector4(32, y + 9, -40, y + 54), Vector4(-32, y + 59, 40, y + 104)] as Array[Vector4])
	var c := j.josefa.lampara.y + cam_y
	s.sort_custom(func(a: Vector4, b: Vector4) -> bool: return absf((a.y + a.w) / 2.0 - c) < absf((b.y + b.w) / 2.0 - c))
	var r := PackedVector4Array()
	for q in s.slice(0, 10):
		r.append(q + Vector4(LUGAR - cam_x, -cam_y, LUGAR - cam_x, -cam_y))
	while r.size() < 10:
		r.append(Vector4.ZERO)
	return r
