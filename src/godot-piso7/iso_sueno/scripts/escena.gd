class_name SuEscena
extends Node3D
## Una escena del sueño. Cada una arma su lugar, dice cómo la mira la cámara, qué se puede hacer y cuándo se corta.

var j: Node
var t := 0.0
var giro := 45.0 ## para dónde mira la cámara
var angulo := -48.0
var espejo := 1.0
var alto := 1.0 ## cuánto más se ve que lo normal
var lejos := 42.0 ## a cuánto va la cámara, y hasta dónde ve
var alcance := 90.0
var quien := "josefa" ## qué cuerpo lleva Josefa
var _quieta := false
var _mat: ShaderMaterial

func arma() -> void: pass
func empieza() -> void: pass
func avanza(_dt: float) -> void: pass
func sale() -> void: pass
func quieta() -> bool: return _quieta
func anda() -> bool: return not _quieta ## si la palanca sirve para algo
func botones() -> Array: return [] ## [nombre, letrero]
func boton(_b: String) -> void: pass
func lugares() -> Array: return [] ## dónde se puede hacer algo: [punto, a cuánto, letrero, qué]
func saca(p: Vector2, _r: float) -> Vector2: return p
func piso(_x: float, _z: float) -> float: return 0.0
func piso_un_pie(corre: bool) -> void: j.son.toca(j.josefa.pisa, 0.5 if corre else 0.32)
func camara() -> Vector3: return Vector3(j.josefa.pos.x, j.josefa.position.y + 0.8, j.josefa.pos.y)
func dibuja(_h: SuHud) -> void: pass
func final(que: String, v: Variant) -> void: j.final.set_shader_parameter(que, v)

# ---------- para armar ----------
func cosa(brillo := 1.0) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://iso_sueno/shaders/cosa.gdshader"); m.set_shader_parameter("brillo", brillo); return m
func modelo(cual: String, m: Material, en: Node3D = self) -> Dictionary:
	var g: Node3D = load("res://iso_sueno/modelos/%s.glb" % cual).instantiate(); en.add_child(g); var l := {}
	for o: MeshInstance3D in g.find_children("*", "MeshInstance3D"): o.material_override = m; l[String(o.name)] = o
	return l
func sol(color: Color, fuerza: float, hacia: Vector3, sombra := true, hasta := 60.0) -> DirectionalLight3D:
	var s := DirectionalLight3D.new(); s.light_color = color; s.light_energy = fuerza; s.basis = Basis.looking_at(hacia.normalized(), Vector3.UP); s.shadow_enabled = sombra; s.shadow_bias = 0.04; s.shadow_normal_bias = 1.2; s.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; s.directional_shadow_max_distance = hasta; s.directional_shadow_fade_start = 1.0; add_child(s); return s
func luz(p: Vector3, color: Color, r: float, fuerza: float, en: Node3D = self) -> OmniLight3D: var l := OmniLight3D.new(); l.position = p; l.light_color = color; l.omni_range = r; l.omni_attenuation = 1.15; l.light_energy = fuerza; en.add_child(l); return l
func aire(fondo: Color, sombra: Color, fuerza: float) -> void: var a: Environment = j.cam.environment; a.background_color = fondo; a.ambient_light_color = sombra; a.ambient_light_energy = fuerza
func alguien(cual: String, p: Vector3, d: Vector2, a: String, repite: Array, en: Node3D = self) -> SuCuerpo: var c := SuCuerpo.new(); en.add_child(c); c.carga(cual).repite(repite); c.position = p; c.encara(d); c.anima(a, 1.0, 0.0); c.avanza(randf() * 2.0); return c
func caja(p: Vector3, t_: Vector3, c: Color, k: float, m: Material, en: Node3D = self) -> MeshInstance3D: var o := MeshInstance3D.new(); o.mesh = caja_malla(t_, c, k); o.material_override = m; o.position = p; en.add_child(o); return o
## Una caja con el color en los vértices, como las de herramientas/lugares.py. k: de qué es.
func caja_malla(t_: Vector3, c: Color, k: float) -> ArrayMesh:
	var b := BoxMesh.new(); b.size = t_; var a := b.get_mesh_arrays(); var q := PackedColorArray(); var l := c.srgb_to_linear(); l.a = k; q.resize(a[Mesh.ARRAY_VERTEX].size()); q.fill(l); a[Mesh.ARRAY_COLOR] = q; a[Mesh.ARRAY_TANGENT] = null; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
## Un cuadro grande pegado a la cámara, atrás de todo.
func telon(m: ShaderMaterial, metros: Vector2, a: float) -> MeshInstance3D: var o := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = metros; o.mesh = q; o.material_override = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.position = Vector3(0, 0, -a); j.cam.add_child(o); m.set_shader_parameter("metros", metros); return o
func fuera_cajas(p: Vector2, r: float, l: Array) -> Vector2: ## l: [x, z, medio ancho, medio fondo]
	for c in l:
		var d := p - Vector2(c[0], c[1]); var q := Vector2(clampf(d.x, -c[2], c[2]), clampf(d.y, -c[3], c[3])); var e := d - q; var n := e.length(); if n >= r: continue
		if n > 0.001: p = Vector2(c[0], c[1]) + q + e / n * r
		elif c[2] - absf(d.x) < c[3] - absf(d.y): p.x = c[0] + signf(d.x) * (c[2] + r)
		else: p.y = c[1] + signf(d.y) * (c[3] + r)
	return p
