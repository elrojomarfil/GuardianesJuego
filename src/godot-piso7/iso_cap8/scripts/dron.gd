class_name Iso8Dron
extends Node3D
## El dron que barre la calle con su luz. No se lo puede bajar. Si te agarra la luz descarga y llama a los que estén cerca; si algo te tapa de arriba, te pierde. También levanta a los que quedaron tirados.

var j: Node
var pos := Vector2.ZERO
var ruta: Array[Vector2] = []
var activo := false
var visto := 0.0 ## 0 a 1
var alerta := 0.0
var foco := Vector2.ZERO ## dónde da la luz
var cuerpo: Iso5Cuerpo ## el que está levantando
var _sube := 0.0
var _k := 0
var _t := randf() * 9.0
var _espera := 0.0
var _luz: SpotLight3D
var _malla: MeshInstance3D
var _cono: MeshInstance3D
var _haz: ShaderMaterial
const HAZ := "shader_type spatial;\nrender_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;\nuniform vec4 color : source_color = vec4(1.0);\nuniform float fuerza = 0.1;\nvoid fragment() { ALBEDO = color.rgb; ALPHA = fuerza * pow(1.0 - UV.y, 0.6) * smoothstep(0.0, 0.5, abs(dot(normalize(NORMAL), VIEW))); }"
func arma(juego: Node, mundo: Iso5Mundo) -> void:
	j = juego; mundo.add_child(self); var n: Node3D = load("res://iso_cap8/modelos/dron.glb").instantiate(); add_child(n); _malla = n.find_children("*", "MeshInstance3D")[0]; _malla.material_override = Iso5Cuerpo._mat; _malla.set_instance_shader_parameter("tinte", Color(2.3, 2.3, 2.5)); _malla.extra_cull_margin = 2.0; _malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_luz = SpotLight3D.new(); _luz.spot_range = 17.0; _luz.spot_angle = 18.0; _luz.spot_attenuation = 0.4; _luz.spot_angle_attenuation = 0.4; add_child(_luz)
	var c := CylinderMesh.new(); c.top_radius = 0.12; c.bottom_radius = Iso8Ajustes.DRON_RADIO * 0.95; c.height = 1.0; c.radial_segments = 20; c.rings = 1; c.cap_top = false; c.cap_bottom = false; _haz = ShaderMaterial.new(); _haz.shader = Shader.new(); _haz.shader.code = HAZ; _cono = MeshInstance3D.new(); _cono.mesh = c; _cono.material_override = _haz; _cono.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mundo.add_child(_cono); termina()
func empieza(l: Array[Vector2]) -> void: ruta = l; pos = l[0]; foco = pos; activo = true; visible = true; _cono.visible = true; _k = 0; visto = 0.0; alerta = 0.0; _espera = 0.0; cuerpo = null; _pone(0.0)
func termina() -> void: activo = false; visible = false; _cono.visible = false; cuerpo = null
func color() -> Color: return Color("d8e6ff").lerp(Color("ff4a2c"), clampf(maxf(visto, alerta), 0.0, 1.0)) if cuerpo == null else Color("a8ffd0")
func levanta(c: Iso5Cuerpo) -> void: cuerpo = c; _sube = 0.0
func avanza(dt: float) -> void:
	if not activo: return
	_t += dt; _espera -= dt; var T: Iso5Tomero = j.tomero; var hay: bool = T.estado != "muerto" and not j.historia.quieta(); alerta = move_toward(alerta, 0.0, dt / Iso8Ajustes.DRON_OLVIDA)
	var tapado: bool = Iso8Ajustes.a_cubierto(j.mundo, T.pos, T.agachado)
	if cuerpo: _levantando(dt)
	else:
		var va := ruta[_k]; if alerta > 0.05 and hay and not tapado: va = T.pos
		elif foco.distance_to(va) < 0.6: _k = (_k + 1) % ruta.size()
		foco = foco.move_toward(va, Iso8Ajustes.DRON_VEL * (1.2 if alerta > 0.05 else 1.0) * dt)
	pos = pos.lerp(foco + (Vector2(1.6, 2.0) + Vector2(sin(_t * 0.7), cos(_t * 0.9)) * 0.7) * (0.1 if cuerpo else 1.0), 1.0 - exp(-dt * 1.6))
	var en: bool = hay and cuerpo == null and foco.distance_to(T.pos) < Iso8Ajustes.DRON_RADIO and not tapado; visto = clampf(visto + (dt / Iso8Ajustes.DRON_TARDA if en else -dt * 0.8), 0.0, 1.0)
	if visto >= 1.0 and _espera <= 0.0: _descarga(T)
	_pone(dt); j.son.sigue("dron", 0.42 * clampf(1.3 - T.pos.distance_to(pos) / 26.0, 0.0, 1.0), 1.0 + alerta * 0.2)
