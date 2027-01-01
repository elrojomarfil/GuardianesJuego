extends Node
## Tunuyán en vista isométrica. Lo abre scripts/juego.gd (con `adentro`), que le da lo que Tomero trae y recibe lo que se lleva; sola (iso/juego.tscn) tiene un menú para probar cada parte. Arma el lugar, mueve la cámara de a píxeles enteros, reparte los pedidos del jugador y lleva la historia.

signal guardo(estado: Dictionary) ## llegó a algo: es el momento de guardar la partida
signal termino(lleva: Dictionary) ## despegaron: con qué se va
signal listo ## ya está todo armado y se puede ver

var adentro := false ## la abrió el juego: sin menú, y al terminar avisa
var trae := {} ## cartuchos, botiquines, vida, caballito, música, y "sigue": lo de guardo, para seguir desde ahí
var pausado := false
var vista := 0 ## la que eligió con la lupa: 0 la de siempre, 1 cerca, 2 más cerca
var _lejos := 2.0 ## píxeles de pantalla por píxel del dibujo, en la vista de siempre
var _paso_zoom := 0.0 ## por dónde va la cámara, de 0 a 2
var _abierta := 0.0 ## cuánto falta para volver a cerrar después de galopar
var _apunto := 0.0 ## y después de apuntar
const GUSTOS := "user://iso.cfg"
var botiquines := 1
var caballito := false ## Tomero encontró el caballito de madera en el Cap. 1
var _pantalla := Vector2.ZERO
var _guardados := 0 ## cuántas cosas había hechas la última vez que se guardó
var _aviso := false
var mundo: IsoMundo
var tomero: IsoTomero
var caballo: IsoCaballo
var poseidos: Array[IsoPoseido] = []
var chispas: IsoChispas
var son: IsoSonidos
var hud: IsoHud
var controles: IsoControles
var cam: Camera3D
var vp: SubViewport
var final: ShaderMaterial
var dialogos: Dictionary
var foco := Vector3.ZERO
var escala := 2.0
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
var _techo := [0.0, 0.0]
var _guarda := {"pos": Vector2(-10.5, 46.0), "caballo": Vector2(-18.2, 35.4), "montado": false}
var _lento := 0.0
var _cuadros := 0
var _mide := 0.0
var _rect: ColorRect

## Dónde están: tipo, x, z, grupo. Una manada donde dobla el camino, otra en la plaza, y los que rodean el puesto.
const HAY := [["poseido", 14.1, 14.8, "manada"], ["mujer", 17.4, 13.2, "manada"], ["gordo", 19.2, 16.0, "manada"], ["viejita", 15.2, 17.8, "manada"], ["poseido", 21.0, 13.4, "manada"], ["mujer", 11.2, 16.4, "manada"], ["poseido", 17.2, 19.4, "manada"],
	["poseido", 31.0, 4.4, "campo"], ["viejita", -13.6, 26.4, "campo"], ["poseido", 4.8, -7.0, "campo"], ["mujer", 28.0, -9.5, "campo"], ["gordo", -47, 41, "campo"], ["mujer", 53, 0, "campo"], ["poseido", 50, -34, "campo"], ["mujer", -30, 55, "campo"],
	["poseido", -75.4, 27.6, "puesto"], ["mujer", -71.6, 27.4, "puesto"], ["poseido", -69.6, 22.4, "puesto"],
	["poseido", 77.5, 15.2, "plaza"], ["mujer", 79.6, 16.4, "plaza"], ["mujer", 82.0, 15.4, "plaza"], ["gordo", 77.4, 19.4, "plaza"], ["viejita", 83.0, 19.0, "plaza"], ["poseido", 82.6, 22.4, "plaza"], ["mujer", 79.8, 24.0, "plaza"], ["poseido", 77.6, 23.0, "plaza"], ["poseido", 85.0, 21.0, "plaza"],
	["gordo", 14.0, -23.0, "patio"], ["mujer", 27.5, -25.2, "patio"], ["poseido", 37.2, -27.4, "patio"]]
## En qué anda cada uno, por su número: vaga (hasta cuántos metros para cada lado), mira o golpea (qué cosa) o come (qué animal). El que no está se queda parado.
const HACEN := {0: ["come", Vector2(9.5, 12.4)], 1: ["vaga", 3.0], 3: ["vaga", 2.5], 4: ["vaga", 4.0], 5: ["come", Vector2(9.5, 12.4)], 7: ["vaga", 5.0], 8: ["vaga", 3.0], 9: ["vaga", 5.0], 10: ["mira", Vector2(20, -20)], 11: ["vaga", 5.0], 12: ["vaga", 4.0], 13: ["vaga", 5.0], 14: ["vaga", 5.0],
	15: ["golpea", Vector2(-74.0, 24.0)], 16: ["mira", Vector2(-73.4, 23.6)], 17: ["golpea", Vector2(-72.0, 22.4)], 18: ["vaga", 3.0], 19: ["mira", Vector2(80, 20.5)], 20: ["vaga", 2.5], 21: ["mira", Vector2(80, 20.5)], 23: ["vaga", 3.0], 24: ["mira", Vector2(80, 20.5)], 26: ["vaga", 3.0],
	27: ["mira", Vector2(12.6, -30.0)], 28: ["vaga", 3.0], 29: ["vaga", 3.0]}
