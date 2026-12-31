extends Node
## El Cap. 10, "En blanco": el sueño de Josefa. Seis escenas cortadas en seco, cada una en su archivo (scripts/e_*.gd, que extienden SuEscena). Esto es lo que comparten: el dibujo de a píxeles enteros, la cámara, los pedidos del jugador, el menú para probar y los cortes.
## Lo abre scripts/juego.gd (con `adentro`); sola (iso_sueno/juego.tscn) tiene un menú.

signal guardo(estado: Dictionary) ## llegó a algo: es el momento de guardar la partida
signal termino(lleva: Dictionary) ## terminó: con qué se va
signal listo ## ya está todo armado y se puede ver

const DESDE := [["DESDE EL PRINCIPIO", 0], ["EL TREN DEL FUTRE", 1], ["LAS RUINAS", 2], ["LA MESA DE ESPE", 3], ["EL CALLAO", 4], ["LA CASA DEL DIBUJO", 5]]
var ESCENAS := [SuBlanco, SuTren, SuRuinas, SuMesa, SuCallao, SuCasa, SuTubo]
var historia: SuEscena: ## como la llaman los controles del Cap. 6
	get: return escena
var escena: SuEscena
var cual := -1
var adentro := false ## la abrió el juego: sin menú, y al terminar avisa
var trae := {} ## capitulo, musica y "sigue": lo de guardo
var _aviso := false
var josefa: SuJosefa
var cuerpos := {}
var son: SuSonidos
var hud: SuHud
var controles: SuControles
var chispas: SuChispas
var cam: Camera3D
var vp: SubViewport
var final: ShaderMaterial
var dialogos: Dictionary
var foco := Vector3.ZERO
var escala := 2.0
var titulo := 1.0
var acaba := 0.0
var elegido := 0
var apuntando := false
var pausado := false
var vista := 0
var negro := 1.0
var blanco := 0.0
var dolor := 0.0
var _abre := 0.8 ## cuánto se aclara por segundo
var _corte := -1.0
var _tiembla := 0.0
var _arranco := false
var _tiempos: Array = []
var _callar: Array = []
var _medida := Vector2.ZERO
var valle: IsoVMundo ## el del Cap. 1: tarda en armarse, así que se arma una vez, al abrir
## Lo que cada escena puede cambiar del dibujo final, y cómo arranca.
const FINAL := {"rincon": 1.0, "foco": 1.0, "resplandor": 0.5, "pintura": 0.0, "bruma": 0.0, "humo": 0.0, "gris": 0.0, "agua": 0.0, "filtro": Color.WHITE, "color_bruma": Color(0.5, 0.5, 0.5), "color_humo": Color(0.8, 0.72, 0.55)}

func _ready() -> void:
	dialogos = JSON.parse_string(FileAccess.get_file_as_string("res://iso_sueno/datos/dialogos.json")); SuCuerpo._mat = null
	vp = SubViewport.new(); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_DISABLED; vp.positional_shadow_atlas_size = 0; add_child(vp)
	cam = Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.near = 1.0; vp.add_child(cam); var a := Environment.new(); a.background_mode = Environment.BG_COLOR; a.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; a.tonemap_mode = Environment.TONE_MAPPER_LINEAR; cam.environment = a
	chispas = SuChispas.new(); vp.add_child(chispas); son = SuSonidos.new(); add_child(son)
	final = ShaderMaterial.new(); final.shader = load("res://iso_sueno/shaders/final.gdshader"); for k in ["chico", "chicos"]: final.set_shader_parameter(k, vp.get_texture())
	var c := CanvasLayer.new(); add_child(c); var r := ColorRect.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; r.material = final; c.add_child(r)
	valle = IsoVMundo.new(); valle.ambiente = a; valle.final = ShaderMaterial.new(); valle.final.shader = load("res://iso_valle/shaders/final.gdshader"); vp.add_child(valle); valle.arma(); valle.visible = false
	controles = SuControles.new(); controles.j = self; c.add_child(controles); hud = SuHud.new(); hud.j = self; c.add_child(hud)
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; Input.emulate_touch_from_mouse = false; Input.emulate_mouse_from_touch = false
	if adentro: _entra()
	else: va_a(0)
	(func(): listo.emit()).call_deferred()
# ---------- lo que va y viene con el resto del juego ----------
func _entra() -> void:
	titulo = 0.0; son.con_musica(trae.get("musica", true)); var s: Dictionary = trae.get("sigue", {}); va_a(clampi(int(s.get("desde", 0)), 0, DESDE.size() - 1)); _abre = 1.2
	if not s.has("desde"): hud.capitulo("CAPÍTULO 10", ["EN BLANCO"])
func lleva() -> Dictionary: return {}
func estado() -> Dictionary: var n := mini(cual, DESDE.size() - 1); return {"capitulo": 10, "donde": ["EL BLANCO", "EL TREN", "LAS RUINAS", "LA MESA", "EL CALLAO", "LA CASA"][n], "desde": n}

