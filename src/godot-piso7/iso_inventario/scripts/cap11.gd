extends "res://iso_nodriza/scripts/juego.gd"
## El Cap. 11 con inventario: el del Tomero, que viene de antes, y el de Josefa, que despertó sin nada. El capítulo es el mismo, sin tocar.

var inv: InvEnlace
var _de_tomero: InvLleva
var _de_josefa: InvLlevaNave
func _arma_inv() -> void: _de_tomero = InvLleva.new(self, 11); _de_josefa = InvLlevaNave.new(self, 11); InvEnlace.nuevo(self, "tomero", _de_tomero)
func _ready() -> void: super(); if not inv: _arma_inv()
func _entra() -> void:
	_arma_inv(); var s: Dictionary = trae.get("sigue", {}); if s.has("mochilas"): inv.todas_de(str_to_var(s.mochilas), {"tomero": _de_tomero, "josefa": _de_josefa})
	super()
func encarna(quien: Iso5Tomero, p: Vector2, m := Vector2.RIGHT) -> void: super(quien, p, m); if inv: inv.cambia_de("tomero" if quien == tom else "josefa", _de_tomero if quien == tom else _de_josefa); inv.calla()
## estado() se mira en cada cuadro para ver si cambió algo: las mochilas se suman recién cuando se guarda.
func _va_guardando() -> void:
	if _muerto > 0.0 or _fundiendo > 0.0 or _termina: return
	var e := estado(); var a := "%s %s" % [e.desde, e.guarda]; if a != _anotado: _anotado = a; guardo.emit(e.merged({"mochilas": var_to_str(inv.todas())}))
func lleva() -> Dictionary: return super().merged(inv.para_despues())
func _process(dt: float) -> void:
	if inv and not pausado and inv.avanza(dt): return
	super(dt)
func _accion() -> Array: return inv.r.accion(super()) if inv else super()
