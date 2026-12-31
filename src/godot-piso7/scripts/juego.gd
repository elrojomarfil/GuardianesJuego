class_name Juego
extends Node
## El edificio de los Caps. 3 y 4: pone el piso que toca (planta7.gd, planta6.gd), lleva la pelea y reparte la luz a los shaders.
## Lo que Josefa tiene y lo que ya pasó está en partida; los diálogos salen de js.html (ver README.md).

const PLANTAS := {Valle.NUMERO: preload("res://scripts/valle.gd"), 7: preload("res://scripts/planta7.gd"), 6: preload("res://scripts/planta6.gd"), 5: preload("res://scripts/planta5.gd"), 1: preload("res://scripts/planta1.gd"), 0: preload("res://scripts/planta0.gd"),
	Cap5.CAMPAMENTO: preload("res://scripts/campamento.gd"), Cap5.CALLE: preload("res://scripts/calle.gd"), Cap5.HOSPITAL: preload("res://scripts/hospital.gd"), Cap5.VIAJE: preload("res://scripts/viaje.gd"),
	Cap6.CENTRO: preload("res://scripts/centro.gd"), Cap6.BASILICA: preload("res://scripts/basilica.gd"), Encuentro.NUMERO: preload("res://scripts/encuentro.gd"),
	Tunuyan.PUEBLO: preload("res://scripts/pueblo.gd"), Tunuyan.CASA: preload("res://scripts/casa.gd")}

## Los capítulos que se juegan en vista isométrica, cada uno en la escena de su carpeta.
const ISO := {1: "iso_valle", 2: "iso_valle", 3: "iso_edificio", 4: "iso_edificio", 5: "iso_cap5", 6: "iso_cap6", 7: "iso_cap7", 8: "iso_cap8", 9: "iso_nave", 10: "iso_sueno", 11: "iso_nodriza", Tunuyan.CAPITULO: "iso"}
## Los que tienen inventario: el mismo capítulo, con la mochila (iso_inventario/README.md). El sueño (10) no tiene.
const CON_INVENTARIO := {1: "tomero", 2: "tomero", 3: "josefa", 4: "josefa", 5: "cap5", 6: "cap6", 7: "cap7", 8: "cap8", 9: "cap9", 11: "cap11", Tunuyan.CAPITULO: "tunuyan"}
const ULTIMO_DE_COSTADO := 7 ## con ?costado la historia termina ahí, con el cruce de antes

signal termino(capitulo: int)

@export var ajustes: Ajustes

var ancho := 384.0 ## lo que se ve de ancho, en píxeles del juego (el alto es siempre 216)
var cam_x := 0.0
var tiempo := 0.0
var fogonazo := 0.0
var zona := "piso" ## en qué parte del piso está Josefa: el B y el pasillo ("piso"), o el A ("7A", "6A")
var planta: Planta ## el piso que está puesto
var plantas := {} ## los que ya se armaron: quedan como estaban
var escalera: Escalera ## se arma la primera vez que se usa
var bajada: Bajada ## la escalera larga, del 5 a la planta baja
var vuelo: Vuelo ## los dos viajes del Cap. 2
var portada: Portada ## el menú (solo si el juego entero corre acá)
var menu := Menu.new()
var paquetes := Paquetes.new()
var desde_el_menu := false ## el capítulo se eligió en la lista: no trae nada del anterior
var nena := Espe.new() ## Espe
var clara := Clara.new() ## su mamá, en el Cap. 5
var espe: Espe = nena ## la que acompaña: Espe a Josefa, Clara al Tomero
var perro := Perro.new()
var partida := Partida.new()
var josefa: Josefa ## a quien se maneja: Josefa, o el Tomero en los Caps. 1 y 2
var tomero := Tomero.new()
var escala := 3.0
var completo := RenderingServer.get_current_rendering_method() == "forward_plus" ## en PC o app: rebote en vivo, sombras de contacto y bordes suavizados

var _ojo := Vector3(192, 84, -400)
var _ojo_x := 0.0
var _ojo_y := 0.0
var _sacudon := 0.0
var _k := 1.0
var _medida := Vector2i.ZERO ## la ventana con la que se calculó el ancho
var pixel := true ## todo a un mismo tamaño de píxel y con la paleta de la escena. Con ?suave en la dirección, o -- suave, se ve como antes
var vp_pixel: SubViewport ## la imagen armada, a un píxel del juego
var vp_paleta: SubViewport ## la misma, con los colores de la paleta
var vp_resto: SubViewport ## los degradés de luz que la paleta aplana, en chico
var _pal: ShaderMaterial
var vp_velo: SubViewport ## el aire y los resplandores, juntos
var _velo: ShaderMaterial
var _armado: ShaderMaterial ## lleva el dibujo a la pantalla y le suma la luz (luces.gdshader)
var _pal_puesta: Array = [null]
var tecnicas := Tecnicas.new(self) ## reflejos, oclusión, relieve, ruido y sombras suaves, en las calles del centro
var _final: ShaderMaterial ## el del armado (final.gdshader)
var _negro := 1.0
var _negro_meta := 0.0
var _guarda_t := 0.0
var _mirando := 0 ## el capítulo marcado en la lista del menú
var _dijo_tierra := false
var _prox_ascensor := 5.0
var _mats: Array[ShaderMaterial] = [] ## los que están siempre: los protagonistas, el polvo, el aire
var _luz_de := {} ## lugar -> {"mats": sus materiales, "puesto": lo último que se les puso}. La clave null son los de _mats
var _vestidos := {} ## qué personajes y piezas ya tienen sus dibujos
var _cuadros := 0
var _acum := 0.0
var _lentos := 0
var _flojo := 0 ## cuántas veces seguidas dio lento
var _por_pasar: Array = [] ## [segundos que faltan, qué pasa]
var _clavado_t := 0.0 ## el instante en que todo se frena cuando un golpe pega fuerte
var _cerca := 1.0 ## el acercamiento de la cámara
var _cerca_meta := 1.0
var _cerca_en := Vector2(192, 150)
var _cayo_t := -1.0 ## hace cuánto cayó Josefa
var _tiene: Enemigo ## el que la tiene agarrada
var saliendo := "" ## de qué pieza acaba de salir
var _rendido: Ramirez ## el que está por rematar
var ramirez: Ramirez:
	get: return _planta(7).ramirez
var objetos: Objetos:
	get: return planta.objetos
var manchas: Manchas:
	get: return planta.manchas

@onready var vp_mundo: SubViewport = $Mundo
@onready var vp_guia: SubViewport = $Guia
@onready var vp_sil: SubViewport = $Siluetas
@onready var vp_aire: SubViewport = $Aire
@onready var vp_b1: SubViewport = $Brillo1
@onready var vp_b2: SubViewport = $Brillo2
@onready var cam: Camera3D = $Mundo/Camara
@onready var cam_guia: Camera3D = $Guia/Camara
@onready var ella: Josefa = $Edificio/Josefa
@onready var pieza: Pieza = $Edificio/Pieza
@onready var puente: Puente = $Puente
@onready var sonido: Sonido = $Sonido
@onready var brillos: Brillos = $Brillos
@onready var hud: Hud = $Hud
@onready var pantalla: ColorRect = $Pantalla

func _ready() -> void:
	randomize()
	if OS.has_feature("web") and hud.tactil:
		escala = 2.0
	if completo:
		_graficos_completos()
	brillos.juego = self
	_luz_de[null] = {"mats": _mats, "puesto": {}}
	sonido.ajustes = ajustes
	_arma_polvo()
	pieza.cabina = Cabina.new(self)
	ella.preparar("josefa", preload("res://arte/personajes.png"), preload("res://arte/personajes-n.png"), Color(0, 1, 0), vp_sil)
	tomero.name = "Tomero"
	tomero.preparar("tomero", null, null, Color(0, 1, 0), vp_sil)
	$Edificio.add_child(tomero)
	_une(ella)
	_une(tomero)
	for par: Array in [[nena, "Espe", "espe"], [clara, "Clara", "cap5"], [perro, "Perro", "cap5"]]:
		var q: SpriteMundo = par[0]
		q.name = par[1]
		q.set("j", self)
		q.preparar(par[2], null, null, Color(0, 1, 0), vp_sil)
		q.visible = false
		$Edificio.add_child(q)
		_mats.append(q.material_override)
	con(ella)
	_arma_imagen()
	pixel = not ("suave" in OS.get_cmdline_user_args() or OS.has_feature("web") and bool(JavaScriptBridge.eval("/[?&]suave/.test(location.search)")))
	if pixel:
		_arma_pixel()
	for n: Object in [pieza, hud, hud.mochila]:
		n.set("partida", partida)
		n.set("ajustes", ajustes)
	hud.pieza = pieza
	hud.espe = espe
	pieza.hud = hud
	pieza.sonido = sonido
	hud.mochila.sonido = sonido
	pieza.sale.connect(_sale_de_pieza)
	hud.toco.connect(_empieza)
	hud.cambia_arma.connect(_cambia_arma)
	hud.llama_al_perro.connect(func() -> void: planta.llama() if planta.llamado() != "" else perro.manda())
	hud.muestra_fps = false
	_mide()
	planta = Planta.new() # vacía: el primer piso se arma al empezar un capítulo
	planta.j = self
	$Edificio.add_child(planta)
	josefa.reiniciar(18.0)
	partida.vida = ajustes.vida
	partida.vidas = ajustes.vidas
	partida.bateria = ajustes.bateria
	puente.entra.connect(_entra)
	puente.musica.connect(func(si: bool) -> void:
		sonido.con_musica(si)
		if iso:
			iso.trae.musica = si
			if iso.son:
				iso.son.con_musica(si))
	puente.pausa.connect(func() -> void:
		if iso:
			iso.pausar()
		else:
			hud.pausar())
	costado = "costado" in OS.get_cmdline_user_args() or OS.has_feature("web") and bool(JavaScriptBridge.eval("/[?&]costado/.test(location.search)"))
	if puente.unido:
		hud.titulo = false
		hud.muestra_fps = false
	menu.hud = hud
	menu.hasta = _ultimo()
	hud.menu = menu
	add_child(menu)
	menu.cerrar()
	paquetes.hud = hud
	add_child(paquetes)
	paquetes.llego.connect(_llego_paquete)
	if puente.unido:
		paquetes.cuando_este(Paquetes.DE_COSTADO + 3, puente.listo) # adentro de js.html se juega solo el piso 7
		return
	termino.connect(_sigue)
	menu.empezo.connect(_primer_toque)
	menu.mira.connect(_muestra)
	menu.abre_lista.connect(func() -> void:
		for n: int in _ultimo(): # los lugares de los viajes; lo que se juega baja al elegirlo
			paquetes.pide(_lo_del_viaje(n + 1)))
	menu.eligio.connect(_eligio)
	menu.salteo.connect(func() -> void: portada.salta())
	abrir_portada()
	puente.listo()

## Conecta lo que hace uno de los protagonistas.
func _une(q: Josefa) -> void:
	q.partida = partida
	q.ajustes = ajustes
	q.sonido = sonido
	q.disparo.connect(_disparo)
	q.golpea.connect(_golpe)
	q.lastimada.connect(sacudir.bind(0.3))
	q.cayo.connect(_cayo)
	q.empuja.connect(_empujon)
	q.zafo.connect(func(dir: int, cuanto: float) -> void: _empujon(dir, cuanto, true))
	q.mordida.connect(_mordida)
	q.remato.connect(_remato)
	q.piso.connect(func(corre: bool) -> void: planta.pisa(josefa.centro(), corre))
	_mats.append(q.material_override)

## Cambia a quién se maneja.
func con(q: Josefa) -> void:
	josefa = q
	tomero.de_a_uno = false
	for otro: Josefa in [ella, tomero]:
		otro.partida = partida # el que acompaña en el Cap. 7 lleva la suya
		if otro != q:
			otro.visible = false
			otro.silueta.visible = false
	espe = clara if q == tomero else nena
	hud.espe = espe
	for otro: SpriteMundo in [nena, clara, perro]:
		otro.visible = false
		otro.silueta.visible = false
	hud.quien = q.quien()

func _empieza() -> void:
	if _cayo_t > 1.2:
		_vuelve()
	if hud.titulo or menu.abierto:
		_arranca({"entra": "inicio"})

# ---------- la portada y el paso de un capítulo a otro ----------

func en_portada() -> bool:
	return portada != null and menu.abierto

## Muestra la portada.
func abrir_portada() -> void:
	if portada == null:
		portada = Portada.new()
		$Edificio.add_child(portada)
		portada.armar(self)
		_suma_lugar(portada, portada.materiales)
	_limpia_todo()
	hud.soltar()
	hud.titulo = false
	partida.de_cero()
	partida.vida = ajustes.vida
	for q: Josefa in [ella, tomero]:
		q.partida = partida
	if vuelo:
		vuelo.visible = false
	portada.empezar()
	_mirando = 0
	paquetes.pide(_lo_de(int(_guardada().get("capitulo", 1))))
	paquetes.pide(_lo_del_viaje(1))
	menu.descubierta = bool(historia().get("tunuyan_visto", false)) or "tunuyan" in OS.get_cmdline_user_args()
	menu.puede_continuar = str(_guardada().get("nombre", ""))
	menu.de_las_camas = CAMAS.keys().filter(func(c: int) -> bool: return not _guardada(CAMAS[c][0]).is_empty()).map(func(c: int) -> Array: return [CAMAS[c][1], str(_guardada(CAMAS[c][0]).get("cuando", "")), "cama", c])
	menu.abrir()
	puente.jugando(false)
	if not menu.tapado:
		_suena_portada()

