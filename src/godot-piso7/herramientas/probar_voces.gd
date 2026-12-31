extends SceneTree
## Que ningún poseído suene a caballo, que cada tipo tenga varias voces y varias muertes, y que no se repita la misma seguida.
##   godot --headless --path . -s herramientas/probar_voces.gd
const MOTORES := {"iso": "Tunuyán", "iso_valle": "1 y 2", "iso_edificio": "3 y 4", "iso_cap5": "5, 7, 8, 9 y 11", "iso_cap6": "6 y 7", "iso_nave": "9"}
const DEL_CABALLO := ["bufido", "casco-", "relincho", "caballo-asustado"]
const CON_CABALLO := ["iso/scripts/historia.gd", "iso/scripts/caballo.gd", "iso/scripts/tomero.gd", "scripts/tunuyan.gd", "scripts/pueblo.gd", "scripts/casa.gd"] ## donde sí hay uno
var fallas := 0

func _initialize() -> void: _corre.call_deferred()
func ve(que: String, bien: bool) -> void:
	if not bien: fallas += 1; print("MAL  ", que)
func _corre() -> void:
	for m: String in MOTORES:
		var s: Node = load("res://%s/scripts/sonidos.gd" % m).new(); root.add_child(s); s.set_process(false)
		for tipo: String in ["poseido", "mujer", "gordo", "viejita", "marido", "esposa", "encargado", "medio", "parado", "fraile"]:
			for muere in [false, true]:
				var q := Node.new(); var antes := ""; var van := {}
				for i in 30:
					for v in s._voces: v.stop()
					s._reloj += 5.0; s._sono = null
					if muere: s.muere(q, tipo, Vector2.ZERO)
					else: s.voz(q, tipo, 0.7, Vector2.ZERO)
					var ruta: String = s._sono.stream.resource_path.get_file() if s._sono else ""; van[ruta] = true
					ve("%s: %s %s no suena" % [m, tipo, "al morir" if muere else "al gruñir"], ruta != "")
					ve("%s: %s suena a caballo" % [m, tipo], not DEL_CABALLO.any(func(c): return ruta.begins_with(c)))
					if van.size() > 1: ve("%s: %s repite %s" % [m, tipo, ruta], ruta != antes)
					antes = ruta
				ve("%s: %s tiene una sola %s" % [m, tipo, "muerte" if muere else "voz"], van.size() >= 4 or m == "iso_cap6" and tipo == "marido" and not muere); q.free()
		var a := Node.new(); var b := Node.new(); s._reloj += 5.0; s._sono = null; s.voz(a, "gordo", 0.5, Vector2.ZERO); var suya: AudioStreamPlayer = s._sono; s._sono = null
		s.voz(b, "gordo", 0.5, Vector2.ZERO); ve(m + ": gruñen dos encimados", s._sono == null)
		s.voz(a, "dron", 1.0, Vector2.ZERO); ve(m + ": gruñe un dron", s._sono == null)
		var era := suya.stream; s.muere(a, "gordo", Vector2.ZERO); ve(m + ": sigue gruñendo después de muerto", not suya.playing or suya.stream != era); a.free(); b.free(); s.queue_free()
	for r in _guiones("res://"):
		if r in CON_CABALLO or r.contains("herramientas/"): continue
		var texto := "\n".join(Array(FileAccess.get_file_as_string("res://" + r).split("\n")).filter(func(l): return not l.begins_with("##")))
		for c: String in DEL_CABALLO: ve("%s usa «%s»" % [r, c], not texto.contains('("' + c) and not texto.contains(': "' + c))
	print("voces: ", "todo bien" if fallas == 0 else "%d FALLAS" % fallas); quit(1 if fallas else 0)
func _guiones(de: String) -> Array:
	var l := []
	for d in DirAccess.get_directories_at(de):
		if not d.begins_with(".") and d != "salida": l += _guiones(de.path_join(d))
	for f in DirAccess.get_files_at(de): if f.ends_with(".gd"): l.append(de.path_join(f).trim_prefix("res://"))
	return l