## El menú: desde dónde se puede probar
const DESDE := [["DESDE EL PRINCIPIO", -1], ["LA CASA, DE TARDE", 10], ["LA NOCHE", 12], ["LA MAÑANA Y LA VUELTA", 13]]
var elegido := 0
var historia: IsoHistoria
var pajaros: IsoPajaros
var _callar: Array = []
var _fundido := Callable()
var _fundiendo := false
var _muertos := {}
## Se va a negro, hace eso y vuelve.
func funde(que: Callable) -> void: _fundido = que; _fundiendo = true
## Cuando terminen de hablar.
func al_callar(que: Callable) -> void: _callar.append(que)
func fin() -> void: acaba = 0.01
func opciones() -> Array: var s := Vector2(get_tree().root.size); var e: float = hud.e; return range(DESDE.size()).map(func(i): return Rect2(s.x / 2 - 92 * e, s.y * 0.5 + i * 19 * e, 184 * e, 17 * e))
func empieza_en(cual: int) -> void:
	_hechos.clear(); _muertos.clear(); tomero.cartuchos = 0; botiquines = maxi(botiquines, 1); _guarda = {"pos": Vector2(-33, 79.4), "caballo": Vector2(-18.2, 35.4), "va": -1 if cual < 10 else cual}
	if cual >= 10:
		_hechos = {"monto": true, "tuCaballo": true, "tuManso": true, "tuManada": true}; for i in 6: _hechos["lugar%d" % i] = true
		_guarda.caballo = IsoHistoria.CORRAL; _guarda.pos = IsoHistoria.CORRAL + Vector2(-1.6, 0) if cual == 15 else Vector2(12.8, -33.0); historia.tarde = 0.0; _guarda.h = {"tapas": [0, 0, 0], "lena": 0, "agua": 0, "comida": 0} if cual == 10 else {"tapas": [2, 2, 2], "lena": 2, "agua": 1, "comida": 1}; _guarda.tarde = 0.0; tomero.cartuchos = 14
	_empieza(); if cual == 10: historia.empieza_la_tarde()
	if cual == 12: hud.cartel("QUE NO ENTREN"); hud.ayuda("Sostené las entradas con el cuerpo y no dejes que se apague el fuego.", 8.0)

func _ready() -> void:
	dialogos = JSON.parse_string(FileAccess.get_file_as_string("res://iso/datos/dialogos.json"))
	vp = SubViewport.new(); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_DISABLED; vp.positional_shadow_atlas_size = 0; add_child(vp)
	cam = Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.near = 1.0; cam.far = 90.0; cam.rotation_degrees = Vector3(IsoAjustes.ANGULO, IsoAjustes.GIRO, 0); vp.add_child(cam)
	var a := Environment.new(); a.background_mode = Environment.BG_COLOR; a.background_color = Color("2a2620"); a.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; a.tonemap_mode = Environment.TONE_MAPPER_LINEAR; cam.environment = a
	final = ShaderMaterial.new(); final.shader = load("res://iso/shaders/final.gdshader"); mundo = IsoMundo.new(); mundo.ambiente = a; mundo.final = final; vp.add_child(mundo); mundo.arma(cam.basis)
	chispas = IsoChispas.new(); chispas.mundo = mundo; vp.add_child(chispas); _fogon = OmniLight3D.new(); _fogon.light_color = Color("ffc878"); _fogon.omni_range = 6.5; _fogon.light_energy = 0.0; vp.add_child(_fogon)
	son = IsoSonidos.new(); add_child(son)
	var c := CanvasLayer.new(); add_child(c); _rect = ColorRect.new(); _rect.set_anchors_preset(Control.PRESET_FULL_RECT); _rect.mouse_filter = Control.MOUSE_FILTER_IGNORE; _rect.material = final; c.add_child(_rect)
	var t := vp.get_texture(); for k in {"chico": t, "chicos": t, "sol": load("res://iso/arte/sol.png"), "der": cam.basis.x, "arr": cam.basis.y, "mira": -cam.basis.z, "asol": IsoAjustes.ASOL.normalized(), "ppm": IsoAjustes.PPM}.keys(): final.set_shader_parameter(k, {"chico": t, "chicos": t, "sol": load("res://iso/arte/sol.png"), "der": cam.basis.x, "arr": cam.basis.y, "mira": -cam.basis.z, "asol": IsoAjustes.ASOL.normalized(), "ppm": IsoAjustes.PPM}[k])
	caballo = IsoCaballo.new(); caballo.j = self; vp.add_child(caballo); caballo.carga("manso", IsoCaballo.REPITEN)
	tomero = IsoTomero.new(); tomero.j = self; vp.add_child(tomero); tomero.carga("tomero", IsoTomero.REPITEN); tomero.arma = tomero.mallas.filter(func(m): return String(m.name).begins_with("escopeta"))[0]
	controles = IsoControles.new(); controles.j = self; c.add_child(controles); hud = IsoHud.new(); hud.j = self; c.add_child(hud)
	pajaros = IsoPajaros.new(); vp.add_child(pajaros); pajaros.arma(self); historia = IsoHistoria.new(); add_child(historia); historia.arma(self); _suelo = IsoSPiso.new(); _suelo.cuesta = true; vp.add_child(_suelo); _suelo.arma(self)
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; Input.emulate_touch_from_mouse = false; Input.emulate_mouse_from_touch = false # el resto del juego va estirado; esta dibuja a la medida de la pantalla (scripts/juego.gd lo deja como estaba)
	var g := ConfigFile.new(); if g.load(GUSTOS) == OK: vista = clampi(int(g.get_value("camara", "vista", 0)), 0, 2)
	if adentro: titulo = 0.0; _entra()
	else: _empieza()
	mundo._siembra(tomero.pos, 60); _mide_pantalla(); (func(): listo.emit()).call_deferred()

