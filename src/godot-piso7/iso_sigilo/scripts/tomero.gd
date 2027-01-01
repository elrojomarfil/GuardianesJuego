class_name IsoSTomero
extends Iso5Tomero
## Lo que se le suma a Tomero para no pelear: agarrar por atrás al que no lo vio, y tirar una botella para que miren para otro lado.

var botellas := 0 ## solo las que encuentra: no es algo que siempre lleve (pedido de Cris)

## Al que puede agarrar: cerca, de espaldas y sin saber que está.
func de_espaldas() -> IsoSPoseido: return a_mano(j.poseidos, pos, mira) if estado == "libre" else null
## Lo mismo para el Tomero de los Caps. 1 y 2, que es otra clase (iso_valle/scripts/tomero.gd).
static func a_mano(poseidos: Array, pos: Vector2, mira: Vector2) -> IsoSPoseido:
	var m: IsoSPoseido = null; var r := IsoSAjustes.POR_ATRAS
	for z: Iso5Poseido in poseidos:
		if not z is IsoSPoseido: continue
		var d := pos - z.pos; var l := d.length(); if l > r or not z.vivo() or not z.estado in ["quieto", "atento", "duda", "acosa"]: continue
		if absf(angle_difference(z.mira.angle(), d.angle())) > 1.5 and absf(angle_difference(mira.angle(), (-d).angle())) < 2.3: r = l; m = z
	return m
func ahorca() -> void:
	var z := de_espaldas(); if z == null: return
	mira = z.mira; pos = j.mundo.saca(z.pos - z.mira * 0.36, 0.25); hacer("ahorca", IsoSAjustes.AHORCA); z.lo_agarran(); j.ruido(pos, IsoSAjustes.RUIDO_AHORCA, 0.5)
## a: dónde tiene que caer.
func lanza(a: Vector2) -> void:
	if estado != "libre" or botellas <= 0: return
	botellas -= 1; j._hechos.botella = botellas; mira = (a - pos).normalized(); hacer("lanza", 0.7); j.son.toca("aire", 0.35)
	j.despues(0.3, func() -> void: if ahora == "lanza": j.vuela_botella(position + Vector3(mira.x * 0.35 + mira.y * 0.25, 1.6, mira.y * 0.35 - mira.x * 0.25), a))
func mueve(quiere: Vector2, corre: bool, al: Vector2, dt: float) -> void:
	var tiene := estado == "hace" and ahora == "ahorca"; var p := pos; super.mueve(quiere, corre, al, dt)
	if tiene: pos = p; position.x = p.x; position.z = p.y; arma.visible = false; fal.visible = false