func _primer_toque() -> void:
	if not puente.en_la_pagina() and OS.has_feature("web") and hud.tactil: # en el celu, pantalla completa con el primer toque
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	if "pelea" in OS.get_cmdline_user_args(): # la prueba de pelea: derecho a la calle, sin pasar por la portada
		paquetes.cuando_este(Paquetes.DE_COSTADO + 5, _prueba_de_pelea)
		return
	if "plazoleta" in OS.get_cmdline_user_args(): # y la de la plazoleta: desde el viaje en la camioneta
		paquetes.cuando_este(Paquetes.DE_COSTADO + 5, _prueba_de_plazoleta)
		return
	portada.empezar()
	_suena_portada()

func _suena_portada() -> void:
	sonido.musica("menu")
	sonido.noche(true)

func _cierra_portada() -> void:
	hud.titulo = false
	if portada:
		portada.cerrar()
	menu.cerrar()
	puente.jugando(true)
	sonido.noche(false)

func _eligio(que: String, capitulo: int) -> void:
	if que in ["continuar", "cama"]:
		_negro_meta = 1.0
		luego(0.6, _continua if que == "continuar" else _vuelve_a_la_cama.bind(capitulo))
	else:
		paquetes.cuando_este(_lo_de(capitulo), func() -> void: # si falta bajar algo, espera en la torre
			if not paquetes.esta(_lo_del_viaje(capitulo)): # el lugar por el que pasa la cámara no llegó: derecho al capítulo
				_llego_al_capitulo(capitulo)
				return
			_arma_para_la_portada(capitulo)
			portada.viajar(capitulo, _llego_al_capitulo.bind(capitulo), que == "nueva"))

## Lleva la cámara al lugar de un capítulo de la lista (0: la torre). Si todavía no se bajó, va cuando llega.
func _muestra(capitulo: int) -> void:
	_mirando = capitulo
	if capitulo == 0 or paquetes.esta(_lo_del_viaje(capitulo)):
		_arma_para_la_portada(capitulo)
		portada.muestra(capitulo)

## Los lugares por los que pasa la cámara se arman antes de salir, así el viaje no se traba.
func _arma_para_la_portada(capitulo: int) -> void:
	capitulo = Portada.PRESTADO.get(capitulo, capitulo)
	if capitulo in [1, 2]:
		_planta(Valle.NUMERO)
	elif capitulo == 4:
		_planta(0)
	elif capitulo == 5:
		_planta(Cap5.CAMPAMENTO)
	elif capitulo == 6:
		_planta(Cap6.CENTRO)
	elif capitulo == 7:
		_planta(Encuentro.NUMERO)
	elif capitulo == Tunuyan.CAPITULO:
		_planta(Tunuyan.PUEBLO)

func _llego_paquete(_n: String) -> void:
	sonido.trae()
	if _mirando > 0 and en_portada() and not menu.eligiendo():
		_muestra(_mirando)

## Hace algo en cuanto se haya bajado lo que usa un capítulo. Si hay que esperar, se espera en negro.
func con_lo_de(capitulo: int, que: Callable) -> void:
	if not paquetes.esta(capitulo):
		_negro_meta = 1.0
	paquetes.cuando_este(capitulo, que)

## La cámara ya está en el lugar: el Cap. 1 de costado empieza ahí mismo, sin corte; los demás, con un fundido a negro.
func _llego_al_capitulo(capitulo: int) -> void:
	if capitulo == 1 and costado:
		_ojo_x = portada.ojo().x - ancho / 2.0
		empezar_capitulo(1)
		_negro = 0.0
		return
	_negro_meta = 1.0
	luego(0.45, empezar_capitulo.bind(capitulo))

## Empieza un capítulo de cero, con lo que se tiene a esa altura de la historia.
func empezar_capitulo(n: int) -> void:
	desde_el_menu = true
	match n:
		1, 2:
			empezar_en_el_valle(n)
		3:
			_cap3()
		4:
			partida.de_cero()
			if not costado:
				_abre_iso(4)
				return
			_cierra_portada()
			partida.de_dic({"vida": ajustes.vida, "vidas": ajustes.vidas, "bateria": ajustes.bateria, "linterna": true, "pistola": true, "barreta": true, "pilas": 1, "botiquines": 1, "llaves": true, "balas": 12,
				"apagado": true, "puerta_b": true, "puerta_a": true, "etapa": "muerto", "piso6": true, "puerta_6a": true, "visto": {"tutorial": true}})
			_limpia_todo()
			con(ella)
			_llega_por_la_escalera(5, 6)
		5:
			_cap5()
		6:
			_cap6()
		7:
			_cap7()
		8, 9, 10, 11:
			_cap_nuevo(n)
		Tunuyan.CAPITULO:
			_tunuyan()

func _cap3() -> void:
	partida.de_cero()
	if not costado:
		_abre_iso(3)
		return
	_arranca({"entra": "inicio", "vida": ajustes.vida, "vidas": ajustes.vidas, "bateria": ajustes.bateria, "titulo": true})

## Terminó un capítulo: viene el que sigue, o la portada.
func _sigue(n: int) -> void:
	desde_el_menu = false
	_anota_lo_de(n)
	match n:
		1:
			empezar_en_el_valle(2)
		2:
			if historia().destino == "S":
				con_lo_de(_lo_de(Tunuyan.CAPITULO), _tunuyan)
			else:
				con_lo_de(_lo_de(3), _cap3)
		Tunuyan.CAPITULO: # vuelve a la Ciudad, y la historia sigue donde estaba
			con_lo_de(_lo_de(3), _cap3)
		4:
			con_lo_de(_lo_de(5), _cap5)
		5:
			con_lo_de(_lo_de(6), _cap6)
		6:
			con_lo_de(_lo_de(7), _cap7)
		var q when q >= 7 and q < _ultimo():
			con_lo_de(_lo_de(n + 1), _cap_nuevo.bind(n + 1))
		_:
			_borra_guardada()
			_negro_meta = 0.0
			sonido.musica("")
			abrir_portada()

## Lo que un capítulo deja para los que vienen después.
func _anota_lo_de(n: int) -> void:
	var p := partida
	match n:
		1:
			_anota({"mapaVecinos": p.tomado.get("mapa", false), "caballito": p.hecho.get("juguete", false)})
		2:
			_anota({"destino": destino if destino else vuelo.destino if vuelo else "N", "cartuchos": p.cartuchos, "botiquines": p.botiquines, "campera": p.campera, "tunuyan": false, "vida": p.vida})
		Tunuyan.CAPITULO:
			_anota({"destino": "S", "tunuyan": true, "cartuchos": p.cartuchos, "botiquines": p.botiquines, "vida": p.vida})
		4:
			_anota({"rubia": p.hecho.get("rubiaSalvada", false), "balas": p.balas, "balas38": p.balas38, "revolver": p.revolver, "barreta": p.barreta, "pilas": p.pilas, "vendas": p.botiquines})
		5:
			_anota({"balasFal": p.balas_fal, "cartuchos5": p.cartuchos, "recortada": p.recortada, "perro": p.nombre_perro, "confianza": p.confianza})
		6:
			_anota({"balas386": p.balas38, "pilas6": p.pilas})
		7:
			_anota({"perro": p.nombre_perro, "confianza": p.confianza, "cartuchos5": p.cartuchos, "balasFal": p.balas_fal})

func _limpia_todo() -> void:
	_por_pasar.clear()
	_cayo_t = -1.0
	_tiene = null
	pieza.cual = ""
	_cerca_meta = 1.0
	_negro_meta = 0.0
	hud.avisar("")
	hud.limpiar()
	espe.visible = false
	perro.visible = false
	perro.silueta.visible = false
	tomero.lleva = ""
	for q: Escalera in [escalera, bajada]:
		if q:
			q.visible = false

# ---------- lo que queda guardado ----------

const ARCHIVO := "user://partida.json" ## se pisa sola a cada rato; en la web user:// queda en el navegador de cada uno
## Las que se guardan durmiendo, por capítulo: Tomero en el campamento y Josefa en la basílica. A cada una solo la pisa volver a dormir ahí.
const CAMAS := {5: ["user://campamento.json", "VOLVER AL CAMPAMENTO"], 6: ["user://basilica.json", "VOLVER A LA BASÍLICA"]}

## Guarda dónde va: al empezar un capítulo y cada vez que se llega a un piso. estado: lo que da la escena isométrica para seguir desde ahí.
func _guarda(capitulo: int, piso: int, de: int, estado := {}) -> void:
	if puente.unido or "pelea" in OS.get_cmdline_user_args() or "plazoleta" in OS.get_cmdline_user_args(): # las pruebas no pisan la partida guardada
		return
	paquetes.pide(_lo_de(capitulo))
	if capitulo == 2 and partida.tomado.get("mapa", false):
		paquetes.pide(_lo_de(Tunuyan.CAPITULO))
	paquetes.pide(_lo_de(3 if capitulo == Tunuyan.CAPITULO else mini(capitulo + 1, _ultimo()))) # lo que viene se va bajando mientras se juega
	_escribe(ARCHIVO, _como_va(capitulo, piso, de) if estado.is_empty() else _como_va_iso(capitulo, estado))

func _escribe(donde: String, d: Dictionary) -> bool:
	var f := FileAccess.open(donde, FileAccess.WRITE)
	return f != null and f.store_string(JSON.stringify(d))

func _como_va(capitulo: int, piso: int, de: int) -> Dictionary:
	return {"capitulo": capitulo, "piso": piso, "de": de, "partida": partida.a_dic(),
			"nombre": "TUNUYÁN · " + ("LA CASA" if piso == Tunuyan.CASA else "EL PUEBLO") if capitulo == Tunuyan.CAPITULO else "CAPÍTULO %d" % capitulo + ("" if capitulo < 3 else " · " + ["CAMPAMENTO", "LA CALLE", "HOSPITAL", "LA CAMIONETA", "EL CENTRO", "LA BASÍLICA", "SAN MARTÍN"][piso - Cap5.CAMPAMENTO] if capitulo >= 5 else " · PLANTA BAJA" if piso == 0 else " · PISO %d" % piso)}

func _como_va_iso(capitulo: int, estado: Dictionary) -> Dictionary:
	return {"capitulo": capitulo, "piso": 0, "de": 0, "partida": partida.a_dic(), "iso": estado, "nombre": "CAPÍTULO %d" % capitulo + (" · " + str(estado.donde) if estado.has("donde") else "")}

## Guarda donde se durmió (la cama del campamento, las frazadas de la basílica), aparte de la que se pisa sola: así se puede volver aunque después se pruebe otro capítulo.
## Lleva también lo que pasó en los capítulos de antes. Si el navegador no deja guardar (en incógnito, por ejemplo), devuelve que no.
func guardar_en_la_cama(capitulo := 5) -> bool:
	guardar_cap5(planta.numero)
	return _a_la_cama(capitulo, _como_va(capitulo, planta.numero, planta.numero))

func _a_la_cama(capitulo: int, como: Dictionary) -> bool:
	var t := Time.get_datetime_dict_from_system()
	var pudo := _escribe(CAMAS[capitulo][0], como.merged({"cuando": "GUARDADA EL %d/%d A LAS %d:%02d" % [t.day, t.month, t.hour, t.minute], "historia": historia()}))
	puente.cuidar_lo_guardado()
	return pudo and OS.is_userfs_persistent()

func _guardada(donde := ARCHIVO) -> Dictionary:
	if not FileAccess.file_exists(donde):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(donde))
	if not (d is Dictionary and d.has("partida")):
		return {}
	if int(d.get("capitulo", 0)) == 8 and str(d.get("nombre", "")).begins_with("TUNUYÁN"): # cuando los capítulos eran siete, Tunuyán era el 8
		d.capitulo = Tunuyan.CAPITULO
	return d

func _borra_guardada() -> void:
	if FileAccess.file_exists(ARCHIVO):
		DirAccess.remove_absolute(ARCHIVO)

## Sigue desde lo último guardado.
func _continua() -> void:
	con_lo_de(_lo_de(int(_guardada().get("capitulo", 1))), func() -> void: _retoma(_guardada()))

## Sigue desde donde se durmió en ese capítulo.
func _vuelve_a_la_cama(capitulo: int) -> void:
	var d := _guardada(CAMAS[capitulo][0])
	_anota(d.get("historia", {}))
	con_lo_de(_lo_de(capitulo), _retoma.bind(d))

func _retoma(d: Dictionary) -> void:
	var n := int(d.get("capitulo", 1))
	var piso := int(d.get("piso", 0))
	desde_el_menu = false
	if d.is_empty():
		empezar_capitulo(1)
	elif not costado and n != Tunuyan.CAPITULO:
		partida.de_cero()
		partida.de_dic(d.partida)
		_abre_iso(n, d.iso if d.has("iso") else _lo_viejo(n, piso, int(d.get("de", 0))))
	elif n == 1 or d.has("iso"): # lo guardado en la isométrica no dice en qué lugar de la de costado está: el principio del capítulo
		empezar_capitulo(n if n == Tunuyan.CAPITULO else mini(n, _ultimo()))
	elif n == 2:
		partida.de_cero()
		partida.de_dic(d.partida)
		empezar_en_el_valle(2, true)
	elif n >= 5:
		partida.de_cero()
		partida.de_dic(d.partida)
		partida.vida = maxf(partida.vida, ajustes.vida * 0.5)
		if n == 5:
			_al_cap5(piso)
		elif n == 6:
			_al_cap6(piso)
		elif n == Tunuyan.CAPITULO and costado:
			_al_cap5(piso)
		elif n == Tunuyan.CAPITULO:
			_abre_iso(n, partida.visto.get("tuIso", {"va": _de_costado_a_iso(piso, partida.c8)}))
		else:
			_al_cap7()
	elif n == 3 and int(d.de) == piso: # el principio del Cap. 3
		empezar_capitulo(3)
	else:
		partida.de_cero()
		var p: Dictionary = d.partida
		p.vida = maxf(float(p.vida), ajustes.vida * 0.5) # nunca se vuelve casi sin vida
		p.merge({"entra": "escalera", "piso": piso, "de": int(d.de)}, true)
		_arranca(p)

