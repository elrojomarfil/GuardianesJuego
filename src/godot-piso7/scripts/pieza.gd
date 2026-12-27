class_name Pieza
extends Node3D
## Las piezas en primera persona: la de Josefa (con el apagón), la de Ramírez (con la pistola), la de Hernán (con la pizarra) y la de Espe (en el placard); y las casas del valle: la del Tomero, la de los vecinos y el galpón del fumigador; y la cabina de la avioneta (cabina.gd). En el Cap. 5, la farmacia del hospital, con quien atiende. Se elige una cosa con el
## dedo o la palanca, la linterna la alumbra y un menú corto dice qué se puede hacer. Modeladas en Blender: herramientas/modelar_piezas.py.

signal sale
signal lleva(insumo: String) ## de la farmacia del hospital

const COSAS := {
	"josefa": [["pzVentana", "Ventana"], ["pzTele", "Tele"], ["pzFoto", "Foto"], ["pzGuirnalda", "Lucecitas"], ["pzPlanta", "Potus"], ["pzBiblio", "Biblioteca"], ["pzVelador", "Velador"], ["pzCelu", "Celular"], ["pzCajon", "Mesa de luz"], ["pzCama", "Cama"]],
	"ramirez": [["vgPistola", "Pistola"], ["vgCargador", "Cargador"], ["vgHandy", "Handy"], ["vgPilas", "Linterna del vigilador"], ["vgFoto", "Foto"], ["vgPlanilla", "Planilla de turnos"], ["vgReloj", "Despertador"], ["vgVentana", "Ventana"], ["vgCama", "Cama"]],
	"hernan": [["hnPizarra", "Pizarra"], ["hnVentana", "Ventana"], ["hnLibros", "Biblioteca"], ["hnCompu", "Computadora"], ["hnCuaderno", "Cuaderno"], ["hnParciales", "Parciales"], ["hnTaza", "Taza"], ["hnCama", "Cama"], ["hnPapeles", "Carpeta"]],
	"espe": [["lcPlacard", "Placard"], ["lcCarpa", "Carpa"], ["lcDibujos", "Dibujos"], ["lcVentana", "Ventana"], ["lcCama", "Camita"], ["lcEstrellas", "Estrellitas"]],
	"tomero": [["radio", "Radio"], ["quinque", "Quinqué"], ["ventana", "Ventana"], ["foto", "Foto del abuelo"], ["calendario", "Calendario"], ["sombrero", "Sombrero del abuelo"], ["escopeta", "Escopeta"], ["dulces", "Frascos"], ["pala", "Pala"], ["mate", "Mate"], ["damajuana", "Damajuana"], ["mochila", "Mochila"]],
	"vecino": [["botiquin", "Botiquín"], ["fotoVecino", "Foto"], ["arañazos", "Arañazos"], ["ventanaRota", "Ventana rota"], ["alacena", "Alacena"], ["mapa", "Mapa"], ["nota", "Nota"], ["juguete", "Caballito"], ["mancha", "Mancha verde"]],
	"galpon": [["pizarron", "Pizarrón"], ["campera", "Campera de cuero"], ["fotoPiloto", "Foto"], ["tambor", "Tambor"], ["banco", "Banco de trabajo"], ["carta", "Carta de vuelo"], ["cartuchos", "Caja de cartuchos"], ["tractor", "Tractor"], ["baba", "Baba verde"], ["bidon", "Bidones de nafta"]],
	"farmacia": [["fmFarma", "Farmacéutica"], ["fmSuero", "Suero"], ["fmVendas", "Vendas"], ["fmCaja", "Caja"], ["fmHeladera", "Heladera"], ["fmRecetas", "Recetas"], ["fmVentana", "Ventana"]],
	"cabina": Cabina.COSAS}
