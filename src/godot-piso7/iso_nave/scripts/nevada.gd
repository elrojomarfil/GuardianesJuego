class_name IsoNNevada
extends MultiMeshInstance3D
## La nevada y la tormenta: cuántos copos hay, para dónde sopla y las ráfagas. Los dibuja shaders/copo.gdshader;
## la nieve que corre por el piso, shaders/nieve.gdshader; y las cortinas del viento blanco, shaders/final.gdshader.

var j: Node
var cuanto := 0.0 ## 0, nada; 1, la tormenta
var racha := 0.0 ## la ráfaga de este momento: 0, afloja; 1, a pleno
var viento := Vector2.ZERO ## metros por segundo, en el piso
var menos := 1.0 ## si el aparato no llega, la mitad
var _llevado := Vector2.ZERO
var _cayo := 0.0
var _reloj := 0.0
var _ruido := FastNoiseLite.new()
var _mat: ShaderMaterial
var _tapa := 0.0

func arma(j_: Node) -> void:
	j = j_; _ruido.seed = 11; _ruido.frequency = 0.11; _mat = ShaderMaterial.new(); _mat.shader = load("res://iso_nave/shaders/copo.gdshader")
	_mat.set_shader_parameter("alturas", j.mundo.mat_nieve.get_shader_parameter("alturas"))
	var b: Basis = j.cam.basis; _mat.set_shader_parameter("ex", Vector2(b.x.x, b.x.z).normalized()); _mat.set_shader_parameter("ez", Vector2(b.z.x, b.z.z).normalized())
	var q := QuadMesh.new(); q.size = Vector2.ONE; q.material = _mat
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_custom_data = true; m.mesh = q; m.instance_count = IsoNAjustes.COPOS
	var r := RandomNumberGenerator.new(); r.seed = 5
	for i in m.instance_count: m.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(r.randf(), r.randf(), r.randf()))); m.set_instance_custom_data(i, Color(r.randf(), r.randf(), r.randf(), float(i) / m.instance_count))
	multimesh = m; custom_aabb = AABB(Vector3(-100, -100, -100), Vector3(400, 400, 1200)); cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## De golpe, sin esperar a que crezca: al empezar en otra parte.
func ya(q: float) -> void: cuanto = q
func avanza(dt: float, meta: float, blanco: float) -> void:
	_reloj += dt; cuanto = move_toward(cuanto, meta, dt * 0.05); visible = cuanto > 0.002; multimesh.visible_instance_count = int(minf(1.0, cuanto) * multimesh.instance_count * menos)
	racha = clampf(0.5 + _ruido.get_noise_1d(_reloj) * 1.1 + _ruido.get_noise_1d(_reloj * 4.0 + 90.0) * 0.45, 0.0, 1.0)
	var fuerza := lerpf(0.25, 1.9, cuanto) * lerpf(0.6, 1.4, racha) + blanco * lerpf(5.0, 13.0, racha)
	var d := (j.al_suelo(Vector2(1.0, 0.42)) as Vector2).normalized(); viento = d.rotated(_ruido.get_noise_1d(_reloj * 0.7 + 40.0) * 0.5) * fuerza
	_llevado += viento * dt; _cayo += dt * lerpf(1.0, 1.7, blanco)
	var f: ShaderMaterial = j.final; var n: ShaderMaterial = j.mundo.mat_nieve; var a: Color = j.mundo.ambiente.background_color; var dia := clampf(1.0 - j.mundo.momento * 0.5, 0.0, 1.0)
	var c := Color("b4c4ee").lerp(Color("fff4ea"), dia)
	for q in [["foco", j.foco], ["llevado", _llevado], ["sopla", viento], ["cayo", _cayo], ["cuanto", cuanto], ["reloj", _reloj], ["blanco", blanco], ["redondo", 0.0 if j.pixeles else 1.0], ["color", Vector3(c.r, c.g, c.b)]]: _mat.set_shader_parameter(q[0], q[1])
	for k in ["cono", "conod", "conoc"]: _mat.set_shader_parameter(k, f.get_shader_parameter(k))
	var H: IsoNHilux = j.hilux; var F: OmniLight3D = j.historia._farol; var fr: Vector3 = H.to_global(Vector3(-2.6, 0.9, 0)); var r: Array = j.mundo.mapa.refugio
	_mat.set_shader_parameter("lampara", PackedVector4Array([Vector4(F.position.x, F.position.y, F.position.z, 6.0 * j.historia.farol), Vector4(fr.x, fr.y, fr.z, 4.5 * H.faros), Vector4(r[0], j.mundo.alto(r[0], r[1]) + 1.0, r[1], 5.0)]))
	_mat.set_shader_parameter("lamparac", PackedVector3Array([Vector3(1.5, 0.95, 0.42), Vector3(1.0, 0.10, 0.07), Vector3(0.7, 0.4, 0.15)]))
	for m in [f, n]: m.set_shader_parameter("rumbo", d); m.set_shader_parameter("llevado", _llevado)
	n.set_shader_parameter("polvo", clampf(blanco * lerpf(0.45, 1.0, racha) + smoothstep(0.35, 1.0, cuanto) * racha * 0.35, 0.0, 1.0)); n.set_shader_parameter("tapada", smoothstep(0.15, 0.9, cuanto))
	f.set_shader_parameter("racha", racha)
	_tapa -= dt * blanco; if _tapa <= 0.0: _tapa = 0.25; if blanco > 0.2: j.mundo.tapa_huellas(0.90)