## Desde el juego: el principio del capítulo o la vuelta por la escalera.
func _entra(d: Dictionary) -> void:
	hud.soltar()
	hud.titulo = false
	_negro = 1.0
	sonido.con_musica(d.get("musica", true))
	_arranca(d)

func _arranca(d: Dictionary) -> void:
	partida.de_dic(d)
	_cierra_portada()
	_limpia_todo()
	if vuelo:
		vuelo.visible = false
	con(ella)
	if d.get("entra", "") == "escalera":
		_llega_por_la_escalera(int(d.get("piso", 7)), int(d.get("de", 6)))
		return
	for n: int in plantas: # de cero: lo que se movió o se manchó vuelve a su lugar
		plantas[n].manchas.limpiar_sangre()
		plantas[n].objetos.reiniciar()
	poner_piso(7)
	zona = "piso"
	josefa.reiniciar(18.0)
	sonido.musica("miedo" if partida.apagado else "")
	pieza.entrar("josefa")
	_guarda(3, 7, 7)
	if d.get("titulo", false):
		titulo_de_capitulo(3, "MIEDO A LA\nOSCURIDAD", hud.decir.bind("c3Intro"))
	else:
		luego(0.8, hud.decir.bind("c3Intro"))

## Empieza el Cap. 1 o el 2, con el Tomero en el valle.
func empezar_en_el_valle(capitulo: int, guardada := false) -> void:
	destino = ""
	if not costado:
		if desde_el_menu:
			partida.de_cero()
		_abre_iso(capitulo)
		return
	_cierra_portada()
	_limpia_todo()
	if vuelo:
		vuelo.visible = false
	con(tomero)
	var valle: Valle = _planta(Valle.NUMERO)
	if not tomero.gira.is_connected(valle._gira):
		tomero.gira.connect(valle._gira)
		tomero.media_vuelta.connect(valle._media_vuelta)
		tomero.sin_cartuchos.connect(func() -> void:
			if not tomero.con_fal():
				hud.avisar("SIN CARTUCHOS · A LOS PUÑOS"))
	poner_piso(Valle.NUMERO)
	zona = "piso"
	_negro_meta = 0.0
	(planta as Valle).empezar(capitulo, guardada)
	_guarda(capitulo, 0, 0)

# ---------- el Cap. 5 ----------

const HISTORIA := "user://historia.json"

## Lo que pasó en los capítulos de Tomero y vuelve a importar en el 5, aunque en el medio se juegue con Josefa.
func historia() -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(HISTORIA)) if FileAccess.file_exists(HISTORIA) else null
	return d if d is Dictionary else {}

## Si se llevó el mapa de los vecinos cuando pasó por el Cap. 1. Si nunca lo jugó, no.
func con_mapa() -> bool:
	return bool(historia().get("mapaVecinos", historia().get("destino", "N") == "S"))

func _anota(d: Dictionary) -> void:
	var todo := historia().merged(d, true) # se lee antes de abrirlo: al abrirlo para escribir queda vacío
	var f := FileAccess.open(HISTORIA, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(todo))

## El Cap. 5 desde el principio, con lo que a Tomero le quedó del 2.
func _cap5() -> void:
	var h := historia()
	partida.de_cero()
	if not costado:
		_abre_iso(5, {"desde": 30, "cartuchos": int(h.get("cartuchos", 0))})
		return
	partida.de_dic({"vida": clampf(float(h.get("vida", ajustes.cap5_vida)), 2.0, ajustes.vida), "vidas": ajustes.vidas, "escopeta": true, "mochila": true, "campera": bool(h.get("campera", false)), "cartuchos": clampi(int(h.get("cartuchos", ajustes.cap5_cartuchos)), ajustes.cartuchos_minimos, ajustes.cap5_cartuchos + 4), "botiquines": maxi(1, int(h.get("botiquines", 1)))})
	_al_cap5(Cap5.CAMPAMENTO)
	(planta as Campamento).empezar()

func _al_cap5(n: int) -> void:
	_cierra_portada()
	_limpia_todo()
	if vuelo:
		vuelo.visible = false
	con(tomero)
	if not tomero.sin_cartuchos.is_connected(_se_quedo_sin):
		tomero.sin_cartuchos.connect(_se_quedo_sin)
	_llega_al_cap5(n)

## Tomero solo en la calle del Cap. 5, donde lo rodean tres (prueba_pelea.gd). Con "dibujada", con los dibujos de antes, para comparar.
func _prueba_de_pelea() -> void:
	partida.de_cero()
	partida.de_dic({"vida": ajustes.vida, "vidas": ajustes.vidas, "mochila": true, "botiquines": 2, "c5": 12, "visto": {"c5Cuadra": 3, "c5Pelea": true}})
	ajustes.pelea_3d = "dibujada" not in OS.get_cmdline_user_args()
	_al_cap5(Cap5.CALLE)
	tomero.px = PruebaPelea.X
	var calle := planta as Calle
	calle.prueba = PruebaPelea.new(calle)
	calle.prueba.vacia()

## Desde el viaje: chocan contra la plazoleta y se la recorre (plazoleta.gd).
func _prueba_de_plazoleta() -> void:
	partida.de_cero()
	partida.de_dic({"vida": ajustes.vida, "vidas": ajustes.vidas, "escopeta": true, "cartuchos": 8, "mochila": true, "botiquines": 2, "fal": true, "con_fal": true, "balas_fal": 20, "c5": 10})
	_al_cap5(Cap5.CALLE)

func _se_quedo_sin() -> void:
	if tomero.con_fal():
		hud.avisar("SIN BALAS EN EL FAL")

func _llega_al_cap5(n: int) -> void:
	poner_piso(n)
	(planta as Cap5).pone_al_llegar()
	planta.manchas.limpiar_sangre()
	_negro_meta = 0.0
	sonido.musica(planta.musica())
	guardar_cap5(n)

## Pasa a otro lugar del capítulo, en ese momento de la historia (partida.c5 o c6).
func va_a_cap5(n: int, momento: int) -> void:
	_negro_meta = 1.0
	sonido.toca("puerta-abre")
	luego(0.6, func() -> void:
		if n >= Tunuyan.PUEBLO:
			partida.c8 = momento
		elif n >= Encuentro.NUMERO:
			partida.c7 = momento
		elif n >= Cap6.CENTRO:
			partida.c6 = momento
		else:
			partida.c5 = momento
		hud.soltar()
		_ojo_x = 0.0
		_llega_al_cap5(n))

func guardar_cap5(n: int) -> void:
	_guarda(Tunuyan.CAPITULO if n >= Tunuyan.PUEBLO else 7 if n >= Encuentro.NUMERO else 6 if n >= Cap6.CENTRO else 5, n, n)

# ---------- el Cap. 6 ----------

## El Cap. 6 desde el principio, con lo que a Josefa le quedó del 4. Si no se jugó, lo de siempre, y la rubia está a salvo.
func _cap6() -> void:
	var h := historia()
	partida.de_cero()
	partida.de_dic({"vida": ajustes.vida, "vidas": ajustes.vidas, "bateria": ajustes.bateria, "linterna": true, "pistola": true, "armada": true, "espe": true, "barreta": bool(h.get("barreta", true)), "revolver": true, # si no lo encontró en el 1, lo tiene igual: en la basílica le deja la pistola al fraile
		"balas": clampi(int(h.get("balas", 12)), ajustes.cap6_balas.x, ajustes.cap6_balas.y), "balas38": clampi(int(h.get("balas38", 4)), 0, 12), "pilas": clampi(int(h.get("pilas", 1)), 0, 3), "botiquines": clampi(int(h.get("vendas", 0)), 0, 3), "hecho": {"rubiaSalvada": bool(h.get("rubia", true))}})
	if not costado:
		_abre_iso(6)
		return
	_al_cap6(Cap6.CENTRO)
	(planta as Centro).empezar()

func _al_cap6(n: int) -> void:
	_cierra_portada()
	_limpia_todo()
	if vuelo:
		vuelo.visible = false
	con(ella)
	_llega_al_cap5(n)

# ---------- el Cap. 7 ----------

## El Cap. 7: primero Josefa y después Tomero. De costado sigue el de antes: se elige con quién, y cada uno trae lo que le quedó del suyo (el 5 o el 6).
func _cap7() -> void:
	partida.de_cero()
	if not costado:
		_abre_iso(7)
		return
	partida.c7 = Encuentro.ELIGE
	_cierra_portada()
	_limpia_todo()
	con(tomero)
	poner_piso(Encuentro.NUMERO)
	zona = "piso"
	josefa.reiniciar(Encuentro.ESQUINA)
	cam_x = Encuentro.ESQUINA - ancho / 2.0
	sonido.musica("")
	hud.avisar("¿CON QUIÉN SEGUÍS?", true)
	hud.elegir([["TOMERO", _elige_con.bind("tomero")], ["JOSEFA", _elige_con.bind("josefa")]])

func _elige_con(quien: String) -> void:
	hud.avisar("")
	_negro_meta = 1.0
	luego(0.5, func() -> void:
		var h := historia()
		var a := ajustes
		partida.de_cero()
		partida.de_dic({"con_quien": quien, "vida": a.vida, "vidas": a.vidas, "bateria": a.bateria, "linterna": quien == "josefa", "mochila": true, "botiquines": 2, "espe": true, "clara": true, "barreta": true,
			"nombre_perro": h.get("perro", "") if h.get("perro", "") else "Perro", "confianza": maxf(0.5, float(h.get("confianza", 0.6))), "campera": bool(h.get("campera", false)),
			"escopeta": quien == "tomero", "recortada": quien == "tomero" and bool(h.get("recortada", false)), "cartuchos": clampi(int(h.get("cartuchos5", a.cap7_cartuchos)), 3, 10), "fal": quien == "tomero", "con_fal": quien == "tomero", "balas_fal": clampi(int(h.get("balasFal", a.cap7_fal)), a.cap7_fal, 24),
			"armada": quien == "josefa", "revolver": quien == "josefa", "con_revolver": quien == "josefa", "balas38": clampi(int(h.get("balas386", a.cap7_balas)), a.cap7_balas, 40), "pilas": clampi(int(h.get("pilas6", 1)), 0, 3)})
		_al_cap7()
		(planta as Encuentro).empezar())

func _al_cap7() -> void:
	_cierra_portada()
	_limpia_todo()
	if vuelo:
		vuelo.visible = false
	con(tomero if partida.con_quien == "tomero" else ella)
	_llega_al_cap5(Encuentro.NUMERO)

## Los que existen solo en vista isométrica: del 8 en adelante. Lo que llevan de un capítulo a otro lo leen de historia().
func _cap_nuevo(n: int) -> void:
	partida.de_cero()
	_abre_iso(n)

# ---------- Tunuyán ----------

## La misión escondida, entre el 2 y el 3, con lo que traía en la avioneta. Se llega volando al sur, y al sur se vuela solo con el mapa de los vecinos.
func _tunuyan() -> void:
	var h := historia()
	_anota({"tunuyan_visto": true})
	partida.de_cero()
	partida.de_dic({"vida": ajustes.vida, "vidas": ajustes.vidas, "escopeta": true, "con_escopeta": true, "mochila": true, "mapa": true, "campera": bool(h.get("campera", false)),
		"cartuchos": clampi(int(h.get("cartuchos", ajustes.tunuyan_llega)), ajustes.tunuyan_llega, ajustes.tunuyan_llega + 6), "botiquines": maxi(1, int(h.get("botiquines", 1)))})
	if not costado:
		_abre_iso(Tunuyan.CAPITULO)
		return
	_al_cap5(Tunuyan.PUEBLO)
	(planta as Pueblo).empezar()

# ---------- los capítulos en vista isométrica (cada uno en su carpeta: ver ISO) ----------
# Cada uno es otra escena, con su cámara, sus botones y su dibujo a la medida de la pantalla. Mientras está abierta, todo lo de acá duerme.

var iso: Node ## la escena abierta, o nada
var iso_cap := 0 ## qué capítulo se está jugando ahí
var destino := "" ## adónde voló en el Cap. 2 isométrico
var costado := false ## con ?costado se juega todo como antes, visto de costado
var _dormidos := {} ## SubViewport -> cómo se dibujaba

## El último capítulo de la historia.
func _ultimo() -> int:
	return ULTIMO_DE_COSTADO if costado else Menu.CAPITULOS.size()

## Qué hay que tener bajado para empezar ese capítulo.
func _lo_de(capitulo: int) -> int:
	return _lo_del_viaje(capitulo) if costado else capitulo

## Y para que la cámara de la portada viaje hasta su lugar, que sigue siendo el de costado.
func _lo_del_viaje(capitulo: int) -> int:
	return Portada.PRESTADO.get(capitulo, capitulo) + Paquetes.DE_COSTADO