const TITULO := {"josefa": "PIEZA DE JOSEFA", "ramirez": "PIEZA DE RAMÍREZ", "hernan": "PIEZA DE HERNÁN", "espe": "PIEZA DE ESPE", "tomero": "CASA DE TOMERO", "vecino": "CASA DE LOS VECINOS", "galpon": "GALPÓN DEL FUMIGADOR", "cabina": "CABINA DEL PUELCHE", "farmacia": "FARMACIA DEL HOSPITAL"}
const LUGAR := {"josefa": 3000.0, "ramirez": 4000.0, "hernan": 5000.0, "espe": 9000.0, "tomero": 10000.0, "vecino": 11000.0, "galpon": 12000.0, "cabina": 14000.0, "farmacia": 16000.0} ## dónde está el centro de cada una, lejos del piso
const VENTANA := {"josefa": Vector4(-108, 14, 174, 118), "ramirez": Vector4(90, -2, 80, 94), "hernan": Vector4(46, 2, 76, 84), "espe": Vector4(-160, 10, 68, 70), "tomero": Vector4(-150, 26, 70, 78), "vecino": Vector4(62, 20, 82, 88), "galpon": Vector4(62, -7, 76, 21), "cabina": Vector4(-600, -500, 1200, 700), "farmacia": Vector4(62, 0, 56, 34)}
const OJO_Y := {"josefa": 90.0, "ramirez": 60.0, "hernan": 72.0, "espe": 72.0, "tomero": 78.0, "vecino": 78.0, "galpon": 78.0, "cabina": 84.0, "farmacia": 80.0}
const DEL_VALLE := ["tomero", "vecino", "galpon"]
const FONDO := 240.0
const TECHO := -8.0
const LINTERNA_Z := -330.0
const SALIR := "salir"

var partida: Partida
var hud: Hud
var sonido: Sonido
var ajustes: Ajustes
var cual := "" ## una de las de COSAS, o ninguna
var elegida := 0
var menu: Array = [] ## [texto, qué hace]
var menu_i := 0
var corte := -1.0 ## segundos desde que empezó el apagón
var ojo := Vector3.ZERO
var _t := 0.0
var _mira := Vector3.ZERO ## hacia dónde alumbra la linterna, con un poco de inercia
var _antes := Vector2.ZERO
var _titila := 1.0
var cabina: Cabina
var _grupos := {}
var _sitio: Dictionary = (Datos.json("res://datos/piezas.json") as Dictionary).merged(Datos.json("res://datos/casas.json")).merged(Datos.json("res://datos/farmacia.json")).merged({"ckPista": Cabina.PISTA})

## Suma las piezas de un archivo (piezas o casas).
func armar(archivo: String, m: ShaderMaterial, guia: ShaderMaterial) -> void:
	for d: Dictionary in Piso.trae(archivo).grupos:
		var eje := Node3D.new()
		eje.position.x = LUGAR[d.pieza]
		add_child(eje)
		for par: Array in [[m, 1], [guia, 2]]:
			var n := MeshInstance3D.new()
			n.mesh = d.malla
			n.material_override = par[0]
			n.layers = par[1]
			eje.add_child(n)
		_grupos["%s/%s" % [d.pieza, d.tipo]] = eje

func entrar(a: String) -> void:
	cual = a
	elegida = 0
	menu = []
	_t = 0.0
	corte = -1.0
	if a == "cabina":
		cabina.entrar()
	_mira = _centro(0)
	_antes = Vector2.ONE # la palanca tiene que volver al medio antes de contar como un empujón

func abierta() -> bool:
	return cual != ""

func centro_x() -> float:
	return LUGAR[cual]

func cosas() -> Array:
	var l: Array = (COSAS[cual] as Array).filter(func(c: Array) -> bool: return not partida.tomado.get(c[0], false) and not (c[0] == "carta" and partida.mapa) and not (c[0] == "ckMapa" and not partida.mapa))
	return l + [[SALIR, "Salir"]]

func _centro(i: int) -> Vector3:
	var c: Array = cosas()[i]
	if c[0] == SALIR:
		return _mira if _mira != Vector3.ZERO else Vector3(0, 150, 60)
	var s: Array = _sitio[c[0]]
	var largo: float = s[5] - s[4]
	return Vector3((s[0] + s[2]) / 2.0, (s[1] + s[3]) / 2.0, s[4] + (largo * 0.6 if largo > 60.0 else 0.0)) # a una cama se le apunta al medio, no al borde

## Un punto de la pieza en la pantalla.
func proyecta(p: Vector3, ancho: float) -> Vector2:
	var o := Vector2(ancho / 2.0 + ojo.x, ojo.y)
	return o + (Vector2(ancho / 2.0 + p.x, p.y) - o) * 400.0 / (400.0 + p.z)