# ---------- lo que va y viene con el resto del juego ----------
func _entra() -> void:
	caballito = trae.get("caballito", false); son.con_musica(trae.get("musica", true)); var s: Dictionary = trae.get("sigue", {})
	if s.has("hechos"):
		for k in s.hechos: _hechos[str(k)] = true
		for k in s.muertos: _muertos[int(k)] = true
		var p := func(q: Array) -> Vector2: return Vector2(q[0], q[1])
		_guarda = {"pos": p.call(s.pos), "caballo": p.call(s.caballo), "va": int(s.va)}
		if s.has("h"): _guarda.h = {"tapas": s.h.tapas.map(func(n): return int(n)), "lena": int(s.h.lena), "agua": int(s.h.agua), "comida": int(s.h.comida)}; _guarda.tarde = float(s.tarde)
		_empieza()
	else: empieza_en(int(s.get("va", -1)))
	tomero.cargada = mini(2, int(trae.cartuchos)); tomero.cartuchos = int(trae.cartuchos) - tomero.cargada; botiquines = int(trae.botiquines); _guardados = _hechos.size()
	if not s.has("hechos") and historia.va == -1: hud.capitulo()
func lleva() -> Dictionary: return {"cartuchos": tomero.cartuchos + tomero.cargada, "botiquines": botiquines, "vida": tomero.vida}
## Lo que hace falta para seguir desde el último lugar seguro, en algo que se pueda escribir en JSON.
func estado() -> Dictionary:
	var e := {"va": _guarda.get("va", 0), "pos": [_guarda.pos.x, _guarda.pos.y], "caballo": [_guarda.caballo.x, _guarda.caballo.y], "hechos": _hechos.keys(), "muertos": _muertos.keys()}
	if _guarda.has("h"): e.h = _guarda.h.duplicate(true); e.tarde = _guarda.tarde
	return e
func anota() -> void: _guardados = _hechos.size(); guardo.emit(estado())
func pausar() -> void: if titulo <= 0.0 and _muerto <= 0.0 and acaba <= 0.0 and not hud.hablando(): _pausa(true)
func _pausa(si: bool) -> void: pausado = si; controles.nada(); AudioServer.set_bus_mute(0, si)
func cura() -> void:
	if botiquines <= 0 or tomero.vida >= IsoAjustes.VIDAS or tomero.lleva or tomero.estado != "libre": return
	var ya := func(): botiquines -= 1; tomero.vida = mini(IsoAjustes.VIDAS, tomero.vida + IsoAjustes.CURA); son.toca("agarra", 0.8)
	if tomero.montado: ya.call()
	else: tomero.hacer("agacha", 1.1, ya)

func _empieza() -> void:
	for z in poseidos: z.queue_free()
	poseidos.clear()
	_tiempos.clear(); _callar.clear(); hud._dice = []; _fundiendo = false; apuntando = false; acaba = 0.0; var va: int = _guarda.get("va", 0)
	if va < 10:
		for i in HAY.size(): if not _muertos.has(i): var h: Array = HAY[i]; var z := IsoPoseido.new(); vp.add_child(z); z.pone(self, h[0], Vector2(h[1], h[2]), h[3]); z.set_meta("cual", i); poseidos.append(z); _ocupa(z, HACEN.get(i, []))
	tomero.pos = _guarda.pos; tomero.position = Vector3(tomero.pos.x, mundo.piso(tomero.pos.x, tomero.pos.y), tomero.pos.y); tomero.vida = IsoAjustes.VIDAS; tomero.cargada = 2; tomero.cartuchos = maxi(tomero.cartuchos, IsoAjustes.CARTUCHOS); tomero.estado = "libre"; tomero.montado = false; tomero.agachado = false; tomero.torcido = 0.0; tomero.ahora = ""; tomero.mira = Vector2(-0.6, -0.8)
	caballo.pos = _guarda.caballo; caballo.rumbo = 2.2; caballo.v = 0.0; caballo.y = mundo.piso(caballo.pos.x, caballo.pos.y); caballo.viene = false; _muerto = 0.0; _negro = 1.0; tomero.lleva = ""
	if _guarda.has("h"): historia.h = _guarda.h.duplicate(true); historia.tarde = _guarda.tarde
	if va == 12 and _hechos.has("perdio"): var l: Array = historia.h.tapas; l[l.find(l.min())] = mini(3, l.min() + 1); historia.h.lena = maxi(1, historia.h.lena) # la segunda vez la aguantan mejor
	if _suelo: _suelo.limpia()
	historia.acomoda(va); foco = historia.avioneta.position if va == -1 else tomero.position

