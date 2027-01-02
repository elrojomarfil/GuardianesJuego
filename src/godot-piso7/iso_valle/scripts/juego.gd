extends Node
## Los Caps. 1 y 2 en vista isométrica. Los abre scripts/juego.gd (con `adentro`), que le da lo que Tomero trae y recibe lo que se lleva; sola (iso_valle/juego.tscn) tiene un menú para probar cada parte. Arma el lugar, mueve la cámara de a píxeles enteros, reparte los pedidos del jugador y lleva la historia.

signal guardo(estado: Dictionary) ## llegó a algo: es el momento de guardar la partida
signal paso(capitulo: int) ## terminó ese capítulo y el que sigue empieza acá mismo, sin corte
signal termino(lleva: Dictionary) ## aterrizó: con qué se va
signal listo ## ya está todo armado y se puede ver

var adentro := false ## la abrió el juego: sin menú, y al terminar avisa
var trae := {} ## capitulo, con_mapa, musica, lo de la partida, y "sigue": lo de guardo, para seguir desde ahí
var destino := "N" ## adónde voló: "N" la Ciudad, "S" Tunuyán
var _firma := [] ## lo que ya estaba guardado
var _aviso := false
var pausado := false
var vista := 0 ## la que eligió con la lupa: 0 la de siempre, 1 cerca, 2 más cerca
var _lejos := 2.0 ## píxeles de pantalla por píxel del dibujo, en la vista de siempre
var _paso_zoom := 0.0 ## por dónde va la cámara, de 0 a 2
var _abierta := 0.0 ## cuánto falta para volver a cerrar después de galopar
var _apunto := 0.0 ## y después de apuntar
const GUSTOS := "user://iso.cfg"
var botiquines := 0
var tiene := {"escopeta": false, "mochila": false, "mapa": false, "campera": false}
var intentos := IsoVAjustes.INTENTOS
var final_de := "FIN DEL CAPÍTULO 1"
var final_sigue := "TOCÁ PARA VOLVER AL MENÚ"
var _pantalla := Vector2.ZERO
var mundo: IsoVMundo
var tomero: IsoVTomero
var poseidos: Array[IsoVPoseido] = []
var chispas: IsoVChispas
var son: IsoVSonidos
var hud: IsoVHud
var controles: IsoVControles
var cam: Camera3D
var vp: SubViewport
var final: ShaderMaterial
var dialogos: Dictionary
var foco := Vector3.ZERO
var der := Vector3.RIGHT ## la derecha de la pantalla, en el mundo: la de la cámara, o la contraria si el dibujo va espejado
var escala := 2.0
var ppm := IsoVAjustes.PPM ## píxeles por metro: en el vuelo se ve de más lejos
var titulo := 1.0
var acaba := 0.0
var mira_lejos := 6.0
var apuntando := false ## con los dedos: la palanca lleva la mira
var _arranco := false
var _hechos := {}
var _tiempos: Array = []
var _tiembla := 0.0
var _dolor := 0.0
var _negro := 1.0
var _muerto := 0.0
var _fogon: OmniLight3D
var _fogon_t := 0.0
var _techo := {"tomero": 0.0, "vecino": 0.0, "galpon": 0.0}
var _guarda := {"pos": Vector2(170, 29), "va": 1}
var _lento := 0.0
var _cuadros := 0
var _mide := 0.0
var _rect: ColorRect