func recuadro(i: int, ancho: float) -> Rect2:
	var c: Array = cosas()[i]
	if c[0] == SALIR:
		return Rect2(8, 24 if cual == "cabina" else Datos.ALTO - 28, 52, 20) # en la cabina, arriba: abajo está el acelerador
	var s: Array = _sitio[c[0]]
	var r := Rect2(proyecta(Vector3(s[0], s[1], s[4]), ancho), Vector2.ZERO)
	for x: float in [s[0], s[2]]:
		for y: float in [s[1], s[3]]:
			for z: float in [s[4], s[5]]:
				r = r.expand(proyecta(Vector3(x, y, z), ancho))
	return r.intersection(Rect2(3, 3, ancho - 6, Datos.ALTO - 6))

func menu_caja(ancho: float) -> Rect2:
	var r := recuadro(elegida, ancho)
	var alto := menu.size() * 16.0 + 6.0
	var w := 0.0
	for m: Array in menu:
		w = maxf(w, hud.mide(m[0]))
	w += 26.0
	return Rect2(clampf(r.end.x + 4.0, 6.0, ancho - w - 6.0), clampf(r.position.y, 20.0, Datos.ALTO - alto - 30.0), w, alto)

func paso(dt: float, e: Dictionary, ancho: float) -> void:
	_t += dt
	_luces_de_la_pieza(dt)
	var foco := _centro(elegida)
	_mira = _mira.lerp(foco, minf(1.0, dt * 7.0))
	ojo = Vector3(lerpf(ojo.x, foco.x * 0.1 + sin(_t * 0.35) * 4.0, minf(1.0, dt * 2.2)), OJO_Y[cual] + sin(_t * 0.27) * 1.2, -400.0)
	var p: Vector2 = e.palanca
	var emp := Vector2i(signi(int(p.x > 0.6 and _antes.x <= 0.6)) - signi(int(p.x < -0.6 and _antes.x >= -0.6)), signi(int(p.y > 0.6 and _antes.y <= 0.6)) - signi(int(p.y < -0.6 and _antes.y >= -0.6)))
	_antes = p
	if cual == "cabina" and cabina.paso(dt, e):
		return
	if hud.hablando() or hud.tapado():
		return
	if cual == "josefa" and corte < 0.0 and not partida.apagado and _t > ajustes.apagon_solo:
		apagon()
	var toque: Vector2 = e.toque
	if not menu.is_empty():
		_paso_menu(e, emp, toque, ancho)
		return
	var l := cosas()
	elegida = mini(elegida, l.size() - 1)
	if emp != Vector2i.ZERO:
		elegida = posmod(elegida + (emp.x if emp.x != 0 else emp.y), l.size())
		sonido.toca("elige")
	var usa := -1
	if e.accion_toco:
		usa = elegida
	if toque.x >= 0.0: # gana la cosa más chica de las que están debajo del dedo
		var area := 1e9
		for i in l.size():
			var r := recuadro(i, ancho)
			if r.grow(4.0).has_point(toque) and r.get_area() < area:
				area = r.get_area()
				usa = i
	if e.atras:
		usa = l.size() - 1
	if usa < 0:
		return
	elegida = usa
	if l[usa][0] == SALIR:
		_salir()
		return
	sonido.toca("elige")
	menu = _acciones(l[usa][0])
	menu_i = 0
	if menu.size() == 1: # con una sola cosa para hacer, se hace
		_hace(0)

func _paso_menu(e: Dictionary, emp: Vector2i, toque: Vector2, ancho: float) -> void:
	if emp != Vector2i.ZERO:
		menu_i = posmod(menu_i + (emp.y if emp.y != 0 else emp.x), menu.size())
		sonido.toca("elige")
	if toque.x >= 0.0:
		var c := menu_caja(ancho)
		if c.has_point(toque):
			_hace(clampi(int((toque.y - c.position.y - 3.0) / 16.0), 0, menu.size() - 1))
		else:
			menu = []
	elif e.atras:
		menu = []
	elif e.accion_toco:
		_hace(menu_i)

func _hace(i: int) -> void:
	var f: Callable = menu[i][1]
	menu = []
	f.call()
	elegida = mini(elegida, cosas().size() - 1)

func _di(clave: String) -> Callable:
	return hud.decir.bind(clave)

func _salir() -> void:
	if cual == "josefa":
		if not partida.apagado:
			hud.decir("c3Espera" if corte >= 0.0 else "c3NoSalir")
			return
		if not partida.linterna:
			hud.decir("c3SinLinterna")
			return
	sale.emit()