func _ocupa(z: IsoPoseido, q: Array) -> void:
	if q.is_empty(): return
	match q[0]:
		"vaga":
			var r: Array[Vector2] = []; for k: Vector2 in [Vector2(1.0, 0.5), Vector2(-0.3, -1.0), Vector2(-0.8, 0.6)]: r.append(mundo.saca(z.pos + k * q[1], 0.4))
			z.ocupa("vaga", z.pos, r)
		"golpea": # contra la pared
			var d: Vector2 = (q[1] - z.pos).normalized()
			for i in 40:
				var p := z.pos + d * 0.15; if mundo.saca(p, 0.35).distance_to(p) > 0.01: break
				z.pos = p
			z.ocupa("golpea", q[1])
		"come": z.pos = mundo.saca(q[1] + (z.pos - q[1]).normalized() * 1.05, 0.3); z.ocupa("come", q[1])
		_: z.ocupa(q[0], q[1])

func _mide_pantalla() -> void:
	var s := Vector2(get_tree().root.size); _pantalla = s; var dedos := controles.dedos; _lejos = maxf(1.0, roundf(s.y / (IsoAjustes.ALTO_CELU if dedos else IsoAjustes.ALTO))); var n := mini(int(_paso_zoom), 1); escala = lerpf(_escala_de(n), _escala_de(n + 1), smoothstep(0.0, 1.0, _paso_zoom - n))
	var t := Vector2i((s / _escala_de(int(_paso_zoom))).ceil()) + Vector2i(4, 4); t += t % 2 # mientras se mueve se dibuja lo de más lejos, y recién al llegar se achica
	if vp.size != t: vp.size = t
	cam.size = t.y / IsoAjustes.PPM; hud.e = maxf(1.0, roundf(s.y / (290.0 if dedos else 330.0))); final.set_shader_parameter("pantalla", s); final.set_shader_parameter("tam", Vector2(t)); final.set_shader_parameter("escala", escala)

## Quieta, la escala es siempre un número entero: el dibujo no se deforma, solo se ven menos cosas y más grandes.
func _escala_de(n: int) -> float: return maxf(_lejos + n, roundf(_lejos * IsoAjustes.VISTAS[n]))
func acerca(n: int) -> void:
	n = clampi(n, 0, 2); if n == vista: return
	vista = n; son.toca("elige", 0.25); var c := ConfigFile.new(); c.set_value("camara", "vista", vista); c.save(GUSTOS)
func _zoom(dt: float) -> void:
	_abierta -= dt; _apunto -= dt; if tomero.apunta: _apunto = 0.9 # de lo más cerca, para apuntar se abre un paso
	if tomero.montado and caballo.v > IsoAjustes.ABRE_AL_GALOPE: _abierta = 1.2
	var meta := 0 if _abierta > 0.0 or historia.mira_a != null or titulo > 0.0 or acaba > 0.0 else mini(vista, 1) if _apunto > 0.0 else vista
	var va := move_toward(_paso_zoom, meta, dt / IsoAjustes.ACERCA); if va != _paso_zoom: _paso_zoom = va; _mide_pantalla()

# ---------- de la pantalla al suelo ----------
func en_pantalla(p: Vector3) -> Vector2: var d := p - foco; return get_tree().root.size / 2.0 + Vector2(d.dot(cam.basis.x), -d.dot(cam.basis.y)) * IsoAjustes.PPM * escala
## Una dirección de la pantalla, en el suelo: arriba es para el fondo, y las diagonales van adonde se ven.
func al_suelo(d: Vector2) -> Vector2:
	var x := Vector2(cam.basis.x.x, cam.basis.x.z); var f := Vector2(-cam.basis.z.x, -cam.basis.z.z).normalized(); return (x * d.x + f * (-d.y / sin(deg_to_rad(-IsoAjustes.ANGULO)))).normalized() * d.length()

# ---------- lo que pasa ----------
func despues(s: float, que: Callable) -> void: _tiempos.append([s, que])
func sacude(f: float) -> void: _tiembla = maxf(_tiembla, f)
func duele() -> void: _dolor = 0.55; sacude(2.0)
func encabrito() -> void: tomero.ahora = ""
func fogonazo(p: Vector3) -> void: _fogon.position = p; _fogon_t = 0.09
func ruido(p: Vector2, r: float, dt: float) -> void:
	if r > 30.0: pajaros.espanta(p, 26.0)
	for z in poseidos: z.oye(p, r, dt)
