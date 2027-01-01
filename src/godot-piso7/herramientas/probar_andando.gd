extends SceneTree
# Cargar y tirar mientras se anda, con Tomero y con Josefa (scripts/dos_capas.gd): godot --headless --path . --fixed-fps 60 -s herramientas/probar_andando.gd -- valle|tunuyan|edificio|cinco|seis|nieve|nave_tomero|nave_josefa
# Mide que avance, que los pies den pasos, que no peguen saltos y que la cintura no se despegue.
const CASOS := {"valle": ["iso_valle", 1, "tomero"], "tunuyan": ["iso", 12, "tomero"], "edificio": ["iso_edificio", 3, "josefa"], "cinco": ["iso_cap5", 1, "tomero"], "seis": ["iso_cap6", 0, "josefa"], "nieve": ["iso_nave", 2, "tomero"], "nave_tomero": ["iso_nodriza", 0, "tom"], "nave_josefa": ["iso_nodriza", 3, "jos"]}
const DT := 1.0 / 60.0
var j: Node
var q: Node
var fallas := 0
func ve(que: String, bien: bool) -> void: print("  ", "ok   " if bien else "FALLA ", que); if not bien: fallas += 1
func _init() -> void:
	await process_frame
	var cual: String = OS.get_cmdline_user_args()[0]; var c: Array = CASOS[cual]; j = load("res://%s/juego.tscn" % c[0]).instantiate(); root.add_child(j); for i in 30: await process_frame
	j.titulo = 0.0; j.empieza_en(c[1]); for i in 20: await process_frame
	j.set_process(false); q = j.get(c[2]); q.visible = true
	if "tiene" in j and j.tiene is Dictionary and j.tiene.has("escopeta"): j.tiene.escopeta = true
	for k in ["linterna", "pistola"]: if k in q: q.set(k, true)
	q.estado = "libre"
	if "agachado" in q: q.agachado = false
	var lugar := _lugar(); print("%s: desde %s para %s" % [cual, lugar[0], lugar[1]]); var d: Vector2 = lugar[1]
	if cual != "nave_josefa":
		for corre in [false, true]: _carga(lugar[0], d, corre)
		if "agachado" in q: q.agachado = true; _carga(lugar[0], d, false); q.agachado = false
	for g in [0.0, 90.0, 180.0]: for corre in [false, true]: _tira(lugar[0], d, d.rotated(deg_to_rad(g)), corre, int(g))
	print(cual, ": ", "BIEN" if fallas == 0 else "%d FALLAS" % fallas); quit(fallas)
## Dónde hay lugar para andar derecho seis metros, cerca de donde empieza.
func _lugar() -> Array:
	var mejor := [q.pos, Vector2.RIGHT, 0.0]; for a in 24: for b in 16:
		var p: Vector2 = j.mundo.saca(q.pos + Vector2.from_angle(a * TAU / 24.0) * (a % 4) * 2.5, 0.3); var d := Vector2.from_angle(b * TAU / 16.0); var x := p
		for k in 40:
			var y: Vector2 = j.mundo.saca(x + d * 0.15, 0.3); if y.distance_to(x + d * 0.15) > 0.01: break # sin nada que lo corra
			x = y
		if p.distance_to(x) > mejor[2] + 0.01: mejor = [p, d, p.distance_to(x)]
	return mejor
func _pone(p: Vector2) -> void: q.pos = p; q.v = Vector2.ZERO; q.estado = "libre"; q._espera = 0.0; q.vida = 5; q._intocable = 99.0; for i in 30: q.mueve(Vector2.ZERO, false, Vector2.ZERO, DT); q.avanza(DT)
## Un rato andando: [metros, cuánto se mueven los pies respecto del cuerpo, el salto más grande de un pie en un cuadro, lo más que se despega la cintura]
func _anda(d: Vector2, al: Vector2, corre: bool, n: int, cada: Callable) -> Array:
	var p0: Vector2 = q.pos; var mas := 0.0; var hay := 0.0; var menos := INF; var maximo := -INF; var suelta := 0.0; var antes := Vector3.INF; var e: Skeleton3D = q.esq; var pie := e.find_bone("piec")
	for i in n:
		cada.call(); q.mueve(d, corre, al, DT); q.avanza(DT); var x := e.get_bone_pose(pie).origin - e.get_bone_pose(e.find_bone("pelvis")).origin; menos = minf(menos, x.length()); maximo = maxf(maximo, x.length())
		var l := e.get_bone_pose(pie).origin; if antes != Vector3.INF: if antes != Vector3.INF: mas = maxf(mas, l.distance_to(antes)); hay += l.distance_to(antes)
		antes = l; var w := func(h: int) -> Vector3: return e.get_bone_pose(h) * (e.get_bone_rest(h).affine_inverse() * DosCapas.CINTURA)
		suelta = maxf(suelta, (w.call(e.find_bone("pelvis")) as Vector3).distance_to(w.call(e.find_bone("lomo"))))
	return [p0.distance_to(q.pos), hay / (n * DT), mas, suelta]
func _carga(p: Vector2, d: Vector2, corre: bool) -> void:
	_pone(p); var josefa: bool = "balas38" in q; if josefa: q.cargada = 0; q.balas = 20
	else: q.cargada = 0; q.cartuchos = 10; if "con_fal" in q: q.con_fal = false
	q.dispara(); ve("se pone a cargar", q.estado == "recarga"); var r := _anda(d, Vector2.ZERO, corre, 110, func(): pass)
	ve("carga andando%s: %.1f m, pies %.1f m/s, salto %.2f, cintura %.3f" % [" agachado" if "agachado" in q and q.agachado else "", r[0], r[1], r[2], r[3]], r[0] > (1.1 if "agachado" in q and q.agachado else 1.9) and r[1] > 0.5 and r[2] < 0.3 and r[3] < 0.08); ve("quedó cargada", q.cargada > 0)
func _tira(p: Vector2, d: Vector2, al: Vector2, corre: bool, g: int) -> void:
	_pone(p); q.mira = al; var n := [0]; var tira := func() -> void:
		if "cargada" in q: q.cargada = 2
		if "calor" in q: q.calor = 0.0
		var e: float = q._espera; if e <= 0.0 and q.estado == "libre": q.dispara(); n[0] += 1
	var r := _anda(d, al, corre, 120, tira); ve("tira%s a %d grados: %d tiros, %.1f m, pies %.1f m/s, salto %.2f, cintura %.3f" % [" corriendo" if corre else "", g, n[0], r[0], r[1], r[2], r[3]], n[0] >= 2 and r[0] > 0.8 and r[1] > 0.5 and r[2] < 0.3 and r[3] < 0.08)
