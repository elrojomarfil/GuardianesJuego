class_name IsoVAvioneta
extends Node3D
## La avioneta del fumigador: el mismo modelo del juego (herramientas/avioneta.py de src/godot-piso7), pasado a metros. Mira a +x; el origen es donde apoyan las ruedas.

const PARADA := 0.119 ## la trompa en alto, apoyada en la rueda de cola
var j: Node
var vueltas := 0.0
var cabeceo := PARADA
var alabeo := 0.0
var _partes := {}
var _polvo := 0.0

func arma(juego: Node) -> void:
	j = juego; var at: Texture2D = load("res://iso_valle/arte/avioneta.png"); var m := ShaderMaterial.new(); m.shader = load("res://iso_valle/shaders/avioneta.gdshader"); m.set_shader_parameter("dibujo", at)
	for q in [["cuerpo", Vector3.ZERO], ["cabina", Vector3.ZERO], ["piloto", Vector3.ZERO], ["helice", Vector3(42, 30, 0)], ["aleta1", Vector3(25.4, 30, -10.6)], ["aleta2", Vector3(25.4, 30, 10.6)], ["vidrio", Vector3.ZERO]]:
		var o := MeshInstance3D.new(); o.mesh = load("res://iso_valle/modelos/avioneta-%s.res" % q[0]); o.position = q[1] / 20.0; o.extra_cull_margin = 3.0; o.material_override = m
		if q[0] == "vidrio": var v := StandardMaterial3D.new(); v.albedo_color = Color(0.55, 0.72, 0.85, 0.30); v.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; v.cull_mode = BaseMaterial3D.CULL_DISABLED; o.material_override = v; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(o); _partes[q[0]] = o
	var d := MeshInstance3D.new(); var c := QuadMesh.new(); c.size = Vector2(2.4, 2.4); c.orientation = PlaneMesh.FACE_X; d.mesh = c; d.position = Vector3(2.12, 1.5, 0); var dm := ShaderMaterial.new(); dm.shader = load("res://iso_valle/shaders/helice.gdshader"); d.material_override = dm; d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(d); _partes.disco = d; piloto(false)
func piloto(si: bool) -> void: _partes.piloto.visible = si
func pone(p: Vector3) -> void: position = p
func avanza(dt: float, v: float) -> void:
	_partes.helice.rotation.x += vueltas * dt; _partes.helice.visible = vueltas < 26.0; _partes.disco.visible = vueltas >= 26.0; basis = Basis(Vector3(0, 0, 1), cabeceo) * Basis(Vector3(1, 0, 0), alabeo) * Basis.from_scale(Vector3(1, 1, j.espejado)) # en el dibujo dado vuelta, el modelo también: así la matrícula se lee
	_polvo -= dt; if vueltas > 20.0 and position.y - j.mundo.alto(position.x, position.z) < 1.2 and _polvo <= 0.0: # el viento de la hélice levanta tierra
		_polvo = 0.05; j.chispas.salta(position + Vector3(-1.5, 0.1, randf_range(-1.6, 1.6)), 2 + int(v * 0.3), Color("c0a078"), 1.8, Vector3(-1, 0.5, 0), 0.9, 3.0, 0.5)