func _pone(_dt: float) -> void:
	var y: float = j.mundo.alto(pos.x, pos.y) + Iso8Ajustes.DRON_ALTO + sin(_t * 1.6) * 0.25; position = Vector3(pos.x, y, pos.y); var f := Vector3(foco.x, j.mundo.alto(foco.x, foco.y), foco.y); var d := f - position; _malla.get_parent().rotation = Vector3(sin(_t * 1.3) * 0.06, atan2(-d.z, d.x), -0.35)
	_luz.look_at(f, Vector3(0.3, 0, 1).normalized()); _luz.light_color = color(); _luz.light_energy = 6.5; var l := d.length(); var b := Basis(Quaternion(Vector3.DOWN, d / l)); _cono.transform = Transform3D(b.scaled_local(Vector3(1, l, 1)), position + d / 2.0); _haz.set_shader_parameter("color", color()); _haz.set_shader_parameter("fuerza", 0.16 if cuerpo == null else 0.3)
## Se queda quieto encima; el cuerpo se despega del suelo, despacio, y sube hasta que no está más.
func _levantando(dt: float) -> void:
	if not is_instance_valid(cuerpo): cuerpo = null; return
	_sube += dt; foco = foco.move_toward(Vector2(cuerpo.position.x, cuerpo.position.z), Iso8Ajustes.DRON_VEL * dt); if foco.distance_to(Vector2(cuerpo.position.x, cuerpo.position.z)) > 0.3: _sube = 0.0; return
	var k := _sube / Iso8Ajustes.DRON_LEVANTA; cuerpo.position.y = lerpf(j.mundo.piso(foco.x, foco.y), position.y - 0.8, k * k); cuerpo.rotation.y += dt * 0.5; cuerpo.rotation.x = sin(_sube * 1.3) * 0.12
	if fmod(_sube, 0.12) < dt: j.chispas.salta(cuerpo.position + Vector3(randf_range(-0.5, 0.5), 0.1, randf_range(-0.5, 0.5)), 1, Color("a8ffd0"), 0.8, Vector3.UP, 0.8, 1.2, -1.0)
	if k >= 1.0: cuerpo.visible = false; cuerpo = null; j.son.toca("dron-ve", 0.5, pos)
func _descarga(T: Iso5Tomero) -> void:
	_espera = Iso8Ajustes.DRON_CADA; if alerta <= 0.05: j.son.toca("dron-ve", 0.9); j.hud.cartel("TE VIO"); j.hud.ayuda("Abajo de un árbol o de un techo te pierde. En la acequia, solo si estás agachado.", 5.0)
	alerta = 1.0; T._hiere(1); T._empuje = (T.pos - pos).normalized() * 3.0; j.son.toca("chispa", 0.8); var p := T.position + Vector3(0, 1.0, 0); j.traza(position, p); j.chispas.salta(p, 16, Color("ff8a50"), 4.0, Vector3.UP, 0.4, 1.6); j.ruido(T.pos, 18.0, 1.0)
