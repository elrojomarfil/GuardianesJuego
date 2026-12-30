class_name Iso6HistoriaSalida
extends Iso6Historia
## Josefa y Espe salen del edificio Gómez por la puerta de servicio, de noche y lloviendo. Los vecinos que escaparon con ellas le dan lo que tienen; la rubia, balas.
## va: 0 sale, 1 le dieron las cosas.

const VECINOS := Vector2(84.6, 5.6)
const RUBIA := Vector2(92.2, 7.4)
var vecino: Iso6Companero
var vecina: Iso6Companero
var rubia: Iso6Companero

func arma(juego: Node) -> void: super(juego); _espe(); vecino = _uno("padre"); vecina = _uno("madre"); rubia = _uno("rubia")
func llueve() -> float: return 1.0
func desde(_cual: int) -> Dictionary: var p: Vector2 = j.mundo.lugar2("servicio"); return {"pos": j.mundo.saca(p + Vector2(0.3, 1.0), 0.35), "mira": Vector2(0.5, 0.87), "va": 0, "hechos": {}, "muertos": {}, "lleva": {"pistola": true, "con_revolver": false, "cargada": Iso6Ajustes.BALAS, "balas": Iso6Ajustes.SUELTAS, "tambor": Iso6Ajustes.TAMBOR, "balas38": Iso6Ajustes.SUELTAS38, "botiquin": 0}}
func acomoda(donde: int) -> void:
	super(donde); j.lluvia.cuanta = 1.0; vecino.planta(j.mundo.saca(VECINOS, 0.3), Vector2(-1, 0.1)); vecina.planta(j.mundo.saca(VECINOS + Vector2(1.0, 0.7), 0.3), Vector2(-1, -0.2)); rubia.planta(j.mundo.saca(RUBIA, 0.3), Vector2(-1, -0.3)); _con_espe(); rubia.visible = j.con_rubia
func sale() -> void: super(); j.son.para("lluvia")

func lugares() -> Array:
	var l := [[j.mundo.lugar("servicio"), 1.5, "ENTRAR", func(): j.son.toca("puerta-cerrada", 0.7)]]
	if va >= 1: l.append([vecino.position + Vector3(0, 1.0, 0), 1.7, "HABLAR", func(): _habla(vecina, "c6VecinosOtra")])
	return l

func avanza(dt: float) -> void:
	super(dt); if j._muerto > 0.0 or j.acaba > 0.0: return
	j.son.musica("res://musica/miedo.mp3", 0.3); j.son.sigue("lluvia", 0.45); if quieta(): return
	var T: Iso6Josefa = j.josefa; vecino.mira = vecino.mira.slerp((T.pos - vecino.pos).normalized(), dt * 2.0); vecina.mira = vecina.mira.slerp((T.pos - vecina.pos).normalized(), dt * 2.0); rubia.mira = rubia.mira.slerp((T.pos - rubia.pos).normalized(), dt * 2.0)
	if not _hecho("c6Sale"):
		if _t > 0.9: j.dice("c6Sale"); j.al_callar(func(): j.hud.ayuda("Palanca izquierda: caminar. Sostené TIRAR: la palanca lleva la mira, y al soltar dispara. Tocá el arma, arriba a la izquierda, para recargar o cambiarla. La lupa acerca la cámara." if j.controles.dedos else "WASD: caminar. SHIFT: correr. Clic derecho: apuntar. Clic: tirar, o golpear si no apunta. ESPACIO: empujar. R: recargar. TAB: cambiar de arma. C: curarse. V o la rueda: acercar la cámara.", 11.0))
		return
	if va == 0 and T.pos.distance_to(vecino.pos) < 2.2 and not j.hud.hablando():
		_habla(vecino, "c6Vecinos", func(): va = 1; vecino.hace = "quieto"; j.josefa.botiquin += 1; j.son.toca("agarra", 0.7); j.hud.cartel("BOTIQUÍN Y PILAS · A LA BANDOLERA"); j.guarda(1); j.despues(4.2, func(): if j.parte == "garibaldi" and not _quieta: j.hud.cartel("SEGUÍ POR SAN MARTÍN")), true); vecino.hace = "da"
	if va == 1 and rubia.visible and not _hecho("c6Rubia") and T.pos.distance_to(rubia.pos) < 2.2: _habla(rubia, "c6Rubia", func(): rubia.hace = "quieto"; _da("balas", Iso6Ajustes.RUBIA, "%d BALAS" % Iso6Ajustes.RUBIA); j.guarda(1), true); rubia.hace = "da"
	if T.pos.y > 26.0 or T.pos.x > 122.0: # por San Martín, hasta Espejo, y por Espejo a España: ese tramo no se camina
		if va == 0: va = 1; j.josefa.botiquin += 1
		_quieta = true; j.funde(func(): j.a_otra_parte(10))
