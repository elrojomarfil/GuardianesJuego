class_name Iso7HistoriaIglesia
extends Iso7HistoriaTomero
## C7-09. San Francisco después de la horda: la puerta rota, los bancos partidos, los que quedaron. Un fraile reza de rodillas frente al altar, de espaldas. Clara lo llama. En el piso quedó la pistola de Josefa, vacía; en la sacristía, un sol dibujado por Espe. Escapan por la puerta del costado.
## Que la encuentren destruida, con zombies y el fraile, y que escapen, es de Cris. Que el fraile ya sea uno de ellos, la pistola y el dibujo, propuesta.
## va: 20 entran, 21 el fraile se levantó, 22 cayó, 23 vuelven, 24 vio el sol.

const HAY7 := [["mujer", Vector2(50.0, 9.5)], ["poseido", Vector2(44.0, 22.0)], ["viejita", Vector2(37.0, 8.0)], ["poseido", Vector2(30.5, 23.0)], ["gordo", Vector2(25.5, 8.0)]]
const CAIDOS := [["poseido", Vector2(56.0, 14.8)], ["mujer", Vector2(47.5, 16.8)], ["obrero", Vector2(38.0, 19.0)], ["gordo", Vector2(33.2, 14.4)], ["poseido", Vector2(26.6, 15.0)], ["mujer", Vector2(20.2, 21.8)]]
## Qué hace cada uno de HAY7: come a uno de los CAIDOS, por su número, o va y viene hasta un punto. Los otros están parados.
const TAREAS7 := {0: ["vaga", Vector2(54.0, 19.5)], 1: ["come", 1], 3: ["come", 2], 4: ["vaga", Vector2(31.0, 10.5)]}
const ALTAR := Vector2(21.6, 15.5)
const PISTOLA := Vector2(22.6, 17.0)
const HOJA := Vector2(9.7, 25.5)
const A_LA_CALLE := Vector2(13.9, 27.3)
const ENTRAN := [Vector2(62.0, 14.6), Vector2(61.8, 16.6), Vector2(60.8, 15.5)]
var fraile: Iso7Fraile
var _pistola: Node3D
var _hoja: MeshInstance3D
var _motores := false

func arma(juego: Node) -> void:
	super(juego); var W: Iso7Adentro = j.mundo; W.piezas.campana.position = Vector3(10.4, 3.95, 7.6); W.piezas.soga.position = Vector3(10.9, 3.9, 8.4); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); Iso7Adentro.caja(st, Transform3D(Basis.IDENTITY, Vector3(0, 0.05, 0)), Vector3(0.36, 0.06, 0.08), Color("b8c0cc")); Iso7Adentro.caja(st, Transform3D(Basis(Vector3.UP, -0.3), Vector3(-0.13, 0.05, 0.11)), Vector3(0.10, 0.06, 0.20), Color("5a4a40")); st.generate_normals(); _pistola = W.suelto(st.commit()); _pistola.position = Vector3(PISTOLA.x, 0, PISTOLA.y); _pistola.rotation.y = 0.7
	_hoja = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.62, 0.72); _hoja.mesh = q; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = load("res://iso_cap7/arte/hoja-sol.png"); m.albedo_color = Color(0.62, 0.6, 0.62); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST; _hoja.material_override = m; _hoja.rotation_degrees = Vector3(-90, 38, 0); _hoja.position = Vector3(HOJA.x, 0.04, HOJA.y); W.add_child(_hoja)
func desde(cual: int) -> Dictionary:
	var g := a_quien_da(16, 20); g.va = cual; g.pos = Vector2(61.4, 15.5) if cual < 22 else Vector2(24.0, 15.6); for q in ["primera", "perro", "c7Lento", "c5Perro", "rodeado", "grune", "c7Campanas", "avisa13"]: g.hechos[q] = true
	return g
func acomoda(donde: int) -> void:
	_de_nuevo(donde, Vector2.LEFT); var W: Iso7Adentro = j.mundo; W.olvida(); W.ahi = ""; W.gastan = 0.9; _motores = false; for q in ["puerta1", "puerta2"]: W.abre(q, true, true)
	W.abre("sacristia", true, true); W.abre("patio", false, true); W.abre("calle", false, true)
	for c in CAIDOS: j.un_muerto(c[1], c[0] if Iso5Ajustes.ZOMBIE.has(c[0]) else "poseido")
	for i in HAY7.size():
		if j._muertos.has("i%d" % i) or donde >= 22: continue
		var z: IsoSPoseido = j.nuevo(HAY7[i][0], HAY7[i][1], "nave", "i%d" % i); if not TAREAS7.has(i): continue
		if TAREAS7[i][0] == "come": j.a_comer(z, CAIDOS[TAREAS7[i][1]][1])
		else: var r: Array[Vector2] = [z.pos, j.mundo.saca(TAREAS7[i][1], 0.4)]; z.ocupa("vaga", z.pos, r)
	fraile = null; if donde < 22: fraile = Iso7Fraile.new(); j.vp.add_child(fraile); fraile.pone(j, "fraile", ALTAR, "fraile"); j.poseidos.append(fraile)
	_pistola.visible = not j._hechos.has("c7Pistola"); if donde == 20: j.despues(0.8, func(): if va == 20 and j.parte == "hospital": j.hud.cartel("BUSCÁ A ESPE"))
	if donde == 20: j.despues(1.5, func(): if va == 20: _avisa(HAY7[0][1]))

