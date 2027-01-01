class_name IsoMJosefa
extends IsoSTomero
## Josefa en la nave: se mueve y se defiende como Tomero, con sus animaciones y el arma de plasma, que no lleva balas pero se calienta.

const SUYAS := {"quieto": "quieto0", "camina": "camina0", "corre": "corre0", "golpeado": "golpeada", "agarrado": "agarrada", "culatazo": "golpe", "recarga": "toma0"}
var calor := 0.0
var trabada := 0.0 ## se pasó de calor: hay que esperar
func viste(cual: String) -> void:
	carga("../../iso_nodriza/modelos/" + cual, ["quieto0", "camina0", "corre0", "apunta", "apunta_adelante", "apunta_atras", "apunta_costado", "agarrada", "agachado", "agachado_camina", "flota", "pelea"]); fal = MeshInstance3D.new(); add_child(fal); var l := mallas.filter(func(m): return String(m.name).begins_with("plasma")); arma = l[0] if l else MeshInstance3D.new(); if not l: add_child(arma)
	for m in mallas: m.set_instance_shader_parameter("luz_ojos", Color(0.49, 0.96, 1.0)) # las líneas de luz del traje
func anima(a: String, vel := 1.0, funde := 0.12, desde := false) -> void: super.anima(SUYAS.get(a, a), vel, funde, desde)
func dura(a: String) -> float: return super.dura(SUYAS.get(a, a))
func _trota() -> float: return IsoMAjustes.TROTA
func _pasos() -> Dictionary: return SUYAS
func cambia(_avisa := true) -> void: pass
func mueve(quiere: Vector2, corre: bool, al: Vector2, dt: float) -> void:
	super.mueve(quiere, corre, al, dt); trabada -= dt; if trabada <= 0.0: calor = maxf(0.0, calor - IsoMAjustes.PLASMA.enfria * dt * (1.0 if _espera <= 0.0 else 0.25))
func dispara() -> void:
	if estado != "libre" or _espera > 0.0: return
	if trabada > 0.0: _espera = 0.3; j.son.toca("vacia", 0.5); return
	var P := IsoMAjustes.PLASMA; _espera = P.cada; t = 0.0; calor += P.calor; anima("tira", 1.3, 0.03, true); j.son.toca("plasma", 0.6); j.ruido(pos, 16.0, 0.8); j.sacude(1.2)
	if calor >= 1.0: calor = 1.0; trabada = P.trabada; j.son.toca("plasma-calor", 0.8); j.chispas.salta(position + Vector3(mira.x * 0.5, 1.3, mira.y * 0.5), 14, Color("d8f4ff"), 1.4, Vector3.UP, 0.8, 1.8, -0.5)
	var va := mira.rotated(deg_to_rad(randf_range(-abre, abre) * 0.35)); var boca := Vector3(pos.x, 1.24, pos.y) + Vector3(mira.x, 0, mira.y) * 0.85; j.destello(boca, Color(0.5, 1.6, 2.1), 4.5, 0.12); j.balas.tira(boca, va * P.vel, true, P.danio); abre = minf(_mal(), abre + 2.0)