## Las partidas guardadas en el Tunuyán de costado siguen en el mismo momento de la historia.
func _de_costado_a_iso(piso: int, c8: int) -> int:
	if piso != Tunuyan.CASA:
		return 15 if c8 >= 20 else -1
	return 13 if c8 >= 13 else 12 if c8 >= 11 else 10

## Una partida guardada cuando se jugaba de costado: el lugar equivalente. "desde" son los puntos de partida de cada escena (empieza_en).
func _lo_viejo(n: int, piso: int, de: int) -> Dictionary:
	var p := partida
	if n == 3:
		return {} if not p.piso6 and piso == 7 or de == piso else {"desde": 5, "lleva": _lleva_josefa()}
	if n == 4:
		var k := 11 if p.piso1 else 10 if p.hall or piso < 5 else 8 if p.espe else 7
		return {"desde": k, "lleva": _lleva_josefa(), "tiene": {"rubia": true} if p.hecho.get("rubiaSalvada", false) else {}}
	if n == 5:
		var d := {"cartuchos": p.cartuchos, "balas": p.balas_fal}
		if piso == Cap5.CAMPAMENTO:
			d.desde = 31 if p.c5 >= 8 else 30
		elif piso == Cap5.VIAJE:
			d.desde = 40
		elif piso == Cap5.HOSPITAL:
			d.desde = 10 if p.c5 <= 20 else 11 if p.c5 == 21 else 13
		else:
			d.desde = {10: 6, 11: 0, 12: 2, 13: 3, 30: 5, 31: 5, 32: 5, 33: 5}.get(p.c5, 0)
		return d
	if n == 6:
		if piso == Cap6.BASILICA:
			return {"desde": 20 + clampi(p.c6 - 10, 0, 4)}
		return {"desde": 13 if p.c6 >= 20 else 11 if p.c6 == 2 else 0}
	return {}

func _lleva_josefa() -> Dictionary:
	return {"balas": partida.balas, "balas38": partida.balas38, "pilas": partida.pilas, "botiquin": partida.botiquines}

## Con qué empieza Josefa el Cap. 6: lo que le quedó del 4, y nunca menos que lo pensado para esa escena.
func _armas_del_6() -> Dictionary:
	var b := clampi(partida.balas, Iso6Ajustes.BALAS + Iso6Ajustes.SUELTAS, 40)
	var c := clampi(partida.balas38, Iso6Ajustes.TAMBOR + Iso6Ajustes.SUELTAS38, 24)
	return {"cargada": Iso6Ajustes.BALAS, "balas": b - Iso6Ajustes.BALAS, "tambor": Iso6Ajustes.TAMBOR, "balas38": c - Iso6Ajustes.TAMBOR, "botiquin": partida.botiquines}

## Qué dice Tomero al llegar al campamento, según de dónde viene.
func _al_llegar_al_5() -> String:
	return "tuPromesa" if historia().get("tunuyan", false) else "c5LlegaRadio" if historia().get("destino", "N") == "S" else "c5Llega"

## Abre un capítulo con lo que hay en `partida`. sigue: el estado que guardó la escena, para volver a ese lugar.
func _abre_iso(capitulo: int, sigue := {}) -> void:
	iso_cap = capitulo
	_cierra_portada()
	_limpia_todo()
	if vuelo:
		vuelo.visible = false
	sonido.calla()
	_negro = 1.0
	_negro_meta = 1.0
	var tapa := CanvasLayer.new() # armarla tarda un momento: mientras, negro
	tapa.layer = 50
	var negro := ColorRect.new()
	negro.color = Color.BLACK
	negro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tapa.add_child(negro)
	add_child(tapa)
	iso = load("res://iso_inventario/scripts/%s.gd" % CON_INVENTARIO[capitulo]).new() if CON_INVENTARIO.has(capitulo) else (load("res://%s/juego.tscn" % ISO[capitulo]) as PackedScene).instantiate()
	iso.process_mode = Node.PROCESS_MODE_ALWAYS
	iso.adentro = true
	iso.trae = {"capitulo": capitulo, "con_mapa": con_mapa(), "lleva": _armas_del_6(), "rubia": bool(partida.hecho.get("rubiaSalvada", true)), "llega": _al_llegar_al_5(), "cama": func() -> bool: return _a_la_cama(iso_cap, _como_va_iso(iso_cap, iso.estado())),
		"cartuchos": partida.cartuchos, "botiquines": partida.botiquines, "vida": partida.vida, "caballito": bool(historia().get("caballito", false)), "musica": sonido.suena_musica(), "historia": historia(), "sigue": sigue}
	iso.guardo.connect(_guarda_iso)
	if iso.has_signal("paso"):
		iso.paso.connect(_paso_iso)
	iso.termino.connect(_cierra_iso)
	iso.listo.connect(tapa.queue_free)
	await get_tree().process_frame
	await get_tree().process_frame
	_duerme(true)
	add_child(iso)

func _duerme(si: bool) -> void:
	hud.soltar()
	hud.visible = not si
	pantalla.visible = not si
	process_mode = Node.PROCESS_MODE_DISABLED if si else Node.PROCESS_MODE_INHERIT
	if si:
		for v: SubViewport in find_children("*", "SubViewport", true, false):
			_dormidos[v] = v.render_target_update_mode
			v.render_target_update_mode = SubViewport.UPDATE_DISABLED
		return
	for v: SubViewport in _dormidos:
		v.render_target_update_mode = _dormidos[v]
	_dormidos.clear()
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	Input.emulate_touch_from_mouse = true
	Input.emulate_mouse_from_touch = true
	_mide()

## Terminó un capítulo y el que sigue es en la misma escena (el 1 y el 2, el 3 y el 4): no hay corte.
func _paso_iso(n: int) -> void:
	_anota_mochilas(iso.lleva())
	partida.de_dic(iso.lleva())
	_anota_lo_de(n)
	iso_cap = n + 1

## Cómo quedó acomodado el inventario, para el capítulo que siga con el mismo personaje.
func _anota_mochilas(lleva: Dictionary) -> void:
	if lleva.has("mochilas"):
		_anota({"mochilas": (historia().get("mochilas", {}) as Dictionary).merged(lleva.mochilas, true)})

func _guarda_iso(estado: Dictionary) -> void:
	partida.de_dic(iso.lleva())
	if iso_cap != Tunuyan.CAPITULO:
		iso_cap = int(estado.get("capitulo", estado.get("va", iso_cap)))
		_guarda(iso_cap, 0, 0, estado)
		return
	var va: int = estado.va
	partida.c8 = 20 if va >= 15 else maxi(va, 0) # como lo cuenta el de costado
	partida.visto.tuIso = estado
	var piso := Tunuyan.CASA if va >= 10 and va < 15 else Tunuyan.PUEBLO
	_guarda(Tunuyan.CAPITULO, piso, piso)

## Terminó: la historia sigue acá, con lo que se lleva.
func _cierra_iso(lleva: Dictionary) -> void:
	_anota_mochilas(lleva)
	partida.de_dic(lleva)
	partida.visto.erase("tuIso")
	if iso_cap == 2:
		destino = iso.destino
	iso.queue_free()
	iso = null
	_negro = 1.0
	_duerme(false)
	termino.emit(iso_cap)

# ---------- los pisos ----------

func _planta(n: int) -> Planta:
	if not plantas.has(n):
		_viste(n)
		var p: Planta = PLANTAS[n].new()
		$Edificio.add_child(p)
		p.armar(self)
		_suma_lugar(p, p.materiales)
		p.poner(false)
		plantas[n] = p
	return plantas[n]

## Los dibujos y las piezas que se usan en un piso, la primera vez que hacen falta.
func _viste(piso: int) -> void:
	if piso == Valle.NUMERO:
		tomero.viste(load("res://arte/tomero.png"), load("res://arte/tomero-n.png"))
		tomero.sumar_hoja("tomero-agarrado", load("res://arte/tomero-agarrado.png"), load("res://arte/tomero-agarrado-n.png"))
		tomero.sumar_hoja("armas", load("res://arte/armas.png"), load("res://arte/armas-n.png"))
		_arma_piezas("casas")
		_suma_lugar(pieza, pieza.cabina.armar(pieza.eje_de("cabina")))
		return
	if piso >= Tunuyan.PUEBLO:
		_una_vez("tunuyan", func() -> void:
			tomero.viste(load("res://arte/tomero.png"), load("res://arte/tomero-n.png"))
			tomero.sumar_hoja("tomero-agarrado", load("res://arte/tomero-agarrado.png"), load("res://arte/tomero-agarrado-n.png"))
			tomero.sumar_hoja("armas", load("res://arte/armas.png"), load("res://arte/armas-n.png"))
			tomero.sumar_hoja("caballo", load("res://arte/caballo.png"), load("res://arte/caballo-n.png")))
		return
	if piso == Encuentro.NUMERO: # los dos, con los que traen
		_viste_a_josefa()
		_viste_a_espe()
		_viste_a_tomero()
		_una_vez("cap7", func() -> void:
			clara.sumar_hoja("cap7", load("res://arte/cap7.png"), load("res://arte/cap7-n.png"))
			nena.sumar_hoja("espe7", load("res://arte/espe7.png"), load("res://arte/espe7-n.png")))
		return
	if piso >= Cap6.CENTRO:
		_viste_a_josefa()
		_viste_a_espe()
		_una_vez("josefa6", func() -> void:
			for q: SpriteMundo in [ella, nena]:
				q.sumar_hoja("josefa6", load("res://arte/josefa6.png"), load("res://arte/josefa6-n.png")))
		return
	if piso >= Cap5.CAMPAMENTO:
		_viste_a_tomero()
		if piso == Cap5.HOSPITAL:
			_una_vez("farmacia", func() -> void:
				_arma_piezas("farmacia")
				pieza.lleva.connect(func(k: String) -> void: (planta as Hospital).saca(k)))
		return
	_viste_a_josefa()
	if piso >= 5:
		_una_vez("piezas", _arma_piezas.bind("piezas"))
	if piso <= 5:
		_viste_a_espe()

func _viste_a_josefa() -> void:
	_una_vez("agarrada", func() -> void: ella.sumar_hoja("agarrada", load("res://arte/agarrada.png"), load("res://arte/agarrada-n.png")))

## Con el fusil, y con el perro y Clara: los Caps. 5 y 7.
func _viste_a_tomero() -> void:
	_una_vez("cap5", func() -> void:
		tomero.viste(load("res://arte/tomero.png"), load("res://arte/tomero-n.png"))
		tomero.sumar_hoja("tomero-agarrado", load("res://arte/tomero-agarrado.png"), load("res://arte/tomero-agarrado-n.png"))
		tomero.sumar_hoja("armas", load("res://arte/armas.png"), load("res://arte/armas-n.png"))
		tomero.sumar_hoja("fal", load("res://arte/fal.png"), load("res://arte/fal-n.png"))
		if ajustes.pelea_3d:
			tomero.sumar_hoja("pelea3d", load("res://arte/pelea3d.png"), load("res://arte/pelea3d-n.png"))
		for q: SpriteMundo in [clara, perro]:
			q.viste(load("res://arte/cap5.png"), load("res://arte/cap5-n.png")))

func _viste_a_espe() -> void:
	_una_vez("espe", func() -> void: nena.viste(load("res://arte/espe.png"), load("res://arte/espe-n.png")))

func _una_vez(que: String, hace: Callable) -> void:
	if not _vestidos.has(que):
		_vestidos[que] = true
		hace.call()

func _arma_piezas(archivo: String) -> void:
	var atlas: Texture2D = load("res://arte/atlas-%s.png" % archivo)
	var m := material_de(atlas)
	_suma_lugar(pieza, [m] as Array[ShaderMaterial])
	pieza.armar(archivo, m, guia_de(atlas))

## Cambia el piso que está a la vista. El otro queda como estaba.
func poner_piso(n: int) -> void:
	if planta:
		planta.poner(false)
	planta = _planta(n)
	planta.poner(true)
	espe.en_el_aire = false
	planta.acomodar()

func _llega_por_la_escalera(n: int, de: int) -> void:
	poner_piso(n)
	zona = "piso"
	josefa.reiniciar(Planta.ESCALERA - 22.0)
	josefa.mirando = -1
	cam_x = Planta.PASILLO.y - ancho
	_negro_meta = 0.0
	espe.venir()
	sonido.musica(planta.musica())
	_guarda(3 if n >= 6 and not partida.espe and not partida.cap4 else 4, n, de)
	planta.llega(de)

## Baja o sube por la escalera: se la ve recorrerla. 
func cambiar_piso(n: int) -> void:
	var de := planta.numero
	if puente.unido: # adentro de js.html solo se juega el 7: la escalera también la muestra el resto del juego
		sonido.toca("puerta-abre")
		_negro_meta = 1.0
		luego(0.5, func() -> void:
			var d := partida.a_dic()
			d.piso = n
			puente.sale(d))
		return
	por_la_escalera([_nombre(maxi(de, n)), _nombre(mini(de, n))], n > de, func() -> void:
		if PLANTAS.has(n):
			con_lo_de(_lo_de(3 if n >= 6 else 4), _llega_por_la_escalera.bind(n, de))
		else: # suelta, sin el resto del juego: hasta acá
			hud.avisar("El piso %d sigue en el juego completo" % n)
			_llega_por_la_escalera(de, n))

static func _nombre(n: int) -> String:
	return "PB" if n == 0 else str(n)

