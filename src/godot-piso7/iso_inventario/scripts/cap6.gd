extends "res://iso_cap6/scripts/juego.gd"
## El Cap. 6 con el inventario de Josefa. El capítulo es el mismo, sin tocar: esto solo le agrega la mochila.

var inv: InvEnlace
func _ready() -> void: super(); if not inv: InvEnlace.nuevo(self, "josefa", InvLlevaJosefa.new(self, 6))
func _entra() -> void: InvEnlace.nuevo(self, "josefa", InvLlevaJosefa.new(self, 6)); super()
func _empieza() -> void: super(); if inv: inv.r.empieza(_guarda)
func guarda(va: int) -> void: super(va); if inv: _guarda["inventario"] = inv.a_dic()
func _process(dt: float) -> void:
	if inv and not pausado and inv.avanza(dt): return
	super(dt)
func _accion() -> Array: return inv.r.accion(super()) if inv else super()
func lleva() -> Dictionary: return super().merged(inv.para_despues())
