extends "res://iso_sigilo/scripts/sigilo.gd"
## Cap. 7, la parte de Tomero: del hospital a la casa. Es el juego del Cap. 5, con el sigilo y los zombies con peso de iso_sigilo/, y otras historias: Garibaldi (su mapa), Av. España y Necochea (el mapa del Cap. 6) y la basílica rota. No toca nada de iso_cap5. La abre iso_cap7/juego.gd, siempre con `adentro`.
## Para el motor, "calle" es Garibaldi y "hospital" es la basílica por dentro: son los nombres con los que decide la luz y la cámara.

const LUGARES7 := ["calle", "espana", "hospital", "espana"] ## las decenas de cada punto de partida

func _init() -> void: con_perro = true
## Por Garibaldi, frente a la iglesia y adentro hasta que se levanta el fraile, y después de él. Con la horda y cuando los corren no hay a quién esconderse.
func hay_sigilo() -> bool: return historia is Iso7HistoriaTomero and (parte == "calle" or parte == "espana" and historia.va == 13 or parte == "hospital" and historia.va in [20, 22])
func _arma_calle(cual: String) -> void:
	if cual == "calle": historias.calle.free(); historias.calle = Iso7HistoriaGaribaldi.new(); dialogos.merge(JSON.parse_string(FileAccess.get_file_as_string("res://iso_cap7/datos/dialogos.json")), true); dialogos.c5Perro = dialogos.c7Perro
	var f := ShaderMaterial.new(); f.shader = load("res://iso_cap5/shaders/final.gdshader"); var m: Iso5Mundo = Iso5Mundo.new() if cual == "calle" else Iso7Mundo.new(); m.suf = "-garibaldi" if cual == "calle" else "-espana"; m.ambiente = cam.environment; m.final = f; vp.add_child(m); m.arma(cam.basis); calles[cual] = {"mundo": m, "final": f}
	var t := vp.get_texture(); var q := {"chico": t, "chicos": t, "sol": load("res://%s/arte/sol%s.png" % ["iso_cap5" if cual == "calle" else "iso_cap6", m.suf]), "der": cam.basis.x, "arr": cam.basis.y, "mira": -cam.basis.z, "asol": Iso5Ajustes.ASOL.normalized(), "ppm": Iso5Ajustes.PPM}; for k in q: f.set_shader_parameter(k, q[k])
	if historias.has(cual): return
	mundo = m; historias[cual] = Iso7HistoriaEspana.new(); add_child(historias[cual]); historias[cual].arma(self)
func _arma_hospital() -> void:
	hospi = Iso7Adentro.new(); hospi.ambiente = cam.environment; vp.add_child(hospi); hospi.arma(cam.basis); hospi.todos.append(Iso5Cuerpo._mat); hospi.set_meta("chispa", hospi.material("chispa")); mat_aire = hospi.material("aire")
	vl = SubViewport.new(); va = SubViewport.new(); va.disable_3d = true; for v in [vl, va]: v.msaa_3d = Viewport.MSAA_DISABLED; v.positional_shadow_atlas_size = 0; add_child(v)
	vl.world_3d = vp.find_world_3d(); cam_luz = Camera3D.new(); cam_luz.projection = Camera3D.PROJECTION_ORTHOGONAL; cam_luz.near = 1.0; cam_luz.far = 80.0; cam_luz.rotation_degrees = cam.rotation_degrees; cam_luz.cull_mask = 2; var a := Environment.new(); a.background_mode = Environment.BG_COLOR; a.background_color = Color.BLACK; cam_luz.environment = a; vl.add_child(cam_luz)
	var r := ColorRect.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.material = mat_aire; va.add_child(r); final_dentro = ShaderMaterial.new(); final_dentro.shader = load(Iso7Adentro.SH7 % "final")
	for m in [final_dentro, mat_aire]: m.set_shader_parameter("chico", vp.get_texture()); m.set_shader_parameter("clara", vl.get_texture())
	final_dentro.set_shader_parameter("aire", va.get_texture()); mat_aire.set_shader_parameter("der", cam.basis.x); mat_aire.set_shader_parameter("arr", cam.basis.y); mat_aire.set_shader_parameter("mira", -cam.basis.z); mat_aire.set_shader_parameter("pasos", 12); hospi.reparte(); mundo = hospi; historias.hospital = Iso7HistoriaIglesia.new(); add_child(historias.hospital); historias.hospital.arma(self)
func _pasa_a(cual: String) -> void:
	if parte == cual: return
	super(cual); if cual == "hospital": Iso5Cuerpo._mat.shader = load("res://iso_cap7/shaders/cuerpo_dentro.gdshader"); perro.activo = true; perro.visible = true # entra con ellos
func _luz(dt: float) -> void: super(dt); var h: Dictionary = historia.hora(); for k in h: hospi.pon(k, h[k])

func _entra() -> void:
	son.con_musica(trae.get("musica", true)); var s: Dictionary = trae.get("sigue", {}); var k := int(s.get("desde", 0)); var g: Variant = str_to_var(s.guarda) if s.has("guarda") else null
	if g is Dictionary and g.get("parte") in LUGARES7 and g.has_all(["pos", "va", "hechos", "muertos", "cartuchos", "balas"]): _pasa_a(g.parte); _guarda = g; _empieza(); guardo.emit(estado()); return
	_pasa_a(LUGARES7[k / 10]); _guarda = historia.desde(k); _guarda.parte = parte; if trae.get("perro", "") and k >= 10: _guarda.hechos.nombre = trae.perro
	var h: Dictionary = trae.get("historia", {}); if k == 0: _guarda.cartuchos = clampi(int(h.get("cartuchos5", 0)), _guarda.cartuchos, 30); _guarda.balas = clampi(int(h.get("balasFal", 0)), _guarda.balas, 40)
	_empieza(); guardo.emit(estado())
func empieza_en(cual: int) -> void: _pasa_a(LUGARES7[cual / 10]); _guarda = historia.desde(cual); _guarda.parte = parte; _empieza()
## Sigue en otro lugar, con lo que tiene encima.
func a_otra_parte(cual: int) -> void:
	var T := tomero; var h := _hechos.duplicate(true); var l := [T.vida, T.cargada, T.cartuchos, T.balas, T.con_fal]; var de := clara_vida(); _pasa_a(LUGARES7[cual / 10]); _guarda = historia.desde(cual); _guarda.parte = parte; h.merge(_guarda.hechos); _guarda.hechos = h; _guarda.cartuchos = l[2]; _guarda.balas = l[3]; _empieza(); T.vida = maxi(3, l[0]); T.cargada = l[1]; T.con_fal = l[4]; historia.clara.vida = maxi(2, de); _por_guardar = true
func clara_vida() -> int: return historia.clara.vida
func lleva() -> Dictionary: return {"vida": tomero.vida, "cartuchos": tomero.cartuchos + tomero.cargada, "balas_fal": tomero.balas, "con_fal": tomero.con_fal, "escopeta": true, "fal": true, "perro": _hechos.has("perro"), "nombre_perro": str(_hechos.get("nombre", "")), "confianza": float(_hechos.get("confianza", 0.3)), "clara": true}
func estado() -> Dictionary: return {"capitulo": 7, "donde": {"calle": "GARIBALDI", "espana": "EL CENTRO", "hospital": "SAN FRANCISCO"}[_guarda.parte], "guarda": var_to_str(_guarda)}
