extends "res://iso_cap6/scripts/juego.gd"
## Cap. 7, la parte de Josefa: de la salida de la iglesia a la luz. Es el juego del Cap. 6 con otra historia en la misma calle; no toca nada de iso_cap6. La abre iso_cap7/juego.gd, siempre con `adentro`.

var vidrio: Iso7Vidrio
func _arma_calle(cual: String) -> void:
	historias[cual] = null; super(cual); dialogos.merge(JSON.parse_string(FileAccess.get_file_as_string("res://iso_cap7/datos/dialogos.json")), true); mundo = calles[cual].mundo
	vidrio = Iso7Vidrio.new(); vidrio.j = self; add_child(vidrio); historias[cual] = Iso7HistoriaJosefa.new(); add_child(historias[cual]); historias[cual].arma(self)
func _entra() -> void:
	son.con_musica(trae.get("musica", true)); con_rubia = trae.get("rubia", true); var s: Dictionary = trae.get("sigue", {}); var k := int(s.get("desde", 0)); var g: Variant = str_to_var(s.guarda) if s.has("guarda") else null; _pasa_a("espana")
	if g is Dictionary and g.has_all(["pos", "va", "hechos", "muertos", "lleva"]): _guarda = g; _empieza(); guardo.emit(estado()); return
	_guarda = historia.desde(k); _guarda.parte = parte; _guarda.lleva.balas38 = clampi(int(trae.get("historia", {}).get("balas386", 0)) - _guarda.lleva.tambor, _guarda.lleva.balas38, 30); _empieza() # las del revólver que le quedaron del 6
	if k == 0: hud.capitulo("CAPÍTULO 7", ["EL ENCUENTRO"])
	guardo.emit(estado())
func empieza_en(cual: int) -> void: _guarda = historia.desde(cual); _guarda.parte = parte; _empieza()
func estado() -> Dictionary: return {"capitulo": 7, "donde": "EL CENTRO", "guarda": var_to_str(_guarda), "rubia": con_rubia}
## Con el mouse encima de un dron que está volando, la mira va a él: si no, el punto caería en el piso de atrás.
func _apunta() -> Vector2:
	if not controles.dedos and not controles.palanca and not apuntando:
		var m: Iso7Dron = null; var r := 26.0 * escala
		for z in poseidos: if z is Iso7Dron and z.vivo(): var d: float = en_pantalla(z.position).distance_to(controles.raton); if d < r: r = d; m = z
		if m: mira_lejos = minf(m.pos.distance_to(josefa.pos), josefa.alcance()); return (m.pos - josefa.pos).normalized()
	return super()