func opciones() -> Array: var s := Vector2(get_tree().root.size); var e: float = hud.e; return range(DESDE.size()).map(func(i): return Rect2(s.x / 2 + (-152 if i < 3 else 4) * e, s.y * 0.54 + (i % 3) * 21 * e, 148 * e, 18 * e))

# ---------- de una escena a la otra ----------
## "Cambia": un pestañeo en negro y ya es otra cosa.
func corta(espera := 0.16) -> void: if _corte < 0.0: _corte = espera; negro = 1.0; son.calla()
func va_a(n: int) -> void:
	if escena: escena.sale(); escena.queue_free(); vp.remove_child(escena)
	cual = n; _tiempos.clear(); _callar.clear(); hud._dice = []; hud.menu = []; hud._ayuda_t = 0.0; blanco = 0.0; dolor = 0.0; _tiembla = 0.0; acaba = 0.0; _corte = -1.0; _abre = 9.0; controles.nada(); chispas.limpia(); chispas.piso = 0.0
	for k in FINAL: final.set_shader_parameter(k, FINAL[k])
	escena = ESCENAS[n].new(); escena.j = self
	if not cuerpos.has(escena.quien): var q := SuJosefa.new(); q.j = self; q.carga(escena.quien); q.repite(Array(q.ap.get_animation_list()).filter(func(a): return String(a).trim_suffix("0") in ["quieto", "camina", "corre", "bandera", "bandera_corre", "bandera_anda", "hoja", "sentada", "grita", "flota", "ahoga"])); cuerpos[escena.quien] = q
	for k in cuerpos: if cuerpos[k].get_parent(): vp.remove_child(cuerpos[k])
	josefa = cuerpos[escena.quien]; vp.add_child(josefa); josefa.estado = "libre"; josefa.v = Vector2.ZERO; josefa._empuje = Vector2.ZERO; josefa._luego = Callable(); josefa.quieta_ = "quieto0"; josefa.camina_ = "camina0"; josefa.corre_ = "corre0"; josefa.pisa = "descalzo"; josefa.ahora = ""; josefa.visible = true; josefa.vida = SuAjustes.VIDAS; josefa.pone("tinte", Color.WHITE); josefa.scale = Vector3.ONE; josefa.position = Vector3.ZERO
	vp.add_child(escena); encuadra(); escena.arma(); escena.empieza(); josefa.mueve(Vector2.ZERO, false, 0.0); josefa.avanza(0.01); foco = escena.camara()
	if adentro and n < DESDE.size(): guardo.emit(estado())
func encuadra() -> void: cam.rotation_degrees = Vector3(escena.angulo, escena.giro, 0); final.set_shader_parameter("espejo", escena.espejo); _mide_pantalla()
func _mide_pantalla() -> void:
	var s := Vector2(get_tree().root.size); _medida = s; escala = maxf(1.0, roundf(s.y / ((SuAjustes.ALTO_CELU if controles.dedos else SuAjustes.ALTO) * escena.alto))); var t := Vector2i((s / escala).ceil()) + Vector2i(4, 4); t += t % 2; if vp.size != t: vp.size = t
	cam.size = t.y / SuAjustes.PPM; cam.far = escena.alcance; hud.e = maxf(1.0, roundf(s.y / (290.0 if controles.dedos else 330.0))); final.set_shader_parameter("pantalla", s); final.set_shader_parameter("tam", Vector2(t)); final.set_shader_parameter("escala", escala)
func en_pantalla(p: Vector3) -> Vector2: var d := p - foco; return get_tree().root.size / 2.0 + Vector2(d.dot(cam.basis.x) * escena.espejo, -d.dot(cam.basis.y)) * SuAjustes.PPM * escala
func al_suelo(d: Vector2) -> Vector2:
	var x := Vector2(cam.basis.x.x, cam.basis.x.z); var f := Vector2(-cam.basis.z.x, -cam.basis.z.z).normalized(); return (x * d.x * escena.espejo + f * (-d.y / maxf(0.5, sin(deg_to_rad(-escena.angulo))))).normalized() * d.length()

# ---------- lo que pasa ----------
func despues(s: float, que: Callable) -> void: _tiempos.append([s, que])
func al_callar(que: Callable) -> void: _callar.append(que)
func sacude(f: float) -> void: _tiembla = maxf(_tiembla, f)
func duele(f := 0.6) -> void: dolor = maxf(dolor, f); sacude(2.0)
func dice(k: String) -> void: hud.decir(dialogos[k])
func fin() -> void: acaba = 0.01
func primera_mira() -> Vector2: return Vector2.RIGHT
func acerca(_n: int) -> void: pass
func pausar() -> void: if titulo <= 0.0 and acaba <= 0.0: _pausa(true)
func _pausa(si: bool) -> void: pausado = si; controles.nada(); AudioServer.set_bus_mute(0, si)
func _accion() -> Array:
	if titulo > 0.0 or acaba > 0.0 or _corte >= 0.0 or escena.quieta() or josefa.estado != "libre": return []
	var m := []; var d := 1e9; for l in escena.lugares(): var e := Vector2(l[0].x, l[0].z).distance_to(josefa.pos); if e < l[1] and e < d: d = e; m = l
	return m