# ---------- la luz: el amanecer por las ventanas ----------
func hora() -> Dictionary: return {"dia": Vector3(0.25, 0.225, 0.28), "C_LUNA": Vector3(1.5, 0.98, 0.72), "LUNA": Vector3(0.90, 0.40, -0.17).normalized()}
func noche() -> float: return 0.45
func miedo() -> float: return 0.35 if va in [21, 23, 24] else 0.12
func luces() -> Array: return [[Vector3(65.4, 2.4, 15.5), 11.0, Color(0.75, 0.6, 0.56), Rect2(17, 3, 51, 25)]]
func sombras() -> Array: var l: Array = [clara] + j.poseidos.filter(func(z): return z.vivo()); l.sort_custom(func(a, b): return a.pos.distance_squared_to(j.tomero.pos) < b.pos.distance_squared_to(j.tomero.pos)); return l.slice(0, 2).map(func(o): return Vector4(o.pos.x, o.pos.y, 0.2, 1.5))

func lugares() -> Array:
	var l := []; var H: Dictionary = j._hechos; if quieta(): return l
	if va >= 22 and not H.has("c7Pistola"): l.append([Vector3(PISTOLA.x, 0.3, PISTOLA.y), 1.7, "REVISAR", _la_pistola])
	if va >= 22 and not H.has("c7Sol"): l.append([Vector3(HOJA.x, 0.3, HOJA.y), 1.7, "MIRAR", _el_sol])
	if va == 24: l.append([Vector3(A_LA_CALLE.x, 1.1, A_LA_CALLE.y), 1.6, "SALIR", _escapan])
	return l
func avanza(dt: float) -> void:
	_t += dt; _pasea(dt); if j._muerto > 0.0 or j.acaba > 0.0: return
	_musica({21: "horda", 23: "encuentro", 24: "encuentro"}.get(va, "basilica" if _despiertos(12.0) == 0 else "miedo"), 0.32); if quieta(): return
	var T: Iso5Tomero = j.tomero; _esperala(dt)
	match va:
		20:
			if not fraile.vivo(): _cayo()
			elif fraile.estado != "reza": pass
			elif T.pos.distance_to(fraile.pos) < 9.5 and _despiertos(6.0) == 0 and clara.pos.distance_to(T.pos) < 8.0 and T.estado == "libre": _padre()
		21: if not fraile.vivo(): _cayo()
		22: if j._hechos.has("c7Pistola") or _t > 6.0: if T.pos.x < 16.6 and not j._hechos.has("sacristia"): j._hechos.sacristia = true; j.hud.cartel("LA SACRISTÍA")
		24: _entran(dt)
## La cámara va al altar. Se levanta despacio, y recién de frente se ve qué es.
func _padre() -> void:
	_para(); mira_a = Vector3(ALTAR.x + 2.2, 0.8, ALTAR.y); clara.mira = (ALTAR - clara.pos).normalized(); j.dice("c7Padre", false); j.al_callar(func():
		fraile.se_para(); j.despues(0.5, func(): j.son.toca("perro-grune", 1.0, j.perro.pos)); j.despues(3.6, func(): if va == 20: j.son.toca("monstruo", 0.8, fraile.pos); mira_a = null; _quieta = false; va = 21; _t = 0.0; fraile.viene(); fraile._olvida = 90.0))
func _cayo() -> void: va = 22; _t = 0.0; j.guarda(22); j.despues(1.2, func(): if va == 22: j.hud.cartel("BUSCÁ A ESPE EN LA SACRISTÍA"))
func _la_pistola() -> void: j.tomero.hacer("acaricia", 1.1); j.despues(1.1, func(): _pistola.visible = false; j.son.toca("vacia", 0.8); j.dice("c7Pistola"))
func _el_sol() -> void:
	_quieta = true; j.hud._foto = load("res://iso_cap7/arte/hoja-sol.png"); j.hud.mostrar_foto(func():
		clara.mira = (HOJA - clara.pos).normalized(); j.dice("c7Sol"); j.al_callar(func():
			j.son.toca("auto-motor", 0.22, null, -0.1); j.despues(1.6, func(): j.son.toca("auto-motor", 0.18, null, -0.16)) # los dos autos que pasan por la esquina, con Josefa y Espe
			j.despues(3.2, _vuelven)))
func _vuelven() -> void: va = 24; _t = 0.0; _falta = 1.0; _quieta = false; clara.tope = Iso7Ajustes.CLARA_ESCAPA; j.mundo.abre("calle", false); j.son.toca("portazos", 0.9, Vector2(20, 20)); _avisa(Vector2(18, 24.7), Callable(), 0.9); j.hud.cartel("SALGAN POR LA PUERTA DEL COSTADO"); for i in 3: _mete(i)
func _mete(i: int) -> void: var z: Iso5Poseido = j.nuevo(TIPOS[(i + _llegaron) % 7], Vector2(21.0 + i * 1.4, 23.6 + i * 0.7), "horda"); _llegaron += 1; z.viene(); z._olvida = 90.0; z._corre = i % 2 == 0
func _entran(dt: float) -> void: _falta -= dt; if _falta <= 0.0 and _vivos(30.0).size() < 9: _falta = 1.7; _mete(randi() % 3)
func _escapan() -> void: _para(); j.mundo.abre("calle"); j.son.toca("puerta-abre", 0.9); j.funde(func(): j.a_otra_parte(30))
func quieta() -> bool: return _quieta or j.hud.foto_que.is_valid()
