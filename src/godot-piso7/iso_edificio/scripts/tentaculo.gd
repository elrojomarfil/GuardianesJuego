class_name IsoETentaculo
extends IsoECarne
## Un tentáculo del ascensor. Uno se lleva a Espe (rehen). Los otros amagan arriba de Josefa y golpean, o van por el piso, la agarran del pie y la arrastran.

const PARTES := 18
const LADOS := 7
const DORSO := Color("84364e")
const PANZA := Color("d08c98")
var m: IsoEMasa
var rehen := false
var lado := 1.0
var fase := 0.0
var p := Vector3.ZERO ## la punta
var meta := Vector2.ZERO ## a dónde va el golpe
var fijo := false ## ya eligió dónde
var espera := 1.0
var _malla: MeshInstance3D
var _c: PackedVector3Array = []
var _v := 0.0
var _muerde := 0.0
var _barrio := 0

func arma_(masa: IsoEMasa, es_rehen: bool, l: float) -> void: m = masa; j = m.j; rehen = es_rehen; lado = l; fase = l * 1.7 + 2.0; _malla = _malla_nueva(); _malla.mesh = ArrayMesh.new(); _malla.position = IsoEMasa.BOCA; visible = false
func empieza() -> void: vida = IsoEAjustes.M_REHEN if rehen else IsoEAjustes.M_TENTACULO; p = IsoEMasa.BOCA; _v = 0.0; espera = 1.8 + fase * .3; _a("guardado" if rehen else "quieto"); _barrio = 0
func _a(e: String) -> void: estado = e; t = 0.0
func vivo() -> bool: return m.vivo() and not estado in ["guardado", "cortado", "agonia", "tirado"]
func conviene() -> bool: return rehen or not estado in ["quieto"]
func activo() -> bool: return estado in ["amaga", "golpe", "barre", "arrastra"]

# ---------- por dónde pasa ----------
func _curva() -> void:
	var a := IsoEMasa.BOCA; var l := a.distance_to(p); var bajo := estado in ["barre", "arrastra", "tirado"]; var c1 := a + Vector3(lado * .15 if not rehen else 0.0, .35 if not bajo else -.75, minf(1.3, l * .35)); var h := Vector3(p.x - a.x, 0, p.z - a.z).normalized(); var c2 := p + (-h * minf(1.6, l * .35) + Vector3(0, .12, 0) if bajo else Vector3(0, 1.1, 0) - h * .5 if estado in ["golpe", "clavado"] else -h * minf(1.2, l * .3) + Vector3(0, .35, 0)); var s := Vector3(-h.z, 0, h.x)
	_c = []; for i in PARTES + 1:
		var k := float(i) / PARTES; var q := a.bezier_interpolate(c1, c2, p, k); var onda := 0.0 if estado == "tirado" else sin(m.reloj * (4.0 if estado != "agonia" else 9.0) + fase - k * 6.0) * (.05 + l * .035) * 4.0 * k * (1.0 - k); q += s * onda
		q.y = maxf(q.y, .1 * (1.0 - k * .6)); _c.append(q)
func _gordo(k: float) -> float: return (.19 * (1.0 - k) + .055) * (1.0 + .07 * sin(k * 60.0)) * (1.0 + .10 * sin(m.reloj * 5.0 - k * 14.0 + fase))
func _dibuja() -> void:
	_curva(); var hasta := PARTES if estado != "cortado" else maxi(3, PARTES - int(t * 26.0)); var v := PackedVector3Array(); var n := PackedVector3Array(); var c := PackedColorArray(); var ix := PackedInt32Array(); var do_ := DORSO.srgb_to_linear(); var pa := PANZA.srgb_to_linear(); var os := NEGRO.lerp(DORSO, .45).srgb_to_linear(); var rojo := Color("d84a3a").srgb_to_linear()
	for i in hasta + 1:
		var e := (_c[mini(i + 1, PARTES)] - _c[maxi(i - 1, 0)]).normalized(); var u := e.cross(Vector3.UP); if u.length() < .05: u = Vector3.RIGHT
		u = u.normalized(); var w := u.cross(e); var k := float(i) / PARTES; var r := _gordo(k) if i < hasta else .012; var o := _c[i] - IsoEMasa.BOCA
		for q in LADOS: # la panza, con las ventosas; de punta, colorada cuando va a pegar
			var g := TAU * q / LADOS; var d := u * cos(g) + w * sin(g); v.append(o + d * r); n.append(d); var abajo := sin(g) < -.55; var col := (pa if i % 2 else do_) if abajo else os if i % 3 == 0 else do_; if estado == "amaga" and i > PARTES - 4: col = col.lerp(rojo, .5 + .4 * sin(m.reloj * 20.0))
			c.append(col)
			if i < hasta: var A := i * LADOS + q; var B := i * LADOS + (q + 1) % LADOS; ix.append_array([A, B, B + LADOS, A, B + LADOS, A + LADOS])
	var l := []; l.resize(Mesh.ARRAY_MAX); l[Mesh.ARRAY_VERTEX] = v; l[Mesh.ARRAY_NORMAL] = n; l[Mesh.ARRAY_COLOR] = c; l[Mesh.ARRAY_INDEX] = ix; var am: ArrayMesh = _malla.mesh; am.clear_surfaces(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, l)

