class_name IsoMEcos
extends Node3D
## Tomero contra sí mismo: el rastro de lo que va haciendo, las copias que lo repiten y los discos que hay que pisar todos a la vez.
## Con dos discos hay una copia; con tres, dos; con cuatro, tres. La cuenta sale sola si se camina a compás.

signal rompio(etapa: int)
var j: Node
var hora := 0.0
var etapa := 0
var anda := false
var copias: Array[IsoMEco] = []
var discos: Array = [] ## {p, n, luz, queda}
var tiros: Array = [] ## [hora, dónde, para dónde, con el FAL, quiénes ya avisaron]
var prendidos := 0
var _rastro: Array = [] ## [hora, dónde, para dónde, animación, velocidad, con el FAL, las piernas]
var _marcas: Array[MeshInstance3D] = []
var _nucleo: MeshInstance3D
var _losa: MeshInstance3D
var _t := 0.0 ## desde que empezó la etapa
var _junta := 0.0
var _despierta := 0.0
var _vio := false
var _cg := 0
var _bl := 0

func arma(juego: Node, desde_etapa: int) -> void:
	j = juego; etapa = desde_etapa; var c := IsoMAjustes.ECO.centro as Vector2; _nucleo = j.mundo.copia("t_huso", Vector3(c.x, 0, c.y), null, self); _losa = j.mundo.copia("t_losa", Vector3(c.x, 0, c.y), null, self)
	for p in IsoMAjustes.ECO.discos: discos.append({"p": p, "n": j.mundo.copia("t_disco", Vector3(p.x, 0, p.y), null, self), "luz": 0.0, "queda": 0.0})
	var b := BoxMesh.new(); b.size = Vector3(0.17, 0.01, 0.075); for i in 90: var n := MeshInstance3D.new(); n.mesh = b; n.material_override = j.balas._rayas[0].n.material_override; n.layers = 3; n.visible = false; add_child(n); _marcas.append(n)
	for i in etapa + 1: _suma()
func _suma() -> IsoMEco: var e := IsoMEco.new(); add_child(e); e.nace(self, IsoMAjustes.ECO.cada * (copias.size() + 1)); copias.append(e); j.poseidos.append(e); return e
func empieza() -> void: anda = true; hora = 0.0; _t = 0.0; _rastro.clear(); tiros.clear(); _anota(); _cg = j.tom.cargada; _bl = j.tom.balas
func desde() -> float: return _rastro[0][0] if _rastro else 1e9
## Al principio se las puede cruzar: recién las está conociendo.
func muerde() -> bool: return etapa > 0 or _t > IsoMAjustes.ECO.gracia
func _pisan() -> Array: return IsoMAjustes.ECO.etapas[mini(etapa, IsoMAjustes.ECO.etapas.size() - 1)]
func _anota() -> void: var T: Iso5Tomero = j.tom; _rastro.append([hora, T.pos, T.mira, T.ahora, T.ap.speed_scale, T.con_fal, T.capas.como() if T.capas else []])
## Cómo estaba a esa hora.
func donde(h: float) -> Array:
	var a := 0; var b := _rastro.size() - 1
	while a < b:
		var m := (a + b + 1) / 2
		if _rastro[m][0] <= h: a = m
		else: b = m - 1
	var q: Array = _rastro[a].duplicate(); if a + 1 < _rastro.size(): var s: Array = _rastro[a + 1]; q[1] = q[1].lerp(s[1], clampf((h - q[0]) / maxf(s[0] - q[0], 0.0001), 0.0, 1.0))
	return q
func aprendio() -> void: _vio = true

func avanza(dt: float) -> void:
	for d in discos: d.luz = move_toward(d.luz, 0.0 if not anda or not discos.find(d) in _pisan() else 1.0 if d.queda > 0.0 else 0.16 + 0.10 * sin(hora * 3.0), dt * 5.0); d.n.set_instance_shader_parameter("vive", d.luz)
	_nucleo.set_instance_shader_parameter("vive", 0.0 if etapa >= IsoMAjustes.ECO.etapas.size() else 0.25 + 0.65 * prendidos / _pisan().size() + 0.08 * sin(hora * 5.0)); if not anda: return
	hora += dt; _t += dt; _anota(); var T: Iso5Tomero = j.tom; if T.cargada < _cg or T.balas < _bl: tiros.append([hora, T.pos, T.mira, T.balas < _bl, []])
	_cg = T.cargada; _bl = T.balas; var tope: float = hora - IsoMAjustes.ECO.cada * 4.0 - 2.0
	while _rastro.size() > 2 and _rastro[0][0] < tope: _rastro.pop_front()
	while tiros and tiros[0][0] < tope: tiros.pop_front()
	_las_marcas(); _los_discos(dt); _las_sueltas(dt)