## Dónde están: tipo, x, z. Los mismos nueve del capítulo, en el mismo orden; tres se corrieron para que haya parejas: con uno solo, los zombies de iso_sigilo/ eran muy fáciles.
const HAY := {1: [["poseido", 126.5, 28.4], ["mujer", 108.5, 27.6], ["poseido", 102.0, 30.2], ["gordo", 75.5, 28.2], ["mujer", 50.5, 27.8], ["poseido", 45.0, 29.8], ["gordo", 16.0, 28.6], ["mujer", 5.0, 27.6], ["poseido", -1.5, 30.2]], 2: [["poseido", -115.5, -43.0], ["mujer", -123.0, -46.5], ["gordo", -128.5, -42.5], ["poseido", -134.5, -47.5], ["mujer", -162.0, -48.5]]}
## En qué anda cada uno, por su número: vaga (hasta cuántos metros para cada lado), mira (qué cosa: el fuego, un farol) o golpea (dónde se para, y contra qué). El que no está se queda parado.
const HACEN := {1: {0: ["vaga", 5.0], 1: ["mira", Vector2(105.0, 25.2)], 2: ["vaga", 3.0], 3: ["mira", Vector2(66.2, 27.3)], 4: ["vaga", 5.0], 5: ["vaga", 3.0], 6: ["vaga", 4.0], 7: ["mira", Vector2(-1.8, 27.3)], 8: ["vaga", 3.0]}, 2: {0: ["vaga", 5.0], 2: ["vaga", 4.0], 3: ["mira", Vector2(-150.0, -51.1)], 4: ["golpea", Vector2(-155.0, -51.35), Vector2(-155.0, -52.0)]}}
## El menú: desde dónde se puede probar
const DESDE := [["CAP. 1 · DESDE EL PRINCIPIO", 1], ["CAP. 1 · DIRECTO AL ENTE", 11], ["CAP. 2 · EL VIAJE", 2], ["CAP. 2 · CON EL TANQUE LLENO", 21], ["CAP. 2 · VOLAR A LA CIUDAD", 22], ["CAP. 2 · VOLAR A TUNUYÁN", 23]]
var elegido := 0
var historia: IsoVHistoria
var _callar: Array = []
var _fundido := Callable()
var _fundiendo := false
var _muertos := {}
## Se va a negro, hace eso y vuelve.
func funde(que: Callable) -> void: _fundido = que; _fundiendo = true
## Cuando terminen de hablar.
func al_callar(que: Callable) -> void: _callar.append(que)
func fin() -> void: acaba = 0.01
func opciones() -> Array: var s := Vector2(get_tree().root.size); var e: float = hud.e; return range(DESDE.size()).map(func(i): return Rect2(s.x / 2 - 92 * e, s.y * 0.47 + i * 19 * e, 184 * e, 17 * e))
func empieza_en(cual: int) -> void:
	_hechos.clear(); _muertos.clear(); intentos = IsoVAjustes.INTENTOS; historia.de_cero(); tomero.cartuchos = 0; tomero.cargada = 0; botiquines = 0; tiene = {"escopeta": false, "mochila": false, "mapa": false, "campera": false}; _guarda = {"pos": Vector2(170, 29), "va": 1}
	if cual == 11: tiene.escopeta = true; tiene.mochila = true; tiene.mapa = true; botiquines = 1; tomero.cartuchos = 21; tomero.cargada = 2; historia.saltea(); _guarda.pos = Vector2(-9.0, 29.2); for i in 9: _muertos[i] = true
	if cual in [2, 21, 22, 23]: tiene.escopeta = true; tiene.mochila = true; tiene.mapa = true; botiquines = 1; tomero.cartuchos = 10; historia.saltea(); historia.tomado.mapa = true; historia.pasa_al_dos(cual >= 21)
	_empieza(); historia.arranca(cual)

func _ready() -> void:
	dialogos = JSON.parse_string(FileAccess.get_file_as_string("res://iso_valle/datos/textos.json"))
	vp = SubViewport.new(); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_DISABLED; vp.positional_shadow_atlas_size = 0; add_child(vp)
	cam = Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.near = 1.0; cam.far = 90.0; vp.add_child(cam)
	var a := Environment.new(); a.background_mode = Environment.BG_COLOR; a.background_color = Color("0c0f1a"); a.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; a.tonemap_mode = Environment.TONE_MAPPER_LINEAR; cam.environment = a
	final = ShaderMaterial.new(); final.shader = load("res://iso_valle/shaders/final.gdshader"); mundo = IsoVMundo.new(); mundo.ambiente = a; mundo.final = final; vp.add_child(mundo); mundo.arma()
	chispas = IsoVChispas.new(); chispas.mundo = mundo; vp.add_child(chispas); _fogon = OmniLight3D.new(); _fogon.light_color = Color("ffc878"); _fogon.omni_range = 6.5; _fogon.light_energy = 0.0; vp.add_child(_fogon)
	son = IsoVSonidos.new(); add_child(son)
	var c := CanvasLayer.new(); add_child(c); _rect = ColorRect.new(); _rect.set_anchors_preset(Control.PRESET_FULL_RECT); _rect.mouse_filter = Control.MOUSE_FILTER_IGNORE; _rect.material = final; c.add_child(_rect)
	var t := vp.get_texture(); var pone := {"chico": t, "chicos": t, "ppm": IsoVAjustes.PPM}; for k in pone: final.set_shader_parameter(k, pone[k])
	gira()
	tomero = IsoVTomero.new(); tomero.j = self; vp.add_child(tomero); tomero.carga("tomero", IsoVTomero.REPITEN); tomero.arma = tomero.mallas.filter(func(m): return String(m.name).begins_with("escopeta"))[0]; tomero.mochila = tomero.mallas.filter(func(m): return String(m.name).begins_with("mochila"))[0]
	controles = IsoVControles.new(); controles.j = self; c.add_child(controles); hud = IsoVHud.new(); hud.j = self; c.add_child(hud)
	historia = IsoVHistoria.new(); add_child(historia); historia.arma(self); _suelo = IsoSPiso.new(); vp.add_child(_suelo); _suelo.arma(self)
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; Input.emulate_touch_from_mouse = false; Input.emulate_mouse_from_touch = false # el resto del juego va estirado; esta dibuja a la medida de la pantalla (scripts/juego.gd lo deja como estaba)
	var g := ConfigFile.new(); if g.load(GUSTOS) == OK: vista = clampi(int(g.get_value("camara", "vista", 0)), 0, 2)
	if adentro: titulo = 0.0; _entra()
	else: empieza_en(1); titulo = 1.0; hud.vista = null; hud._dice = []
	mundo._siembra(tomero.pos, 60); _mide_pantalla(); (func(): listo.emit()).call_deferred()

