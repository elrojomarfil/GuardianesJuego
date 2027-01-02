extends RefCounted
## Las pintadas por el agua en las paredes del Centro (pedido de Cris, 2/1/2027): son decorado, no se tocan ni frenan a nadie. Cada calle llama a pone() cuando termina de armarse.
## Los dibujos salen de herramientas/dibuja.py; dónde hay lugar en una pared lo dice herramientas/paredes.py. Ver README.md.

const PM := 26.0 ## píxeles del dibujo por metro de pared
const SALE := 0.03 ## cuánto se despega de la pared, para que no titile
## Por calle (el suf de cada mundo): dibujo, x y z del medio, altura del borde de abajo, giro de la pared en grados (0 mira al sur; 90, al este), cuánto se acuesta, y cuánto se abre si tapa al que juega (0: nunca).
const DONDE := {
	"": [ # Cap. 5, la Alem
		["vende-rojo", -131.72, 1.3, 0.3, 94.0, 0.0, 1.7],
		["7722-ladrillo", 8.58, -9.8, -0.25, 93.0, 0.0, 1.7],
		["memoria", 35.3, -22.45, 0.3, 7.1, 0.0, 0.0],
		["vendimia", 118.62, -24.9, 0.4, 102.0, 0.0, 1.7],
	],
	"-costanera": [ # Cap. 5, el viaje: en el talud del canal Cacique Guaymallén
		["vende-canal", 262.0, -27.45, -1.78, 0.0, 40.6, 0.0],
		["negocia-canal", 335.0, -27.45, -1.78, 0.0, 40.6, 0.0],
		["7722-canal", 408.0, -27.45, -1.78, 0.0, 40.6, 0.0],
		["oro-canal", 520.0, -27.45, -1.78, 0.0, 40.6, 0.0],
		["negocia-canal", 640.0, -27.45, -1.78, 0.0, 40.6, 0.0],
	],
	"-garibaldi": [ # Cap. 7, Tomero
		["negocia-mural", -2.46, -21.07, 0.4, 84.0, 0.0, 1.7],
		["avisaron-grande", 92.0, 46.0, 0.3, 90.0, 0.0, 5.2],
		["vende-negro", -113.0, 10.0, 0.5, 90.0, 0.0, 5.2],
	],
	"-espana": [ # Caps. 6 y 7
		["negocia-banco-1", -10.35, -81.4, -0.1, 90.0, 0.0, 1.7], # el banco de antes de llegar a Necochea
		["negocia-banco-2", -10.35, -92.5, -0.1, 90.0, 0.0, 1.7],
		["negocia-banco-3", -10.35, -104.6, -0.1, 90.0, 0.0, 1.7],
		["oro", 92.4, -130.95, 0.0, 0.0, 0.0, 1.7], # el banco grande de Necochea
		["7722-negro", -10.5, -23.1, 0.1, 90.0, 0.0, 1.7],
		["avisaron", -19.25, -9.05, 0.3, 0.0, 0.0, 1.9],
		["gota-negra", -10.74, 89.4, 0.5, 90.0, 0.0, 1.7], # persianas de la cuadra de Josefa y Espe
		["gota-negra", -10.39, 77.7, 0.5, 90.0, 0.0, 1.7],
	],
	"-barrio": [ # Cap. 8, Lorenzo Barcala
		["canilla", -8.68, -18.28, 0.2, 84.0, 0.0, 1.9],
		["echaron", -11.83, 14.88, 0.6, 84.0, 0.0, 5.2],
		["vendimia-cal", 107.29, -5.48, 0.2, 84.0, 0.0, 1.9],
	],
}

## Cuelga del mundo las pintadas de su calle y suma sus materiales a los que se abren alrededor del que juega.
static func pone(mundo: Node3D, suf: String, recortan: Array[ShaderMaterial]) -> void:
	for q: Array in DONDE.get(suf, []):
		var t: Texture2D = load("res://iso_pintadas/arte/%s.png" % q[0]); var m := ShaderMaterial.new(); m.shader = load("res://iso_pintadas/shaders/pintada.gdshader")
		m.set_shader_parameter("dibujo", t); m.set_shader_parameter("recorta", 1.0 if q[6] > 0.0 else 0.0)
		if q[6] > 0.0: m.set_shader_parameter("abre", q[6]); recortan.append(m)
		var malla := QuadMesh.new(); malla.size = t.get_size() / PM; malla.center_offset = Vector3(0, malla.size.y / 2.0, SALE)
		var o := MeshInstance3D.new(); o.name = "pintada_" + String(q[0]); o.mesh = malla; o.material_override = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		o.basis = Basis(Vector3.UP, deg_to_rad(q[4])) * Basis(Vector3.RIGHT, -deg_to_rad(q[5])); o.position = Vector3(q[1], q[3], q[2]); mundo.add_child(o)
