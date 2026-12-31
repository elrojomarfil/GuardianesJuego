extends "res://iso_cap7/scripts/juego_josefa.gd"
## El Cap. 7, la parte de Josefa, con su inventario. El capítulo es el mismo, sin tocar: esto solo le agrega la mochila.

var inv: InvEnlace
func _ready() -> void: super(); if not inv: InvEnlace.nuevo(self, "josefa", InvLlevaJosefa.new(self, 7))
func _entra() -> void: InvEnlace.nuevo(self, "josefa", InvLlevaJosefa.new(self, 7)); super()
func _empieza() -> void: super(); if inv: inv.r.empieza(_guarda)
func guarda(va: int) -> void: super(va); if inv: _guarda["inventario"] = inv.a_dic()
func _process(dt: float) -> void:
	if inv and not pausado and inv.avanza(dt): return
	super(dt)
func _accion() -> Array: return inv.r.accion(super()) if inv else super()
func lleva() -> Dictionary: return super().merged(inv.para_despues())
