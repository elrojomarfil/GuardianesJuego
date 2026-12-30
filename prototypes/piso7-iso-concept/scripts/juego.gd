# PROTOTYPE - NOT FOR PRODUCTION
extends Node
## El piso 7 del Cap. 3 en vista isométrica: la muestra. Arma el lugar, mueve la cámara de a píxeles enteros, dibuja la luz aparte, reparte los pedidos del jugador y lleva la partida.

var mundo: Mundo
var josefa: Josefa
var ramirez: Ramirez
var historia: Historia
var chispas: Chispas
var son: Sonidos
var hud: Hud
var controles: Controles
var cam: Camera3D
var cam_luz: Camera3D
var vp: SubViewport ## el dibujo: chico, de píxeles enteros
var vl: SubViewport ## la luz: más fina, para que nunca se vea pixelada
var va: SubViewport ## el aire
var final: ShaderMaterial
var mat_aire: ShaderMaterial
var dialogos: Dictionary
var foco := Vector3.ZERO
var escala := 2.0
var titulo := 1.0
var acaba := 0.0
var mira_lejos := 5.0
var apuntando := false ## con los dedos: la palanca lleva la mira
var nervios := 0.0 ## la linterna titila
var guia: Variant = null
var murio_en := Vector2(17, 6)
var vista := 0
var elegido := 0
var _lejos := 2.0
var _paso_zoom := 0.0
var _arranco := false
var _hechos := {}
var _tiempos: Array = []
var _callar: Array = []
var _tiembla := 0.0
var _dolor := 0.0
var _negro := 1.0
var _muerto := 0.0
var _guarda := {}
var _destellos: Array = []
var _fina := 2.0
var _lento := 0
var _cuadros := 0
var _mide := 0.0
var _medida := Vector2.ZERO
const GUSTOS := "user://iso.cfg"
const DESDE := [["DESDE EL PRINCIPIO", 0], ["CON LA LINTERNA", 1], ["EL PASILLO", 2], ["EL 7 A", 3], ["RAMÍREZ", 4]]

func _ready() -> void:
	dialogos = JSON.parse_string(FileAccess.get_file_as_string("res://datos/dialogos.json")); vp = _vista(false); vp.own_world_3d = true; vl = _vista(false); vl.world_3d = vp.find_world_3d(); va = _vista(true)
	cam = _camara_en(vp, 1); cam_luz = _camara_en(vl, 2); mundo = Mundo.new(); vp.add_child(mundo); mundo.arma(); Cuerpo.mat = mundo.material("cuerpo"); mat_aire = mundo.material("aire")
	var r := ColorRect.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.material = mat_aire; va.add_child(r); chispas = Chispas.new(); chispas.mundo = mundo; vp.add_child(chispas); son = Sonidos.new(); add_child(son)
	var c := CanvasLayer.new(); add_child(c); final = ShaderMaterial.new(); final.shader = load("res://shaders/final.gdshader"); var f := ColorRect.new(); f.set_anchors_preset(Control.PRESET_FULL_RECT); f.mouse_filter = Control.MOUSE_FILTER_IGNORE; f.material = final; c.add_child(f)
	final.set_shader_parameter("chico", vp.get_texture()); final.set_shader_parameter("clara", vl.get_texture()); final.set_shader_parameter("aire", va.get_texture()); mat_aire.set_shader_parameter("chico", vp.get_texture()); mat_aire.set_shader_parameter("clara", vl.get_texture()); mat_aire.set_shader_parameter("der", cam.basis.x); mat_aire.set_shader_parameter("arr", cam.basis.y); mat_aire.set_shader_parameter("mira", -cam.basis.z)
	josefa = Josefa.new(); josefa.j = self; vp.add_child(josefa); josefa.arma_(); ramirez = Ramirez.new(); ramirez.j = self; vp.add_child(ramirez); ramirez.arma_(); mundo.reparte()
	controles = Controles.new(); controles.j = self; c.add_child(controles); hud = Hud.new(); hud.j = self; c.add_child(hud); historia = Historia.new(); add_child(historia); historia.arma(self)
	var g := ConfigFile.new(); if g.load(GUSTOS) == OK: vista = clampi(int(g.get_value("camara", "vista", 0)), 0, 2)
	empieza_en(0)
