class_name SuBlanco
extends SuEscena
## 1. El vacío blanco. Sin horizonte ni sombra. Si anda, hay otros pasos atrás; si para, paran, un paso más tarde. A los metros aparecen unos rieles y viene un tren.

const PITCH := 17.4 ## de un coche al otro
const TREN_X := -2.75 ## el eje de la vía, desde donde anda ella
const FONDO := Color(0.93, 0.935, 0.945)
var anduvo := 0.0
var tren: Node3D
var _coches: Array = []
var _camino := PackedVector2Array() ## por dónde pasó, cada 10 cm
var _otro := 0.0 ## por qué metro del camino viene el otro
var _lejos := SuAjustes.LEJOS_AL_EMPEZAR
var _para := 0.0
var _su_paso := 0.0
var _pie := 1.0
var _su_pie := 1.0
var _huellas: MultiMesh
var _h: Array = []
var _hi := 0
var _motas: MultiMesh
var _mo := PackedVector2Array()
var _silbo := 0
var _via := 0.0
var _vel := 9.0
var _sube := false
var _mat_tren: ShaderMaterial

func arma() -> void:
	aire(FONDO, Color.WHITE, 0.78); sol(Color.WHITE, 0.42, Vector3(-0.5, -1.0, -0.3), false); final("rincon", 0.16); final("foco", 0.4); final("resplandor", 0.05)
	_huellas = _planos(140, Vector2(3, 7) / SuAjustes.PPM); for i in 140: _h.append(null)
	_motas = _planos(110, Vector2(2, 2) / SuAjustes.PPM); for i in 110: _mo.append(Vector2(randf(), randf()) * 30.0); _motas.set_instance_color(i, Color(0.80, 0.81, 0.85))
func _planos(n: int, tam: Vector2) -> MultiMesh:
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_colors = true; var p := PlaneMesh.new(); p.size = tam; var a := StandardMaterial3D.new(); a.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; a.vertex_color_use_as_albedo = true; p.material = a; m.mesh = p; m.instance_count = n; var o := MultiMeshInstance3D.new(); o.multimesh = m; o.custom_aabb = AABB(Vector3(-900, -1, -900), Vector3(1800, 2, 1800)); add_child(o)
	for i in n: m.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ZERO), Vector3.ZERO))
	return m
func empieza() -> void: j.josefa.pos = Vector2.ZERO; j.josefa.mira = Vector2(1, 0); _camino.append(Vector2.ZERO); j.hud.ayuda("Palanca: caminar. A fondo: correr." if j.controles.dedos else "WASD o flechas: caminar. SHIFT: correr.", 12.0) if j.titulo <= 0.0 else null
func anda() -> bool: return not _sube
func quieta() -> bool: return _sube
func piso(_x: float, _z: float) -> float: return 0.0
func _huella(p: Vector2, d: Vector2, lado: float, suya: bool) -> void: _h[_hi] = [t, suya]; _huellas.set_instance_transform(_hi, Transform3D(Basis(Vector3.UP, atan2(d.x, d.y)), Vector3(p.x - d.y * lado * 0.1, 0.0, p.y + d.x * lado * 0.1))); _hi = (_hi + 1) % _h.size()
func piso_un_pie(corre: bool) -> void: super(corre); _pie = -_pie; _huella(j.josefa.pos, j.josefa.mira, _pie, true)
func camara() -> Vector3: var J: SuJosefa = j.josefa; var a := minf(1.0, _via) * 1.6; return Vector3(J.pos.x - a, 0.8, J.pos.y)
func saca(p: Vector2, r: float) -> Vector2:
	if tren and p.x < tren.position.x + 1.75 + r: p.x = tren.position.x + 1.75 + r
	return p
func avanza(dt: float) -> void:
	var J: SuJosefa = j.josefa; j.son.sigue("zumbido", 0.16)
	for i in _h.size(): if _h[i] != null: var k := clampf((t - _h[i][0]) / 14.0, 0.0, 1.0); _huellas.set_instance_color(i, Color(0.74, 0.76, 0.80).lerp(FONDO, k))
	for i in _mo.size(): var q := Vector2(J.pos.x + fposmod(_mo[i].x - J.pos.x, 30.0) - 15.0, J.pos.y + fposmod(_mo[i].y - J.pos.y, 30.0) - 15.0); _motas.set_instance_transform(i, Transform3D(Basis(), Vector3(q.x, -0.01, q.y)))
	if j.titulo > 0.0 or _sube: return
	var paso := J.pos.distance_to(_camino[-1]); if paso > 0.1: _camino.append(J.pos); anduvo += paso
	_sigue(dt)
	if _silbo < 2 and anduvo > SuAjustes.SILBATOS[_silbo]: _silbo += 1; j.son.toca("silbato", 0.10 * _silbo, null, -0.05)
	if tren == null:
		if anduvo > SuAjustes.TREN_A: _viene()
	else: _pasa(dt)