# ---------- lo que va y viene con el resto del juego ----------
func _entra() -> void:
	son.con_musica(trae.get("musica", true)); var s: Dictionary = trae.get("sigue", {}); var n := int(trae.get("capitulo", 1))
	if s.is_empty():
		empieza_en(n)
		if n == 2: # con lo que traía del 1; el camino al sur solo lo conoce si se llevó el mapa de los vecinos
			if not trae.get("con_mapa", false): historia.tomado.erase("mapa")
			if int(trae.get("cartuchos", 0)) > 0: tomero.cartuchos = maxi(0, int(trae.cartuchos) - tomero.cargada)
			botiquines = maxi(1, int(trae.get("botiquines", 1)))
	else:
		empieza_en(n); historia.inicial.corta(); _tiempos.clear(); hud._dice = []; hud.vista = null; hud._cap_t = 99.0; _hechos.clear(); _muertos.clear()
		for k in s.hechos: _hechos[str(k)] = true
		for k in s.muertos: _muertos[int(k)] = true
		for k in tiene: tiene[k] = bool(s.tiene.get(k, false))
		historia.sigue_desde(s); intentos = int(s.intentos); botiquines = int(s.botiquines); tomero.cartuchos = maxi(0, int(s.cartuchos) - 2); _guarda.pos = Vector2(s.pos[0], s.pos[1])
		_empieza(); historia.tema()
	_firma = _como_va(); guardo.emit(estado())
func lleva() -> Dictionary: return {"cartuchos": tomero.cartuchos + tomero.cargada, "botiquines": botiquines, "vida": tomero.vida, "campera": tiene.campera, "mapa": tiene.mapa, "mochila": tiene.mochila, "escopeta": tiene.escopeta, "tomado": historia.tomado.duplicate(), "hecho": {"juguete": _hechos.has("juguete")}, "cargados": historia.cargados}
## Lo que hace falta para seguir desde el último lugar seguro, en algo que se pueda escribir en JSON.
func estado() -> Dictionary: return {"va": historia.va, "pos": [_guarda.pos.x, _guarda.pos.y], "segura": historia._segura, "abiertas": historia.abiertas, "tomado": historia.tomado.keys(), "cargados": historia.cargados, "refuerzos": historia.refuerzos, "tiene": tiene.duplicate(), "intentos": intentos, "cartuchos": tomero.cartuchos + tomero.cargada, "botiquines": botiquines, "hechos": _hechos.keys(), "muertos": _muertos.keys()}
func _como_va() -> Array: return [historia.va, historia._segura, historia.abiertas, historia.tomado.size(), historia.cargados]
func anota() -> void:
	if titulo > 0.0 or _muerto > 0.0 or _fundiendo or acaba > 0.0 or historia.vuelo.activo or _como_va() == _firma: return
	_firma = _como_va(); guardo.emit(estado())

func pausar() -> void: if titulo <= 0.0 and _muerto <= 0.0 and acaba <= 0.0 and not hud.hablando(): _pausa(true)
func _pausa(si: bool) -> void: pausado = si; controles.nada(); AudioServer.set_bus_mute(0, si)
func cura() -> void:
	if botiquines <= 0 or tomero.vida >= IsoVAjustes.VIDAS or tomero.lleva or tomero.estado != "libre": return
	var ya := func(): botiquines -= 1; tomero.vida = minf(IsoVAjustes.VIDAS, tomero.vida + IsoVAjustes.CURA); son.toca("agarra", 0.8)
	tomero.hacer("agacha", 1.1, ya)

## Vuelve a empezar desde el último lugar seguro.
func _empieza() -> void:
	for z in poseidos: z.queue_free()
	poseidos.clear(); _tiempos.clear(); _callar.clear(); hud._dice = []; _fundiendo = false; apuntando = false; acaba = 0.0; var va: int = _guarda.va
	for i in HAY[va].size(): if not _muertos.has(i): var h: Array = HAY[va][i]; var z := suma(h[0], Vector2(h[1], h[2])); z.set_meta("cual", i); _ocupa(z, HACEN[va].get(i, []))
	tomero.carga_cosa(""); tomero.pos = _guarda.pos; tomero.position = Vector3(tomero.pos.x, mundo.piso(tomero.pos.x, tomero.pos.y), tomero.pos.y); tomero.vida = IsoVAjustes.VIDAS; tomero.quema = 0.0; tomero._agarra = null; tomero._ente = null; tomero.en_el_aire = 0.0
	if tiene.escopeta: tomero.cargada = 2; tomero.cartuchos = maxi(tomero.cartuchos, IsoVAjustes.CARTUCHOS)
	tomero.visible = true; tomero.estado = "libre"; tomero.agachado = false; tomero.torcido = 0.0; tomero.ahora = ""; tomero.mira = Vector2(-1, 0); _muerto = 0.0; _negro = 1.0; historia.acomoda(va); foco = tomero.position; if _suelo: _suelo.limpia()
	mundo._siembra(tomero.pos, 60)
