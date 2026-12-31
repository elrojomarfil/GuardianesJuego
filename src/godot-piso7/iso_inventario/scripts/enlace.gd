class_name InvEnlace
extends Node
## Une el inventario con un capítulo sin cambiar nada del capítulo: mira cuántas cosas tiene el juego (`cuanto`), y lo que apareció lo pone en la cuadrícula y lo muestra; lo que se gastó, lo saca.
## Quien contesta (josefa.gd y tomero.gd contestan ellos mismos; los demás capítulos, con un InvLleva) tiene que tener: cuanto(), puestos(), tranquila(), peligra(), puede(id), usa(id), detalle(id), titulo_mochila(), carga_de(id, n), hay_piso(), en_el_suelo(id, p), donde_esta(), persona(), columnas(), filas(), con_boton().

const ESPERA := 0.35 ## que se vea la mano agarrando, antes de abrir
const ALCANCE := 0.95 ## a cuánto se levanta lo que quedó en el piso
## Lo que cada uno lleva consigo de un capítulo a otro aunque el que sigue no lo use. Lo demás se queda en su capítulo.
const SUYAS := ["linterna", "llaves", "manojo", "cinta", "foto", "barreta", "pilas", "botiquin", "mapa", "carta", "caballito", "vianda", "pistola_vacia"]
var j: Node
var r: Object ## el que contesta
var propias := {} ## cuántas tiene de las que el capítulo no cuenta: id -> n
var quien := "" ## tomero o josefa
var _otras := {} ## la mochila del otro, cuando en un capítulo se juega con los dos
var m: InvMochila
var pantalla := InvPantalla.new()
var tirados: Array = [] ## {id, n, p, en, nodo}: lo que dejó en el piso
var _puestos := []
var _calla := 0.6 ## recién empieza: lo que ya tiene entra sin mostrarse
var _hace := 0.0
var _late := 0.0 ## el ícono late cuando entró algo sin que se abriera la pantalla
var _despues := "" ## lo que eligió usar, para cuando tenga las manos libres
var _despues_t := 0.0
var _capa := CanvasLayer.new()
var _boton := Control.new()

## Para un capítulo que contesta con un InvLleva: lo arma con lo que trae de antes. Hay que llamarlo cuando ya están el hud y los controles.
static func nuevo(juego: Node, de: String, contesta: InvLleva) -> InvEnlace:
	var i := InvEnlace.new(); juego.inv = i; juego.add_child(i); i.arma(juego, de, contesta); i.trae_de(juego.trae.get("historia", {})); i.pantalla.dedos = juego.controles.dedos; return i
func arma(juego: Node, de := "", contesta: Object = null) -> void:
	j = juego; quien = de; r = contesta if contesta else juego; m = InvMochila.new(InvMochila.lee_fichas(), r.columnas(), r.filas()); add_child(_capa); _capa.layer = 20; _boton.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _boton.mouse_filter = Control.MOUSE_FILTER_IGNORE; _boton.draw.connect(_dibuja); _capa.add_child(_boton)
	pantalla.m = m; pantalla.quien = self; _capa.add_child(pantalla); pantalla.cerro.connect(_cerro)
func limpia() -> void:
	m.cosas.clear(); propias = {}; m.ancho = r.columnas(); m.alto = r.filas(); _puestos = r.puestos(); for t in tirados: t.nodo.queue_free()
	tirados.clear(); calla()
func calla(t := 0.6) -> void: _calla = t; _despues = ""
func a_dic() -> Dictionary: return {"mochila": m.a_dic(), "propias": propias.duplicate(), "tirados": tirados.map(func(t): return {"id": t.id, "n": t.n, "x": t.p.x, "y": t.p.y, "en": t.en})}
func de_dic(d: Dictionary) -> void:
	limpia(); if d.is_empty(): return
	m.ancho = r.columnas(); m.alto = r.filas(); m.de_dic(d.mochila); m.alto = r.filas(); propias = d.get("propias", {}).duplicate(); for t in d.get("tirados", []): _apoya(t.id, int(t.n), Vector2(t.x, t.y), t.en)

## Lo que va al capítulo que sigue: cómo la tenía acomodada, y las cosas suyas.
func para_despues() -> Dictionary:
	var d := a_dic(); d.erase("tirados"); return {"mochilas": {"%s %d" % [quien, r.capitulo()]: var_to_str(d)}}
## Lo que trae del último capítulo de antes en el que se jugó con él (no de uno de más adelante, si elige uno viejo en el menú). Las cosas suyas que este capítulo no cuenta siguen con él.
func trae_de(historia: Dictionary) -> void:
	var l: Dictionary = historia.get("mochilas", {}); var de := -1.0; var d: Variant = null
	for k: String in l: var q := k.split(" "); if q.size() == 2 and q[0] == quien and _orden(int(q[1])) > de and _orden(int(q[1])) < _orden(r.capitulo()): de = _orden(int(q[1])); d = str_to_var(l[k])
	if not d is Dictionary: limpia(); propias = r.de_arranque(); return
	de_dic(d); _que_siga()