## El apagón: la Ciudad se apaga de lejos hacia acá, y al final la pieza.
func apagon() -> void:
	if corte >= 0.0 or partida.apagado:
		return
	corte = 0.0
	menu = []
	sonido.toca("apagon")

func _luces_de_la_pieza(dt: float) -> void:
	_titila = 1.0
	if corte >= 0.0:
		var antes := corte
		corte += dt
		if corte > 1.4 and not partida.apagado:
			_titila = 0.2 if randf() < 0.5 else 1.0
		if corte >= 2.6 and not partida.apagado:
			partida.apagado = true
			sonido.toca("clic")
			sonido.musica("miedo")
		if antes < 3.8 and corte >= 3.8:
			hud.decir("c3Apagon")
	for i in 3:
		_ve("josefa/ciudad%d" % i, not partida.apagado and corte < 0.7 + i * 0.7)
	for g: String in ["velador", "tele", "guirnalda"]:
		_ve("josefa/" + g, not partida.apagado and _titila > 0.5)
	for g: String in ["vgPistola", "vgCargador", "vgPilas"]:
		_ve("ramirez/" + g, not partida.tomado.get(g, false))

	for g: String in ["escopeta", "mochila"]:
		_ve("tomero/" + g, not partida.tomado.get(g, false))
	_ve("tomero/dial", _radio_prendida())
	for g: String in ["botiquin", "mapa"]:
		_ve("vecino/" + g, not partida.tomado.get(g, false))
	for g: String in ["campera", "cartuchos"]:
		_ve("galpon/" + g, not partida.tomado.get(g, false))
	_ve("galpon/carta", not partida.mapa)
	_ve("galpon/bidon1", partida.bidones < 2)
	_ve("galpon/bidon2", partida.bidones < 1)
	for g: String in ["llaveSi", "llaveNo", "cebadorSi", "cebadorNo", "acelSi", "acelNo", "mapaCabina"]:
		_ve("cabina/" + g, cabina.se_ve(g))
	_ve("hernan/luzCompu", _titila_compu())
	for g: String in ["fmSuero", "fmVendas"]:
		_ve("farmacia/" + g, not partida.tomado.get(g, false))
	_ve("farmacia/parpadea", fmod(_t, 4.3) < 0.13 or fmod(_t, 11.0) < 0.12)
	_ve("espe/placardCerrado", not partida.hecho.get("placard", false))
	_ve("espe/placardAbierto", partida.hecho.get("placard", false))

func _radio_prendida() -> bool:
	return not partida.hecho.get("radioApagada", false)

## La lucecita de la computadora de Hernán, que se está quedando sin batería.
func _titila_compu() -> bool:
	return fmod(_t, 1.8) < 0.5

## El nodo donde se armó una pieza, para sumarle algo.
func eje_de(a: String) -> Node3D:
	return _grupos[a + "/fijo"]

func _ve(g: String, si: bool) -> void:
	if _grupos.has(g): # las casas del valle y las piezas del edificio se arman por separado
		(_grupos[g] as Node3D).visible = si

func ambiente() -> Vector3:
	if cual == "cabina":
		return Vector3(0.19, 0.21, 0.3)
	if cual in DEL_VALLE:
		return Vector3(0.17, 0.165, 0.21)
	if cual == "farmacia":
		return Vector3(0.105, 0.115, 0.135)
	if cual == "ramirez":
		return Vector3(0.07, 0.073, 0.115)
	if cual == "espe":
		return Vector3(0.066, 0.062, 0.1)
	if cual == "hernan":
		return Vector3(0.06, 0.068, 0.105)
	return Vector3(0.05, 0.053, 0.105) if partida.apagado else Vector3(0.2, 0.18, 0.26)

