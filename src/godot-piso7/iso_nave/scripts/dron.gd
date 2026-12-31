class_name IsoNDron
extends Node3D
## El dron que barre la ladera con su luz. No se lo puede bajar: hay que ir de piedra en piedra. Si te agarra la luz, despierta a los que estén cerca y descarga.

var j: Node
var pos := Vector2.ZERO
var ruta: Array[Vector2] = []
var activo := false
var visto := 0.0 ## 0 a 1
var alerta := 0.0
var foco := Vector2.ZERO ## dónde da la luz
var _k := 0
var _t := 0.0
var _espera := 0.0
var _luz: SpotLight3D
var _malla: MeshInstance3D
var _lejos := 1.0
func arma(juego: Node) -> void:
	j = juego; var n: Node3D = load("res://iso_nave/modelos/dron.glb").instantiate(); add_child(n); _malla = n.find_children("*", "MeshInstance3D")[0]; _malla.material_override = j.mundo.mat_auto; _malla.set_instance_shader_parameter("nieve", 0.0); _malla.extra_cull_margin = 2.0; _malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF # está pegado a su propia luz
	_luz = SpotLight3D.new(); _luz.spot_range = 16.0; _luz.spot_angle = 17.0; _luz.spot_attenuation = 0.5; _luz.spot_angle_attenuation = 0.5; _luz.shadow_enabled = true; _luz.shadow_bias = 0.05; add_child(_luz); visible = false
func empieza(l: Array[Vector2]) -> void: ruta = l; pos = l[0]; foco = pos; activo = true; visible = true; _k = 0; visto = 0.0; alerta = 0.0; _espera = 0.0
func termina() -> void: activo = false; visible = false; _luz.light_energy = 0.0
func color() -> Color: return Color("cfe0ff").lerp(Color("ff4a2c"), clampf(maxf(visto, alerta), 0.0, 1.0))
## Si entre el que mira y él hay una piedra, no lo ve.
func _tapado() -> bool: var d: Vector2 = foco - j.tomero.pos; return j.mundo.corta(j.tomero.pos, pos, 0.9) < 0.99 and j.tomero.pos.distance_to(pos) > 1.0 or _pegado() and (j.tomero.agachado or d.length() > IsoNAjustes.DRON_RADIO * 0.6)
func _pegado() -> bool: return j.mundo.choques.any(func(c): return c.r > 0.9 and c.c.distance_to(j.tomero.pos) < c.r + 0.75)
func avanza(dt: float) -> void:
	if not activo: return
	_t += dt; _espera -= dt; var T: Iso5Tomero = j.tomero; var hay := T.estado != "muerto"; alerta = move_toward(alerta, 0.0, dt / 5.0)
	var va := ruta[_k]; if alerta > 0.05 and hay: va = T.pos
	elif foco.distance_to(va) < 0.6: _k = (_k + 1) % ruta.size()
	foco = foco.move_toward(va, IsoNAjustes.DRON_VEL * (1.25 if alerta > 0.05 else 1.0) * dt); pos = pos.lerp(foco + Vector2(1.6, 2.2) + Vector2(sin(_t * 0.7), cos(_t * 0.9)) * 0.7, 1.0 - exp(-dt * 1.6))
	var en: bool = hay and foco.distance_to(T.pos) < IsoNAjustes.DRON_RADIO and not _tapado() and not j.historia.quieta(); visto = clampf(visto + (dt / IsoNAjustes.DRON_TARDA if en else -dt * 0.8), 0.0, 1.0)
	if visto >= 1.0 and _espera <= 0.0: _descarga(T)
	var y: float = j.mundo.alto(pos.x, pos.y) + IsoNAjustes.DRON_ALTO + sin(_t * 1.6) * 0.25; position = Vector3(pos.x, y, pos.y); var f := Vector3(foco.x, j.mundo.alto(foco.x, foco.y), foco.y); var d := f - position; _malla.get_parent().rotation = Vector3(sin(_t * 1.3) * 0.06, atan2(-d.z, d.x), -0.35)
	_luz.look_at(f, Vector3(0.3, 0, 1).normalized()); _luz.light_color = color(); _luz.light_energy = 4.6
	j.son.sigue("dron", 0.42 * clampf(1.3 - T.pos.distance_to(pos) / 26.0, 0.0, 1.0), 1.0 + alerta * 0.2)
func _descarga(T: Iso5Tomero) -> void:
	_espera = IsoNAjustes.DRON_CADA; if alerta <= 0.05: j.son.toca("dron-ve", 0.9); j.hud.cartel("TE VIO")
	alerta = 1.0; T._hiere(1); T._empuje = (T.pos - pos).normalized() * 3.0; j.son.toca("chispa", 0.8); var p := T.position + Vector3(0, 1.0, 0); j.traza(position, p); j.chispas.salta(p, 16, Color("ff8a50"), 4.0, Vector3.UP, 0.4, 1.6)
	for z in j.poseidos: if z is IsoNHelado and z.estado == "helado" and z.pos.distance_to(T.pos) < 16.0: z.despierta()
func haz() -> Array: return [position, (Vector3(foco.x, j.mundo.alto(foco.x, foco.y), foco.y) - position).normalized()]