func _ocupa(z: IsoVPoseido, q: Array) -> void:
	if q.is_empty(): return
	match q[0]:
		"vaga":
			var r: Array[Vector2] = []; for k: Vector2 in [Vector2(1.0, 0.8), Vector2(-0.3, -1.0), Vector2(-1.0, 0.5)]: r.append(mundo.saca(z.pos + Vector2(k.x * q[1], k.y), 0.4))
			z.ocupa("vaga", z.pos, r)
		"golpea": z.pos = mundo.saca(q[1], 0.35); z.ocupa("golpea", q[2])
		_: z.ocupa(q[0], q[1])
func suma(tipo: String, p: Vector2) -> IsoVPoseido: var z := IsoVPoseido.new(); vp.add_child(z); z.pone(self, tipo, p, ""); poseidos.append(z); return z

func _mide_pantalla() -> void:
	var s := Vector2(get_tree().root.size); _pantalla = s; var dedos := controles.dedos; _lejos = maxf(1.0, roundf(s.y / (IsoVAjustes.ALTO_CELU if dedos else IsoVAjustes.ALTO))); var n := mini(int(_paso_zoom), 1); escala = lerpf(_escala_de(n), _escala_de(n + 1), smoothstep(0.0, 1.0, _paso_zoom - n))
	var t := Vector2i((s / _escala_de(int(_paso_zoom))).ceil()) + Vector2i(4, 4); t += t % 2 # mientras se mueve se dibuja lo de más lejos, y recién al llegar se achica
	if vp.size != t: vp.size = t
	cam.size = t.y / ppm; hud.e = maxf(1.0, roundf(s.y / (290.0 if dedos else 330.0))); final.set_shader_parameter("pantalla", s); final.set_shader_parameter("tam", Vector2(t)); final.set_shader_parameter("escala", escala)

## Quieta, la escala es siempre un número entero: el dibujo no se deforma, solo se ven menos cosas y más grandes.
func _escala_de(n: int) -> float: return maxf(_lejos + n, roundf(_lejos * IsoVAjustes.VISTAS[n]))
func acerca(n: int) -> void:
	n = clampi(n, 0, 2); if n == vista: return
	vista = n; son.toca("elige", 0.25); var c := ConfigFile.new(); c.set_value("camara", "vista", vista); c.save(GUSTOS)
func _zoom(dt: float) -> void:
	_abierta -= dt; _apunto -= dt; if tomero.apunta: _apunto = 0.9 # de lo más cerca, para apuntar se abre un paso
	var meta := 0 if _abierta > 0.0 or historia.mira_a != null or titulo > 0.0 or acaba > 0.0 else mini(vista, 1) if _apunto > 0.0 else vista
	var va := move_toward(_paso_zoom, meta, dt / IsoVAjustes.ACERCA); if va != _paso_zoom: _paso_zoom = va; _mide_pantalla()

## Pone la cámara, y todo lo que depende de para dónde mira: la luna, sus rayos, el pasto y el suelo.
func gira() -> void:
	cam.rotation_degrees = Vector3(IsoVAjustes.ANGULO, IsoVAjustes.GIRO, 0); espeja(IsoVAjustes.ESPEJO); mundo.gira(cam.basis)
	var pone := {"der": cam.basis.x, "arr": cam.basis.y, "mira": -cam.basis.z, "asol": IsoVAjustes.ASOL.normalized(), "sol": load("res://iso_valle/arte/sol.png")}; for k in pone: final.set_shader_parameter(k, pone[k])

## Con -1 el dibujo se muestra dado vuelta de izquierda a derecha.
var espejado := 1.0
func espeja(e: float) -> void: espejado = e; der = cam.basis.x * e; final.set_shader_parameter("espejo", e)

# ---------- de la pantalla al suelo ----------
func en_pantalla(p: Vector3) -> Vector2:
	if cam.projection == Camera3D.PROJECTION_PERSPECTIVE: return Vector2(-999, -999) if cam.is_position_behind(p) else get_tree().root.size / 2.0 + (cam.unproject_position(p) - vp.size / 2.0) * escala
	var d := p - foco; return get_tree().root.size / 2.0 + Vector2(d.dot(der), -d.dot(cam.basis.y)) * ppm * escala
## Una dirección de la pantalla, en el suelo: arriba es para el fondo, y las diagonales van adonde se ven.
func al_suelo(d: Vector2) -> Vector2:
	var x := Vector2(der.x, der.z); var f := Vector2(-cam.basis.z.x, -cam.basis.z.z).normalized(); return (x * d.x + f * (-d.y / sin(deg_to_rad(-IsoVAjustes.ANGULO)))).normalized() * d.length()