## Las luces sueltas: [lugar, alcance, color].
func luces() -> Array:
	if cual == "cabina":
		return cabina.luces()
	if cual == "tomero": # el quinqué, la vela, la luna y el dial
		var fl := 0.9 + 0.1 * sin(_t * 11.0 + sin(_t * 7.0))
		var v := 0.85 + 0.15 * sin(_t * 14.0 + 2.0)
		return [[Vector3(-98, 100, 50), 420.0, Vector3(2.7, 1.6, 0.74) * fl], [Vector3(160, 112, 200), 260.0, Vector3(2.0, 1.16, 0.52) * v], [Vector3(-115, 66, 205), 240.0, Vector3(0.24, 0.34, 0.6)], [Vector3(-134, 118, 34), 50.0, Vector3(0.7, 0.36, 0.12) * float(_radio_prendida())]]
	if cual == "farmacia": # la lámpara de querosén del mostrador, y la luna
		var fl := 0.92 + 0.08 * sin(_t * 9.0 + sin(_t * 6.0))
		return [[Vector3(100, 96, -78), 330.0, Vector3(2.5, 1.62, 0.8) * fl], [Vector3(60, 60, 110), 300.0, Vector3(0.9, 0.62, 0.36) * fl], [Vector3(-130, 66, 130), 170.0, Vector3(0.75, 0.62, 0.46) * fl], [Vector3(90, 18, 205), 240.0, Vector3(0.22, 0.34, 0.58)]]
	if cual == "vecino": # una vela que se consume, la luna y la baba
		var fl := 0.85 + 0.15 * sin(_t * 13.0) * sin(_t * 5.1)
		return [[Vector3(66, 108, 84), 400.0, Vector3(2.5, 1.45, 0.65) * fl], [Vector3(103, 60, 205), 260.0, Vector3(0.28, 0.38, 0.7)], [Vector3(-110, 168, 90), 130.0, Vector3(0.06, 0.42, 0.18) * (0.7 + 0.3 * sin(_t * 1.7))], [Vector3(-30, 170, -30), 130.0, Vector3(0.06, 0.42, 0.18) * (0.7 + 0.3 * sin(_t * 1.7))]]
	if cual == "galpon": # la lamparita y la chapa por donde entra la luna
		var fl := 0.92 + 0.08 * sin(_t * 23.0)
		return [[Vector3(-29, 52, 92), 460.0, Vector3(2.5, 2.1, 1.42) * fl], [Vector3(100, 10, 200), 260.0, Vector3(0.24, 0.34, 0.62)], [Vector3(-10, 170, 50), 130.0, Vector3(0.06, 0.4, 0.17) * (0.7 + 0.3 * sin(_t * 1.7))]]
	if cual == "ramirez":
		var p := 0.8 + 0.2 * sin(_t * 2.5)
		return [[Vector3(130, 60, 200), 200.0, Vector3(0.12, 0.16, 0.3)], [Vector3(150, 170, -30), 90.0, Vector3(0.06, 0.3, 0.13) * p]]
	if cual == "espe":
		return [[Vector3(-126, 50, 200), 210.0, Vector3(0.13, 0.15, 0.29)], [Vector3(0, 6, 120), 110.0, Vector3(0.05, 0.12, 0.04)]]
	if cual == "hernan": # la luna y, muy al sur, lo verde
		return [[Vector3(84, 50, 200), 210.0, Vector3(0.12, 0.15, 0.28)], [Vector3(70, 84, 225), 120.0, Vector3(0.03, 0.2, 0.09) * (0.75 + 0.25 * sin(_t * 1.6))], [Vector3(-84, 134, 84), 22.0, Vector3(0.5, 0.22, 0.04) * float(_titila_compu())]]
	var l := [[Vector3(-20, 80, 205), 230.0, Vector3(0.12, 0.13, 0.24)]]
	if not partida.apagado:
		l.append_array([[Vector3(160, 104, -8), 230.0, Vector3(1.5, 0.94, 0.48) * _titila], [Vector3(-146, 112, 66), 150.0, Vector3(0.4, 0.68, 1.3) * _titila * (0.9 + 0.1 * sin(_t * 17.0) * sin(_t * 5.3))], [Vector3(-20, 14, 205), 190.0, Vector3(0.8, 0.5, 0.28) * _titila]])
	return l

## La linterna sale de al lado de la vista, a la derecha, donde la tiene Josefa. Devuelve [x, y, ángulo, cuánto apunta hacia el fondo].
func linterna() -> Vector4:
	var o := Vector2(ojo.x + 46.0, ojo.y + 22.0)
	var d := _mira - Vector3(o.x, o.y, LINTERNA_Z)
	return Vector4(o.x, o.y, atan2(d.y, d.x), d.z / maxf(0.5, Vector2(d.x, d.y).length()))

# ---------- qué se puede hacer con cada cosa (como en el juego de siempre) ----------

