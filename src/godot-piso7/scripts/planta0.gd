class_name Planta0
extends Planta
## La planta baja: el hall, el mostrador, la puerta de calle y lo que vive en el ascensor. Se sale por la puerta de servicio, con la
## llave que está en el taller del primero.

const VENTANA := Vector4(28, 90, 116, 40)
const CLAUDIO := 668.0

var monstruo := Monstruo.new()
var _claudio := Dibujos.new()
var _columna: Node3D

func _init() -> void:
	numero = 0

func _puebla() -> void:
	monstruo.armar(j)
	add_child(monstruo)
	materiales.append(monstruo.material())
	monstruo.estado.connect(_paso_algo)
	_claudio.preparar("vecinos", preload("res://arte/vecinos.png"), preload("res://arte/vecinos-n.png"))
	add_child(_claudio)
	materiales.append(_claudio.material_override)
	var m := _claudio.medida("cuarenton_muerto_0")
	_claudio.empezar()
	_claudio.pone("cuarenton_muerto_0", CLAUDIO - m.x / 2.0, Datos.PISO - 21.0, 1.0, true)
	_claudio.listo()
	for g in _grupos:
		if g.tipo == "columna":
			_columna = g.nodo
			_columna.position.y = -Datos.PISO + 1.0 # gira sobre su base

func se_ve(tipo: String) -> bool:
	return tipo != "escombros" or monstruo.columna >= 1.0

func ventana() -> Vector4:
	return VENTANA

func muro() -> Vector4:
	return Vector4.ZERO

func luces(pone: Callable) -> void:
	pone.call(Vector3(890, 103, Datos.FONDO - 16.0), 150.0, Vector3(0.34, 1.5, 0.78) * j.ajustes.cartel_salida, 0.5)
	if monstruo.modo not in ["nada", "muerto"]:
		var k := 0.8 + 0.2 * sin(j.tiempo * 1.3)
		pone.call(Vector3(580, 150, Datos.FONDO - 20.0), 110.0, Vector3(0.16, 0.62, 0.3) * k, 0.4)

func ocupado() -> bool:
	return monstruo.modo in ["toma", "muere"]

func lugares() -> Array:
	var p := j.partida
	var m := monstruo
	var l := [[84, "PUERTA DE CALLE", _di("c4Tapada" if m.columna >= 1.0 else "c4CalleSinEspe" if m.vivo() else "c4Calle")], [CLAUDIO, "VECINO", _di("c4Claudio")], [235, "BUZONES", _di("c4Buzones")],
		[330, "MOSTRADOR", _di("c4Mostrador")], [755, "SERVICIO", _servicio]]
	l.append([890, "ESCALERA", _di("c4NoSubir") if p.ascensor != "muerto" else j.cambiar_piso.bind(1)])
	if m.modo == "muerto":
		l.append([580, "ASCENSOR", _di("c4AscensorMuerto")])
	return l

func brillos() -> Array:
	return monstruo.brillos()

func miedo_de_espe() -> float:
	return Monstruo.BOCA.x if monstruo.vivo() else INF

func tiro(p: Vector2, danio: int) -> bool:
	return monstruo.tiro(p, danio)

func paso(dt: float) -> void:
	monstruo.paso(dt, not j.josefa.quieta and j.josefa.viva())
	if _columna:
		_columna.rotation.z = PI / 2.0 * monstruo.columna * monstruo.columna
	if monstruo.modo in ["toma", "pelea", "muere"]:
		j.hud.jefe = float(maxi(0, monstruo.vida)) / j.ajustes.m_vida
		j.hud.jefe_nombre = "EL ASCENSOR"
		j.hud.jefe_nota = "" if monstruo.libre else "primero soltá a Espe"

func acomodar() -> void:
	match j.partida.ascensor:
		"muerto": monstruo.dejar_muerto()
		"vivo": _de_nuevo()
		_: monstruo.empezar()

func llega(_de: int) -> void:
	j.partida.hall = true
	if j.partida.ascensor == "nada":
		j.hud.decir("c4Lobby", func() -> void: j.despues(0.8, _se_la_lleva))

func _se_la_lleva() -> void:
	j.partida.ascensor = "vivo"
	monstruo.atacar()
	j.sonido.toca("portazo")
	j.sacudir(0.4)
	j.hud.avisar("ESPE: ¡JOSEFAAA!")

func _de_nuevo() -> void:
	monstruo.empezar()
	j.espe.en_el_aire = false
	j.despues(1.0, monstruo.atacar)

func vuelve() -> void:
	super()
	if j.partida.ascensor == "vivo":
		_de_nuevo()

func musica() -> String:
	return "ramirez" if j.partida.ascensor == "vivo" else super()

func _paso_algo(que: String) -> void:
	var hud := j.hud
	match que:
		"pelea":
			j.sonido.musica("ramirez")
			var pide := hud.avisar.bind("DISPARALE AL TENTÁCULO QUE LA TIENE")
			if j.partida.visto.get("tentaculo", false):
				pide.call()
			else:
				j.partida.visto.tentaculo = true
				hud.decir("c4Tentaculo", pide)
		"libre":
			hud.avisar("¡ESPE ESTÁ LIBRE!")
			j.despues(1.2, _di("c4Libre"))
		"muere":
			j.partida.ascensor = "muerto"
			j.sonido.musica(musica())

func _servicio() -> void:
	if monstruo.vivo():
		j.hud.decir("c4ServicioPelea" if monstruo.libre else "c4ServicioSinEspe")
	elif not j.partida.llaves_servicio:
		j.sonido.toca("puerta-cerrada")
		j.hud.decir("c4SinLlaves")
	else:
		j.sonido.toca("puerta-abre")
		j.hud.decir("c4Sale", j.fin_del_capitulo.bind(4))