## Funde a negro, muestra la escalera entre esos pisos (de arriba para abajo) y al final hace lo que sigue.
func por_la_escalera(pisos: Array, sube: bool, despues_de: Callable) -> void:
	sonido.toca("puerta-abre")
	_negro_meta = 1.0
	luego(0.45, func() -> void:
		if escalera == null:
			escalera = Escalera.new()
			$Edificio.add_child(escalera)
			escalera.armar(self, "esc1")
			_suma_lugar(escalera, escalera.materiales)
		hud.soltar()
		_ojo_x = 0.0
		planta.poner(false)
		espe.visible = false
		escalera.empezar(pisos, sube)
		_negro_meta = 0.0
		escalera.llego.connect(func() -> void:
			_negro = 1.0
			sonido.toca("puerta-cierra")
			despues_de.call(), CONNECT_ONE_SHOT))

## Del 5 a la planta baja de un tirón, con los vecinos y el cuadrúpedo.
func bajar_todo() -> void:
	sonido.toca("puerta-abre")
	_negro_meta = 1.0
	luego(0.45, func() -> void:
		if bajada == null:
			bajada = Bajada.new()
			$Edificio.add_child(bajada)
			bajada.armar(self, "esc5")
			_suma_lugar(bajada, bajada.materiales)
			bajada.llego.connect(func() -> void:
				_negro = 1.0
				sonido.toca("puerta-cierra")
				_llega_por_la_escalera(0, 5))
		hud.soltar()
		_ojo_x = 0.0
		planta.poner(false)
		espe.visible = false
		bajada.empezar(["5", "4", "3", "2", "1", "PB"], false)
		_negro_meta = 0.0)

## El título del capítulo sobre negro, o sobre la escena; al irse, sigue la historia.
func titulo_de_capitulo(n: int, nombre: String, sigue: Callable, en_negro := true) -> void:
	_negro = 1.0
	hud.capitulo(n, nombre, sigue, en_negro)

## Se terminó un capítulo: funde a negro y sigue lo que toque.
func fin_del_capitulo(n: int) -> void:
	_negro_meta = 1.0
	luego(0.9, func() -> void: termino.emit(n))

## Pasa del pasillo al departamento A o al revés. donde: en qué x queda. al_llegar: lo que pasa mientras está todo negro.
func cambiar_zona(a: String, donde: float, cara: int, al_llegar := Callable()) -> void:
	sonido.toca("puerta-cierra" if a == "piso" else "puerta-abre")
	_negro_meta = 1.0
	luego(0.45, func() -> void:
		zona = a
		josefa.px = donde - 22.0
		josefa.mirando = cara
		cam_x = donde
		_negro_meta = 0.0
		if al_llegar.is_valid():
			al_llegar.call())

## Entra a una pieza en primera persona. La primera vez dice algo.
func entrar_pieza(cual: String, visto: String, dice: String) -> void:
	sonido.toca("puerta-abre")
	_negro_meta = 1.0
	luego(0.45, func() -> void:
		pieza.entrar(cual)
		_negro_meta = 0.0
		if dice != "" and not partida.visto.get(visto, false):
			partida.visto[visto] = true
			hud.decir(dice))

func curar(cuanto: int) -> void:
	partida.vida = minf(ajustes.vida, partida.vida + cuanto)

func sacudir(cuanto: float) -> void:
	_sacudon = maxf(_sacudon, cuanto)

## Los enemigos que están en la misma parte del piso que Josefa y pueden pelear.
func rivales() -> Array[Enemigo]:
	return planta.enemigos.filter(func(e: Enemigo) -> bool: return e.zona == zona and e.visible and not e.de_relleno)

## El más cercano de los que cumplen algo, o null.
func _cercano(sirve: Callable) -> Enemigo:
	var mejor: Enemigo = null
	for e in rivales():
		if sirve.call(e) and (mejor == null or absf(e.x - josefa.centro()) < absf(mejor.x - josefa.centro())):
			mejor = e
	return mejor

# ---------- armado ----------