func _acciones(c: String) -> Array:
	if cual == "cabina":
		return cabina.acciones(c)
	var a := partida.apagado
	match c:
		"pzVentana": return [["Mirar", _di("c3VentanaPost") if a else hud.decir.bind("c3VentanaPre", apagon)]]
		"pzTele": return [["Prender" if a else "Mirar", _di("c3TelePost" if a else "c3TelePre")]]
		"pzGuirnalda": return [["Mirar", _di("c3GuirPost" if a else "c3GuirPre")]]
		"pzVelador": return [["Prender" if a else "Mirar", func() -> void: sonido.toca("clic"); hud.decir("c3VeladorPost" if a else "c3VeladorPre")]]
		"pzCelu": return [["Mirar", _di("c3CeluPost" if a else "c3CeluPre")]]
		"pzCajon": return [["Abrir", _di("c3CajonVacioP") if partida.linterna else _di("c3CajonPre") if not a else _saca_linterna]]
		"pzCama": return [["Acostarse", _di("c3Cama")]]
		"vgPistola": return [["Tomar", _saca_pistola], ["Examinar", _di("c3PistolaVer")]]
		"vgCargador": return [["Tomar", _saca_cargador]]
		"vgPilas": return [["Sacarle las pilas", _saca_pilas]]
		"hnPizarra": return [["Mirar", _mira_pizarra]]
		"lcPlacard":
			if partida.hecho.get("placard", false):
				return [["Mirar", _di("c4PlacardVacio") if partida.espe else _con_espe]]
			return [["Abrir", _abre_el_placard], ["Escuchar", _di("c4Llanto")]]
		"lcCarpa": return [["Mirar adentro", _di("c4Carpa")]]
		"hnCuaderno": return [["Leer", func() -> void: sonido.toca("papel"); hud.decir("c3Cuaderno")]]
		"vgHandy": return [["Escuchar", _di("c3Handy")]]
	if cual == "farmacia":
		return _acciones_de_la_farmacia(c)
	if cual in DEL_VALLE:
		return _acciones_del_valle(c)
	if cual == "espe":
		return [["Examinar", _di("c4" + c.substr(2))]]
	return [["Examinar", _di("c3" + c[0].to_upper() + c.substr(1))]]

## Lo que hay en los estantes se puede llevar. Cuando no queda nada más, le dice de la otra farmacia, la del subsuelo.
func _acciones_de_la_farmacia(c: String) -> Array:
	match c:
		"fmFarma": return [["Hablar", _la_otra]]
		"fmSuero": return [["Llevar", _lleva.bind(c, "c5FarmaSuero")]]
		"fmVendas": return [["Llevar", _lleva.bind(c, "c5FarmaVendas")]]
		"fmCaja": return [["Mirar", hud.decir.bind("c5FarmaCaja", func() -> void: if not partida.visto.get("c5Abajo", false): _la_otra())]]
		"fmRecetas": return [["Leer", func() -> void: sonido.toca("papel"); hud.decir("c5FarmaRecetas")]]
	return [["Mirar", _di("c5Farma" + c.substr(2))]]

func _lleva(cosa: String, insumo: String) -> void:
	partida.tomado[cosa] = true
	lleva.emit(insumo)

func _la_otra() -> void:
	hud.decir("c5FarmaOtra" if partida.visto.get("c5Abajo", false) else "c5FarmaAbajo")
	partida.visto.c5Abajo = true

func _mira_pizarra() -> void:
	hud.pizarra = true
	if not partida.hecho.get("pizarra", false):
		partida.hecho.pizarra = true
		hud.decir("c3Pizarra")

## El placard se abre y ahí está Espe: se la ve de cerca mientras hablan.
func _abre_el_placard() -> void:
	partida.hecho.placard = true
	sonido.toca("puerta-abre")
	_con_espe()

func _con_espe() -> void:
	hud.de_cerca = true
	hud.decir("c4Espe", func() -> void:
		hud.de_cerca = false
		partida.espe = true
		hud.espe.vida = ajustes.e_vida
		hud.avisar("ESPE TE SIGUE")
		sonido.toca("agarra"))

func _saca_linterna() -> void:
	partida.linterna = true
	sonido.toca("agarra")
	sonido.toca("clic")
	hud.decir("c3Linterna")

