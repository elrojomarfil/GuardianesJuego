class_name InvLleva
extends RefCounted
## Lo que un capítulo le contesta al inventario: qué tiene cada uno, cuándo se puede abrir y qué se hace con cada cosa. Este es el de Tomero, del 5 en adelante; lleva_josefa.gd es el de ella.
## Lee los personajes y la historia del capítulo, sin cambiarlos.

const VIANDA := 3 ## corazones
const BOTIQUIN := 3
var j: Node
var _cap := 5
func _init(juego: Node, cap := 5) -> void: j = juego; _cap = cap
func capitulo() -> int: return _cap
func persona() -> Node3D: return j.tomero
func filas() -> int: return 5
func columnas() -> int: return 10
func lugar_boton() -> Vector2: return Vector2(67, 19)
func titulo_mochila() -> String: return "LA MOCHILA DEL TOMERO"
func puestos() -> Array: return ["mochila"] + (["parca"] if _cap in [9, 11] else ["campera"] if _antes().get("campera", false) else [])
func _antes() -> Dictionary: return j.trae.get("historia", {})
## Lo que tiene si no jugó los capítulos de antes con el inventario.
func de_arranque() -> Dictionary: return {"mapa": 1} if _antes().get("mapaVecinos", false) else {}
func donde_esta() -> String: return j.parte if "parte" in j and j.parte is String else "acá"

func _lo(que: String) -> bool: return j.historia != null and j.historia.has_method(que) and j.historia.call(que)
func _num(que: String) -> float: return float(j.get(que)) if que in j and j.get(que) != null else 0.0
func _menu() -> bool: # hay algo para elegir o para leer en pantalla
	var h: Control = j.hud; for q in ["elige", "menu"]: if q in h and h.get(q) is Array and not h.get(q).is_empty(): return true
	return h.has_method("titula") and h.titula() or "foto_que" in h and h.foto_que.is_valid() or "nombra" in h and h.nombra.is_valid()
func con_boton() -> bool: return j.historia != null and not _lo("quieta") and not _lo("maneja") and not _menu() and persona().visible
func hay_piso() -> bool: return con_boton()
func tranquila() -> bool:
	var P := persona(); if j.titulo > 0.0 or j._muerto > 0.0 or _num("acaba") > 0.0 or _num("final_t") > 0.0 or _num("_fundiendo") > 0.0 or j.pausado or not con_boton(): return false
	return j.historia.get("mira_a") == null and j.historia.get("guia") == null and P.estado in ["libre", "hace"] and not ("carga_" in P and P.carga_)
func peligra() -> bool:
	if persona().estado == "agarrado": return true
	var e: Variant = j.historia.get("jefe"); if is_instance_valid(e) and e.activo: return true
	return j.poseidos.any(func(z): return z.vivo() and not (z.has_method("manso") and z.manso()) and z.pos.distance_to(persona().pos) < 11.0)

func con_fal() -> bool: return not _lo("sin_fal")
func cuanto() -> Dictionary:
	var T: Node3D = persona(); var d := {"escopeta": 1, "fal": int(con_fal()), "cartuchos": T.cartuchos, "balas_fal": T.balas if con_fal() else 0}; d.merge(_del_capitulo()); return d
## Lo de cada capítulo.
func _del_capitulo() -> Dictionary: return {}
func carga_de(id: String, n: int) -> void:
	match id:
		"cartuchos": persona().cartuchos += n
func puede(id: String) -> String:
	var T: Node3D = persona()
	match id:
		"cartuchos": return "CARGAR" if T.cargada < 2 and T.cartuchos > 0 else ""
		"escopeta": return "EMPUÑAR" if T.con_fal else ""
		"fal": return "EMPUÑAR" if not T.con_fal else ""
		"botiquin", "vianda": return ("COMER" if id == "vianda" else "CURARSE") if T.vida < _vidas() else ""
	return ""
func _vidas() -> int: return Iso5Ajustes.VIDAS
func _recarga() -> float: return Iso5Ajustes.RECARGA
func usa(id: String) -> void:
	var T: Node3D = persona()
	match id:
		"cartuchos":
			if T.con_fal: T.cambia(false)
			T._pone("recarga", "recarga", T.dura("recarga") / _recarga()); j.son.toca("amartilla", 0.6)
		"escopeta", "fal": T.cambia()
		"botiquin", "vianda": cura(id)
## El botiquín que traía de antes, o lo que le dio Norma: son cosas suyas, que el capítulo no cuenta.
func cura(id: String) -> void:
	var p: Dictionary = j.inv.propias; if p.get(id, 0) <= 0: return
	p[id] -= 1; persona().vida = mini(_vidas(), persona().vida + (VIANDA if id == "vianda" else BOTIQUIN)); j.son.toca("papel", 0.7)
func detalle(id: String) -> String:
	match id:
		"escopeta": return "%d DE 2 CARGADOS" % persona().cargada
		"fal": return "%d BALAS" % persona().balas
	return ""
func _material() -> Material: return Iso5Cuerpo._mat
func en_el_suelo(id: String, p: Vector2) -> Node3D: var f := InvEnlace.chico(id); j.vp.add_child(f); f.position = Vector3(p.x, j.mundo.piso(p.x, p.y) + 0.02, p.y); InvEnlace.pinta(f, _material()); return f

# ---------- lo que usa cada capítulo, igual en todos ----------
## Lo que dejó en el piso, si está más cerca que lo que ya podía hacer.
func accion(a: Array) -> Array:
	if not j.inv or not tranquila(): return a
	var t: Dictionary = j.inv.a_mano(); var P := persona(); if not t or a and t.p.distance_to(P.pos) >= Vector2(a[0].x, a[0].z).distance_to(P.pos): return a
	return [Vector3(t.p.x, P.position.y + 0.5, t.p.y), InvEnlace.ALCANCE, "AGARRAR", j.inv.levanta.bind(t)]
## Empieza, o vuelve al último lugar guardado: con la mochila como estaba ahí. g: lo que guarda el capítulo.
func empieza(g: Dictionary) -> void:
	if g.has("inventario"): j.inv.de_dic(g.inventario)
	else: j.inv.calla(); g["inventario"] = j.inv.a_dic()
