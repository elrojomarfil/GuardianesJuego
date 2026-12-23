class_name SpriteMundo
extends MeshInstance3D
## Un personaje: el cuadro de la hoja puesto como un panel en z = 0, y su silueta para cortar la luz.

var hoja := ""
var cuadro := Rect2()
var esquina := Vector2.ZERO
var espejo := false
var silueta: Sprite2D

func preparar(nombre: String, textura: Texture2D, relieve: Texture2D, tinta: Color, vp_siluetas: SubViewport) -> void:
	hoja = nombre
	var q := QuadMesh.new()
	mesh = q
	extra_cull_margin = 100.0
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/personaje.gdshader")
	m.set_shader_parameter("uHoja", textura)
	m.set_shader_parameter("uRelieve", relieve)
	material_override = m
	silueta = Sprite2D.new()
	silueta.texture = textura
	silueta.centered = false
	silueta.region_enabled = true
	var s := ShaderMaterial.new()
	s.shader = preload("res://shaders/silueta.gdshader")
	s.set_shader_parameter("uTinta", tinta)
	silueta.material = s
	vp_siluetas.add_child(silueta)

## Pone el cuadro con la esquina de arriba a la izquierda en (x, y) del piso.
func poner(clave: String, x: float, y: float, da_vuelta: bool, golpe := 0.0) -> void:
	var c: Array = Datos.cuadros[hoja][clave]
	cuadro = Rect2(c[0], c[1], c[2], c[3])
	esquina = Vector2(roundf(x), roundf(y))
	espejo = da_vuelta
	(mesh as QuadMesh).size = cuadro.size
	position = Datos.p3(esquina.x + cuadro.size.x / 2.0, esquina.y + cuadro.size.y / 2.0, 0.0)
	var m := material_override as ShaderMaterial
	m.set_shader_parameter("uCuadro", Vector4(c[0], c[1], c[2], c[3]))
	m.set_shader_parameter("uPos", esquina)
	m.set_shader_parameter("uEspejo", 1.0 if espejo else 0.0)
	m.set_shader_parameter("uGolpe", golpe)
	silueta.region_rect = cuadro
	silueta.flip_h = espejo

func acomodar_silueta(cam_x: float) -> void:
	silueta.visible = visible
	silueta.position = Vector2(roundf(esquina.x - cam_x), esquina.y)
