extends "res://herramientas/probar.gd"
## Fotos de Tunuyán.  xvfb-run godot --path . -s herramientas/probar_tunuyan.gd -- carpeta [baja|camino|galope|doma|lugares|apie|tropilla|manada|puerta|tarde|patio|ocaso|cena|noche|radio|vuelta|portada|menu] [sinpaleta]

func _corre(cual: String) -> void:
	await cuadros(5)
	j.hud.tactil = "tactil" in OS.get_cmdline_user_args()
	if cual in ["portada", "menu"]:
		j.menu.tapado = false
		if cual == "portada":
			j._muestra(Tunuyan.CAPITULO)
		else:
			await cuadros(40)
			j.menu._elige(j.menu.items().size() - 1)
		await cuadros(180)
		await foto(cual)
		quit()
		return
	j.empezar_capitulo(Tunuyan.CAPITULO)
	await cuadros(60)
	j.hud.callar()
	j.hud.capitulo_t = -1.0
	j._negro = 0.0
	match cual:
		"baja":
			for x: float in [236.0, 420.0, 600.0]:
				j.josefa.px = x - 22.0
				await cuadros(70)
				await foto("baja-%d" % x)
				j.hud.callar()
		"camino": # entero, de a caballo
			j.partida.c8 = 1
			j.planta.acomodar()
			for i in 18:
				await _de_a_caballo(700.0 + i * 430.0, 100.0, 14)
				await foto("camino-%02d" % i)
		"lugares": # cada uno, al paso
			j.partida.c8 = 1
			j.planta.acomodar()
			j.hud.tactil = true
			for q: Array in Pueblo.LUGARES:
				await _de_a_caballo(q[0] - 60.0, 30.0, 50)
				await foto("lugar-%d" % q[0])
		"apie": # y lo mismo, bajándose
			j.partida.c8 = 1
			j.partida.escopeta = true
			j.planta.acomodar()
			j.hud.tactil = true
			for x: float in [Pueblo.ERMITA, Pueblo.BEBEDERO, Pueblo.PUESTO, Pueblo.ALMACEN, Pueblo.CAJONES, 4500.0, Pueblo.CARRO]:
				await _de_a_caballo(x - 30.0, 0.0, 3)
				j.planta._baja()
				j.josefa.px = x - 22.0
				await cuadros(60)
				_sigue_dialogo()
				await foto("apie-%d" % x)
				j.planta._montar()
				j.hud.callar()
				j.hud._tutorial = false
		"tropilla":
			j.partida.c8 = 1
			j.planta.acomodar()
			await _de_a_caballo(5900.0, 200.0, 1)
			j.hud.tactil = true
			j.hud._dedo_palanca = 5
			j.hud._palanca = Vector2(1, 0.1)
			for i in 10:
				await cuadros(22)
				await foto("tropilla-%02d" % i)
		"manada": # la despierta de un tiro y sale para el otro lado
			j.partida.c8 = 1
			j.planta.acomodar()
			j.partida.visto["lugar LA PLAZA"] = true
			await _de_a_caballo(4330.0, 0.0, 20)
			j.planta._tira()
			j.hud.tactil = true
			j.hud._dedo_palanca = 5
			j.hud._palanca = Vector2(-1, 0)
			for i in 8:
				await cuadros(26)
				await foto("manada-%02d" % i)
		"galope":
			j.partida.c8 = 1
			j.planta.acomodar()
			j.planta._x = 1130.0
			j.planta._v = 200.0
			for i in 12:
				if i == 2:
					j.planta._vy = j.ajustes.caballo_salta
					j.planta._y = 0.1
				if i == 6:
					j.planta._tira()
				await cuadros(9)
				await foto("galope-%02d" % i)
		"doma": # todo lo que hace el caballo, seguido; con --fixed-fps 60 queda a 20 cuadros por segundo
			j.partida.c8 = 1
			j.planta.acomodar()
			j.hud.tactil = true
			j.planta._mania_t = 0.3
			j.hud._dedo_palanca = 5
			for q in j.planta._van:
				q.x = -5000.0
			var n := 0
			for q: Array in [[0.0, 0.0, 170], [0.3, 0.0, 110], [0.55, 0.0, 90], [1.0, 0.0, 175], [-1.0, 0.0, 215], [1.0, 0.0, 170], [0.0, 0.0, 150], [0.0, 0.0, 6], [0.0, 0.0, 100]]:
				j.hud._palanca = Vector2(q[0], q[1])
				for i: int in q[2]:
					j.hud._salto = false
					if n % 3 == 0:
						await foto("doma-%04d" % n)
					else:
						await cuadros(1)
					n += 1
		"puerta":
			await _momento(27, 2)
			await foto("puerta")
			j.planta._golpea_la_puerta()
			await cuadros(110)
			await foto("puerta-abre")
		"tarde":
			await _momento(28, 10)
			for x: float in [80.0, 250.0, 430.0, 600.0]:
				j.josefa.px = x
				await cuadros(80)
				await foto("tarde-%d" % x)
				_sigue_dialogo()
		"patio", "ocaso":
			await _momento(28, 10)
			_sigue_dialogo()
			j.zona = "patio"
			if cual == "ocaso":
				j.planta._tarde = 140.0
			j.tomero.lleva = "cosa_tablas"
			var l := ["tablas", "lena", "agua", "comida", "nafta"]
			var i := 0
			for x: float in [1060.0, 1300.0, 1500.0, 1680.0, 1960.0, 2140.0]:
				j.josefa.px = x
				j.tomero.lleva = "cosa_" + l[i % 5]
				i += 1
				await cuadros(80)
				await foto("%s-%d" % [cual, x])
				_sigue_dialogo()
		"cena":
			await _momento(28, 11)
			await _serie("cena", 30, 60)
		"noche":
			j.partida.visto.tuCasa = {"tapas": [2, 1, 2], "lena": 1, "agua": 1, "comida": 1}
			await _momento(28, 12)
			var va := [330.0, 110.0, 540.0, 660.0, 250.0]
			for i in 26:
				j.josefa.px = va[(i / 3) % 5]
				j.partida.vida = 6.0
				await cuadros(110)
				await foto("noche-%02d" % i)
		"radio":
			j.partida.visto.tuCasa = {"tapas": [3, 2, 2], "lena": 1, "agua": 1, "comida": 1}
			await _momento(28, 13)
			await _serie("radio", 6, 60)
			j.planta._regalo()
			await cuadros(50)
			await foto("regalo")
			j.partida.c8 = 14
			j.zona = "patio"
			j.josefa.px = 1700.0
			await cuadros(60)
			await foto("bidon")
			j.josefa.px = 1910.0
			j.planta._montar()
			await _serie("chau", 5, 40)
		"vuelta":
			await _momento(27, 20)
			await _serie("vuelta", 12, 34)
	quit()

func _momento(lugar: int, n: int) -> void:
	j.partida.c8 = n
	j._llega_al_cap5(lugar)
	j._negro = 0.0
	await cuadros(30)

func _sigue_dialogo() -> void:
	if j.hud.hablando():
		var f: Callable = j.hud._al_terminar
		j.hud.callar()
		if f.is_valid():
			f.call()
	j.hud._tutorial = false

func _serie(n: String, cuantas: int, cada: int) -> void:
	for i in cuantas:
		await cuadros(cada)
		await foto("%s-%02d" % [n, i])
		if j.hud._letras > 10.0:
			_sigue_dialogo()

func _de_a_caballo(x: float, v: float, cuantos: int) -> void:
	var u := j.planta as Pueblo
	u._x = x
	u._v = v
	j.partida.vida = 6.0
	j.cam_x = u.foco() - j.ancho / 2.0
	await cuadros(cuantos)