# ---------- los tiros y los golpes ----------
func blanco() -> Vector3: return _c[10] if _c.size() > 10 else IsoEMasa.BOCA
func cruza(a: Vector2, d: Vector2, hasta: float) -> float:
	var mejor := -1.0; if not rehen and not activo() and estado != "clavado": return mejor # los que están esperando no tapan al cuerpo
	for i in range(4, _c.size()):
		var q := Vector2(_c[i].x, _c[i].z) - a; var k := q.dot(d); if k > .1 and k < hasta + .3 and absf(q.cross(d)) < .3 and (mejor < 0.0 or k < mejor): mejor = k
	return mejor
func cerca_de(o: Vector2) -> Vector2:
	var r := pos; var l := 1e9; for q in _c: if q.y < 1.7: var e := Vector2(q.x, q.z); var k := e.distance_to(o); if k < l: l = k; r = e
	return r
func pega(danio: float, d: Vector2, bala: bool, _fuerte := false) -> void:
	if not vivo(): return
	vida -= danio * (IsoEAjustes.M_CLAVADO_DOBLE if estado == "clavado" else 1.0); brilla(.45); j.despues(.07, brilla.bind(0.0)); var q := cerca_de(j.josefa.pos) if not bala else pos; j.chispas.salta(Vector3(q.x, 1.0 if bala else .5, q.y), 14, Color("5a1c34", .02), 2.4, Vector3(d.x, .5, d.y), 6.0, 1.5); j.son.toca("impacto", .8, q)
	if vida > 0.0: return
	if estado == "arrastra": j.josefa.zafa = 9.0; j.josefa.forcejea()
	_a("cortado"); j.son.toca("salpica", .9, q); j.sacude(2.5); m.grita(); for i in 3: j.chispas.salta(_c[14 - i * 3], 14, Color("4a1428", .02), 3.0, Vector3.UP, 8.0, 1.8)
	if rehen: m.solto()
## Josefa se zafó.
func empujado(_d: Vector2, _z := false) -> void: if estado == "arrastra": _a("quieto"); espera = 2.2; m.grita(.5)
func suelta() -> void: if estado == "arrastra": _a("quieto"); espera = 3.0