func _vista(plana: bool) -> SubViewport: var v := SubViewport.new(); v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; v.msaa_3d = Viewport.MSAA_DISABLED; v.positional_shadow_atlas_size = 0; v.disable_3d = plana; add_child(v); return v
func _camara_en(v: SubViewport, capa: int) -> Camera3D: var k := Camera3D.new(); k.projection = Camera3D.PROJECTION_ORTHOGONAL; k.near = 1.0; k.far = 80.0; k.rotation_degrees = Vector3(Ajustes.ANGULO, Ajustes.GIRO, 0); k.cull_mask = capa; var a := Environment.new(); a.background_mode = Environment.BG_COLOR; a.background_color = Color.BLACK; k.environment = a; v.add_child(k); return k

# ---------- la partida ----------
func opciones() -> Array: var s := Vector2(get_tree().root.size); var e: float = hud.e; return range(DESDE.size()).map(func(i): return Rect2(s.x / 2 - 92 * e, s.y * 0.5 + i * 19 * e, 184 * e, 17 * e))
func empieza_en(cual: int) -> void: _guarda = historia.desde(cual); _empieza()
func _empieza() -> void:
	_tiempos.clear(); _callar.clear(); _destellos.clear(); hud._dice = []; hud._cartel_t = 0.0; hud._ayuda_t = 0.0; apuntando = false; acaba = 0.0; guia = null; nervios = 0.0; var g := _guarda; var J := josefa; _hechos = g.dichos.duplicate()
	J.pos = g.pos; J.mira = (g.mira as Vector2).normalized(); J.v = Vector2.ZERO; J.vida = g.vida; J.linterna = g.linterna; J.bateria = g.bateria; J.pilas = g.pilas; J.pistola = g.pistola; J.cargada = g.cargada; J.balas = g.balas; J.botiquin = g.botiquin; J.estado = "libre"; J.ahora = ""; J._agarra = null; J.position = Vector3(J.pos.x, 0, J.pos.y)
	historia.acomoda(g.paso, g.tiene); mundo.olvida(); mundo.ahi = ""; mundo.baja_ya(J.pos); mundo.baja_ya(J.pos); _muerto = 0.0; _negro = 1.0; foco = J.position + Vector3(0, 0.8, 0); _mide_pantalla()
func guarda(paso: String) -> void: var J := josefa; murio_en = ramirez.pos; _guarda = {"paso": paso, "pos": J.pos, "mira": J.mira, "tiene": historia.tiene.duplicate(), "dichos": _hechos.duplicate(), "vida": maxi(J.vida, 4), "linterna": J.linterna, "bateria": maxf(J.bateria, 0.4), "pilas": J.pilas, "pistola": J.pistola, "cargada": J.cargada, "balas": J.balas, "botiquin": J.botiquin}
func perdio() -> void: _muerto = 0.01
func fin() -> void: acaba = 0.01

# ---------- la pantalla ----------
func _mide_pantalla() -> void:
	var s := Vector2(get_tree().root.size); _medida = s; var dedos := controles.dedos; _lejos = maxf(1.0, roundf(s.y / (Ajustes.ALTO_CELU if dedos else Ajustes.ALTO))); var n := mini(int(_paso_zoom), 1); escala = lerpf(_escala_de(n), _escala_de(n + 1), smoothstep(0.0, 1.0, _paso_zoom - n))
	var t := Vector2i((s / _escala_de(int(_paso_zoom))).ceil()) + Vector2i(4, 4); t += t % 2 # mientras se mueve se dibuja lo de más lejos, y recién al llegar se achica
	if vp.size != t: vp.size = t
	var l := Vector2i(Vector2(t) * minf(_fina, escala)); if vl.size != l: vl.size = l
	var a := Vector2i(Vector2(t) * 0.5); if va.size != a: va.size = a
	cam.size = t.y / Ajustes.PPM; cam_luz.size = cam.size; hud.e = maxf(1.0, roundf(s.y / (290.0 if dedos else 330.0))); final.set_shader_parameter("pantalla", s); final.set_shader_parameter("tam", Vector2(t)); final.set_shader_parameter("escala", escala); mat_aire.set_shader_parameter("tam", Vector2(t)); mat_aire.set_shader_parameter("metros", Vector2(t) / Ajustes.PPM)
