class_name Desprendido
extends Enemigo
## Uno de los que se despegan del Conglomerado (conglomerado.gd): la mujer y el hombre que se arrastran, y el del pantalón, que se para.
## Van derecho a Tomero y manotean. Los dibuja herramientas/conglomerado_sueltos.py.

const EJE := 48.0 ## dónde está el medio del cuerpo en el dibujo, que mira a la derecha
const SUELO := 67.0
const PEGA := 0.36 ## en qué segundo del manotazo llega la mano
const TONO := {"mujer": 1.3, "medio": 0.95, "parado": 0.85}

var tipo := "mujer"
var entre := Vector2.ZERO
var _espera := 0.0
var _pego := false
var _golpe := 0.0
var _vx := 0.0

## Sale del monstruo en donde.
func sale(donde: float, lejos: float, limites: Vector2) -> void:
	x = donde
	hondo = lejos
	entre = limites
	vida = ajustes.cong_suelto_vida.y if tipo == "parado" else ajustes.cong_suelto_vida.x
	_espera = 0.4
	_vx = 0.0
	visible = true
	_a("sale")
	sonido.toca_en("grito-mujer" if tipo == "mujer" else "grune", x, 0.8, TONO[tipo])

func afuera() -> void:
	modo = "nada"
	visible = false

func vivo() -> bool:
	return modo not in ["nada", "muere"]

func medio() -> float:
	return 6.0 if tipo == "parado" else 14.0

func alerta(jx: float) -> bool:
	return vivo() and absf(x - jx) < 130.0

func por_pegar() -> bool:
	return modo == "ataca" and not _pego

func caja() -> Rect2:
	if modo == "sale": # todavía se está despegando: el tiro le da al monstruo
		return Rect2(x, -999, 0, 0)
	return Rect2(x - 10.0, Datos.PISO - 46.0, 20, 46) if tipo == "parado" else Rect2(x - 22.0, Datos.PISO - 22.0, 44, 22)

func _a(m: String) -> void:
	modo = m
	t = 0.0

func herir(danio: int, donde: Vector2, hacia: int, voltea := false, tiro := false) -> void:
	if not vivo() or modo == "sale":
		return
	vida -= danio
	_golpe = 0.2
	_vx = hacia * (90.0 if voltea or tiro else 40.0)
	sangra.emit(donde.x, donde.y, 8, 0.6)
	if vida <= 0:
		cae()
	elif modo == "ataca" and not _pego:
		_a("anda")
		_espera = 0.6

## Se muere, por un tiro o porque se murió el monstruo.
func cae() -> void:
	if vivo():
		_a("muere")
		sonido.toca_en("muere", x, 0.8, TONO[tipo])
		murio.emit()

func empujar(hacia: int, cuanto: float) -> void:
	_vx = hacia * cuanto * 3.0
	_espera = 0.9
	if modo == "ataca":
		_a("anda")

func paso(dt: float, jx: float, j_alto: float, activo: bool) -> void:
	_golpe = maxf(0.0, _golpe - dt)
	visible = modo != "nada"
	if not visible:
		return
	if activo or not vivo():
		t += dt
		_espera -= dt
		x = clampf(x + _vx * dt, entre.x, entre.y)
		_vx = move_toward(_vx, 0.0, 360.0 * dt)
		_actua(dt, jx, j_alto)
	_dibuja()

func _actua(dt: float, jx: float, j_alto: float) -> void:
	var d := jx - x
	var llega := ajustes.cong_suelto_llega
	match modo:
		"sale":
			if _termino():
				_a("anda")
		"anda":
			hondo = move_toward(hondo, 0.0, 8.0 * dt)
			if absf(d) > 6.0:
				cara = 1 if d > 0.0 else -1
			if absf(d) > llega - 5.0:
				x += cara * (ajustes.cong_suelto_paso.y if tipo == "parado" else ajustes.cong_suelto_paso.x) * dt
			elif _espera <= 0.0:
				_pego = false
				_a("ataca")
				sonido.toca_en("grune", x, 0.6, TONO[tipo])
		"ataca":
			if not _pego and t >= PEGA:
				_pego = true
				if d * cara > -8.0 and d * cara < llega + 6.0 and j_alto < (30.0 if tipo == "parado" else 12.0):
					pega_a_josefa.emit(1, x)
			if _termino():
				_espera = randf_range(0.8, 1.5)
				_a("anda")

func _termino() -> bool:
	var a: Array = Datos.cuadros.anims["%s_%s" % [tipo, modo]]
	return t >= a[0] / a[1]

func ojos() -> Vector2:
	return Vector2.INF

func _dibuja() -> void:
	var a: Array = Datos.cuadros.anims["%s_%s" % [tipo, modo]]
	var v := 1.5 if tipo == "parado" and modo == "anda" else 1.0
	var i := int(t * a[1] * v)
	var k := "%s_%s_%d" % [tipo, modo, i % int(a[0]) if modo == "anda" else mini(int(a[0]) - 1, i)]
	var c := medida(k)
	poner(k, x - (c[2] - (EJE - c[4]) if cara < 0 else EJE - c[4]), Datos.PISO + 2.0 - SUELO + c[5], cara < 0, _golpe)