func _saca_pistola() -> void:
	partida.tomado.vgPistola = true
	partida.pistola = true
	partida.armada = true
	partida.balas += ajustes.balas
	sonido.toca("agarra")
	sonido.toca("amartilla")
	hud.decir("c3Pistola")

func _saca_cargador() -> void:
	if not partida.pistola:
		hud.decir("c3CargadorSin")
		return
	partida.tomado.vgCargador = true
	partida.balas += ajustes.cargador
	sonido.toca("agarra")
	sonido.toca("amartilla")
	hud.decir("c3Cargador")

func _saca_pilas() -> void:
	partida.tomado.vgPilas = true
	partida.pilas += 1
	sonido.toca("agarra")
	hud.decir("c3PilasVigi")

# ---------- las casas del valle ----------

func _acciones_del_valle(c: String) -> Array:
	match c:
		"radio":
			if _radio_prendida():
				return [["Escuchar", _escucha_la_radio], ["Apagar", func() -> void: partida.hecho.radioApagada = true; sonido.toca("clic")]]
			return [["Prender", func() -> void: partida.hecho.radioApagada = false; hud.decir("radioOtra")]]
		"escopeta": return [["Tomar", _saca_escopeta], ["Examinar", _di("escopetaVer")]]
		"mochila": return [["Tomar", _saca.bind("mochila", "mochila", func() -> void: partida.mochila = true)], ["Examinar", _di("mochilaVer")]]
		"mapa": return [["Tomar", _saca_mapa if partida.mochila else _di("mapaSinMochila")], ["Examinar", _di("mapaVer")]]
		"botiquin": return [["Tomar", _saca.bind("botiquin", "botiquin", func() -> void: partida.botiquines += 1) if partida.mochila else _di("botiquinSinMochila")], ["Examinar", _di("botiquinVer")]]
		"nota": return [["Leer", func() -> void: sonido.toca("papel"); hud.decir("nota")]]
		"bidon": return [["Tomar", _saca_bidon], ["Examinar", _di("bidonVer")]]
		"campera": return [["Ponérsela", _saca_campera], ["Examinar", _di("camperaVer")]]
		"cartuchos": return [["Tomar", _saca_cartuchos if partida.escopeta else _di("cartuchosSin")]]
		"carta": return [["Tomar", func() -> void: partida.mapa = true; sonido.toca("papel"); hud.decir("carta")]]
		"pizarron": return [["Leer", _di(c)]]
		"ventana", "ventanaRota": return [["Mirar", _di(c)]]
		"juguete": return [["Examinar", func() -> void: partida.hecho.juguete = true; hud.decir(c)]] # en Tunuyán, el nene pregunta por él
	return [["Examinar", _di(c)]]

func _saca(que: String, dice: String, da: Callable) -> void:
	partida.tomado[que] = true
	da.call()
	sonido.toca("agarra")
	hud.decir(dice)

func _escucha_la_radio() -> void:
	hud.decir("radioOtra" if partida.hecho.get("radio", false) else "radio", func() -> void: partida.hecho.radio = true)

func _saca_escopeta() -> void:
	partida.tomado.escopeta = true
	partida.escopeta = true
	partida.con_escopeta = true
	partida.cartuchos += ajustes.escopeta_cartuchos
	sonido.toca("agarra")
	sonido.toca("amartilla")
	hud.decir("escopeta")

func _saca_mapa() -> void:
	partida.tomado.mapa = true
	partida.mapa = true
	sonido.toca("agarra")
	sonido.toca("papel")
	hud.decir("mapa", func() -> void: hud.mapa = true)

func _saca_bidon() -> void:
	if partida.bidon:
		hud.decir("bidonUno")
		return
	partida.bidones += 1
	partida.bidon = true
	if partida.bidones >= 2:
		partida.tomado.bidon = true
	sonido.toca("agarra")
	hud.decir("bidon2" if partida.bidones > 1 else "bidon")

func _saca_campera() -> void:
	partida.tomado.campera = true
	partida.campera = true
	sonido.toca("agarra")
	hud.decir("campera", func() -> void: hud.avisar("CAMPERA DE CUERO · %d %% MENOS DE DAÑO" % roundi(ajustes.campera * 100.0)))

func _saca_cartuchos() -> void:
	partida.tomado.cartuchos = true
	partida.cartuchos += ajustes.cartuchos_del_galpon
	sonido.toca("agarra")
	sonido.toca("amartilla")
	hud.decir("cartuchos")