func perdio() -> void: _muerto = 0.01; _hechos.perdio = true
func murio(z: IsoPoseido) -> void:
	if z.has_meta("cual"): _muertos[z.get_meta("cual")] = true
	despues(1.2, func() -> void: if is_instance_valid(z): _suelo.cuesta = mundo.adentro(z.pos.x, z.pos.y) != 1; _suelo.charco(z.pos))

# ---------- el sigilo (lo que preguntan las clases de iso_sigilo/) ----------
var luz_de_tomero := 1.0 ## cuánta luz le da, de 0 a 1
var _suelo: IsoSPiso ## la sangre, y lo que ve cada zombie cuando aparece
var _luz_t := 0.0
func hay_sigilo() -> bool: return historia.hay_sigilo()
func puede_ahorcar() -> bool: return hay_sigilo() and tomero.de_espaldas() != null
func presa(_z: Iso5Poseido) -> Node3D: return tomero
func va_a_mirar(z: IsoSPoseido) -> bool: return poseidos.filter(func(q): return q != z and q.vivo() and q.estado == "duda" and q._busca.distance_to(z._busca) < 4.0).size() < IsoSAjustes.VAN
func suena(_p: Vector2) -> bool: return false
func golpearon(_p: Vector2) -> void: pass
func como_se_hace() -> String:
	if controles.dedos: return "Agachado hacés menos ruido y les cuesta más verte, sobre todo en el pasto alto. Si no te vio, acercate por la espalda: TIRAR pasa a ser ATACAR."
	return "%s: agacharte. Así hacés menos ruido y les cuesta más verte, sobre todo en el pasto alto. Si no te vio, acercate por la espalda y matalo con %s." % (["B", "A"] if controles.palanca else ["C", "E"])
func _mide_luz(dt: float) -> void:
	_luz_t -= dt; if _luz_t > 0.0: return
	_luz_t = IsoSAjustes.LUZ_CADA; var h := clampf(historia._hora, 0.0, 3.0); var a := int(h); var l := lerpf(IsoAjustes.LUZ[a], IsoAjustes.LUZ[mini(a + 1, 3)], h - a); var o := tomero.pos
	luz_de_tomero = 1.0 if _fogon_t > 0.0 else IsoAjustes.ADENTRO if mundo.adentro(o.x, o.y) else l * (IsoAjustes.A_LA_SOMBRA if mundo.a_la_sombra(o) else 1.0)
func dice(k: String, una := true) -> void: if not (una and _hechos.has(k)): _hechos[k] = true; hud.decir(dialogos[k])

## Un toque o una tecla cualquiera: pasa el título, el diálogo o el final. Devuelve si se usó.
func toco(donde := Vector2(-1, -1)) -> bool:
	if pausado: _pausa(false); return true
	if titulo > 0.0:
		if _arranco or _negro > 0.6: return true
		var o := opciones(); if donde.x >= 0.0: elegido = -1; for i in o.size(): if o[i].grow(3).has_point(donde): elegido = i
		if elegido < 0: elegido = 0; return true
		_arranco = true; son.toca("elige", 0.6); return true
	if acaba > 0.0 and not adentro: if acaba > 0.98: titulo = 1.0; _arranco = false; elegido = 0; empieza_en(-1); son.musica("", 0.0)
	if acaba > 0.0 or titulo > 0.0: return true
	if hud.hablando() and (donde.x < 0.0 or Rect2(hud.size * Vector2(0.28, 0.55), hud.size * Vector2(0.44, 0.4)).has_point(donde)): hud.sigue(); return true
	return false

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
	if tomero.estado == "agarrado": tomero.forcejea(); return
	if b in ["golpe", "ataca"] and puede_ahorcar(): tomero.ahorca(); return
	if tomero.lleva and b in ["golpe", "salta", "tira"]: historia.se_le_cae(); return
	if historia.sin_arma() and b in ["golpe", "salta", "tira"]: return
	match b:
		"tira":
			if tomero.apunta: tomero.dispara()
			else: _tira_rapido()
		"golpe": tomero.golpea()
		"salta":
			if tomero.montado: caballo.salta()
			else: tomero.empuja()
		"agacha": if not tomero.montado: tomero.agachado = not tomero.agachado
		"silba": if not tomero.montado and historia.va in [0, 15]: son.toca("silbido", 0.7); ruido(tomero.pos, 13.0, 0.35); despues(0.5, func(): caballo.viene = true)
		"monta":
			if tomero.montado:
				if caballo.v < 1.2 and not caballo.en_aire: tomero.monta(false)
			elif tomero.pos.distance_to(caballo.pos) < 2.1 and tomero.estado == "libre" and historia.va in [0, 15]:
				tomero.monta(true); if not _hechos.has("monto"): _hechos.monto = true; dice("tuCaballo"); despues(4.0, hud.ayuda.bind("Palanca: apenas corrida va al paso, a fondo galopa. Para el otro lado, frena y da la vuelta." if controles.dedos else "WASD: trote. SHIFT: galope. CTRL: al paso. ESPACIO: salta. Para el otro lado, frena y da la vuelta.", 9.0))
		"accion": var a := _accion(); if a: a[3].call()
		"cura": cura()
		"mudo": AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))
