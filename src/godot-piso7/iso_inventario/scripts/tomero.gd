extends "res://iso_valle/scripts/juego.gd"
## Los Caps. 1 y 2 con el inventario del Tomero. El capítulo es el mismo, sin tocar: esto solo le agrega la mochila.

var inv: InvEnlace

func _ready() -> void: super(); inv = InvEnlace.new(); add_child(inv); inv.arma(self, "tomero"); inv.pantalla.dedos = controles.dedos; var s: Dictionary = trae.get("sigue", {}); inv.de_dic(str_to_var(s.inventario) if s.has("inventario") else {})
func empieza_en(cual: int) -> void: super(cual); if inv: inv.limpia()
func _empieza() -> void: super(); if inv: inv.calla() # al perder, acá no se vuelve atrás lo que tenía: la mochila tampoco
func estado() -> Dictionary:
	var e := super(); if inv: e["inventario"] = var_to_str(inv.a_dic())
	return e
func _process(dt: float) -> void:
	if inv and not pausado and inv.avanza(dt): return
	super(dt)
## Propuesta: el caballito de los vecinos, que ya se podía mirar, después de mirarlo se puede llevar.
func _accion() -> Array:
	var a := super(); if not inv: return a
	if a and historia.va == 1 and _es_el_caballito(a):
		if historia.tomado.has("juguete"): a = []
		elif _hechos.has("juguete"): a[2] = "LLEVAR"; a[3] = func() -> void: historia.tomado.juguete = true; historia._visto("juguete", false); son.toca("agarra", 0.9)
	if tranquila(): var t := inv.a_mano(); if t and (a.is_empty() or t.p.distance_to(tomero.pos) < Vector2(a[0].x, a[0].z).distance_to(tomero.pos)): return [Vector3(t.p.x, tomero.position.y + 0.5, t.p.y), InvEnlace.ALCANCE, "AGARRAR", inv.levanta.bind(t)]
	return a
func _es_el_caballito(a: Array) -> bool: var l: Vector3 = historia.lugar("juguete"); return a[2] == "MIRAR" and Vector2(a[0].x - l.x, a[0].z - l.z).length() < 0.05

# ---------- lo que le contesta al inventario ----------
func persona() -> IsoVTomero: return tomero
func filas() -> int: return 5 if tiene.mochila else 3
func columnas() -> int: return 10 if tiene.mochila else 8
func capitulo() -> int: return maxi(1, mini(2, historia.va))
func lleva() -> Dictionary: return super().merged(inv.para_despues() if inv else {})
func puestos() -> Array: return ["mochila", "campera"].filter(func(k): return tiene[k])
func donde_esta() -> String: return "valle"
func titulo_mochila() -> String: return "LA MOCHILA DEL TOMERO" if tiene.mochila else "LO QUE LLEVO ENCIMA"
func con_boton() -> bool: return not historia.quieta() and not historia.vuelo.activo
func hay_piso() -> bool: return not historia.vuelo.activo
func cuanto() -> Dictionary: var t: Dictionary = historia.tomado; return {"escopeta": int(tiene.escopeta), "mapa": int(t.has("mapa")), "carta": int(t.has("carta")), "caballito": int(t.has("juguete")), "botiquin": botiquines, "cartuchos": tomero.cartuchos}
func carga_de(id: String, n: int) -> void:
	match id:
		"botiquin": botiquines += n
		"cartuchos": tomero.cartuchos += n
func tranquila() -> bool: return titulo <= 0.0 and _muerto <= 0.0 and acaba <= 0.0 and not pausado and not _fundiendo and not historia.quieta() and not historia.vuelo.activo and tomero.visible and not tomero.lleva and tomero.estado in ["libre", "hace"]
func peligra() -> bool: return tomero.estado in ["agarrado", "colgado"] or historia.al_ente() != Vector2.INF or poseidos.any(func(z): return z.vivo() and z.pos.distance_to(tomero.pos) < 11.0)
func puede(id: String) -> String:
	match id:
		"botiquin": return "CURARSE" if tomero.vida < IsoVAjustes.VIDAS else ""
		"cartuchos": return "CARGAR" if tiene.escopeta and tomero.cargada < 2 else ""
	return ""
func usa(id: String) -> void:
	match id:
		"botiquin": cura()
		"cartuchos": if tomero.armado(): tomero._pone("recarga", "recarga", tomero.dura("recarga") / IsoVAjustes.RECARGA); son.toca("amartilla", 0.6)
func detalle(id: String) -> String: return "%d DE 2 CARGADOS" % tomero.cargada if id == "escopeta" else ""
func en_el_suelo(id: String, p: Vector2) -> Node3D: var f := InvEnlace.chico(id); vp.add_child(f); f.position = Vector3(p.x, mundo.piso(p.x, p.y) + 0.02, p.y); return f