func _escala_de(n: int) -> float: return maxf(_lejos + n, roundf(_lejos * Ajustes.VISTAS[n]))
func acerca(n: int) -> void:
	n = clampi(n, 0, 2); if n == vista: return
	vista = n; son.toca("elige", 0.25); var c := ConfigFile.new(); c.set_value("camara", "vista", vista); c.save(GUSTOS)
func _zoom(dt: float) -> void: var x := move_toward(_paso_zoom, 0.0 if titulo > 0.0 or acaba > 0.0 else float(mini(vista, 1) if josefa.apunta else vista), dt / Ajustes.ACERCA); if x != _paso_zoom: _paso_zoom = x; _mide_pantalla()
func en_pantalla(p: Vector3) -> Vector2: var d := p - foco; return get_tree().root.size / 2.0 + Vector2(d.dot(cam.basis.x), -d.dot(cam.basis.y)) * Ajustes.PPM * escala
func al_suelo(d: Vector2) -> Vector2: var x := Vector2(cam.basis.x.x, cam.basis.x.z); var f := Vector2(-cam.basis.z.x, -cam.basis.z.z).normalized(); return (x * d.x + f * (-d.y / sin(deg_to_rad(-Ajustes.ANGULO)))).normalized() * d.length()

# ---------- lo que pasa ----------
func despues(s: float, que: Callable) -> void: _tiempos.append([s, que])
func al_callar(que: Callable) -> void: _callar.append(que)
func sacude(f: float) -> void: _tiembla = maxf(_tiembla, f)
func duele() -> void: _dolor = 0.55; sacude(2.0)
func destello(p: Vector3, c: Color, r: float, cuanto: float) -> void: _destellos.append([p, c, r, cuanto, cuanto])
func fogonazo(p: Vector3) -> void: destello(p, Color(2.6, 1.9, 1.0), 6.5, 0.09)
func traza(a: Vector3, b: Vector3) -> void: var n := int(a.distance_to(b) / 0.9); for i in range(1, n): chispas.salta(a.lerp(b, float(i) / n), 1, Color("ffe9b0"), 0.05, Vector3.UP, 0.05, 1.1, 0.0)
func ruido(p: Vector2, r: float) -> void: ramirez.oye(p, r)
func dice(k: String, una := true) -> void: if not (una and _hechos.has(k)): _hechos[k] = true; hud.decir(dialogos[k])
func se_ve(p: Vector2) -> bool: return mundo.corta(josefa.pos, p, 2.3) > 0.95

## Un toque o una tecla cualquiera: pasa el título, el diálogo o el final. Devuelve si se usó.
func toco(donde := Vector2(-1, -1)) -> bool:
	if titulo > 0.0:
		if _arranco or _negro > 0.6: return true
		var o := opciones(); if donde.x >= 0.0: elegido = -1; for i in o.size(): if o[i].grow(3).has_point(donde): elegido = i
		if elegido < 0: elegido = 0; return true
		_arranco = true; son.toca("elige", 0.6); return true
	if acaba > 0.0: if acaba > 0.98: titulo = 1.0; _arranco = false; elegido = 0; empieza_en(0)
	if acaba > 0.0 or titulo > 0.0: return true
	if donde.x >= 0.0 and josefa.linterna and hud.caja_pila().has_point(donde): boton("pilas"); return true
	if donde.x >= 0.0 and josefa.pistola and hud.caja_arma().has_point(donde): boton("cambia"); return true
	if hud.hablando() and (donde.x < 0.0 or Rect2(hud.size * Vector2(0.24, 0.6), hud.size * Vector2(0.48, 0.4)).has_point(donde)): hud.sigue(); return true
	return false
var _acc := {}
func accion_texto() -> String: return _acc.t if _acc and josefa.estado == "libre" and not hud.hablando() else ""
func accion_donde() -> Vector3: return _acc.p if _acc else Vector3.ZERO
func boton(b: String) -> void:
	if b == "lupa": acerca((vista + 1) % 3); return
	if titulo > 0.0 or _muerto > 0.0 or acaba > 0.0 or historia.quieta(): return
	if josefa.estado == "agarrada": josefa.forcejea(); return
	match b:
		"tira": if josefa.pistola: _tira()
		"golpe": if josefa.pistola: josefa.golpea()
		"salta": if josefa.pistola: josefa.empuja()
		"cambia": josefa.recarga()
		"pilas": josefa.cambia_pila()
		"cura": josefa.cura()
		"accion": if _acc and accion_texto(): _acc.f.call()
		"mudo": AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))