# ---------- un cuadro ----------
func _ir(a: Vector3, k: float, dt: float) -> void: p = p.lerp(a, 1.0 - exp(-dt * k))
func mueve(dt: float) -> void:
	t += dt; var J: IsoEJosefa = j.josefa; var b := IsoEMasa.BOCA
	match estado:
		"agarra": # el que se la lleva
			var e: IsoEEspe = j.espe; if t < .4: _ir(Vector3(e.pos.x, .7, e.pos.y), 10.0, dt)
			else: _a("tiene"); m.la_tiene()
		"tiene":
			var a := IsoEAjustes.M_ALTO; var s := m.reloj; _ir(a + Vector3(sin(s * .9) * .9, sin(s * 1.7) * .22, cos(s * .7) * .5), 2.4, dt); j.espe.en_el_aire(p)
		"cortado":
			_ir(b, 4.0, dt); if t > IsoEAjustes.M_VUELVE and not rehen and m.vivo(): vida = IsoEAjustes.M_TENTACULO; _a("quieto"); espera = 1.5
		"quieto":
			_ir(b + Vector3(lado * (.75 + .2 * sin(m.reloj + fase)), .25 + .3 * sin(m.reloj * 1.3 + fase), 1.0 + .2 * sin(m.reloj * .8 + fase)), 3.0, dt); espera -= dt
			if espera <= 0.0 and m.estado == "pelea" and J.alcanzable() and not m.brazos.any(func(q): return q.activo()): fijo = false; _barrio += 1; _a("barre" if _barrio % 3 == 0 or m.libre and _barrio % 2 == 0 else "amaga"); meta = J.pos; if estado == "barre": p = b + Vector3(lado * .3, -.75, .5); j.son.toca("arrastre", .8, pos)
		"amaga":
			var tot: float = IsoEAjustes.M_AMAGA * (.8 if m.libre else 1.0); if t < tot * .5: meta = J.pos
			elif not fijo: fijo = true; j.son.toca("mutado-sisea", .5, meta)
			_ir(Vector3(lerpf(meta.x, b.x, .22), 2.5, lerpf(meta.y, b.z, .22)), 6.0, dt); if t > tot: _a("golpe"); j.son.toca("aire", .8, meta)
		"golpe":
			_ir(Vector3(meta.x, .08, meta.y), 24.0, dt); if t > .16: _clava()
		"clavado": if t > IsoEAjustes.M_CLAVADO: _a("quieto"); espera = (.7 if m.libre else 1.2) + randf()
		"barre": # por el piso, a buscarle el pie
			var o := J.pos - Vector2(p.x, p.z); var d := o.limit_length(1.0).normalized() * IsoEAjustes.M_BARRE * dt; p = Vector3(p.x + d.x, .09, p.z + d.y)
			if o.length() < .38 and J.alcanzable(): _a("arrastra"); _muerde = .5; J.la_agarra(self, "tobillo"); j.hud.cartel("")
			elif t > IsoEAjustes.M_BARRE_DURA or not J.alcanzable(): _a("quieto"); espera = 1.0 + randf()
		"arrastra":
			var o := Vector2(b.x, b.z + .75); var l := J.pos.distance_to(o); if l > .35: J.pos = j.mundo.saca(J.pos + (o - J.pos).normalized() * minf(IsoEAjustes.M_ARRASTRA * dt, l), .24)
			else: _muerde -= dt; if _muerde <= 0.0: _muerde = IsoEAjustes.M_MUERDE; j.son.toca("muerde", .9); m.grita(.4); J._hiere(1)
			if estado == "arrastra": p = Vector3(J.pos.x, .12, J.pos.y); if J.estado != "agarrada": _a("quieto"); espera = 2.0
			if randf() < dt * 5.0: j.chispas.salta(Vector3(J.pos.x, .05, J.pos.y), 2, Color("a89c88", .02), .8, Vector3.UP, .5, 1.3)
		"agonia": _ir(b + Vector3(sin(m.reloj * 8.0 + fase) * 1.7, .6 + cos(m.reloj * 7.0 + fase) * .8, 1.6 + sin(m.reloj * 6.0 + fase)), 5.0, dt)
		"tirado": _v += 9.0 * dt; var q := m.quedan[m.brazos.find(self)] as Vector2; p = Vector3(lerpf(p.x, q.x, minf(1.0, dt * 3.0)), maxf(.07, p.y - _v * dt), lerpf(p.z, q.y, minf(1.0, dt * 3.0)))
	visible = not (estado in ["guardado"] or m.estado == "espera" or estado == "cortado" and t > .8 or m.estado == "nada"); if visible: _dibuja(); var q := blanco() if not estado in ["amaga", "clavado", "barre"] else _c[14]; pos = Vector2(q.x, q.z)
func _clava() -> void:
	_a("clavado"); j.sacude(2.5); j.son.toca("golpe", 1.0, meta); j.son.toca("impacto", .6, meta); var J: IsoEJosefa = j.josefa; j.chispas.salta(Vector3(meta.x, .1, meta.y), 16, Color("b0a08a", .02), 2.6, Vector3.UP * .8, 1.2, 1.5)
	if J.alcanzable() and J.pos.distance_to(meta) < IsoEAjustes.M_RADIO: J.mira = (Vector2(IsoEMasa.BOCA.x, IsoEMasa.BOCA.z) - J.pos).normalized(); J.manotazo()
func avanza(_dt: float) -> void: pass # lo mueve el cuerpo, y solo cuando nadie está hablando
