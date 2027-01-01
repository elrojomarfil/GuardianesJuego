class_name IsoPoseido
extends IsoSPoseido
## Un poseído de Tunuyán: el cuerpo, los sentidos y el modo de andar son los de iso_sigilo/. Acá va lo de este lugar: el caballo, que al paso no les llama la atención, y la noche de la casa.
## Suma a los estados: va (derecho a un lugar, sin mirar a nadie), golpea (una entrada de la casa) y entra (por esa entrada).

var entrada := -1 ## de noche: por cuál de las tres quiere entrar
var _desde := Vector2.ZERO

func pone(juego: Node, cual: String, p: Vector2, g: String) -> void:
	super(juego, cual, p, g); for m in mallas: m.material_override = IsoCuerpo._mat # la luz de este campo
func ficha_de(cual: String) -> Dictionary: return IsoAjustes.ZOMBIE[cual]
func cuanto_ve(o: Vector2) -> float:
	if j.tomero.montado and j.caballo.v < IsoAjustes.AL_PASO and manso(): return 0.0 if pos.distance_to(o) > IsoAjustes.VE_AL_PASO else super(o) * 0.35 # al paso, casi ni lo miran
	return super(o)
## Un caballo al galope se oye y se ve: de cerca no va a investigar, ya sabe lo que es.
func oye(donde: Vector2, radio: float, dt: float) -> void:
	super(donde, radio, dt)
	if estado == "atento" and j.tomero.montado and j.caballo.v > IsoAjustes.AL_GALOPE and pos.distance_to(j.tomero.pos) < IsoAjustes.OYE_GALOPE: _despierta()

func avanza(dt: float) -> void:
	if not estado in ["va", "golpea", "entra"]: super(dt); return
	t += dt; _signo -= dt; visible = true; _mezcla = maxf(0.0, _mezcla - dt / _mezcla_en); _ojos = null; pos += _empuje * dt; _empuje = _empuje.move_toward(Vector2.ZERO, 7.0 * dt)
	match estado:
		"va":
			var falta := pos.distance_to(_busca)
			if falta < 0.45 or falta < 1.4 and _trabado > 0.6 or t > 26.0:
				if entrada < 0: j.historia.se_fue(self); return
				estado = "golpea"; t = 0.0
			else: var como := "renguea" if _rengo else "sigue"; _camina_hasta(_busca, como, ficha.vel * (1.5 if entrada >= 0 else 1.15) / _natural(como), dt)
		"golpea": var a: Vector2 = j.historia.ENTRADAS[entrada].adentro; _ojos = a; _gira(a - pos, 2.6, dt); anima("golpea", _ritmo, 0.2)
		"entra": # por la ventana pasa por arriba; por la puerta, caminando
			var a: Vector2 = j.historia.ENTRADAS[entrada].adentro; var k := clampf(t / 1.1, 0.0, 1.0); pos = _desde.lerp(a, k); mira = (a - _desde).normalized(); anima("apura", 1.1, 0.1)
			_fisica(dt); position = Vector3(pos.x, j.mundo.piso(pos.x, pos.y) + (sin(k * PI) * 0.75 if entrada < 2 else 0.0), pos.y); encara(mira); ap.advance(dt); _acomoda()
			if k >= 1.0: entrada = -1; _sigue()
			return
	pos = j.mundo.saca(pos, 0.3); _fisica(dt); position = Vector3(pos.x, lerpf(position.y, j.mundo.piso(pos.x, pos.y), minf(1.0, dt * 14.0)), pos.y); encara(mira); ap.advance(dt); _acomoda()
func _camina_hasta(q: Vector2, como: String, rapido: float, dt: float) -> void: super(q, como, rapido * (0.6 if j.mundo.en_el_agua(pos.x, pos.y) else 1.0), dt)

func manda(p: Vector2, por := -1) -> void:
	entrada = por; _busca = p; if estado in ["trapo", "para"]: return # primero se levanta
	estado = "va"; t = 0.0; _trabado = 0.0
func entra() -> void: estado = "entra"; sabe = true; t = 0.0; _desde = pos; _voz(0.9)
## De noche, el que quedó afuera vuelve a golpear: no sabe dar la vuelta para buscarlo.
func _sigue() -> void:
	if j.historia.va == 12 and j.mundo.adentro(pos.x, pos.y) != 1: manda_de_nuevo(); return
	super()
func manda_de_nuevo() -> void:
	estado = "va"; if j.historia._se_van >= 0.0: manda(Vector2(30.0, -6.0)); return
	var e: int = entrada if entrada >= 0 else j.historia._golpeadas().pick_random(); manda(j.historia.ENTRADAS[e].afuera, e)
func pega(danio: float, desde: Vector2, fuerte := false, bala := false) -> void: super(danio, desde, fuerte, bala); entrada = -1