## TIRAR sin haber apuntado: a Ramírez, si lo tiene adelante, con la mira abierta.
func _tira() -> void:
	if not josefa.apunta:
		var d := ramirez.pos - josefa.pos; if ramirez.tirable() and not ramirez.arriba() and se_ve(ramirez.pos) and absf(angle_difference(josefa.mira.angle(), d.angle())) < 1.1: josefa.mira = d.normalized()
		josefa.abre = 6.0
	josefa.dispara()
func primera_mira() -> Vector2:
	var d := josefa.mira; if josefa.pistola and ramirez.tirable() and not ramirez.arriba() and se_ve(ramirez.pos): d = (ramirez.pos - josefa.pos).normalized()
	return Vector2(Vector3(d.x, 0, d.y).dot(cam.basis.x), -Vector3(d.x, 0, d.y).dot(cam.basis.y)).normalized()
func _apunta() -> Vector2:
	var a := al_suelo(controles.apunta).normalized(); mira_lejos = 5.0; var R := ramirez; var hay := josefa.pistola and R.tirable() and (se_ve(R.pos) or R.arriba())
	if not controles.dedos and not controles.palanca and not apuntando: # el mouse: al punto del suelo, a la altura del pecho
		var m := (controles.raton - get_tree().root.size / 2.0) / (Ajustes.PPM * escala); var p := foco + cam.basis.x * m.x - cam.basis.y * m.y; p += -cam.basis.z * ((p.y - 1.0) / cam.basis.z.y); var d := Vector2(p.x, p.z) - josefa.pos; mira_lejos = clampf(d.length(), 1.2, 9.0); return d.normalized() if d.length() > 0.2 else a
	if hay and not R.arriba(): var d := R.pos - josefa.pos; if absf(angle_difference(a.angle(), d.angle())) < 0.32: mira_lejos = d.length(); return d.normalized() # se arrima al que tiene cerca de la mira
	return a

func _process(dt: float) -> void:
	dt = minf(dt, 0.05); _calidad(dt); if Vector2(get_tree().root.size) != _medida: _mide_pantalla()
	for q in _tiempos.duplicate(): q[0] -= dt; if q[0] <= 0.0: _tiempos.erase(q); q[1].call()
	if titulo > 0.0:
		_negro = move_toward(_negro, 0.0, dt * 0.8); if _arranco: titulo -= dt * 1.4; if titulo <= 0.0: empieza_en(DESDE[elegido][1])
	elif _muerto > 0.0:
		_muerto += dt; _negro = clampf((_muerto - 1.8) / 1.2, 0, 1); if _muerto > 3.4: _empieza(); dice("c3Reinicio", false)
	elif acaba > 0.0: acaba = minf(1.0, acaba + dt * 0.45); _negro = clampf(acaba * 1.6, 0.0, 1.0)
	else: _negro = move_toward(_negro, 0.0, dt * 0.9)
	if titulo <= 0.0 and _negro < 0.35 and historia.paso == "pieza": dice("c3Intro")
	if not hud.hablando() and not _callar.is_empty(): var c := _callar; _callar = []; for q in c: q.call()
	controles.lee(dt); var libre := titulo <= 0.0 and _muerto <= 0.0 and acaba <= 0.0 and not historia.quieta(); var q := al_suelo(controles.mueve) if libre else Vector2.ZERO; var al := _apunta() if libre and josefa.linterna and controles.apunta != Vector2.ZERO else Vector2.ZERO
	if guia != null: q = ((guia as Vector2) - josefa.pos).limit_length(1.0)
	josefa.mueve(q, controles.corre and guia == null, al, dt); josefa.avanza(dt); ramirez.avanza(dt); if titulo <= 0.0 and acaba <= 0.0 and _muerto <= 0.0: historia.avanza(dt)
	_acc = historia.cerca() if libre else {}; mundo.avanza(dt, josefa.pos); chispas.avanza(dt); _zoom(dt); _camara(dt, al); _luz(dt); hud.avanza(dt); son.oye = josefa.pos

