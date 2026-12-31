class_name IsoMTubo
extends Node3D
## Un tubo con alguien adentro: el pie, la tapa, los cables a la boca, el vidrio y el líquido. Se puede vaciar y romper.

var j: Node
var quien := ""
var pos := Vector2.ZERO
var lleno := 1.0
var raja := 0.0
var viva := 1.0
var roto := false
var vacia := false ## se está vaciando
var cuerpo: Iso5Cuerpo
var cables: MeshInstance3D
var _vidrio: MeshInstance3D
var _pie: MeshInstance3D
var _f := randf() * TAU
const DEL6 := ["viejo", "oficinista", "joven", "senora", "obrero", "muchacho"]
func arma(juego: Node, p: Vector2, q: String, m: ShaderMaterial) -> void:
	j = juego; pos = p; quien = q; position = Vector3(p.x, 0, p.y); var W: IsoMMundo = j.mundo; _pie = W.copia("t_base", Vector3.ZERO, null, self); W.copia("t_tapa", Vector3.ZERO, null, self).set_instance_shader_parameter("golpe", 0.22); cables = W.copia("t_cables", Vector3(0, 0.12, 0), null, self); _vidrio = W.copia("v_vidrio", Vector3.ZERO, m, self); cables.rotation.y = -PI / 4; _vidrio.sorting_offset = 0.5
	if q == "josefa": return
	cuerpo = Iso5Cuerpo.new(); add_child(cuerpo); cuerpo.carga("../../iso_cap6/modelos/" + q if q in DEL6 else q, []); cuerpo.position.y = 0.42; cuerpo.rotation.y = -PI / 4 + randf_range(-0.5, 0.5); var a := "quieto" if cuerpo.ap.has_animation("quieto") else String(cuerpo.ap.get_animation_list()[0]); cuerpo.anima(a); cuerpo.ap.seek(randf(), true); cuerpo.ap.advance(0.0)
	for k in cuerpo.mallas: k.set_instance_shader_parameter("tubo", 1.0)
func nuevo() -> void: lleno = 1.0; raja = 0.0; viva = 1.0; roto = false; vacia = false; _vidrio.mesh = j.mundo.piezas["v_vidrio"].mesh; if cuerpo: cuerpo.visible = true
func rompe() -> void:
	if roto: return
	roto = true; raja = 0.0; lleno = 0.0; viva = 0.25; _vidrio.mesh = j.mundo.piezas["v_roto"].mesh; j.son.toca("vidrio", 0.9, pos); j.son.toca("salpica", 0.8, pos); j.chispas.salta(position + Vector3(0, 1.3, 0), 44, Color("bfeaf6"), 4.2, Vector3(0.6, 0.6, 0.6), 1.0, 1.7); j.sacude(4.0); j.destello(position + Vector3(0.8, 1.2, 0.8), Color(0.6, 1.4, 1.8), 6.0, 0.5)
func avanza(dt: float) -> void:
	if vacia: lleno = move_toward(lleno, 0.0, dt * 0.35); viva = move_toward(viva, 0.15, dt * 0.4)
	_vidrio.set_instance_shader_parameter("lleno", lleno); _vidrio.set_instance_shader_parameter("raja", raja); _vidrio.set_instance_shader_parameter("viva", viva); _pie.set_instance_shader_parameter("vive", viva * 0.5)
	if cuerpo and cuerpo.visible: cuerpo.position.y = 0.30 + 0.12 * lleno + sin(j.mundo.reloj * 0.7 + _f) * 0.035 * lleno