# ---------- lo que pasa ----------
func despues(s: float, que: Callable) -> void: _tiempos.append([s, que])
func sacude(f: float) -> void: _tiembla = maxf(_tiembla, f)
func duele() -> void: _dolor = 0.55; sacude(2.0)
func fogonazo(p: Vector3) -> void: _fogon.position = p; _fogon_t = 0.09
func ruido(p: Vector2, r: float, dt: float) -> void:
	for z in poseidos: z.oye(p, r, dt)
func perdio() -> void: _muerto = 0.01; _hechos.perdio = true
func murio(z: IsoVPoseido) -> void:
	if z.has_meta("cual"): _muertos[z.get_meta("cual")] = true
	despues(1.2, func() -> void: if is_instance_valid(z): _suelo.charco(z.pos))

# ---------- el sigilo (lo que preguntan las clases de iso_sigilo/) ----------
var luz_de_tomero := 1.0 ## cuánta luz le da, de 0 a 1
var _suelo: IsoSPiso ## la sangre, y lo que ve cada zombie cuando aparece
var _luz_t := 0.0
var _destella := 0.0
func hay_sigilo() -> bool: return historia.hay_sigilo()
func puede_ahorcar() -> bool: return hay_sigilo() and tomero.de_espaldas() != null
func presa(_z: Iso5Poseido) -> Node3D: return tomero
func va_a_mirar(z: IsoSPoseido) -> bool: return poseidos.filter(func(q): return q != z and q.vivo() and q.estado == "duda" and q._busca.distance_to(z._busca) < 4.0).size() < IsoSAjustes.VAN
func suena(_p: Vector2) -> bool: return false
func golpearon(_p: Vector2) -> void: pass
func como_se_hace() -> String:
	if controles.dedos: return "Agachado hacés menos ruido y les cuesta más verte, sobre todo en el pasto alto o en la acequia. Si no te vio, acercate por la espalda: %s pasa a ser ATACAR." % ("TIRAR" if tomero.armado() else "GOLPEAR")
	return "%s: agacharte. Así hacés menos ruido y les cuesta más verte, sobre todo en el pasto alto o en la acequia. Si no te vio, acercate por la espalda y matalo con %s." % (["B", "A"] if controles.palanca else ["C", "E"])
func _mide_luz(dt: float) -> void:
	_destella = 1.0 if _fogon_t > 0.0 else move_toward(_destella, 0.0, dt * 2.0); _luz_t -= dt; if _luz_t > 0.0: return
	_luz_t = IsoSAjustes.LUZ_CADA; var o := tomero.pos; luz_de_tomero = clampf(maxf((IsoVAjustes.ADENTRO if mundo.adentro(o.x, o.y) else IsoVAjustes.LUNA) + mundo.alumbra(o), _destella), 0.0, 1.0)
func dice(k: String, una := true) -> void: if not (una and _hechos.has(k)): _hechos[k] = true; hud.decir(dialogos[k])
## Lo mismo, pero cada vez que se lo pide.
func otra(k: String) -> void: hud.decir(dialogos[k])

## Un toque o una tecla cualquiera: pasa el título, el diálogo o el final. Devuelve si se usó.
func toco(donde := Vector2(-1, -1)) -> bool:
	if pausado: _pausa(false); return true
	if historia.en_cine(): historia.en_cine().toca(); return true
	if titulo > 0.0:
		if _arranco or _negro > 0.6: return true
		var o := opciones(); if donde.x >= 0.0: elegido = -1; for i in o.size(): if o[i].grow(3).has_point(donde): elegido = i
		if elegido < 0: elegido = 0; return true
		_arranco = true; son.toca("elige", 0.6); return true
	if acaba > 0.98 and not adentro: titulo = 1.0; _arranco = false; elegido = 0; empieza_en(1); titulo = 1.0; hud.vista = null; hud._dice = []; _tiempos.clear(); son.musica("", 0.0)
	if acaba > 0.0 or titulo > 0.0: return true
	if hud.mirando() and not hud.hablando() and hud.vista_t > 1.0: hud._vista_dura = minf(hud._vista_dura, hud.vista_t + 0.6); return true
	if hud.hablando() and (donde.x < 0.0 or Rect2(hud.size * Vector2(0.28, 0.55), hud.size * Vector2(0.44, 0.4)).has_point(donde)): hud.sigue(); return true
	if historia.cabina.abierta: if not hud.hablando() and not _fundiendo: historia.cabina.toca(hud.al_dibujo(donde) if donde.x >= 0.0 else Vector2(-1, -1))
	return historia.cabina.abierta

func _accion() -> Array:
	if puede_ahorcar(): return [tomero.de_espaldas().position + Vector3(0, 1.5, 0), 9.0, "MATAR", tomero.ahorca]
	var m := []; var d := 1e9
	for l in historia.lugares(): var e := Vector2(l[0].x, l[0].z).distance_to(tomero.pos); if e < l[1] and e < d: d = e; m = l
	return m
func accion_texto() -> String: var a := _accion(); return a[2] if a and tomero.estado == "libre" else ""
func accion_donde() -> Vector3: var a := _accion(); return a[0] if a else Vector3.ZERO