## TIRAR sin haber apuntado: al que tenga más cerca de adonde mira (a caballo, al más cercano), con la mira abierta.
func _tira_rapido() -> void:
	var m: IsoPoseido = null; var d := IsoAjustes.ALCANCE * 0.8
	for z in poseidos:
		if not z.vivo() or z.caido(): continue
		var l := z.pos.distance_to(tomero.pos); if l < d and (tomero.montado or absf(angle_difference(tomero.mira.angle(), (z.pos - tomero.pos).angle())) < 0.7) and mundo.corta(tomero.pos, z.pos) > 0.98: d = l; m = z
	if m: tomero.mira = (m.pos - tomero.pos).normalized()
	if tomero.montado: tomero._mapunta = 0.5
	tomero.abre = IsoAjustes.ABRE * 1.7; tomero.dispara()
## Hacia dónde queda la mira al empezar a apuntar: al más cercano que se vea, o para donde estaba mirando.
func primera_mira() -> Vector2:
	var d := tomero.mira; var z := _cercano(10.0); if z and mundo.corta(tomero.pos, z.pos) > 0.98: d = (z.pos - tomero.pos).normalized()
	return Vector2(Vector3(d.x, 0, d.y).dot(cam.basis.x), -Vector3(d.x, 0, d.y).dot(cam.basis.y)).normalized()
func _cercano(r: float) -> IsoPoseido:
	var m: IsoPoseido = null; for z in poseidos: if z.vivo() and z.pos.distance_to(tomero.pos) < r: r = z.pos.distance_to(tomero.pos); m = z
	return m

func _process(dt: float) -> void:
	if Vector2(get_tree().root.size) != _pantalla: _mide_pantalla() # acá y no con size_changed, que no siempre avisa cuando se va la barra del navegador
	if pausado: hud.queue_redraw(); return
	dt = minf(dt, 0.05); _calidad(dt)
	if _hechos.size() != _guardados and historia.va >= 0 and titulo <= 0.0: anota()
	for q in _tiempos.duplicate(): q[0] -= dt; if q[0] <= 0.0: _tiempos.erase(q); q[1].call()
	if titulo > 0.0:
		_negro = move_toward(_negro, 0.0, dt * 0.8)
		if _arranco: titulo -= dt * 1.4; if titulo <= 0.0: empieza_en(DESDE[elegido][1])
	elif _muerto > 0.0:
		_muerto += dt; _negro = clampf((_muerto - 2.0) / 1.2, 0, 1); if _muerto > 3.6: _empieza()
	elif _fundiendo:
		_negro = move_toward(_negro, 1.0, dt * 1.3); if _negro >= 1.0 and not hud.hablando(): _fundiendo = false; _fundido.call(); foco = (historia.mira_a if historia.mira_a != null else Vector3(tomero.pos.x, 0.8, tomero.pos.y))
	else: _negro = move_toward(_negro, 0.0, dt * 1.2)
	if not hud.hablando() and not _callar.is_empty(): var c: Array = _callar; _callar = []; for q in c: q.call()
	controles.lee(dt); var libre := titulo <= 0.0 and _muerto <= 0.0 and acaba <= 0.0 and not _fundiendo and not historia.quieta(); var q := al_suelo(controles.mueve) if libre else Vector2.ZERO; var al := _apunta() if libre and controles.apunta != Vector2.ZERO else Vector2.ZERO
	if tomero.montado: caballo.manda(q if q.length() > 0.1 else Vector2.ZERO, 0 if controles.paso else 2 if controles.corre else 1, dt); ruido(caballo.pos, [0.0, IsoAjustes.RUIDO_PASO, IsoAjustes.RUIDO_TROTE, IsoAjustes.RUIDO_GALOPE][0 if caballo.v < 0.3 else 1 if caballo.v < 2.4 else 2 if caballo.v < 5.8 else 3], dt); _atropella()
	else: caballo.solo(dt)
	caballo.avanza(dt); tomero.mueve(q, controles.corre and not tomero.agachado, al, dt); tomero.avanza(dt)
	for z in poseidos: z.avanza(dt)
	_mide_luz(dt); _suelo.avanza(dt)
	if historia.en_la_casa(): tomero.pos = tomero.pos.clamp(Vector2(3.5, -44.4), Vector2(40.5, -18.0))
	if titulo <= 0.0: historia.avanza(dt)
	else: mundo.hora(0.0); mundo.casa_prendida(0.3)
	if (tomero.montado and caballo.v > 3.2) or tomero.v.length() > 2.6: pajaros.espanta(tomero.pos, 6.5)
	pajaros.avanza(dt); _pisan(); _viento(dt); mundo.avanza(dt, Vector2(foco.x, foco.z)); chispas.avanza(dt); mundo.rueda.get_child(0).rotation.z += dt * (0.7 + 0.5 * sin(Time.get_ticks_msec() * 0.0004)); _historia(dt); _zoom(dt); _camara(dt, al); hud.avanza(dt); son.oye = tomero.pos