## El polvo del aire.
func _arma_polvo() -> void:
	var pts := PackedVector3Array()
	var az := PackedFloat32Array()
	for i in 170:
		pts.append(Vector3(randf(), 0, 0))
		for k in 4:
			az.append(randf())
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pts
	arr[Mesh.ARRAY_CUSTOM0] = az
	var pm := ArrayMesh.new()
	pm.add_surface_from_arrays(Mesh.PRIMITIVE_POINTS, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var polvo := MeshInstance3D.new()
	polvo.name = "Polvo"
	polvo.mesh = pm
	polvo.custom_aabb = AABB(Vector3(-500, -400, -500), Vector3(3000, 800, 1000))
	var pmat := ShaderMaterial.new()
	pmat.shader = preload("res://shaders/polvo.gdshader")
	polvo.material_override = pmat
	_mats.append(pmat)
	$Edificio.add_child(polvo)

func material_de(atlas: Texture2D) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/mundo_completo.gdshader") if completo else preload("res://shaders/mundo.gdshader")
	m.set_shader_parameter("uAt", atlas)
	return m

func guia_de(atlas: Texture2D) -> ShaderMaterial:
	var g := ShaderMaterial.new()
	g.shader = preload("res://shaders/guia.gdshader")
	g.set_shader_parameter("uAt", atlas)
	return g

## Un sprite que aparece en medio del juego y después se va: recibe la misma luz que los demás.
func sumar_material(q: SpriteMundo) -> void:
	var m: ShaderMaterial = q.material_override
	_prepara([m] as Array[ShaderMaterial])
	_mats.append(m)
	olvida(null)
	q.tree_exited.connect(func() -> void: _mats.erase(m))

func _graficos_completos() -> void:
	escala = 5.0
	vp_mundo.use_hdr_2d = true
	vp_mundo.msaa_3d = Viewport.MSAA_4X
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color.BLACK
	e.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	e.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	e.ssil_enabled = true
	e.ssil_radius = 60.0
	e.ssil_intensity = 2.2
	e.ssao_enabled = true
	e.ssao_radius = 14.0
	e.ssao_intensity = 2.0
	cam.environment = e

func _arma_imagen() -> void:
	var a: ShaderMaterial = $Aire/Aire.material
	a.set_shader_parameter("uGuia", vp_guia.get_texture())
	a.set_shader_parameter("uNubes", Tormenta.NUBES)
	_mats.append(a)
	var b1: ShaderMaterial = $Brillo1/Brillo.material
	b1.set_shader_parameter("uA", vp_mundo.get_texture())
	b1.set_shader_parameter("uCorte", 0.55)
	var b2: ShaderMaterial = $Brillo2/Brillo.material
	b2.set_shader_parameter("uA", vp_b1.get_texture())
	b2.set_shader_parameter("uCorte", 0.0)
	var f: ShaderMaterial = pantalla.material
	_final = f
	for p: Array in [["uE", vp_mundo], ["uGuia", vp_guia], ["uAire", vp_aire], ["uB1", vp_b1], ["uB2", vp_b2]]:
		f.set_shader_parameter(p[0], (p[1] as SubViewport).get_texture())
	_mats.append(f)
	b1.set_shader_parameter("uHdr", 1.0 if completo else 0.0)
	_prepara(_mats)

## El dibujo se arma en chico y se le pone la paleta. La luz (el aire, los haces, los resplandores y los degradés) se suma después, suave, a la resolución de la pantalla.
func _arma_pixel() -> void:
	vp_pixel = _vp_plano(_final)
	_final.set_shader_parameter("uPixel", 1.0)
	_pal = ShaderMaterial.new()
	_pal.shader = preload("res://shaders/paleta.gdshader")
	_pal.set_shader_parameter("uImagen", vp_pixel.get_texture())
	_pal.set_shader_parameter("uSil", vp_sil.get_texture())
	vp_paleta = _vp_plano(_pal)
	var r := ShaderMaterial.new()
	r.shader = preload("res://shaders/resto.gdshader")
	vp_resto = _vp_plano(r)
	_armado = ShaderMaterial.new()
	_armado.shader = preload("res://shaders/luces.gdshader")
	for m: ShaderMaterial in [r, _armado]:
		m.set_shader_parameter("uCruda", vp_pixel.get_texture())
		m.set_shader_parameter("uImagen", vp_paleta.get_texture())
	_velo = ShaderMaterial.new()
	_velo.shader = preload("res://shaders/velo.gdshader")
	for p: Array in [["uAire", vp_aire], ["uB1", vp_b1], ["uB2", vp_b2]]:
		_velo.set_shader_parameter(p[0], (p[1] as SubViewport).get_texture())
	vp_velo = _vp_plano(_velo)
	_armado.set_shader_parameter("uResto", vp_resto.get_texture())
	_armado.set_shader_parameter("uVelo", vp_velo.get_texture())
	_mats.append(_velo)
	_mats.append(_armado)
	pantalla.material = _armado

func _acerca(v: Vector3) -> void:
	_final.set_shader_parameter("uCerca", v)
	if pixel and _armado:
		_velo.set_shader_parameter("uCerca", v)
		_armado.set_shader_parameter("uCerca", v)

func _vp_plano(m: Material) -> SubViewport:
	var v := SubViewport.new()
	v.disable_3d = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var r := ColorRect.new()
	r.name = "Todo"
	r.material = m
	v.add_child(r)
	add_child(v)
	return v

## La paleta de lo que se está viendo.
func _con_paleta() -> void:
	var p := Paletas.de(self)
	if p == _pal_puesta:
		return
	_pal_puesta = p
	_pal.set_shader_parameter("uHay", 0.0 if p.is_empty() else 1.0)
	if not p.is_empty():
		_pal.set_shader_parameter("uPalA", Paletas.cubo(p[0]))
		_pal.set_shader_parameter("uPalB", Paletas.cubo(p[1]))
		_pal.set_shader_parameter("uPasa", p[2])

## Los materiales de un lugar: solo reciben la luz mientras se lo ve.
func _suma_lugar(de: Node3D, mats: Array[ShaderMaterial]) -> void:
	_prepara(mats)
	var q: Dictionary = _luz_de.get_or_add(de, {"mats": [] as Array[ShaderMaterial], "puesto": {}})
	(q.mats as Array[ShaderMaterial]).append_array(mats)
	olvida(de)

## Alguien más le cambió la luz a un lugar: hay que volver a ponérsela entera.
func olvida(de: Node3D) -> void:
	if _luz_de.has(de):
		(_luz_de[de].puesto as Dictionary).clear()

## Lo que un material necesita una sola vez.
func _prepara(mats: Array[ShaderMaterial]) -> void:
	for m in mats:
		m.set_shader_parameter("uHdr", 1.0 if completo else 0.0)
		m.set_shader_parameter("uSil", vp_sil.get_texture())
		m.set_shader_parameter("uProf", vp_guia.get_texture())
		m.set_shader_parameter("uK", _k)

func _mide() -> void:
	_medida = get_window().size
	var v := Vector2(_medida)
	ancho = clampf(roundf(Datos.ALTO * v.x / maxf(1.0, v.y)), 300.0, 540.0)
	var chico := Vector2i(int(ancho), 216)
	get_window().content_scale_size = chico
	var k := minf(escala, maxf(1.0, v.y / Datos.ALTO))
	if pixel: # cada píxel junta un número justo de muestras
		k = maxf(1.0, floorf(k))
		for p: SubViewport in [vp_pixel, vp_paleta, vp_velo]:
			p.size = chico
			(p.get_node("Todo") as ColorRect).size = Vector2(chico)
		vp_resto.size = chico / 4
		(vp_resto.get_node("Todo") as ColorRect).size = Vector2(vp_resto.size)
	vp_mundo.size = Vector2i(int(ancho * k), int(Datos.ALTO * k))
	for p: SubViewport in [vp_guia, vp_sil, vp_aire]:
		p.size = chico
	vp_b1.size = Vector2i(chico.x / 2, 108)
	vp_b2.size = Vector2i(chico.x / 6, 36)
	$Aire/Aire.size = Vector2(chico)
	$Brillo1/Brillo.size = Vector2(vp_b1.size)
	$Brillo2/Brillo.size = Vector2(vp_b2.size)
	($Brillo1/Brillo.material as ShaderMaterial).set_shader_parameter("uPaso", Vector2.ONE / Vector2(vp_b1.size))
	($Brillo2/Brillo.material as ShaderMaterial).set_shader_parameter("uPaso", Vector2.ONE / Vector2(vp_b2.size))
	_k = k
	for q: Dictionary in _luz_de.values():
		for m: ShaderMaterial in q.mats:
			m.set_shader_parameter("uK", k)

## Reparte la luz de este cuadro: a los lugares que se ven, y solo lo que cambió desde el cuadro anterior.
func _reparte(luz: Dictionary) -> void:
	for de: Variant in _luz_de:
		if de != null and not (de as Node3D).visible and not (de == planta and pieza.cual == "cabina"): # por el parabrisas se ve el valle
			continue
		var mats: Array[ShaderMaterial] = _luz_de[de].mats
		var puesto: Dictionary = _luz_de[de].puesto
		for k: StringName in luz:
			var v: Variant = luz[k]
			if puesto.has(k) and puesto[k] == v:
				continue
			puesto[k] = v
			for m in mats:
				m.set_shader_parameter(k, v)

# ---------- un cuadro ----------

func _process(crudo: float) -> void:
	if get_window().size != _medida: # acá y no con size_changed: esa señal no avisa si crece para un solo lado (al irse la barra del navegador) y, si avisa, Godot pisa la medida nueva con la vieja; quedaban franjas negras
		_mide()
	var dt := minf(crudo, 0.05)
	tiempo += dt
	_calidad(crudo)
	if pixel:
		_con_paleta()
	fogonazo = maxf(0.0, fogonazo - dt * 7.0)
	_sacudon = maxf(0.0, _sacudon - dt)
	_negro = move_toward(_negro, 0.55 if hud.titulo else _negro_meta, dt * 2.5)
	var e := hud.entrada()
	hud.jefe = -1.0
	hud.cartel = ""
	hud.puede = ""
	hud.pelea = false
	hud.escena = false
	hud.negro = _negro
	hud.entradas = []
	hud.vuelo = {} # lo llena el vuelo, si se está volando
	if puente.unido:
		_guarda_t += crudo
		if _guarda_t > Puente.GUARDA_CADA:
			_guarda_t = 0.0
			var d := partida.a_dic()
			d.piso = planta.numero
			d.lugar = "pieza" if pieza.abierta() else zona # solo para las pruebas (herramientas/probar_entrada.js)
			puente.guarda(d)
	if en_portada():
		_en_portada(dt)
	elif paquetes.esperando(): # todo en negro hasta que se baje lo que falta
		_reparte({"uNegro": _negro})
	elif pieza.abierta():
		_en_pieza(dt, e)
	elif volando():
		_en_vuelo(dt, e)
	elif _escalera():
		_en_escalera(dt, e, _escalera())
	else:
		_de_costado(dt, e)

func _en_portada(dt: float) -> void:
	_sin_acercar()
	pieza.visible = false
	pieza.cabina.dejar_de_mostrar()
	sonido.de_fondo(false)
	for q: Array in _por_pasar.duplicate():
		q[0] -= dt
		if q[0] <= 0.0:
			_por_pasar.erase(q)
			(q[1] as Callable).call()
	if not en_portada():
		return
	if menu.tapado and paquetes.esta(_lo_del_viaje(1)): # atrás de la pantalla negra del principio se va armando el valle
		_planta(Valle.NUMERO)
	portada.mouse = clampf(get_viewport().get_mouse_position().x / ancho * 2.0 - 1.0, -1.0, 1.0) if not hud.tactil else 0.0
	portada.paso(dt)
	if not en_portada(): # llegó, y empezó un capítulo
		return
	_ojo = portada.ojo()
	_pone_camaras(Vector2.ZERO)
	_luces()

func _en_pieza(dt: float, e: Dictionary) -> void:
	_sin_acercar()
	sonido.de_fondo(true)
	josefa.visible = false
	planta.visible = false
	pieza.visible = true
	if _negro_meta < 0.5 and not hud.titulo:
		pieza.paso(dt, e, ancho)
	if not pieza.abierta():
		return
	cam_x = pieza.centro_x() - ancho / 2.0
	_ojo = pieza.ojo + Vector3(ancho / 2.0, 0, 0)
	if pieza.cual != "cabina":
		_pone_camaras(Vector2.ZERO)
		_luces()
		return
	_pone_camaras(Vector2(randf_range(-1, 1), randf_range(-1, 1)) * (4.0 * _sacudon + (0.12 if pieza.cabina.motor else 0.0)))
	_luces()
	pieza.cabina.mostrar_afuera()

func volando() -> bool:
	return vuelo != null and vuelo.visible

## Termina el despegue y sigue el viaje, de costado: "N" a la Ciudad, "S" a Tunuyán.
func volar(a: String) -> void:
	_negro_meta = 1.0
	luego(0.45, con_lo_de.bind(2, func() -> void:
		if vuelo == null:
			vuelo = Vuelo.new()
			$Edificio.add_child(vuelo)
			vuelo.armar(self)
			_suma_lugar(vuelo, vuelo.materiales)
			vuelo.llego.connect(func() -> void: fin_del_capitulo(2))
		hud.soltar()
		hud.limpiar()
		planta.poner(false)
		josefa.visible = false
		josefa.silueta.visible = false
		vuelo.empezar(a)
		_negro_meta = 0.0))

func _en_vuelo(dt: float, e: Dictionary) -> void:
	_sin_acercar()
	sonido.de_fondo(false)
	sonido.centro = cam_x + ancho / 2.0
	if hud.tapado():
		_luces()
		return
	vuelo.paso(dt, e)
	cam_x = vuelo.dist
	_ojo = Vector3(ancho / 2.0 + vuelo.x * 0.05 + sin(tiempo * 0.35) * 2.0, vuelo.ojo_y(), -400.0)
	_pone_camaras(Vector2(randf_range(-1, 1), randf_range(-0.6, 0.6)) * 7.0 * _sacudon)
	_luces()

func en_escalera() -> bool:
	return _escalera() != null

func lo_que_brilla() -> Array:
	if en_portada():
		return portada.brillos()
	if volando():
		return vuelo.brillos()
	return _escalera().brillos() if en_escalera() else [] if pieza.abierta() else planta.brillos()

## La escalera que se está recorriendo, o null.
func _escalera() -> Escalera:
	return escalera if escalera and escalera.visible else bajada if bajada and bajada.visible else null

## Las piezas y la escalera se ven siempre de la misma distancia, aunque se entre justo después de un agarre.
func _sin_acercar() -> void:
	_cerca = 1.0
	_cerca_meta = 1.0
	brillos.scale = Vector2.ONE
	brillos.position = Vector2.ZERO
	_acerca(Vector3(0.5, 0.5, 1.0))

func _en_escalera(dt: float, e: Dictionary, escalera: Escalera) -> void:
	hud.escena = true
	hud.en_bajada = escalera is Bajada
	_sin_acercar()
	sonido.centro = Escalera.LUGAR
	cam_x = Escalera.LUGAR - ancho / 2.0
	if hud.tapado():
		return
	josefa.inmune = maxf(0.0, josefa.inmune - dt)
	if _cayo_t >= 0.0:
		_cayo_t += dt
	escalera.toque(e)
	escalera.paso(dt, e.accion_toco or e.salto or (e.toque as Vector2).x >= 0.0)
	if not escalera.visible: # llegó
		return
	_ojo_x = lerpf(_ojo_x, (josefa.esquina.x + 23.0 - Escalera.LUGAR) * 0.28, minf(1.0, dt * 2.2))
	_ojo = Vector3(ancho / 2.0 + _ojo_x + sin(tiempo * 0.35) * ajustes.deriva, ajustes.ojo_y + 20.0 + sin(tiempo * 0.27) * 1.2, -400.0)
	_pone_camaras(Vector2.ZERO)
	josefa.acomodar_silueta(cam_x)
	_luces()

func _de_costado(dt: float, e: Dictionary) -> void:
	pieza.visible = false
	pieza.cabina.dejar_de_mostrar()
	planta.visible = true
	sonido.de_fondo(false)
	sonido.centro = cam_x + ancho / 2.0
	sonido.ancho = ancho
	if hud.tapado(): # la bandolera o el tutorial: el mundo espera
		_luces()
		return
	_paso_historia(dt)
	josefa.quieta = hud.hablando() or hud.titulo or hud.capitulo_t >= 0.0 or not hud.opciones.is_empty() or planta.foco() != INF or planta.mira() != INF or _negro_meta > 0.5 or _cayo_t >= 0.0 and josefa.viva()
	var real := dt
	dt *= _ritmo(real)
	_pelea(e)
	planta.antes(e)
	if partida.linterna and not josefa.quieta:
		partida.bateria = maxf(0.0, partida.bateria - dt)
	if _cayo_t >= 0.0:
		_cayo_t += dt
	var usa := _cosa()
	if not usa.is_empty() and e.salto and not josefa.quieta:
		e.salto = false
		(usa.hace as Callable).call()
		josefa.quieta = true
	josefa.limites = planta.limites()
	josefa.paso(dt, e)
	if planta.foco() != INF: # va arriba de algo: no se lo ve
		josefa.visible = false
	if josefa.estado == "agachado" and not _dijo_tierra and not hud.pelea and josefa.alto <= 0.0: # una sola vez, y nunca en medio de una pelea
		_dijo_tierra = true
		hud.avisar("Mantené abajo para tirarte al piso")
	if josefa.estado in ["camina", "corre"]:
		objetos.patear(josefa.centro(), josefa.mirando, 34.0 if josefa.estado == "camina" else 70.0)
	espe.paso(dt if not josefa.quieta or espe.alto > 0.0 or espe.pose != "" else 0.0)
	if perro.esta():
		perro.paso(dt, josefa.quieta)
	for q in planta.enemigos:
		q.presa = espe if espe.expuesta(q) and absf(espe.x - q.x) < absf(josefa.centro() - q.x) else null
		q.paso(dt, espe.x if q.presa else josefa.centro(), 0.0 if q.presa else josefa.alto, zona == q.zona and not josefa.quieta and josefa.viva())
		q.visible = q.visible and zona == q.zona
	manchas.paso(dt)
	planta.paso(dt)
	_ascensor(dt)
	_camara(real)
	planta.mover_puertas(dt)
	_luces()
	if not josefa.quieta:
		hud.cartel = usa.get("cartel", "")
	hud.cartel_x = float(usa.get("x", 0.0)) - cam_x
	hud.al_perro = "" if josefa.quieta or josefa != tomero or not josefa.viva() else planta.llamado() if planta.llamado() != "" else perro.orden()
	hud.perro_aguante = perro.aguante

## El ruido del ascensor sube por el hueco cada tanto, en todos los pisos.
func _ascensor(dt: float) -> void:
	if not partida.apagado or hud.hablando() or planta.numero == 0 or planta.exterior():
		return
	_prox_ascensor -= dt
	if _prox_ascensor <= 0.0:
		_prox_ascensor = randf_range(ajustes.ascensor_cada.x, ajustes.ascensor_cada.y)
		sonido.toca_en("hueco", 580.0, 1.0 if zona == "piso" else ajustes.ascensor_adentro)
		if planta is Planta5:
			(planta as Planta5).se_oye_el_hueco()

func _calidad(dt: float) -> void: # si el teléfono no llega a unos 40 cuadros por segundo, baja la resolución de la escena
	if hud.titulo or dt > 0.5:
		return
	_acum += dt
	_cuadros += 1
	_lentos += 1 if dt > 1.0 / 40.0 else 0
	if _acum >= 2.0: # cuenta los cuadros lentos y no el promedio: una pausa por cargar algo no le baja la resolución al resto del juego
		_flojo = _flojo + 1 if _lentos * 2 > _cuadros else 0
		if _flojo >= 2 and tecnicas.baja():
			_flojo = 0
		elif _flojo >= 2 and escala > 1.0:
			escala = 2.0 if escala > 2.0 else 1.5 if escala > 1.5 and not pixel else 1.0
			_flojo = 0
			_mide()
		_acum = 0.0
		_cuadros = 0
		_lentos = 0

func _camara(dt: float) -> void:
	var r := planta.camara() - Vector2(0, ancho)
	var f := planta.foco() if planta.mira() == INF else planta.mira()
	var va := josefa.centro() - ancho * 0.42 + josefa.mirando * 20.0 if f == INF else f - ancho * 0.5
	if f == INF and planta.encuadre() != INF:
		va = planta.encuadre() - ancho * 0.5
	cam_x = clampf(lerpf(cam_x, va, minf(1.0, dt * (3.0 if f == INF else 2.0))), r.x, r.y)
	var c := ajustes
	var meta := ((josefa.centro() - cam_x - ancho / 2.0) * c.sigue + josefa.mirando * c.mira if f == INF else 0.0) + sin(tiempo * 0.35) * c.deriva
	_ojo_x = lerpf(_ojo_x, meta, minf(1.0, dt * 2.2))
	_ojo_y = lerpf(_ojo_y, planta.baja_ojo() - josefa.alto * 0.12, minf(1.0, dt * 5.0))
	_ojo = Vector3(ancho / 2.0 + _ojo_x, c.ojo_y + _ojo_y + sin(tiempo * 0.27) * 1.2, -400.0)
	var tiembla := Vector2(randf_range(-1, 1), randf_range(-0.6, 0.6)) * 7.0 * _sacudon
	_pone_camaras(tiembla)
	josefa.acomodar_silueta(cam_x)
	espe.acomodar_silueta(cam_x)
	perro.acomodar_silueta(cam_x)
	for q in planta.enemigos:
		q.acomodar_silueta(cam_x)
		q.silueta.visible = q.silueta.visible and q.hondo < 14.0 # la sombra es para los del camino
		if q.hondo < -20.0:
			q.silueta_adelante(cam_x, _ojo)
	_cerca = lerpf(_cerca, _cerca_meta, 1.0 - exp(-dt * (9.0 if _cerca_meta > _cerca else 5.0)))
	if _cerca < 1.004 and _cerca_meta == 1.0:
		_cerca = 1.0
	_acerca(Vector3(_cerca_en.x / ancho, _cerca_en.y / Datos.ALTO, _cerca))
	brillos.scale = Vector2(_cerca, _cerca)
	brillos.position = _cerca_en * (1.0 - _cerca) - tiembla * _cerca

# con el punto de fuga corrido: el plano de los personajes (z = 0) queda fijo y el resto se mueve en profundidad
func _pone_camaras(tiembla: Vector2) -> void:
	for q: Camera3D in [cam, cam_guia]:
		q.position = Vector3(cam_x + tiembla.x + _ojo.x, -_ojo.y + tiembla.y, 400.0)
		var cerca := 60.0
		q.set_frustum(Datos.ALTO * cerca / 400.0, Vector2(ancho / 2.0 - _ojo.x, _ojo.y - Datos.ALTO / 2.0) * cerca / 400.0, cerca, 9000.0 if pieza.cual == "cabina" or en_portada() else 3200.0 if planta.exterior() and not pieza.abierta() else 1200.0)

func _luces() -> void:
	tecnicas.mira(_final)
	if pieza.abierta():
		_luces_pieza()
		return
	var escalera := _escalera()
	var en_escalera := escalera != null
	var c := ajustes
	var pila := 0.0 if planta.duermen() else _pila() * (escalera.cuanta_luz() if en_escalera else 1.0)
	var l := josefa.lampara
	var a := -l.z
	var lp := PackedVector4Array()
	var lc := PackedVector4Array()
	var pone := func(p: Vector3, r: float, k: Vector3, w: float) -> void:
		if lp.size() < 8:
			lp.append(Vector4(p.x - cam_x, p.y, p.z, r))
			lc.append(Vector4(k.x, k.y, k.z, w))
	var col := c.linterna_color * sqrt(pila)
	var afuera := volando() or not en_escalera and planta.exterior()
	if not afuera:
		pone.call(Vector3(l.x, l.y - 6.0, -20), 92.0, col * 0.75, 1.0) # lo que rebota cerca de ella
	var d := Vector3(cos(a), sin(a), c.hacia_fondo)
	var largo := 50.0 if en_escalera else minf(minf((Datos.PISO - l.y) / d.y if d.y > 0.01 else 1e9, (Datos.TECHO - l.y) / d.y if d.y < -0.01 else 1e9), minf(Datos.FONDO / d.z, 240.0)) * 0.92
	var f := maxf(0.0, 1.0 - largo / 330.0) * 0.9
	if f > 0.03 and not afuera: # y lo que rebota donde pega el haz
		pone.call(Vector3(l.x + d.x * largo, l.y + d.y * largo - 4.0, d.z * largo - 8.0), 130.0, Vector3(col.x * 0.55, col.y * 0.5, col.z * 0.42) * f, 1.0)
	if fogonazo > 0.0:
		var b := josefa.boca()
		pone.call(Vector3(b.x, b.y, -12), 260.0, Vector3(5, 3.6, 2) * fogonazo, 1.0)
	if en_portada():
		portada.luces(pone)
	elif volando():
		vuelo.luces(pone)
	elif en_escalera:
		escalera.luces(pone)
	else:
		planta.luces(pone)
	while lp.size() < 8:
		lp.append(Vector4.ZERO)
		lc.append(Vector4.ZERO)
	var v := escalera.ventana() if en_escalera else planta.ventana()
	v.x -= cam_x
	if v.x < -260.0 or v.x > ancho + 320.0:
		v.z = 0.0
	var lim := Vector2(Escalera.LUGAR + Escalera.X0, Escalera.LUGAR + Escalera.X1) if en_escalera else planta.paredes()
	var muro := Vector4.ZERO if en_escalera else planta.muro()
	if muro.y > 0.0:
		muro -= Vector4(cam_x, cam_x, 0, 0)
	var n := {"uEye": _ojo, "uR": Vector2(ancho, Datos.ALTO), "uT": tiempo, "uCamX": cam_x, "uLamp": Vector4(l.x - cam_x, l.y, a, c.linterna_fuerza * pila), "uLampC": col,
		"uMuro": muro, "uMuroP": Vector2(-400, 14), "uLim": lim - Vector2(cam_x, cam_x),
		"uVen": v, "uVenR": Vector3(0, 0, -1), "uFach": 0.0, "uLunaD": c.luna_dir, "uLunaC": c.luna_color, "uDer": 0.3, "uDerA": 0.95, "uLp": lp, "uLc": lc, "uAmb": c.escalera_ambiente if en_escalera else c.ambiente, "uCie": c.cielo, "uRebote": c.rebote, "uRincon": c.rincones, "uLampK": Vector2(c.linterna_largo, c.hacia_fondo),
		"uVol": Vector4(c.luna_volumen, 0, 0, 0.1), "uFlo": c.linterna_volumen * (escalera.cuanta_luz() if en_escalera else 1.0), "uHurt": clampf((josefa.inmune - 0.5) / 0.6, 0.0, 1.0), "uFlash": fogonazo, "uNegro": _negro, "uZF": Escalera.FONDO if en_escalera else Datos.FONDO, "PISO": 9999.0 if en_escalera else Datos.PISO, "uNS": 10.0 if en_escalera else 0.0, "uLampZ": 0.0, "uLampA": 1.0, "uHondo": 0.5, "uSombra": c.linterna_sombra, "uExt": 0.0, "uAstro": Vector4.ZERO, "uClaro": Vector4.ZERO, "uCono": 0.0, "uBruma": 0.0, "uNiebla": Vector4(0.0019, 60.0, 46.0, 0.00062), "uNieC": Vector3(0.052, 0.082, 0.135), "TECHO": -9999.0 if en_escalera else Datos.TECHO}
	if en_portada():
		n.merge(portada.luz(), true)
		n.uHurt = 0.0
	elif volando():
		n.merge(vuelo.luz(), true)
	elif not en_escalera:
		n.merge(planta.luz(), true)
	if en_escalera: # el descanso corta la luna, que entra para el lado de los tramos
		n.uLunaD = Escalera.LUNA_DIR
		n.uSeg = escalera.losas(cam_x)
	_reparte(n)
	($Aire/Aire.material as ShaderMaterial).set_shader_parameter("uLampK", Vector2(c.linterna_aire, c.hacia_fondo))

## Cuánto le da el haz de la linterna a un punto del plano de los personajes, de 0 a 1.
func alumbra(p: Vector2) -> float:
	var l := josefa.lampara
	var v := p - Vector2(l.x, l.y)
	var fuera := absf(angle_difference(v.angle(), -l.z))
	return _pila() * smoothstep(0.34, 0.12, fuera) * clampf(1.0 - v.length() / ajustes.linterna_largo, 0.0, 1.0)

## Cuánto alumbra la linterna: con poca pila titila y se va apagando, pero nunca del todo.
func _pila() -> float:
	if not partida.linterna or josefa.de_la_mano():
		return 0.0
	var f := partida.bateria / ajustes.bateria
	if f > ajustes.bateria_baja:
		return 1.0
	return maxf(ajustes.bateria_minimo, f / ajustes.bateria_baja) * (0.25 if sin(tiempo * 23.0) * sin(tiempo * 7.3) > 0.55 else 1.0)

func _luces_pieza() -> void:
	var c := ajustes
	var lp := PackedVector4Array()
	var lc := PackedVector4Array()
	for q: Array in pieza.luces():
		var p: Vector3 = q[0]
		var k: Vector3 = q[2]
		lp.append(Vector4(p.x + ancho / 2.0, p.y, p.z, q[1]))
		lc.append(Vector4(k.x, k.y, k.z, 0.0))
	while lp.size() < 8:
		lp.append(Vector4.ZERO)
		lc.append(Vector4.ZERO)
	var v: Vector4 = Pieza.VENTANA[pieza.cual]
	v.x += ancho / 2.0
	var l := pieza.linterna()
	var n := {"uEye": _ojo, "uR": Vector2(ancho, Datos.ALTO), "uT": tiempo, "uCamX": cam_x, "uLamp": Vector4(l.x + ancho / 2.0, l.y, l.z, c.linterna_fuerza * 1.15 * _pila()), "uLampC": c.linterna_color,
		"uMuro": Vector4.ZERO, "uLim": Vector2(-1000, 2000), "uVen": v, "uVenR": Vector3(0, 0, -1), "uFach": 0.0, "uLunaD": c.luna_dir, "uLunaC": c.luna_color * (0.8 if pieza.cual == "josefa" else 0.55), "uDer": 0.45, "uDerA": 0.8, "uLp": lp, "uLc": lc, "uAmb": pieza.ambiente(), "uCie": c.cielo * 0.6,
		"uRebote": c.rebote, "uRincon": c.rincones, "uLampK": Vector2(1000, l.w), "uLampZ": Pieza.LINTERNA_Z, "uLampA": 0.36, "uHondo": 1.0, "uSombra": 0.0, "uVol": Vector4(c.luna_volumen * 0.16, 0, 0, 0.1), "uFlo": 0.0, "uHurt": 0.0, "uExt": 0.0, "uFlash": 0.0, "uNegro": _negro, "uZF": Pieza.FONDO, "PISO": Datos.PISO, "uNS": 0.0, "TECHO": Pieza.TECHO}
	if pieza.cual == "cabina": # abierta: la luna entra por todos lados y no hay piso que refleje
		n.merge({"uVol": Vector4.ZERO, "uLunaD": Vector3(-60, 80, -90), "uLunaC": c.luna_color * 1.1, "PISO": 9999.0, "TECHO": -400.0}, true)
	_reparte(n)

# ---------- lo que pasa ----------

## Un punto [x, y, z] del mundo, llevado al plano de los personajes tal como se lo ve.
func al_plano(p: Vector4) -> Vector2:
	var o := Vector2(cam_x + _ojo.x, _ojo.y)
	return o + (Vector2(p.x, p.y) - o) * 400.0 / (400.0 + p.z)

## Lo que se puede usar parada donde está.
func _cosa() -> Dictionary:
	if josefa.alto > 0.0 or not josefa.viva() or josefa.tirada() or josefa.estado in ["agarrada", "zafa", "hace"] or planta.ocupado():
		return {}
	var mejor := {}
	var cerca := 11.0
	for s: Array in planta.lugares():
		var d := absf(josefa.centro() - s[0])
		if d < cerca:
			cerca = d
			mejor = {"x": s[0], "cartel": s[1], "hace": s[2]}
	return mejor

func _nombre_escopeta() -> String:
	return "RECORTADA" if partida.recortada else "ESCOPETA"

func _cambia_arma() -> void:
	if josefa.apunta or josefa.quieta or not josefa.viva():
		return
	if josefa == tomero:
		if not partida.escopeta:
			hud.avisar("NO TENGO ARMA")
		elif partida.fal and tomero.lleva == "": # puños, escopeta, fusil
			var va := 2 if partida.con_fal else 1 if partida.con_escopeta else 0
			va = (va + 1) % 3
			partida.con_escopeta = va == 1
			partida.con_fal = va == 2
			sonido.toca("amartilla" if va else "aire")
			hud.avisar(["BARRETA EN MANO" if partida.barreta else "A LOS PUÑOS", _nombre_escopeta() + " EN MANO", "FAL EN MANO"][va])
		elif not partida.bidon and tomero.lleva == "" and josefa.estado not in Tomero.EN_EL_VOLANTE:
			partida.con_escopeta = not partida.con_escopeta
			sonido.toca("amartilla" if partida.con_escopeta else "aire")
			hud.avisar(_nombre_escopeta() + " EN MANO" if partida.con_escopeta else "A LOS PUÑOS")
		return
	if not partida.arma():
		hud.avisar("NO TENGO ARMA")
		return
	if not partida.pistola: # le dio la pistola al fraile: puños o revólver
		partida.armada = not partida.armada
		partida.con_revolver = partida.armada
		sonido.toca("revolver-equipa" if partida.armada else "aire")
		hud.avisar("REVÓLVER EN MANO" if partida.armada else "A LOS PUÑOS")
		return
	if partida.armada and partida.revolver and not partida.con_revolver: # puños, pistola, revólver
		partida.con_revolver = true
		sonido.toca("revolver-equipa")
		hud.avisar("REVÓLVER EN MANO")
		return
	partida.armada = not partida.armada
	partida.con_revolver = false
	sonido.toca("amartilla" if partida.armada else "aire")
	hud.avisar("PISTOLA EN MANO" if partida.armada else "A LOS PUÑOS")

func _golpe(desde: float, dir: int, g: Dictionary) -> void:
	var llega: float = g.llega + (ajustes.barreta_llega if partida.barreta else 0.0)
	var r := _cercano(func(q: Enemigo) -> bool:
		var dx := (q.x - desde) * dir
		return q.en_el_piso() and dx > -6.0 and dx < llega + q.medio())
	if r:
		r.golpe_de = g.pose
		r.herir(g.saca + (ajustes.barreta_saca if partida.barreta else 0) + (ajustes.desbalance_saca if r.mal_parado() else 0), Vector2(r.x - dir * 10.0, Datos.PISO - 24.0), dir, g.pose == "ppatada")
		josefa.acierto()
		sonido.toca_en("impacto", r.x)
		_clavado_t = 0.03
		if (r as Poseido) and (r as Poseido).grupo and (r as Poseido).en_3d(): # la pelea contra varios: el golpe pesa, y lo que salta sale para el lado del golpe
			var fuerte: bool = partida.barreta and g.pose != "ppatada"
			_clavado_t = ajustes.rodeo_clava.z if not r.vivo() else ajustes.rodeo_clava.y if fuerte else ajustes.rodeo_clava.x
			planta.manchas.chorro(r.x, Datos.PISO - (24.0 if g.pose == "ppatada" else 35.0), dir, 16 if fuerte or not r.vivo() else 8, 1.15 if fuerte else 0.8, "poseido")
		sacudir(0.08)
	elif planta.golpe(desde, dir, llega, g.saca):
		josefa.acierto()
		sonido.toca_en("impacto", desde + dir * llega)
		sacudir(0.08)
	elif g.pose == "ppatada" and objetos.golpe(desde + dir * llega * 0.6, dir, g.empuja): # la patada también corre lo que hay tirado
		sonido.toca_en("cosa", desde + dir * llega * 0.6, 0.6, 0.8)

# ---------- la pelea ----------

## Un golpe que entra frena todo apenas un instante, para que se sienta el peso.
func _ritmo(dt: float) -> float:
	_clavado_t = maxf(0.0, _clavado_t - dt)
	return 0.0 if _clavado_t > 0.0 else 1.0

## Le dice a Josefa dónde está el enemigo más cercano, sigue el forcejeo y ofrece el remate cuando se puede.
func _pelea(e: Dictionary) -> void:
	var r := _cercano(func(q: Enemigo) -> bool: return q.alerta(josefa.centro()))
	hud.pelea = r != null and not josefa.quieta
	josefa.rival = r.x if r and r.en_el_piso() else INF
	hud.atras = josefa.rival != INF and (e.palanca as Vector2).x * signf(josefa.rival - josefa.centro()) < -0.25
	hud.forcejeo = ""
	if josefa.quieta or not josefa.viva():
		return
	if josefa.estado == "agarrada":
		var a := josefa.agarre
		_tiene.forcejeo = a.dibujo("el")
		hud.forcejeo = a.ficha.pide
		hud.grita_y = 92.0 if josefa.alto < 16.0 else 62.0
		hud.pide = a.ficha.grito
		hud.tira = -1 if _tiene.x > josefa.centro() else 1
		hud.marca_x = (_tiene.x + josefa.centro()) / 2.0 - cam_x
		_cerca_en = Vector2(clampf(hud.marca_x, 0.0, ancho), 168.0)
		_cerca_meta = ajustes.agarre_zoom
		return
	var caido := _cercano(func(q: Enemigo) -> bool: return q.modo == "rendido" and absf(q.x - josefa.centro()) < ajustes.remate_cerca)
	if caido and josefa.alto <= 0.0 and not josefa.tirada() and josefa.estado not in ["vaarematar", "remate", "selevanta"]:
		hud.marca_x = caido.x - cam_x
		hud.puede = "REMATAR"
		if e.accion_toco:
			_remata()

## Un enemigo la agarró. como es la ficha de ajustes.agarres; si ella justo se corrió, le erra.
func la_agarra(como: String, quien: Enemigo) -> void:
	if quien.presa: # iba por Espe
		if espe.expuesta(quien):
			if quien is Poseido:
				espe.agarrada(quien)
			else:
				espe.herir(1)
		return
	if not josefa.agarrable():
		return
	_tiene = quien
	josefa.limites = planta.limites()
	var donde := josefa.agarrar(ajustes.agarres[como], quien.x)
	quien.forcejeo = josefa.agarre.dibujo("el")
	quien.tiene(donde, 1 if josefa.centro() > donde else -1)
	sacudir(0.2)

## La tiró el que la tenía, sin que ella se zafara.
func se_solto() -> void:
	_tiene = null
	_cerca_meta = 1.0

## Un golpe que no agarra.
func le_pega(danio: int, desde: float, quien: Enemigo) -> void:
	if quien.presa:
		if espe.expuesta(quien):
			espe.herir(1)
		return
	josefa.herir(danio, desde)

## Espe se quedó sin corazones: se vuelve a empezar, como si la hubieran alcanzado a Josefa.
func perdio_a_espe() -> void:
	if _cayo_t < 0.0:
		_cayo("%s NO LO LOGRÓ" % espe.nombre)

func _mordida() -> void:
	manchas.salpica(josefa.centro() + josefa.mirando * 6.0, Datos.PISO - (12.0 if josefa.agarre and josefa.agarre.ficha.levanta else 38.0), 7, 0.5, "josefa")

## Llega un empujón de Josefa, suelto o para sacárselo de encima.
func _empujon(dir: int, cuanto: float, agarrada := false) -> void:
	var r := _tiene if agarrada else _cercano(func(q: Enemigo) -> bool:
		var dx := (q.x - josefa.centro()) * dir
		return q.en_el_piso() and dx > -10.0 and dx < ajustes.empujon_llega - 24.0 + q.medio())
	if agarrada:
		_cerca_meta = 1.0
		_tiene = null
	if r == null and espe.quien and (espe.quien.x - josefa.centro()) * dir > -10.0 and absf(espe.quien.x - josefa.centro()) < ajustes.empujon_llega:
		r = espe.quien
	if r:
		r.empujar(dir, cuanto)
		sonido.toca_en("golpe", r.x, 0.6)
		sacudir(0.1)
	if objetos.golpe(josefa.centro() + dir * 18.0, dir, 70.0):
		sonido.toca_en("cosa", josefa.centro() + dir * 18.0, 0.6, 0.8)

func _remata() -> void:
	hud.puede = ""
	_rendido = _cercano(func(q: Enemigo) -> bool: return q.modo == "rendido") as Ramirez
	var lado := 1 if josefa.centro() > _rendido.x else -1
	var x := _rendido.x + lado * Josefa.REMATE_LEJOS
	if x > _rendido.w1 - 10.0 or x < _rendido.w0 + 10.0: # contra la pared no entra: va del otro lado
		lado = -lado
		x = _rendido.x + lado * Josefa.REMATE_LEJOS
	_rendido.cara = lado
	_rendido.t = 0.0 # que no se muera justo ahora
	josefa.rematar(x, -lado)
	_cerca_en = Vector2(clampf((_rendido.x + x) / 2.0 - cam_x, 0.0, ancho), 176.0)
	_cerca_meta = ajustes.remate_zoom

func _remato(con_tiro: bool) -> void:
	if con_tiro:
		fogonazo = 1.0
		if not josefa.con_revolver():
			objetos.casquillo(josefa.boca(), josefa.mirando)
	else:
		sonido.toca_en("golpe", _rendido.x)
	_rendido.rematado()
	_clavado_t = 0.05
	luego(0.9, func() -> void: _cerca_meta = 1.0)

func luego(s: float, f: Callable) -> void:
	get_tree().create_timer(s).timeout.connect(f)

## Lo que sigue de la historia: cuenta solo mientras se juega, no durante un diálogo o la tarjeta de la pistola.
func despues(s: float, f: Callable) -> void:
	_por_pasar.append([s, f])

func _paso_historia(dt: float) -> void:
	if hud.hablando():
		return
	for q: Array in _por_pasar.duplicate():
		q[0] -= dt
		if q[0] <= 0.0:
			_por_pasar.erase(q)
			(q[1] as Callable).call()

func _sale_de_pieza() -> void:
	var de := pieza.cual
	saliendo = de
	sonido.toca("puerta-cierra")
	_negro_meta = 1.0
	luego(0.45, func() -> void:
		pieza.cual = ""
		hud.soltar()
		_negro_meta = 0.0
		if de == "josefa":
			josefa.reiniciar(30.0)
			josefa.mirando = 1
			cam_x = 0.0
			hud.decir("c3Living")
		else:
			planta.sale_de_pieza())

## La escopeta: los perdigones salen en abanico. El del medio va primero, y a cada uno le entra un solo impacto.
func _escopetazo(desde: Vector2, angulo: float) -> void:
	fogonazo = 1.0
	sacudir(0.4 if partida.recortada else 0.25)
	var a := ajustes
	var rec := partida.recortada
	var cuantos := a.recortada_perdigones if rec else a.escopeta_perdigones
	var abre := a.recortada_abre if rec else a.escopeta_abre
	var alcance := a.recortada_alcance if rec else a.escopeta_alcance
	var pegado := a.recortada_pegado if rec else 50.0
	var dados := []
	var orden := range(cuantos)
	var medio := (cuantos - 1) / 2.0
	orden.sort_custom(func(p: int, q: int) -> bool: return absf(p - medio) < absf(q - medio))
	for i: int in orden:
		var g := angulo + (i - medio) * abre
		var dir := Vector2(cos(g) * josefa.mirando, -sin(g))
		var p := desde
		var d := -minf(24.0, absf(desde.x - josefa.centro()))
		var directo := planta.tiro_directo(desde, dir, alcance) # al ojo del Ente le entra aunque haya algo adelante
		if directo != Vector2.INF:
			p = directo
			d = alcance
			if planta not in dados:
				dados.append(planta)
				planta.escopetazo(p, desde.distance_to(p), true)
		while d < alcance:
			p = desde + dir * d
			if p.y > Datos.PISO:
				for k in 4:
					manchas.suelta(Vector3(p.x, Datos.PISO - 1.0, randf_range(-6, 6)), Vector3(randf_range(-20, 20), randf_range(-60, -20), 0), 1.0, Color(0.36, 0.3, 0.24), 0.4)
				break
			var r := _cercano(func(q: Enemigo) -> bool: return q.vivo() and q.caja().has_point(p))
			if r:
				if r not in dados:
					dados.append(r)
					var cerca := d < pegado
					var saca := (a.recortada_cerca if cerca else a.recortada_lejos) if rec else a.escopeta_cerca if cerca else a.escopeta_lejos
					r.herir(saca, p, josefa.mirando, cerca, true)
				break
			if planta.escopetazo(p, maxf(0.0, d), false, planta in dados):
				dados.append(planta)
				break
			d += 2.0
		brillos.tiros.append({"a": desde, "b": p, "d": dir, "vida": 0.09})
	if not dados.is_empty():
		sonido.toca_en("impacto", josefa.centro() + josefa.mirando * 40.0)

func _disparo(desde: Vector2, angulo: float) -> void:
	var fusil := josefa == tomero and tomero.con_fal()
	if josefa == tomero and not fusil:
		_escopetazo(desde, angulo)
		return
	var rafaga := fusil and tomero.en_rafaga()
	fogonazo = ajustes.fal_rafaga_luz if rafaga else 1.0 if fusil else 0.75
	sacudir(0.22 if fusil else 0.12)
	if fusil:
		planta.ruido(josefa.centro())
	var dir := Vector2(cos(angulo) * josefa.mirando, -sin(angulo))
	if not josefa.con_revolver():
		objetos.casquillo(desde, josefa.mirando)
	var lim := planta.paredes()
	var muro := planta.muro()
	if muro.y > 0.0 and muro.z < 0.5: # la puerta del B está cerrada
		if josefa.centro() < muro.x:
			lim.y = muro.x
		else:
			lim.x = muro.x
	var p := desde
	var d := -minf(24.0, absf(desde.x - josefa.centro())) # arranca en el cuerpo: al que tiene pegado también le da
	while d < (ajustes.fal_alcance if fusil else ajustes.alcance_hall if planta.numero == 0 else ajustes.alcance_tiro):
		p = desde + dir * d
		if p.y > Datos.PISO or p.y < (-60.0 if planta.exterior() else Datos.TECHO) or p.x > lim.y or p.x < lim.x:
			break
		var r := _cercano(func(q: Enemigo) -> bool: return q.vivo() and q.caja().has_point(p))
		if r:
			r.herir(ajustes.fal_saca if fusil else ajustes.danio_cerca if d < 50.0 else ajustes.danio_lejos, p, josefa.mirando, fusil, true)
			sonido.toca_en("impacto", r.x)
			break
		if planta.tiro(p, ajustes.danio_cerca if d < 50.0 else ajustes.danio_lejos):
			sonido.toca_en("impacto", p.x)
			break
		if d >= 0.0 and objetos.tiro(p, dir):
			break
		d += 2.0
	brillos.tiros.append({"a": desde, "b": p, "d": dir, "vida": 0.09})

func _cayo(como := "TE ALCANZARON") -> void:
	if _tiene:
		_tiene.suelta()
		_tiene = null
	_cerca_meta = 1.0
	partida.vidas -= 1
	_cayo_t = 0.0
	var v := partida.vidas
	hud.avisar(como + " · " + ("sin vidas · tocá para empezar de nuevo" if v <= 0 else ("queda 1 vida" if v == 1 else "quedan %d vidas" % v) + " · tocá para volver"), true)

func cayo_en_la_escalera() -> void:
	_cayo()

## Vuelve en la entrada de la parte del piso donde cayó. Sin vidas, arranca otra vez con las tres.
func _vuelve() -> void:
	_cayo_t = -1.0
	_por_pasar.clear()
	_negro_meta = 1.0
	luego(0.45, func() -> void:
		if _escalera(): # la mató el cuadrúpedo: sigue desde esa frenada, o desde arriba si no le quedan vidas
			var otra := partida.vidas <= 0
			if otra:
				partida.vidas = ajustes.vidas
				sonido.musica(planta.musica())
			partida.vida = ajustes.vida
			hud.avisar("")
			hud.soltar()
			bajada.retoma(otra)
			_negro_meta = 0.0
			return
		if planta.vuelve_a_su_modo():
			hud.avisar("")
			hud.soltar()
			_cerca_meta = 1.0
			_negro_meta = 0.0
			return
		var de_cero := partida.vidas <= 0
		if de_cero:
			partida.vidas = ajustes.vidas
			partida.bateria = maxf(partida.bateria, ajustes.bateria * 0.5)
		partida.vida = ajustes.vida
		partida.balas = maxi(partida.balas, 10 if de_cero else ajustes.balas_minimas)
		hud.avisar("")
		hud.soltar()
		josefa.reiniciar(planta.entrada() - 22.0)
		josefa.mirando = -1 if planta.entrada() == Planta.ESCALERA else 1
		_cerca_meta = 1.0
		cam_x = planta.entrada() - ancho / 2.0
		espe.venir(true)
		planta.vuelve()
		sonido.musica(planta.musica())
		_negro_meta = 0.0
		if de_cero:
			hud.decir("c3Reinicio"))
