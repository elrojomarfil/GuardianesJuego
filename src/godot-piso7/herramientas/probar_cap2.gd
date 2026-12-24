extends "res://herramientas/probar.gd"
## Fotos del Cap. 2.  godot --path . -s herramientas/probar_cap2.gd -- carpeta [pista|cabina|vueloN|vueloS|estadio]

func _corre(cual: String) -> void:
	await cuadros(5)
	j.hud.tactil = "tactil" in OS.get_cmdline_user_args()
	j.empezar_en_el_valle(2)
	await cuadros(10)
	j.hud.capitulo_t = 5.3
	await cuadros(20)
	j.hud._dialogo = []
	await call(cual)
	quit()

func pista() -> void:
	var p: Partida = j.partida
	p.vida = 60.0
	var a: Aerodromo = j.planta.pista
	for e in j.planta.enemigos:
		e.modo = "nada"
	en("piso", 2560)
	p.visto.nodriza = true
	await cuadros(40)
	await foto("p-llega")
	a._nave_t = 6.0
	p.bidon = true
	en("piso", 2690)
	await cuadros(60)
	await foto("p-bidon")
	a.usar()
	await cuadros(45)
	await foto("p-carga")
	await cuadros(70)
	j.hud._dialogo = []
	p.cargados = 2
	j.hud.limpio = true
	a.avioneta.con_piloto(true)
	a.arranco()
	for i in 14:
		await cuadros(22)
		if j.pieza.abierta() or a.fase == "pista":
			break
		await foto("p-anda%d" % i)
	j.pieza.cual = ""
	j._negro_meta = 0.0
	a.alineada()
	j.hud._dialogo = []
	j.hud.rumbo = {"hace": a._elige}
	await cuadros(30)
	await foto("p-elige")
	j.hud._va_para(-1)
	j.hud._dialogo = []
	for i in 7:
		await cuadros(26)
		await foto("p-sube%d" % i)

func cabina() -> void:
	var a: Aerodromo = j.planta.pista
	for e in j.planta.enemigos:
		e.modo = "nada"
	j.partida.cargados = 2
	en("piso", 2690)
	a._nave_t = 9.0
	await cuadros(20)
	a._subir()
	await cuadros(50)
	j.hud._dialogo = []
	await foto("c-sube")
	j.pieza.cabina.llave = true
	j.pieza.cabina.acel = true
	j.pieza.elegida = 3
	await cuadros(30)
	await foto("c-llave")
	a.fase = "pista"
	j.pieza.entrar("cabina")
	await cuadros(5)
	j.hud._dialogo = []
	await cuadros(10)
	await foto("c-pista")
	j.pieza.cabina.corrida = 1.0
	await cuadros(25)
	await foto("c-pista2")

func vueloN() -> void:
	await _vuela("N")

func vueloS() -> void:
	await _vuela("S")

## Recorre el viaje de a saltos, saca fotos y termina aterrizando y, aparte, cayendo.
func _vuela(a: String) -> void:
	j.volar(a)
	await cuadros(60)
	var u: Vuelo = j.vuelo
	var k := 0
	for d: float in [0.02, 0.2, 0.4, 0.55, 0.7, 0.82, 0.95]:
		u.dist = d * u.largo
		u.y = 80.0
		u.temp = 40.0 + d * 30.0
		u.manchas.limpiar_sangre()
		await cuadros(45)
		u.x = 90.0
		await foto("%s-%d" % [a, k])
		k += 1
	u.dist = u.pista.x - 60.0 - RUEDAS_ if u.pista != Vector2.INF else u._estadio() + 90.0
	u.y = 160.0
	u.v = 55.0
	for i in 5:
		await cuadros(22)
		await foto("%s-tierra%d" % [a, i])
	u.empezar(a, u.largo * 0.33)
	u.y = 140.0
	u.temp = 99.9
	u.bajo = 0.2
	u._se_prende()
	for i in 4:
		await cuadros(22)
		await foto("%s-cae%d" % [a, i])

## La llegada a la Ciudad y a la cancha, y el aterrizaje hasta que para.
func estadio() -> void:
	j.volar("N")
	await cuadros(60)
	var u: Vuelo = j.vuelo
	for d: float in [-2600.0, -2000.0, -1500.0, -1100.0, -800.0, -500.0, -300.0, -150.0]:
		u.dist = u._estadio() + d
		u.y = 70.0
		u.temp = 40.0
		u.x = 90.0
		await cuadros(8)
		await foto("E%d" % int(-d))
	u.y = 150.0
	u.v = 55.0
	u.dist = u._estadio() + 60.0
	for i in 6:
		await cuadros(45)
		await foto("E-tierra%d" % i)
	u.dist = u._estadio() + 500.0
	u.x = 60.0
	u.y = 150.0
	await cuadros(4)
	await foto("E-tierra6")

const RUEDAS_ := 150.0