## Lo que levanta la ráfaga donde se está mirando: briznas y hojitas.
var _vuela_t := 0.0
func _viento(dt: float) -> void:
	_vuela_t -= dt; if _vuela_t > 0.0: return
	_vuela_t = 0.05; var p := Vector2(foco.x, foco.z) + Vector2(randf_range(-17, 17), randf_range(-15, 15)); var f := mundo.racha(p); if randf() > f * 0.9 or mundo.adentro(p.x, p.y) > 0: return
	var v := IsoMundo.VIENTO * randf_range(4.0, 7.0); chispas.vuela(Vector3(p.x, mundo.alto(p.x, p.y) + randf_range(0.5, 2.8), p.y), Vector3(v.x, randf_range(-0.2, 0.4), v.y), [Color("d8c070"), Color("a89848"), Color("6c7c38"), Color("c8a058")].pick_random())
var _pisaron := {} ## dónde dejó cada uno la última huella
## Los que se mueven aplastan el pasto, y el que va rápido por el pasto alto levanta briznas.
func _pisan() -> void:
	var l: Array = [[caballo, 0.62, caballo.v]] if tomero.montado else [[caballo, 0.62, caballo.v], [tomero, 0.45, tomero.v.length()]]
	for z in poseidos: if z.vivo() and z.pos.distance_to(tomero.pos) < 24.0: l.append([z, 0.4, 1.0])
	for q in l:
		var p: Vector2 = q[0].pos; var u: Vector2 = _pisaron.get(q[0], Vector2(999, 999)); var d := p - u; if d.length() < 0.2: continue
		_pisaron[q[0]] = p; if u.x > 900.0 or d.length() > 3.0 or (q[0] == caballo and caballo.en_aire): continue
		mundo.pisa(p, q[1], d); var alto := mundo.pasto_alto(p)
		if alto > 0.4 and q[2] > 2.0 and randf() < 0.55: chispas.salta(Vector3(p.x, mundo.alto(p.x, p.y) + 0.5, p.y), 2 if q[2] < 5.0 else 4, [Color("b8a45c"), Color("8a8440"), Color("d0bc70")].pick_random(), 1.5 + q[2] * 0.15, Vector3(-d.normalized().x * 0.5, 0.9, -d.normalized().y * 0.5), 0.9, 1.3, 4.0)

func _apunta() -> Vector2:
	var a := al_suelo(controles.apunta).normalized(); mira_lejos = 6.0
	if not controles.dedos and not controles.palanca and not apuntando: # el mouse: al punto del suelo, a la altura del pecho
		var m := (controles.raton - get_tree().root.size / 2.0) / (IsoAjustes.PPM * escala); var p := foco + cam.basis.x * m.x - cam.basis.y * m.y; var h := tomero.position.y + 1.1; p += -cam.basis.z * ((p.y - h) / cam.basis.z.y); var d := Vector2(p.x, p.z) - tomero.pos; mira_lejos = clampf(d.length(), 1.2, IsoAjustes.ALCANCE); return d.normalized() if d.length() > 0.2 else a
	var mejor := 0.3; var s := a # con el dedo o la palanca, se arrima al que tiene más cerca de la mira
	for z in poseidos: if z.vivo() and not z.caido(): var d := z.pos - tomero.pos; var f := absf(angle_difference(a.angle(), d.angle())); if d.length() < IsoAjustes.ALCANCE and f < mejor: mejor = f; s = d.normalized(); mira_lejos = d.length()
	return s

func _atropella() -> void:
	if caballo.v < 1.5: return
	for z in poseidos:
		if not z.vivo() or z.caido(): continue
		var d := z.pos - caballo.pos - caballo.dir() * 0.7; if d.length() > 1.05 or caballo.y - mundo.piso(z.pos.x, z.pos.y) > 0.8: continue
		if caballo.v > IsoAjustes.PISA: z.pega(6.0, (caballo.dir() + d.normalized() * 0.5).normalized(), true); caballo.v *= 0.86; sacude(2.0); son.toca("golpe", 1.0)
		else: z.suelta((caballo.dir() + d.normalized()).normalized()); caballo.v *= 0.7

