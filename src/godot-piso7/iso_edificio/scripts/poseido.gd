class_name IsoEPoseido
extends IsoSPoseido
## Los poseídos del edificio. El cuerpo, los sentidos y el modo de andar son los de iso_sigilo/. Acá va lo de ellos: cómo agarra cada uno (el hombre del cuello, la mujer de la espalda, el gordo del abrazo, doña Nélida de la muñeca), los que están en un rincón hasta que Josefa se arrima, y que también van por Espe.
## Suma a los estados: rincon (en lo suyo, no oye), levanta (se para de donde dormía) y tiene (agarró a Espe). Don Rubén es otra clase (encargado.gd).

signal desperto
signal murio

func ficha_de(cual: String) -> Dictionary: return IsoEAjustes.POSEIDO[cual]
func de_donde() -> String: return "res://iso_edificio/modelos/"
func alcance() -> float: return ficha.ve + IsoEAjustes.P_VE_MAS
func escondite(_o: Vector2) -> float: return 1.0
func brilla(f: float) -> void: super.brilla(f * 0.4)

func nace(juego: Node, cual: String, p: Vector2, m: Vector2, rincon := false) -> void:
	pone(juego, cual, p, ""); mira = m.normalized(); for o in mallas: o.material_override = IsoECuerpo.mat
	for a in ["muerde", "cuelga", "tironea", "abraza", "tirado"]: if ap.has_animation(a): ap.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	if rincon: estado = "rincon"; anima(ficha.get("duerme", "quieto")); ap.seek(randf() * 2.0, true)
	encara(mira)
func foto() -> Dictionary: return {"tipo": tipo, "pos": pos, "mira": mira, "vida": vida, "estado": estado if estado in ["muerto", "rincon"] else "quieto", "como": "boca" if estado == "muerto" else ""}
func de_foto(f: Dictionary) -> void:
	vida = f.vida; estado = f.estado
	if estado == "muerto": var a: String = f.como if f.como else "boca"; anima(a, 1.0, 0.0, true); ap.seek(dura(a) - 0.01, true); position = Vector3(pos.x, 0, pos.y); encara(mira)
	elif estado == "quieto": anima("quieto")

func dormida() -> bool: return estado == "rincon"
func despierto() -> bool: return vivo() and not estado in ["rincon", "quieto", "atento", "atrapado"]
func arriba() -> bool: return false
func tirable() -> bool: return vivo() and not caido()
func pegable() -> bool: return vivo()
func parado() -> bool: return super.parado() or estado in ["rincon", "levanta", "tiene"]
func en_el_piso() -> bool: return parado()
func alto() -> float: return 2.15

func avanza(dt: float) -> void:
	if not estado in ["rincon", "levanta", "tiene", "agarra"]: super.avanza(dt); return
	t += dt; _signo -= dt; var J: IsoEJosefa = j.josefa; visible = true; _antes_pos = pos
	match estado:
		"rincon": if pos.distance_to(J.pos) < _siente() and j.mundo.corta(pos, J.pos, 1.4) >= 0.99 and j.titulo <= 0.0: _despierta()
		"levanta": if t > dura(ahora) - 0.05: _sigue(); _espera_ = 0.35
		"tiene": if j.espe.pos.distance_to(pos) > 0.02: mira = (j.espe.pos - pos).normalized(); pos = pos.lerp(j.espe.pos - mira * 0.5, minf(1.0, dt * 10.0))
		"agarra":
			var atras: bool = ficha.agarre == "espalda"; pos = pos.lerp(J.pos - J.mira * 0.36 if atras else J.pos + J.mira * (0.92 if ficha.agarre == "muneca" else 0.56), minf(1.0, dt * 12.0)); mira = J.mira if atras else -J.mira; if randf() < dt * 0.5: _voz(0.6)
	position = Vector3(pos.x, 0.18 if estado == "agarra" and ficha.agarre == "espalda" else 0.0, pos.y); encara(mira); ap.advance(dt)
## A qué distancia se da cuenta el que está en lo suyo. A los del 5 B, agachada, se les llega de atrás; a doña Nélida no.
func _siente() -> float:
	if not ficha.has("siente"): return IsoEAjustes.NELIDA_SIENTE
	return ficha.siente if not j.josefa.agachado else ficha.siente * IsoEAjustes.SIENTE_AGACHADA if tipo == "esposa" and mira.dot(j.josefa.pos - pos) > 0.0 else IsoEAjustes.SIENTE_ATRAS
## Lo despertó el otro.
func se_levanta() -> void: if estado == "rincon": _despierta()
func _despierta() -> void:
	if estado != "rincon": super._despierta(); desperto.emit(); return
	_lo_vio(); blanco = j.presa(self); _busca = blanco.pos; _olvida = IsoSAjustes.OLVIDA; alerta = 1.0; t = 0.0; _voz(0.95)
	if ficha.has("duerme"): estado = "levanta"; anima("levanta", 1.0, 0.1, true)
	else: estado = "busca"; _espera_ = 0.7
	desperto.emit()

# ---------- cómo agarra ----------
func agarra() -> void: estado = "agarra"; t = 0.0; anima({"cuello": "muerde", "espalda": "cuelga", "muneca": "tironea", "abrazo": "abraza"}[ficha.agarre], 1.0, 0.12, true); j.josefa.la_agarra(self, ficha.agarre); _voz(0.9)
func agarra_a_espe() -> void: estado = "tiene"; t = 0.0; anima("muerde", 1.0, 0.12, true); j.espe.agarrada(self)
## Sin nada: Josefa cayó y la suelta.
func suelta(d := Vector2.ZERO) -> void:
	if d != Vector2.ZERO: super.suelta(d)
	elif estado == "agarra": _sigue(); _espera_ = 1.6
func empujado(d: Vector2, zafo := false) -> void:
	if not en_el_piso() or estado == "atrapado": return
	if estado == "rincon": _despierta(); if ficha.has("duerme"): return
	alerta = 1.0; _voz(0.5); mira = -d
	if zafo and not tipo in ["poseido", "gordo"]: _se_cae(d * 2.4, 0.3)
	else: super.suelta(d * (0.9 if zafo else 0.75))
func pega(danio: float, desde: Vector2, fuerte := false, bala := false) -> void:
	if not vivo() or estado == "atrapado": return
	if estado == "agarra": j.josefa.zafa = 9.0; j.josefa.forcejea()
	var dormia := estado == "rincon"; var sigue_de_largo: bool = not fuerte and vida > danio and (estado == "levanta" or tipo == "gordo" and randf() < 0.6 or bala and estado == "busca" and randf() < 0.45)
	if dormia and vida > danio or sigue_de_largo: # le entra y sigue viniendo, o lo despierta
		vida -= danio; alerta = 1.0; brilla(1.0); j.despues(0.06, brilla.bind(0.0)); j.chispas.salta(position + Vector3(0, 1.2, 0), 12 if bala else 7, Color("7a1616", 0.02), 2.6, Vector3(desde.x, 0.5, desde.y), 7.0, 1.6); j.son.toca("impacto" if bala else "golpe", 0.8, pos); if dormia: _despierta()
		return
	super.pega(danio, desde, fuerte, bala)