func boton(b: String) -> void:
	if b == "lupa": acerca((vista + 1) % 3); return
	if titulo > 0.0 or _muerto > 0.0 or _fundiendo or historia.quieta(): return
	if tomero.estado in ["agarrado", "colgado"]: tomero.forcejea(); return
	if tomero.lleva and b in ["golpe", "salta", "tira"]: historia.se_le_cae(); return
	if b in ["golpe", "ataca"] and puede_ahorcar(): tomero.ahorca(); return
	match b:
		"tira":
			if tomero.apunta: tomero.dispara()
			else: _tira_rapido()
		"golpe": tomero.golpea()
		"salta": tomero.empuja()
		"agacha": tomero.agachado = not tomero.agachado
		"accion": var a := _accion(); if a: a[3].call()
		"cura": cura()
		"mudo": AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))
## TIRAR sin haber apuntado: al que tenga más cerca de adonde mira, con la mira abierta.
func _tira_rapido() -> void:
	var m: IsoVPoseido = null; var d := IsoVAjustes.ALCANCE * 0.8
	for z in poseidos:
		if not z.vivo() or z.caido(): continue
		var l := z.pos.distance_to(tomero.pos); if l < d and absf(angle_difference(tomero.mira.angle(), (z.pos - tomero.pos).angle())) < 0.9 and mundo.corta(tomero.pos, z.pos) > 0.98: d = l; m = z
	if m: tomero.mira = (m.pos - tomero.pos).normalized()
	elif historia.al_ente() != Vector2.INF: tomero.mira = (historia.al_ente() - tomero.pos).normalized()
	tomero.abre = IsoVAjustes.ABRE * 1.7; tomero.dispara()
## Hacia dónde queda la mira al empezar a apuntar: al más cercano que se vea, o para donde estaba mirando.
func primera_mira() -> Vector2:
	var d := tomero.mira; var z := _cercano(10.0); if z and mundo.corta(tomero.pos, z.pos) > 0.98: d = (z.pos - tomero.pos).normalized()
	elif historia.al_ente() != Vector2.INF: d = (historia.al_ente() - tomero.pos).normalized()
	return Vector2(Vector3(d.x, 0, d.y).dot(der), -Vector3(d.x, 0, d.y).dot(cam.basis.y)).normalized()
func _cercano(r: float) -> IsoVPoseido:
	var m: IsoVPoseido = null; for z in poseidos: if z.vivo() and z.pos.distance_to(tomero.pos) < r: r = z.pos.distance_to(tomero.pos); m = z
	return m

func _process(dt: float) -> void:
	if Vector2(get_tree().root.size) != _pantalla: _mide_pantalla() # acá y no con size_changed, que no siempre avisa cuando se va la barra del navegador
	if pausado: hud.queue_redraw(); return
	if historia.en_cine(): return
	dt = minf(dt, 0.05); _calidad(dt); anota(); if acaba >= 1.0 and adentro and not _aviso: _aviso = true; termino.emit(lleva())
	for q in _tiempos.duplicate(): q[0] -= dt; if q[0] <= 0.0: _tiempos.erase(q); q[1].call()
	if titulo > 0.0:
		_negro = move_toward(_negro, 0.0, dt * 0.8)
		if _arranco: titulo -= dt * 1.4; if titulo <= 0.0: historia._presentado = false; empieza_en(DESDE[elegido][1])
	elif _muerto > 0.0:
		_muerto += dt; _negro = clampf((_muerto - 2.0) / 1.2, 0, 1); if _muerto > 3.6: historia.otra_vez()
	elif _fundiendo:
		_negro = move_toward(_negro, 1.0, dt * 1.3); if _negro >= 1.0 and not hud.hablando(): _fundiendo = false; _fundido.call(); foco = (historia.mira_a if historia.mira_a != null else Vector3(tomero.pos.x, 0.8, tomero.pos.y))
	else: _negro = move_toward(_negro, 0.0, dt * 1.2)
	if not hud.hablando() and not _callar.is_empty(): var c: Array = _callar; _callar = []; for q in c: q.call()
	if historia.vuelo.activo:
		controles.lee(dt); mundo.tiembla(dt); if titulo <= 0.0 and acaba <= 0.0 and not _fundiendo: historia.vuelo.avanza(dt)
		if acaba > 0.0: acaba = minf(1.0, acaba + dt * 0.4)
		chispas.avanza(dt); _camara(dt, Vector2.ZERO); hud.avanza(dt); return
	controles.lee(dt); var libre := titulo <= 0.0 and _muerto <= 0.0 and acaba <= 0.0 and not _fundiendo and not historia.quieta(); var q := al_suelo(controles.mueve) if libre else Vector2.ZERO; var al := _apunta() if libre and controles.apunta != Vector2.ZERO else Vector2.ZERO
	tomero.mueve(q, controles.corre and not tomero.agachado, al, dt); tomero.avanza(dt)
	for z in poseidos: z.avanza(dt)
	if titulo <= 0.0: historia.avanza(dt)
	_mide_luz(dt); _suelo.avanza(dt)
	mundo.hora(0.0); mundo.tiembla(dt)
	_pisan(); _viento(dt); mundo.avanza(dt, Vector2(foco.x, foco.z)); chispas.avanza(dt); mundo.rueda.get_child(0).rotation.z += dt * (0.7 + 0.5 * sin(Time.get_ticks_msec() * 0.0004)); _historia(dt); _zoom(dt); _camara(dt, al); hud.avanza(dt); son.oye = tomero.pos

