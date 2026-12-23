class_name Planta1
extends Planta
## El 1: el taller de don Rubén, donde están las llaves de servicio y el revólver. Se sube desde la planta baja.

const VENTANA := Vector4(118, 115, 56, 31)
const SUELTOS := [["lata", 176, 26, 0.0, Color8(184, 184, 190)], ["lata", 268, 24, 0.0, Color8(72, 122, 184)], ["caja", 412, -20, 0.5, Color8(166, 126, 82)], ["botella", 640, 14, 0.0, Color8(90, 60, 36)]]

var ruben: Poseido

func _init() -> void:
	numero = 1

func sueltos() -> Array:
	return SUELTOS

func _puebla() -> void:
	ruben = _pone_uno("ruben", "encargado", "piso", 364.0, 1, Vector2(44, 942), 220.0)
	ruben.murio.connect(func() -> void: j.despues(1.0, _di("c4RubenMuertoEspe" if j.partida.espe else "c4RubenMuerto")))

func giro(tipo: String) -> float:
	return 1.5 if tipo == "puertaB" and j.partida.puerta_1b else 0.0

func se_ve(tipo: String) -> bool:
	match tipo:
		"manojo": return not j.partida.llaves_servicio
		"cajon": return j.partida.revolver
		"cinta": return not j.partida.hecho.get("cinta", false)
	return true

func ventana() -> Vector4:
	return VENTANA

func limites() -> Vector2:
	return super() if j.partida.puerta_1b else Vector2(478, 890)

func luces(pone: Callable) -> void:
	pone.call(Vector3(890, 103, Datos.FONDO - 16.0), 150.0, Vector3(0.34, 1.5, 0.78) * j.ajustes.cartel_salida, 0.5)
	if j.partida.puerta_1b:
		pone.call(Vector3(334, 118, 50), 46.0, Vector3(0.5, 0.26, 0.07) * (0.8 + 0.2 * sin(j.tiempo * 2.0)), 0.1) # la radio
	if ruben.visible and ruben.vivo() and ruben.ojos() != Vector2.INF:
		pone.call(Vector3(ruben.ojos().x, ruben.ojos().y + 4.0, -4), 26.0, Vector3(0.05, 0.24, 0.1), 0.0)

func lugares() -> Array:
	var p := j.partida
	var hud := j.hud
	var l := [[580, "ASCENSOR", func() -> void: j.sonido.toca_en("ascensor", 580.0); hud.decir("c4Ascensor1")], [755, "1 A", func() -> void: j.sonido.toca("puerta-cerrada"); hud.decir("c4Uno1A")],
		[874, "SUBIR", _di("c4NoSubir1")], [898, "BAJAR", j.cambiar_piso.bind(0)]]
	if not p.puerta_1b:
		l.append([490, "1 B", _abre])
		return l
	l.append_array([[43, "PIEZA", _di("c4PiezaRuben")], [72, "CASCO", _di("c4Casco")], [146, "VENTANA", _di("c4Ventana5B")], [237, "BANCO", _di("c4Banco")], [301, "LLAVERO", _llavero], [334, "RADIO", _di("c4Radio")],
		[364, "CAJÓN", _cajon], [394, "MALVINAS", _di("c4Malvinas")], [426, "ESTANTE", _una_vez.bind("cinta", "c4Cinta", "c4EstanteVacio", func() -> void: pass)]])
	return l

func acomodar() -> void:
	_acomoda_poseidos()
	if not j.partida.puerta_1b:
		ruben.modo = "nada"
		ruben.visible = false

func llega(_de: int) -> void:
	if not j.partida.piso1:
		j.partida.piso1 = true
		j.luego(0.4, _di("c4Piso1"))

## Sale de una, sin charla: quién era se cuenta después.
func _abre() -> void:
	j.partida.puerta_1b = true
	j.sonido.toca("puerta-abre")
	j.sacudir(0.3)
	ruben.volver(true)
	ruben.cara = 1
	ruben.despertar()

func _llavero() -> void:
	if j.partida.llaves_servicio:
		j.hud.decir("c4Llavero")
	elif ruben.vivo():
		j.hud.decir("c4CajonRuben")
	else:
		j.hud.decir("c4ManojoVer", func() -> void: j.hud.elegir([["Agarrar", _agarra_llaves], ["Dejar", func() -> void: pass]]))

func _agarra_llaves() -> void:
	j.partida.llaves_servicio = true
	j.sonido.toca("agarra")
	j.hud.avisar("LLAVES DE SERVICIO")

func _cajon() -> void:
	var p := j.partida
	if ruben.vivo():
		j.hud.decir("c4CajonRuben")
	elif p.revolver:
		j.hud.decir("c4CajonVacio")
	else:
		p.revolver = true
		p.con_revolver = true
		p.armada = true
		p.pistola = true
		p.balas38 += j.ajustes.revolver_balas
		j.sonido.toca("agarra")
		j.sonido.toca("revolver-equipa")
		j.hud.decir("c4Revolver")