static func _orden(cap: int) -> float: return 2.5 if cap == 12 else float(cap) # Tunuyán va entre el 2 y el 3
func _que_siga() -> void:
	var hay: Dictionary = r.cuanto(); for id: String in SUYAS: if m.total(id) > 0: propias[id] = m.total(id)
	for id: String in propias.keys(): if hay.has(id) or not id in SUYAS: propias.erase(id)
## En el Cap. 11 se juega con los dos: cada uno con lo suyo.
func cambia_de(otro: String, contesta: Object) -> void:
	if quien == otro: r = contesta; return
	_otras[quien] = a_dic(); quien = otro; r = contesta; de_dic(_otras.get(otro, {}))
func todas() -> Dictionary: var l := _otras.duplicate(); l[quien] = a_dic(); return {"quien": quien, "de": l}
func todas_de(d: Dictionary, contestan: Dictionary) -> void: _otras = d.de.duplicate(); quien = d.quien; r = contestan[quien]; de_dic(_otras[quien])
func hay() -> Dictionary: var d: Dictionary = propias.duplicate(); d.merge(r.cuanto(), true); return d
func _carga(id: String, n: int) -> void:
	if r.cuanto().has(id): r.carga_de(id, n)
	else: propias[id] = propias.get(id, 0) + n

# ---------- lo que tiene y lo que no ----------
## Cada cuadro. Devuelve si el juego tiene que quedarse quieto.
func avanza(dt: float) -> bool:
	if pantalla.abierta: pantalla.avanza(minf(dt, 0.05)); return true
	_late = maxf(0.0, _late - dt); _calla -= dt; _boton.queue_redraw(); _usa_lo_elegido(dt); for t in tirados: t.nodo.visible = t.en == r.donde_esta()
	var tiene := hay(); var mas := []; for id: String in tiene:
		var d: int = int(tiene[id]) - m.total(id); if d < 0: m.resta(id, -d)
		elif d > 0: mas.append([id, d])
	for c in m.cosas.duplicate(): if not tiene.has(c.id): m.saca(c) # lo que era del capítulo de antes
	m.alto = maxi(m.alto, r.filas()); m.ancho = maxi(m.ancho, r.columnas()); var pu: Array = r.puestos().filter(func(p): return not p in _puestos)
	if mas.is_empty() and pu.is_empty(): _hace = 0.0; return false
	if _calla > 0.0 or r.peligra(): # sin cortar: entra callado, y si no hay lugar queda para cuando esté tranquila
		_puestos.append_array(pu)
		for q in mas:
			if m.suma(q[0], q[1]) > 0 and m.ordena(): m.suma(q[0], int(tiene[q[0]]) - m.total(q[0]))
			if _calla <= 0.0 and m.total(q[0]) == int(tiene[q[0]]): _late = 3.0
		return false
	if not r.tranquila(): _hace = 0.0; return false
	_hace += dt; if _hace < ESPERA: return false
	_hace = 0.0; _abre_lo_demas(); for p in pu: _puestos.append(p); pantalla.muestra_nuevo(p, 1, {})
	for q in mas: var tocadas := []; var falta := m.suma(q[0], q[1], tocadas); pantalla.muestra_nuevo(q[0], q[1], tocadas[-1] if tocadas else {}, falta)
	return pantalla.abierta
func _abre_lo_demas() -> void: j.controles.nada(); j.hud.visible = false; j.controles.visible = false; _boton.visible = false
func _cerro() -> void: j.hud.visible = true; j.controles.visible = true; _boton.visible = true; j.controles.nada(); j.hud._dice_t = 0.0
func puede_abrir() -> bool: return not pantalla.abierta and r.tranquila()
func abre() -> void: if puede_abrir(): _abre_lo_demas(); pantalla.abre()

# ---------- lo que pide la pantalla ----------
func suena(n: String, vol: float) -> void: j.son.toca(n, vol)
func puede(id: String) -> String: return r.puede(id)
func detalle(id: String) -> String: return r.detalle(id)
func titulo() -> String: return r.titulo_mochila()
func puesto() -> Array: return _puestos.map(func(p): return m.fichas[p].nombre)
func hay_piso() -> bool: return r.hay_piso()
func usa(id: String) -> void: _despues = id; _despues_t = 1.6
func _usa_lo_elegido(dt: float) -> void:
	if _despues == "": return
	_despues_t -= dt; if r.persona().estado == "libre": var id := _despues; _despues = ""; r.usa(id)
	elif _despues_t <= 0.0: _despues = ""
func deja(id: String, n: int) -> void:
	_carga(id, -n); var k := tirados.size(); _apoya(id, n, r.persona().pos + Vector2.from_angle(k * 2.4) * (0.28 + 0.05 * (k % 5)), r.donde_esta())
