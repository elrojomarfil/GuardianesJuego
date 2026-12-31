class_name Iso7Autos
extends RefCounted
## Los dos autos de los voluntarios, los mismos de la despedida del Cap. 5: vienen por Necochea, doblan en España para el sur y siguen frente a la plaza San Martín, que es por donde se vuelve al Gambarte.

const CUALES := ["auto-corola", "auto-doce"] ## el de adelante y el de atrás
const CAMINO := [Vector2(98, -122), Vector2(84, -122.4), Vector2(68, -124.4), Vector2(50, -121.7), Vector2(34, -122.6), Vector2(18, -124.3), Vector2(11, -123.9), Vector2(5.4, -121.4), Vector2(2.2, -116.2), Vector2(1.3, -108), Vector2(1.2, -94), Vector2(1.3, -80), Vector2(0.8, -66), Vector2(1.0, -54), Vector2(1.3, -45), Vector2(1.3, -38)]
const SALIDA := [Vector2(1.0, -54), Vector2(0.2, -51.6), Vector2(-1.6, -48), Vector2(-1.75, -42), Vector2(-1.4, -30), Vector2(-0.4, -14), Vector2(0.2, 6), Vector2(1.6, 24)] ## el de atrás, esquivando al que quedó
const MEDIO := Vector2(2.0, 0.85)

var j: Node
var l: Array = [] ## {n, faros, luz, s, v, meta, ch, por}
var _camino := Curve2D.new()
var _salida := Curve2D.new()

func _init(juego: Node) -> void:
	j = juego; _hace(_camino, CAMINO); _hace(_salida, SALIDA); var m := ShaderMaterial.new(); m.shader = load("res://iso_cap6/shaders/cuerpo.gdshader")
	for q in CUALES:
		var n: Node3D = load("res://iso_cap6/modelos/%s.glb" % q).instantiate(); for o: MeshInstance3D in n.find_children("*", "MeshInstance3D"): o.material_override = m
		var f := SpotLight3D.new(); f.light_color = Color("ffe4b0"); f.light_energy = 14.0; f.spot_range = 20.0; f.spot_angle = 30.0; f.spot_attenuation = 0.8; f.position = Vector3(1.9, 1.15, 0); f.rotation_degrees = Vector3(-15, -90, 0); n.add_child(f)
		var r := OmniLight3D.new(); r.light_color = Color("ff3020"); r.light_energy = 1.4; r.omni_range = 3.2; r.position = Vector3(-2.35, 0.7, 0); n.add_child(r)
		j.mundo.add_child(n); l.append({"n": n, "faros": f, "luz": r, "s": 0.0, "v": 0.0, "meta": 0.0, "por": _camino, "ladeo": 0.0, "tope": Iso7Ajustes.AUTO_VEL, "ch": j.mundo._suma({"c": Vector2(9999, 9999), "m": Vector2(MEDIO.length(), 0), "r": 0.0, "x": Vector2.RIGHT, "y": Vector2.DOWN, "alto": 1.15, "tipo": ""})})
	guarda()
func _hace(c: Curve2D, p: Array) -> void:
	c.bake_interval = 0.4; for i in p.size(): var a: Vector2 = p[maxi(0, i - 1)]; var b: Vector2 = p[mini(p.size() - 1, i + 1)]; var h := (b - a) / 6.0; c.add_point(p[i], -h, h)
## A qué altura del recorrido queda ese punto.
func en(p: Vector2) -> float: return _camino.get_closest_offset(p)
func pos(i: int) -> Vector2: return Vector2(l[i].n.position.x, l[i].n.position.z)
func mira(i: int) -> Vector2: return Vector2.from_angle(-l[i].n.rotation.y)
## Un punto al lado del auto: a lo largo, y para qué costado (positivo, el derecho del que maneja).
func al_lado(i: int, q: Vector2) -> Vector2: var m := mira(i); return pos(i) + m * q.x + Vector2(-m.y, m.x) * q.y
func guarda() -> void: for i in l.size(): l[i].n.visible = false; estorba(i, false)
func pone(i: int, s: float, meta := -1.0) -> void: var a: Dictionary = l[i]; a.por = _camino; a.s = s; a.meta = s if meta < 0.0 else meta; a.v = 0.0; a.ladeo = 0.0; a.tope = Iso7Ajustes.AUTO_VEL; a.n.visible = true; a.faros.light_energy = 14.0; a.luz.light_energy = 1.4; _acomoda(a); estorba(i, meta < 0.0)
func sale(i: int) -> void: var a: Dictionary = l[i]; estorba(i, false); a.por = _salida; a.s = 0.0; a.v = 0.0; a.meta = 999.0
func va(i: int, meta: float) -> void: estorba(i, false); l[i].meta = meta
func parado(i: int) -> bool: return l[i].v < 0.05
func avanza(dt: float) -> void:
	var mas := 0.0; var cerca := 0.0
	for i in l.size():
		var a: Dictionary = l[i]; if not a.n.visible: continue
		var falta: float = a.meta - a.s; var tope := minf(a.tope, sqrt(maxf(0.0, 2.0 * Iso7Ajustes.AUTO_FRENA * falta))); var antes: float = a.v; a.v = minf(maxf(tope, antes - 9.0 * dt) if a.tope < 5.0 else tope, a.v + Iso7Ajustes.AUTO_ACELERA * dt); a.s += a.v * dt; _acomoda(a)
		if antes > 0.05 and a.v <= 0.05: estorba(i, true)
		mas = maxf(mas, a.v); cerca = maxf(cerca, clampf(1.3 - j.foco.distance_to(a.n.position) / 34.0, 0.0, 1.0) * (1.0 if a.faros.light_energy > 1.0 else 0.0))
	if cerca > 0.0: j.son.sigue("auto-motor", (0.16 + 0.26 * minf(1.0, mas / 5.0)) * cerca)
func _acomoda(a: Dictionary) -> void:
	var c: Curve2D = a.por; var s: float = minf(a.s, c.get_baked_length() - 1.6); var p := c.sample_baked(s); var d := (c.sample_baked(s + 1.5) - c.sample_baked(maxf(0.0, s - 1.5))).normalized()
	a.n.position = Vector3(p.x, j.mundo.piso(p.x, p.y), p.y); a.n.rotation = Vector3(0, -atan2(d.y, d.x) + a.ladeo, 0)
## Contra un auto parado se choca: se anota en el mapa donde está. Andando, no.
func estorba(i: int, si: bool) -> void:
	var c: Dictionary = j.mundo.choques[l[i].ch]; if not si: c.c = Vector2(9999, 9999); return
	c.c = pos(i); c.m = MEDIO; c.x = mira(i); c.y = Vector2(-c.x.y, c.x.x); var e := Vector2.ONE * (MEDIO.x + 1.0)
	for x in range(floori((c.c.x - e.x) / 4), floori((c.c.x + e.x) / 4) + 1): for y in range(floori((c.c.y - e.y) / 4), floori((c.c.y + e.y) / 4) + 1):
		var k := Vector2i(x, y); var q: PackedInt32Array = j.mundo.grilla.get(k, PackedInt32Array()); if not q.has(l[i].ch): q.append(l[i].ch); j.mundo.grilla[k] = q