func _los_discos(dt: float) -> void:
	var l: Array = _pisan(); prendidos = 0
	for i in l:
		var d: Dictionary = discos[i]; d.queda -= dt; var hay: bool = j.tom.pos.distance_to(d.p) < IsoMAjustes.ECO.radio and j.tom.estado != "agarrado"
		for e in copias: if e.repite() and e.pos.distance_to(d.p) < IsoMAjustes.ECO.radio: hay = true
		if hay: if d.queda <= 0.0: j.son.toca("plasma-prende", 0.35, d.p)
		if hay: d.queda = IsoMAjustes.ECO.queda
		if d.queda > 0.0: prendidos += 1
	_junta = _junta + dt if prendidos == l.size() else 0.0; if _junta < 0.45: return
	_junta = 0.0; etapa += 1; _t = 0.0; _despierta = 0.0; for d in discos: d.queda = 0.0
	_losa.set_instance_shader_parameter("golpe", 1.0); j.despues(0.12, func(): if is_instance_valid(_losa): _losa.set_instance_shader_parameter("golpe", 0.0)); if etapa < IsoMAjustes.ECO.etapas.size(): _suma()
	else: anda = false; prendidos = 0; for m in _marcas: m.visible = false
	rompio.emit(etapa)
## Una deja de copiar y lo viene a buscar. Se deshace si toca a otra que está repitiendo, y el lugar de ella en el rastro queda vacío un momento.
func _las_sueltas(dt: float) -> void:
	var s := copias.filter(func(e): return e.despierto())
	for e in s: for o in copias: if o != e and o.repite() and e.estado in ["suelto", "dolor"] and e.pos.distance_to(o.pos) < 0.85: e.deshace(); aprendio(); j.sacude(4.0); return
	if etapa == 0 or s: return
	_despierta += dt; if _despierta < (IsoMAjustes.ECO.primera if _t < 14.0 else IsoMAjustes.ECO.suelta): return
	var l := copias.filter(func(e): return e.repite()); if l.size() < 2: return
	l.sort_custom(func(a, b): return a.pos.distance_to(j.tom.pos) > b.pos.distance_to(j.tom.pos)); _despierta = 0.0; l[0].despierta()
	if not _vio: j.historia._ayuda("Una se soltó. Hacé que se choque con otra.", "Una se soltó. Hacé que se choque con otra.", 6.0)
## Por dónde van a pasar: las pisadas que dejó y que todavía tienen que repetir.
func _las_marcas() -> void:
	var k := 0; var ultima := Vector2(-9, -9); var viejo := hora - IsoMAjustes.ECO.cada * copias.size(); var lado := 1.0; var i := _rastro.size() - 1
	while i >= 0 and k < _marcas.size() and _rastro[i][0] > viejo:
		var q: Array = _rastro[i]; i -= 1; if q[1].distance_to(ultima) < 0.55: continue
		ultima = q[1]; lado = 1.0 if int(q[0] * 1000.0) % 2 else -1.0; var n := _marcas[k]; k += 1; var c: Vector2 = q[1] + Vector2(-q[2].y, q[2].x) * 0.09 * lado; n.visible = true; n.position = Vector3(c.x, 0.03, c.y); n.rotation.y = atan2(-q[2].y, q[2].x); n.set_instance_shader_parameter("color", Color(0.45, 0.75, 1.0, 0.34 * clampf((q[0] - viejo) / 1.5, 0.0, 1.0)))
	while k < _marcas.size(): _marcas[k].visible = false; k += 1
func luces() -> Array:
	var l := []; var todo := Rect2(Vector2.ZERO, IsoMMundo.TAM); for d in discos: if d.luz > 0.5: l.append([Vector3(d.p.x, 0.8, d.p.y), 3.6, Color(0.5, 1.1, 1.6) * d.luz, todo])
	if etapa < 3: var c: Vector2 = IsoMAjustes.ECO.centro; l.append([Vector3(c.x + 0.9, 1.5, c.y + 0.9), 5.0, Color(0.55, 0.85, 1.3) * (0.35 + 0.4 * prendidos), todo])
	return l
## Se rompe del todo.
func revienta() -> void: _losa.visible = false; var c: Vector2 = IsoMAjustes.ECO.centro; j.son.toca("revienta", 1.0); j.sacude(9.0); j.destello(Vector3(c.x, 1.6, c.y), Color(1.6, 2.6, 3.6), 11.0, 0.9); j.chispas.salta(Vector3(c.x, 1.4, c.y), 60, Color("b8e4ff"), 6.0, Vector3.UP, 0.9, 1.9)
