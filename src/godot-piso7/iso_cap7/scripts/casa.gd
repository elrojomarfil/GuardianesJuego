class_name Iso7Casa
extends Node3D
## La casa donde se refugian: un cuarto solo, armado lejos del mapa, con el piso y dos paredes dibujados (herramientas/casa.py) y unos muebles. Alumbra una vela.

const AQUI := Vector2(320.0, 320.0) ## la esquina de atrás
const TAM := Vector2(8.0, 6.4)
var _vela: OmniLight3D
var _t := 0.0
func arma(y: float) -> void:
	position = Vector3(AQUI.x, y, AQUI.y); _plano("casa-piso", TAM, Vector3(TAM.x / 2, 0, TAM.y / 2), Vector3(-90, 0, 0)); _plano("casa-norte", Vector2(TAM.x, 3.0), Vector3(TAM.x / 2, 1.5, 0), Vector3.ZERO); _plano("casa-oeste", Vector2(TAM.y, 3.0), Vector3(0, 1.5, TAM.y / 2), Vector3(0, 90, 0))
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var M := Color("6a4428"); var O := Color("4a2e1c"); var c := func(x: float, y0: float, z: float, a: float, h: float, b: float, k: Color) -> void: Iso7Adentro.caja(st, Transform3D(Basis.IDENTITY, Vector3(x, y0 + h / 2, z)), Vector3(a, h, b), k)
	c.call(3.9, 0.72, 3.1, 1.9, 0.07, 1.1, M); for x in [3.05, 4.75]: for z in [2.65, 3.55]: c.call(x, 0.0, z, 0.08, 0.72, 0.08, O)
	for q in [[3.3, 1.9, 1], [4.5, 4.3, -1], [5.35, 3.1, 0]]: c.call(q[0], 0.42, q[1], 0.44, 0.06, 0.44, M); c.call(q[0] + (0.2 if q[2] == 0 else 0.0), 0.48, q[1] - 0.2 * q[2], 0.05 if q[2] == 0 else 0.44, 0.5, 0.44 if q[2] == 0 else 0.05, O); for x in [-0.18, 0.18]: for z in [-0.18, 0.18]: c.call(q[0] + x, 0.0, q[1] + z, 0.05, 0.42, 0.05, O)
	c.call(5.6, 0.0, 0.5, 2.0, 0.95, 0.6, O); c.call(5.6, 0.95, 0.5, 2.1, 0.05, 0.66, M); for x in [5.1, 6.1]: c.call(x, 0.15, 0.81, 0.86, 0.66, 0.03, M); c.call(x + 0.3, 0.45, 0.84, 0.05, 0.05, 0.03, Color("d0a850"))
	for k in 4: c.call(4.9 + k * 0.22, 1.0, 0.45, 0.13, 0.30 - 0.05 * (k % 2), 0.13, [Color("4a7a9a"), Color("7a9a5a"), Color("9ab4c0"), Color("4a7a9a")][k]) # agua
	c.call(0.75, 0.0, 4.6, 1.1, 0.24, 2.3, Color("8a8478")); c.call(0.75, 0.24, 4.9, 1.14, 0.07, 1.7, Color("5a3848")); c.call(0.75, 0.24, 3.75, 0.8, 0.14, 0.4, Color("c8c0ac")) # un colchón
	c.call(6.9, 0.0, 4.6, 0.95, 0.42, 1.9, Color("46604c")); c.call(7.3, 0.0, 4.6, 0.24, 0.92, 1.9, Color("3c5442")); for z in [3.68, 5.52]: c.call(6.95, 0.0, z, 0.95, 0.62, 0.18, Color("3c5442")) # el sillón
	c.call(4.0, 0.79, 3.05, 0.07, 0.17, 0.07, Color("e8e0c8")); c.call(3.5, 0.79, 3.35, 0.10, 0.11, 0.10, Color("b8c4c8")); c.call(4.4, 0.79, 2.85, 0.34, 0.05, 0.24, Color("b0a078")); st.generate_normals()
	var n := MeshInstance3D.new(); n.mesh = st.commit(); n.material_override = Iso5Cuerpo._mat; n.set_instance_shader_parameter("tinte", Color.WHITE); n.set_instance_shader_parameter("golpe", 0.0); add_child(n)
	_vela = OmniLight3D.new(); _vela.light_color = Color("ffb868"); _vela.omni_range = 10.0; _vela.omni_attenuation = 0.9; _vela.position = Vector3(4.0, 1.5, 3.05); add_child(_vela); var f := OmniLight3D.new(); f.light_color = Color("6a84c8"); f.omni_range = 4.0; f.light_energy = 0.7; f.position = Vector3(4.0, 1.5, 0.7); add_child(f)
func _plano(cual: String, m: Vector2, p: Vector3, giro: Vector3) -> void:
	var n := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = m; n.mesh = q; n.position = p; n.rotation_degrees = giro; var k := StandardMaterial3D.new(); k.albedo_texture = load("res://iso_cap7/arte/%s.png" % cual); k.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST; k.roughness = 1.0; k.metallic_specular = 0.0; n.material_override = k; add_child(n)
func _process(dt: float) -> void: _t += dt; if _vela: _vela.light_energy = 3.6 + 0.2 * sin(_t * 9.0) + 0.1 * sin(_t * 23.0)
## Un punto del cuarto, en el suelo.
static func en(x: float, z: float) -> Vector2: return AQUI + Vector2(x, z)
