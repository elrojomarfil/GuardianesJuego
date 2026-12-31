extends "res://iso_sigilo/scripts/sigilo.gd"
## La muestra de sigilo: la cuadra del almacén de suelas, para entrar y salir sin que lo vean, mirar a los zombies de cerca o pelear.

const EMPIEZA := [["ENTRAR SIN QUE TE VEAN", 0], ["MIRARLOS DE CERCA", 1], ["PELEAR", 2]]

func _crea(que: String) -> Node: return {"historia": IsoSHistoria, "hud": IsoSHudMuestra}[que].new() if que in ["historia", "hud"] else super._crea(que)
func hay_sigilo() -> bool: return historia.modo == 0
func puede_ahorcar() -> bool: return tomero.de_espaldas() != null
func menu() -> Array: return EMPIEZA
func opciones() -> Array: var s := Vector2(get_tree().root.size); var e: float = hud.e; return range(EMPIEZA.size()).map(func(i): return Rect2(s.x / 2 - 80 * e, s.y * 0.5 + i * 21 * e, 160 * e, 18 * e))
func _ready() -> void: super._ready(); empieza_en(1) # detrás del menú, los que andan dando vueltas