func _camara(dt: float, al: Vector2) -> void:
	var mas := josefa.mira * 0.55; if al != Vector2.ZERO: mas = al * minf(2.6, mira_lejos * 0.45)
	var a := Vector3(josefa.pos.x + mas.x, 0.8, josefa.pos.y + mas.y); foco = foco.lerp(a, 1.0 - exp(-dt * 4.0)); _tiembla = move_toward(_tiembla, 0.0, dt * 14.0)
	var mira_a := foco + (cam.basis.x * randf_range(-1, 1) + cam.basis.y * randf_range(-1, 1)) * _tiembla / Ajustes.PPM; var x := mira_a.dot(cam.basis.x) * Ajustes.PPM; var y := mira_a.dot(cam.basis.y) * Ajustes.PPM; var fx := floorf(x); var fy := floorf(y); var ce := mira_a - cam.basis.x * ((x - fx) / Ajustes.PPM) - cam.basis.y * ((y - fy) / Ajustes.PPM)
	cam.position = ce + cam.basis.z * 40.0; cam_luz.position = cam.position; mat_aire.set_shader_parameter("centro", ce); final.set_shader_parameter("corre", Vector2(x - fx, -(y - fy))); _dolor = move_toward(_dolor, 0.14 if josefa.vida <= 2 and josefa.vida > 0 else 0.0, dt * 0.8); final.set_shader_parameter("dolor", _dolor); final.set_shader_parameter("negro", _negro)
	final.set_shader_parameter("miedo", 0.0 if not historia.oscuro else 1.0 if ramirez.vivo() else 0.55)

var _luz_a := Vector2.DOWN ## la linterna llega un poquito después que el cuerpo
func _luz(dt: float) -> void:
	var J := josefa; _luz_a = Vector2.from_angle(lerp_angle(_luz_a.angle(), J.mira.angle(), 1.0 - exp(-dt * 11.0))); var paso := sin(Time.get_ticks_msec() * 0.009) * 0.025 * minf(1.0, J.v.length()); var d := _luz_a.rotated(paso + (sin(Time.get_ticks_msec() * 0.03) * 0.5 if J.estado == "agarrada" else 0.0)); var h := 1.25 if J.apunta else 1.05
	if J.estado == "muerta": h = 0.12
	mundo.pon("lin_f", J.fuerza(dt)); mundo.pon("lin_p", Vector3(J.pos.x + d.x * 0.42, h, J.pos.y + d.y * 0.42)); mundo.pon("lin_d", Vector3(d.x, -0.22 if J.estado != "muerta" else 0.0, d.y).normalized()); mundo.pon("noche", Ajustes.NOCHE if historia.oscuro else 0.34); mundo.mat_memoria.set_shader_parameter("todo", 0.0 if historia.oscuro else 1.0)
	mundo.pon("cuerpos", PackedVector4Array([Vector4(J.pos.x, J.pos.y, 0.21, 1.6), Vector4(ramirez.pos.x, ramirez.pos.y, 0.36, 0.95) if ramirez.visible and not ramirez.arriba() else Vector4.ZERO, Vector4.ZERO]))
	var l := []; var todo := Rect2(Vector2.ZERO, Mundo.TAM); 
	for q in _destellos.duplicate():
		q[3] -= dt; if q[3] <= 0.0: _destellos.erase(q); continue
		l.append([q[0], q[2], q[1] * (q[3] / q[4]) * 1.4, todo])
	l.append_array(historia.luces()); var p := PackedVector4Array(); var c := PackedVector4Array(); var r := PackedVector4Array(); p.resize(8); c.resize(8); r.resize(8)
	for i in mini(8, l.size()): var q: Array = l[i]; p[i] = Vector4(q[0].x, q[0].y, q[0].z, q[1]); c[i] = Vector4(q[2].r, q[2].g, q[2].b, 0); r[i] = Vector4(q[3].position.x, q[3].position.y, q[3].end.x, q[3].end.y)
	mundo.pon("luz_p", p); mundo.pon("luz_c", c); mundo.pon("luz_r", r)

## Si el aparato no llega, primero la luz se dibuja menos fina y después el aire con menos pasos.
func _calidad(dt: float) -> void:
	_mide += dt; _cuadros += 1; if _mide < 3.0: return
	var fps := _cuadros / _mide; _mide = 0.0; _cuadros = 0; if fps > 40.0 or OS.has_feature("movie"): return
	_lento += 1
	if _lento == 2: _fina = 1.3; _mide_pantalla()
	elif _lento == 4: mat_aire.set_shader_parameter("pasos", 12); _fina = 1.0; _mide_pantalla()