func _primera() -> void: hud.ayuda("Palanca izquierda: caminar. Sostené TIRAR: la palanca lleva la mira, y al soltar dispara. Hay un caballo suelto cerca del molino, siguiendo el camino." if controles.dedos else "WASD: caminar. SHIFT: correr. Sostené X: las mismas teclas apuntan, y al soltar dispara. Con el mouse: clic derecho apunta, clic tira o golpea. ESPACIO: empujar. H: botiquín. V o la rueda: acercar la cámara. Hay un caballo suelto cerca del molino, siguiendo el camino.", 11.0)
func _historia(dt: float) -> void:
	if acaba > 0.0: acaba = minf(1.0, acaba + dt * 0.4); if acaba >= 1.0 and adentro and not _aviso: _aviso = true; termino.emit(lleva())
	var donde := mundo.adentro(tomero.pos.x, tomero.pos.y) # el techo se abre cuando uno entra
	for i in 2:
		_techo[i] = move_toward(_techo[i], 1.0 if donde == i + 1 else 0.0, dt * 3.5); var o: String = ["techo", "techo2"][i]; for m: ShaderMaterial in mundo.materiales(o): m.set_shader_parameter("saca", _techo[i])

func _camara(dt: float, al: Vector2) -> void:
	var mas := Vector2.ZERO; if tomero.montado: mas = caballo.dir() * minf(caballo.v * 0.42, 3.6)
	if al != Vector2.ZERO: mas = mas * 0.5 + al * minf(lerpf(2.6, 4.2, minf(1.0, _paso_zoom)), mira_lejos * lerpf(0.4, 0.55, minf(1.0, _paso_zoom))) # de cerca se corre más hacia la mira
	var en := Vector2(Vector3(mas.x, 0, mas.y).dot(cam.basis.x), Vector3(mas.x, 0, mas.y).dot(cam.basis.y)) * IsoAjustes.PPM * escala / (_pantalla * Vector2(0.36, 0.37)); if en.length() > 1.0: mas /= en.length() # sin que Tomero se salga de la pantalla
	var a := Vector3(tomero.pos.x + mas.x, mundo.alto(tomero.pos.x, tomero.pos.y) + 0.8, tomero.pos.y + mas.y); if historia.mira_a != null and titulo <= 0.0: a = historia.mira_a
	foco = foco.lerp(a, 1.0 - exp(-dt * (9.0 if historia.mira_a != null else 4.5))); _tiembla = move_toward(_tiembla, 0.0, dt * 14.0)
	var ve := foco + (cam.basis.x * randf_range(-1, 1) + cam.basis.y * randf_range(-1, 1)) * _tiembla / IsoAjustes.PPM; var x := ve.dot(cam.basis.x) * IsoAjustes.PPM; var y := ve.dot(cam.basis.y) * IsoAjustes.PPM; var fx := floorf(x); var fy := floorf(y)
	cam.position = ve - cam.basis.x * ((x - fx) / IsoAjustes.PPM) - cam.basis.y * ((y - fy) / IsoAjustes.PPM) + cam.basis.z * 42.0
	final.set_shader_parameter("corre", Vector2(x - fx, -(y - fy))); final.set_shader_parameter("centro", ve); _dolor = move_toward(_dolor, 0.12 if tomero.vida <= 2 and tomero.vida > 0 else 0.0, dt * 0.8); final.set_shader_parameter("dolor", _dolor); final.set_shader_parameter("negro", _negro); final.set_shader_parameter("adentro", _techo[0])
	_fogon_t -= dt; _fogon.light_energy = 3.0 if _fogon_t > 0.0 else 0.0
	var pe := tomero.position + Vector3(0, 1.0, 0)
	for m: ShaderMaterial in [mundo.mat_hojas] + mundo.materiales("muros") + mundo.materiales("techo") + mundo.materiales("techo2"): m.set_shader_parameter("jugador", pe); m.set_shader_parameter("abre", 2.0 if tomero.montado else 1.55)
	var pasa := PackedVector4Array(); pasa.resize(10); pasa[0] = Vector4(tomero.pos.x, tomero.pos.y, 0.75, 1.0); pasa[1] = Vector4(caballo.pos.x + caballo.dir().x * 0.6, caballo.pos.y + caballo.dir().y * 0.6, 0.85, 1.0); pasa[2] = Vector4(caballo.pos.x - caballo.dir().x * 0.6, caballo.pos.y - caballo.dir().y * 0.6, 0.85, 1.0); var i := 3
	for z in poseidos: if i < 10 and z.pos.distance_to(tomero.pos) < 13.0: pasa[i] = Vector4(z.pos.x, z.pos.y, 1.0 if not z.parado() else 0.65, 0.9); i += 1
	mundo.mat_mata.set_shader_parameter("pasa", pasa)

## Si el aparato no llega, primero se simplifica el aire y después las sombras.
func _calidad(dt: float) -> void:
	_mide += dt; _cuadros += 1; if _mide < 3.0: return
	var fps := _cuadros / _mide; _mide = 0.0; _cuadros = 0; if titulo > 0.0: return
	if fps < 38.0: _lento += 1.0; if _lento == 1.0: final.set_shader_parameter("pasos", 3) 
	if fps < 30.0 and _lento >= 3.0: for l in mundo.get_children(): if l is DirectionalLight3D: l.directional_shadow_max_distance = 78.0; get_tree().root.get_viewport().positional_shadow_atlas_size = 0; RenderingServer.directional_shadow_atlas_set_size(1024, true)