func _apoya(id: String, n: int, p: Vector2, en: String) -> void: var nodo: Node3D = r.en_el_suelo(id, p); nodo.visible = en == r.donde_esta(); tirados.append({"id": id, "n": n, "p": p, "en": en, "nodo": nodo})
## Lo más cercano de lo que dejó, si está al alcance.
func a_mano() -> Dictionary:
	var c := {}; var d := ALCANCE; for t in tirados: var l: float = t.p.distance_to(r.persona().pos); if t.en == r.donde_esta() and l < d: d = l; c = t
	return c
func levanta(t: Dictionary) -> void:
	for i in tirados.size(): if is_same(tirados[i], t): tirados.remove_at(i); break
	t.nodo.queue_free(); _carga(t.id, t.n); j.son.toca("agarra", 0.7)
## El modelo chiquito que queda en el piso: las piezas y qué tan grande va. De verdad casi no se verían, así que va más grande.
static func chico(id: String) -> Node3D:
	var n := InvVisor.trae(id); var c := InvVisor.caja_de(n); var g := maxf(c.size.x, maxf(c.size.y, c.size.z)); var e := clampf(g * 0.016, 0.34, 0.9) / g; var f := Node3D.new(); f.add_child(n); n.scale = Vector3.ONE * e; n.position = Vector3(-c.get_center().x, -c.position.y, -c.get_center().z) * e; f.rotation.y = 0.7; return f

## Para los capítulos que dibujan con su propia luz: el color va en los vértices y el material es el de los personajes.
static func pinta(f: Node3D, mat: Material) -> void:
	for m: MeshInstance3D in f.find_children("*", "MeshInstance3D", true, false):
		var a := ArrayMesh.new()
		for s in m.mesh.get_surface_count():
			var q := m.mesh.surface_get_arrays(s); var b: StandardMaterial3D = m.mesh.surface_get_material(s); var c := PackedColorArray(); c.resize(q[Mesh.ARRAY_VERTEX].size()); c.fill((b.albedo_color if b and not b.albedo_texture else Color("d8ccb0")).srgb_to_linear()); var l := []; l.resize(Mesh.ARRAY_MAX); l[Mesh.ARRAY_VERTEX] = q[Mesh.ARRAY_VERTEX]; l[Mesh.ARRAY_NORMAL] = q[Mesh.ARRAY_NORMAL]; l[Mesh.ARRAY_INDEX] = q[Mesh.ARRAY_INDEX]; l[Mesh.ARRAY_COLOR] = c; a.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, l)
		m.mesh = a; m.material_override = mat; m.layers = 3; m.set_instance_shader_parameter("golpe", 0.0); m.set_instance_shader_parameter("propio", 0.0); m.set_instance_shader_parameter("tinte", Color.WHITE)

# ---------- el botón ----------
func caja() -> Rect2: var e: float = j.hud.e; var p: Vector2 = r.lugar_boton() if r.has_method("lugar_boton") else Vector2(86, 4); return Rect2(p * e, Vector2(22, 22) * e)
func _input(v: InputEvent) -> void:
	if pantalla.abierta or not puede_abrir(): return
	var si := false
	if v is InputEventKey: si = v.pressed and not v.echo and v.physical_keycode == KEY_I
	elif v is InputEventJoypadButton: si = v.pressed and v.button_index == JOY_BUTTON_BACK; pantalla.palanca = si or pantalla.palanca
	elif v is InputEventScreenTouch: si = v.pressed and caja().grow(9 * j.hud.e).has_point(v.position); pantalla.dedos = true
	elif v is InputEventMouseButton: si = v.pressed and v.button_index == MOUSE_BUTTON_LEFT and not j.controles.dedos and caja().grow(2 * j.hud.e).has_point(v.position)
	if si: get_viewport().set_input_as_handled(); pantalla.dedos = j.controles.dedos or v is InputEventScreenTouch; abre()
const BOLSO := ["....####....", "...#....#...", "..########..", ".##########.", ".###.##.###.", "############", "#..........#", "############", "####.##.####", "####.##.####", "############", ".##########."]
func _dibuja() -> void:
	if j.titulo > 0.0 or j._muerto > 0.0 or "acaba" in j and j.acaba > 0.0 or not r.con_boton(): return
	var e: float = j.hud.e; var c := caja(); var luz := 0.5 + 0.5 * sin(_late * 9.0) if _late > 0.0 else 0.0; _boton.draw_rect(c, Color(0.06, 0.05, 0.09, 0.55).lerp(Color("a87830"), luz * 0.7)); var tinta := Color("f0dcb0") if puede_abrir() else Color(0.62, 0.57, 0.5, 0.6)
	for y in 12: for x in 12: if BOLSO[y][x] == "#": _boton.draw_rect(Rect2(c.position + Vector2(5 + x, 5 + y) * e, Vector2(e, e)), tinta)
	if not j.controles.dedos and not j.controles.palanca: pantalla._texto(_boton, c.position + Vector2(25, 5) * e, "I", Color(tinta, tinta.a * 0.7), 0.0, e)