func accion_texto() -> String: var a := _accion(); return a[2] if a else ""
func accion_donde() -> Vector3: var a := _accion(); return a[0] if a else Vector3.ZERO
func toco(donde := Vector2(-1, -1)) -> bool:
	if pausado: _pausa(false); return true
	if titulo > 0.0:
		if _arranco or negro > 0.6: return true
		var o := opciones(); if donde.x >= 0.0: elegido = -1; for i in o.size(): if o[i].grow(3).has_point(donde): elegido = i
		if elegido < 0: elegido = 0; return true
		_arranco = true; son.toca("elige", 0.6); return true
	if acaba > 0.0 and not adentro: if acaba > 0.98: titulo = 1.0; _arranco = false; elegido = 0; negro = 1.0; va_a(0); _abre = 0.8
	if acaba > 0.0 or titulo > 0.0: return true
	if hud.menu and not hud.hablando(): hud.toca_menu(donde); return true
	if hud.hablando() and (donde.x < 0.0 or Rect2(hud.size * Vector2(0.28, 0.5), hud.size * Vector2(0.44, 0.45)).has_point(donde)): hud.sigue(); return true
	return false
func boton(b: String) -> void:
	if titulo > 0.0 or acaba > 0.0 or _corte >= 0.0: return
	match b:
		"accion": var a := _accion(); if a: a[3].call()
		"mudo": AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))
		"salta", "golpe": var l := escena.botones(); if l: escena.boton(l[0][0])
		_: for q in escena.botones(): if q[0] == b: escena.boton(b); return

func _process(dt: float) -> void:
	if pausado: hud.queue_redraw(); return
	dt = minf(dt, 0.05); if Vector2(get_tree().root.size) != _medida: _mide_pantalla()
	if _corte >= 0.0:
		_corte -= dt; if _corte < 0.0: va_a(cual + 1)
	else: negro = move_toward(negro, clampf(acaba * 2.0, 0.0, 1.0), dt * _abre) if acaba <= 0.0 else 1.0
	if titulo > 0.0: if _arranco: titulo -= dt * 1.4; if titulo <= 0.0: negro = 1.0; va_a(DESDE[elegido][1]); _abre = 1.2; if cual == 0: hud.capitulo("CAPÍTULO 10", ["EN BLANCO"])
	if acaba > 0.0: acaba = minf(1.0, acaba + dt * 0.6)
	if adentro and acaba >= 1.0 and not _aviso: _aviso = true; termino.emit(lleva())
	var esta := escena
	for q in _tiempos.duplicate(): if _tiempos.has(q): q[0] -= dt; if q[0] <= 0.0: _tiempos.erase(q); q[1].call(); if escena != esta: break
	if not hud.hablando() and not _callar.is_empty(): var c: Array = _callar; _callar = []; for q in c: q.call()
	controles.lee(dt); var libre := titulo <= 0.0 and acaba <= 0.0 and _corte < 0.0 and not escena.quieta(); josefa.mueve(al_suelo(controles.mueve) if libre else Vector2.ZERO, controles.corre, dt); josefa.avanza(dt)
	if _corte < 0.0: escena.t += dt; escena.avanza(dt)
	chispas.avanza(dt); _camara(dt); hud.avanza(dt)
func _camara(dt: float) -> void:
	var P := SuAjustes.PPM; foco = foco.lerp(escena.camara(), 1.0 - exp(-dt * 5.0)); _tiembla = move_toward(_tiembla, 0.0, dt * 14.0); dolor = move_toward(dolor, 0.0, dt * 0.8)
	var ve := foco + (cam.basis.x * randf_range(-1, 1) + cam.basis.y * randf_range(-1, 1)) * _tiembla / P; var x := ve.dot(cam.basis.x) * P; var y := ve.dot(cam.basis.y) * P; var fx := floorf(x); var fy := floorf(y)
	cam.position = ve - cam.basis.x * ((x - fx) / P) - cam.basis.y * ((y - fy) / P) + cam.basis.z * escena.lejos
	var F := final; F.set_shader_parameter("corre", Vector2(x - fx, -(y - fy))); F.set_shader_parameter("lugar", Vector2(x, -y)); F.set_shader_parameter("negro", negro); F.set_shader_parameter("blanco", blanco); F.set_shader_parameter("dolor", dolor)