## Lo que levanta la ráfaga donde se está mirando: briznas y hojitas.
var _vuela_t := 0.0
func _viento(dt: float) -> void:
	_vuela_t -= dt; if _vuela_t > 0.0: return
	_vuela_t = 0.05; var p := Vector2(foco.x, foco.z) + Vector2(randf_range(-17, 17), randf_range(-15, 15)); var f := mundo.racha(p); if randf() > f * 0.9 or mundo.adentro(p.x, p.y) != "": return
	var v := IsoVMundo.VIENTO * randf_range(4.0, 7.0); chispas.vuela(Vector3(p.x, mundo.alto(p.x, p.y) + randf_range(0.5, 2.8), p.y), Vector3(v.x, randf_range(-0.2, 0.4), v.y), [Color("d8c070"), Color("a89848"), Color("6c7c38"), Color("c8a058")].pick_random())
var _pisaron := {} ## dónde dejó cada uno la última huella
## Los que se mueven aplastan el pasto, y el que va rápido por el pasto alto levanta briznas.
func _pisan() -> void:
	var l: Array = [[tomero, 0.45, tomero.v.length()]]
	for z in poseidos: if z.vivo() and z.pos.distance_to(tomero.pos) < 24.0: l.append([z, 0.4, 1.0])
	for q in l:
		var p: Vector2 = q[0].pos; var u: Vector2 = _pisaron.get(q[0], Vector2(999, 999)); var d := p - u; if d.length() < 0.2: continue
		_pisaron[q[0]] = p; if u.x > 900.0 or d.length() > 3.0: continue
		mundo.pisa(p, q[1], d); var alto := mundo.pasto_alto(p)
		if alto > 0.4 and q[2] > 2.0 and randf() < 0.55: chispas.salta(Vector3(p.x, mundo.alto(p.x, p.y) + 0.5, p.y), 2 if q[2] < 5.0 else 4, [Color("b8a45c"), Color("8a8440"), Color("d0bc70")].pick_random(), 1.5 + q[2] * 0.15, Vector3(-d.normalized().x * 0.5, 0.9, -d.normalized().y * 0.5), 0.9, 1.3, 4.0)

func _apunta() -> Vector2:
	var a := al_suelo(controles.apunta).normalized(); mira_lejos = 6.0
	if not controles.dedos and not controles.palanca and not apuntando: # el mouse: al punto del suelo, a la altura del pecho
		var m := (controles.raton - get_tree().root.size / 2.0) / (IsoVAjustes.PPM * escala); var p := foco + der * m.x - cam.basis.y * m.y; var h := tomero.position.y + 1.1; p += -cam.basis.z * ((p.y - h) / cam.basis.z.y); var d := Vector2(p.x, p.z) - tomero.pos; var ente: Vector2 = historia.al_ente()
		if ente != Vector2.INF and controles.raton.distance_to(en_pantalla(historia.ente.ojo())) < 1.3 * ppm * escala: d = ente - tomero.pos # el ojo está alto: apuntarle a lo que se ve es apuntarle a él, no al suelo de atrás
		mira_lejos = clampf(d.length(), 1.2, IsoVAjustes.ALCANCE); return d.normalized() if d.length() > 0.2 else a
	var mejor := 0.3; var s := a # con el dedo o la palanca, se arrima al que tiene más cerca de la mira
	for z in poseidos: if z.vivo() and not z.caido(): var d := z.pos - tomero.pos; var f := absf(angle_difference(a.angle(), d.angle())); if d.length() < IsoVAjustes.ALCANCE and f < mejor: mejor = f; s = d.normalized(); mira_lejos = d.length()
	var o: Vector2 = historia.al_ente(); if o != Vector2.INF: var d := o - tomero.pos; var f := absf(angle_difference(a.angle(), d.angle())); if d.length() < IsoVAjustes.ALCANCE and f < mejor * 0.7: s = d.normalized(); mira_lejos = d.length()
	return s