## Los otros pasos: van por el mismo camino, cada vez más cerca.
func _sigue(dt: float) -> void:
	var va: bool = j.josefa.v.length() > 0.4; _para = 0.0 if va else _para + dt; _lejos = lerpf(SuAjustes.LEJOS_AL_EMPEZAR, SuAjustes.LEJOS_AL_FINAL, clampf(anduvo / SuAjustes.TREN_A, 0.0, 1.0)); if anduvo < 7.0 or _para > SuAjustes.TARDA: return
	var hasta := _camino.size() * 0.1 - _lejos; if hasta < 0.3 and va: return
	var d: float = (maxf(j.josefa.v.length() * 1.04, 1.6) if _otro < hasta or not va else j.josefa.v.length() * 0.7) * dt; _otro += d; _su_paso += d
	if _su_paso > (1.25 if j.josefa.v.length() > 2.7 else 0.72): _su_paso = 0.0; _su_pie = -_su_pie; var i := clampi(int(_otro * 10.0), 1, _camino.size() - 1); var p := _camino[i]; _huella(p, (p - _camino[i - 1]).normalized(), _su_pie, false); j.son.toca("descalzo", clampf(0.62 - _lejos * 0.045, 0.12, 0.6), null, -0.16)
## Los rieles se dibujan solos al lado de ella, y el tren viene de atrás.
func _viene() -> void:
	tren = Node3D.new(); add_child(tren); _mat_tren = cosa(1.4); var l := modelo("tren", _mat_tren, tren); for k in l: l[k].visible = k == "via"
	tren.position = Vector3(j.josefa.pos.x + TREN_X, 1.2, j.josefa.pos.y); l.via.scale.z = 1.6; tren.set_meta("via", l.via)
	for i in 6: var c := Node3D.new(); tren.add_child(c); for k in ["coche", "escalon"] if i else ["locomotora"]: var o: MeshInstance3D = l[k].duplicate(); o.visible = true; c.add_child(o)
	for i in 6: var c: Node3D = tren.get_child(i + 1); c.position.z = 46.0 + i * PITCH; _coches.append(c)
	j.son.toca("silbato", 0.5)
func _pasa(dt: float) -> void:
	var J: SuJosefa = j.josefa; _via = minf(1.0, _via + dt * 0.8); _mat_tren.set_shader_parameter("trama", 1.0 - _via)
	if J.pos.x - tren.position.x > 9.0: tren.position.x += (J.pos.x - tren.position.x - 9.0) # no se la puede dejar atrás
	tren.get_meta("via").position.z = snappedf(J.pos.y - tren.position.z, 0.8)
	var cerca := 1e9; for c in _coches.slice(1): cerca = minf(cerca, absf(tren.position.z + c.position.z - J.pos.y))
	var meta := maxf(1.7, -J.v.y + 0.9); _vel = move_toward(_vel, meta if _coches[1].position.z + tren.position.z < J.pos.y + 9.0 else maxf(9.0, -J.v.y + 6.0), dt * 6.0); var primero := 1e9
	for c in _coches: c.position.z -= _vel * dt
	for i in range(1, 6):
		if _coches[i].position.z + tren.position.z < J.pos.y - 40.0: _coches[i].position.z = _coches.map(func(q): return q.position.z).max() + PITCH # nunca se acaba
	j.son.sigue("marcha", clampf(0.6 - cerca * 0.006, 0.05, 0.55)); primero = _coches[0].position.z + tren.position.z; if primero > J.pos.y - 25.0 and randf() < dt * 22.0: j.chispas.salta(Vector3(tren.position.x, 4.0, primero - 2.9), 2, Color(0.72, 0.73, 0.77), 1.2, Vector3(0, 1, 0.8), 1.6, 5.0, -0.4)
func lugares() -> Array:
	if not tren or _sube: return []
	var l := []; for c in _coches.slice(1): var p := Vector3(tren.position.x + 1.5, 1.6, tren.position.z + c.position.z + 7.95); l.append([p, 1.75, "SUBIR", _arriba.bind(c)])
	return l
func _arriba(c: Node3D) -> void: _sube = true; var J: SuJosefa = j.josefa; J.puesta("sube", Vector3(tren.position.x + 1.5, 0.25, tren.position.z + c.position.z + 7.95), Vector2.LEFT, 0.05); j.son.toca("paso-corre", 0.7); var w := create_tween(); w.tween_property(J, "position", Vector3(tren.position.x + 0.7, 1.15, J.position.z - 0.9), 0.55); j.despues(0.75, j.corta)