func _primera() -> void: hud.ayuda("Palanca izquierda: caminar; a fondo, correr. A la derecha, los botones de lo que se puede hacer." if controles.dedos else "WASD: caminar. SHIFT: correr. Clic: golpear. ESPACIO: empujar. C: agacharse. E: abrir, agarrar, mirar. V o la rueda: acercar la cámara.", 10.0)
func ayuda_escopeta() -> void: hud.ayuda("Sostené TIRAR: la palanca lleva la mira, y al soltar dispara." if controles.dedos else "Sostené X: las mismas teclas apuntan, y al soltar dispara. Con el mouse: clic derecho apunta y clic tira.", 9.0)
func _historia(dt: float) -> void:
	if acaba > 0.0: acaba = minf(1.0, acaba + dt * 0.4)
	var donde := mundo.adentro(tomero.pos.x, tomero.pos.y) # el techo se abre cuando uno entra
	for n: String in _techo:
		_techo[n] = move_toward(_techo[n], 1.0 if donde == n else 0.0, dt * 3.5); for m: ShaderMaterial in mundo.materiales("techo_" + n): m.set_shader_parameter("saca", _techo[n])

func _camara(dt: float, al: Vector2) -> void:
	var mas := Vector2.ZERO; var con: Vector2 = historia.encuadra(); mas = con # contra el Ente, la cámara se corre para que entren los dos
	if al != Vector2.ZERO: mas = mas * 0.8 + al * minf(lerpf(2.6, 4.2, minf(1.0, _paso_zoom)), mira_lejos * lerpf(0.4, 0.55, minf(1.0, _paso_zoom))) # de cerca se corre más hacia la mira
	var en := Vector2(Vector3(mas.x, 0, mas.y).dot(der), Vector3(mas.x, 0, mas.y).dot(cam.basis.y)) * IsoVAjustes.PPM * escala / (_pantalla * Vector2(0.36, 0.37)); if en.length() > 1.0: mas /= en.length() # sin que Tomero se salga de la pantalla
	var a := Vector3(tomero.pos.x + mas.x, mundo.alto(tomero.pos.x, tomero.pos.y) + 0.8, tomero.pos.y + mas.y); if historia.mira_a != null and titulo <= 0.0: a = historia.mira_a
	foco = foco.lerp(a, 1.0 - exp(-dt * (9.0 if historia.mira_a != null else 4.5))); _tiembla = move_toward(_tiembla, 0.0, dt * 14.0)
	if historia.vuelo.activo:
		historia.vuelo.encuadra(cam, foco, _tiembla); final.set_shader_parameter("corre", Vector2.ZERO); final.set_shader_parameter("centro", foco); final.set_shader_parameter("negro", _negro); final.set_shader_parameter("dolor", 0.0); final.set_shader_parameter("adentro", 0.0); return
	var ve := foco + (cam.basis.x * randf_range(-1, 1) + cam.basis.y * randf_range(-1, 1)) * _tiembla / ppm; var x := ve.dot(cam.basis.x) * ppm; var y := ve.dot(cam.basis.y) * ppm; var fx := floorf(x); var fy := floorf(y)
	cam.position = ve - cam.basis.x * ((x - fx) / ppm) - cam.basis.y * ((y - fy) / ppm) + cam.basis.z * (42.0 if ppm > 10.0 else 110.0); cam.far = 90.0 if ppm > 10.0 else 230.0
	final.set_shader_parameter("corre", Vector2(x - fx, -(y - fy))); final.set_shader_parameter("centro", ve); _dolor = move_toward(_dolor, 0.12 if tomero.vida <= 2 and tomero.vida > 0 else 0.0, dt * 0.8); final.set_shader_parameter("dolor", _dolor); final.set_shader_parameter("negro", _negro); final.set_shader_parameter("adentro", _techo.values().max())
	_fogon_t -= dt; _fogon.light_energy = 3.0 if _fogon_t > 0.0 else 0.0
	var pe := tomero.position + Vector3(0, 1.0, 0)
	for m: ShaderMaterial in [mundo.mat_hojas] + mundo.recortan: m.set_shader_parameter("jugador", pe); m.set_shader_parameter("abre", 1.55)
	var pasa := PackedVector4Array(); pasa.resize(10); pasa[0] = Vector4(tomero.pos.x, tomero.pos.y, 0.75, 1.0); var i := 1
	for z in poseidos: if i < 10 and z.pos.distance_to(tomero.pos) < 13.0: pasa[i] = Vector4(z.pos.x, z.pos.y, 1.0 if not z.parado() else 0.65, 0.9); i += 1
	mundo.mat_mata.set_shader_parameter("pasa", pasa)

## Si el aparato no llega, primero se simplifica el aire y después las sombras.
func _calidad(dt: float) -> void:
	_mide += dt; _cuadros += 1; if _mide < 3.0: return
	var fps := _cuadros / _mide; _mide = 0.0; _cuadros = 0; if titulo > 0.0: return
	if fps < 38.0: _lento += 1.0; if _lento == 1.0: final.set_shader_parameter("pasos", 3) 
	if fps < 30.0 and _lento >= 3.0: for l in mundo.get_children(): if l is DirectionalLight3D: l.directional_shadow_max_distance = 78.0; get_tree().root.get_viewport().positional_shadow_atlas_size = 0; RenderingServer.directional_shadow_atlas_set_size(1024, true)
