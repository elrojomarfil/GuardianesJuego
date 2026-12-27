class_name Cap6
extends Cap5
## Lo que comparten los dos lugares del Cap. 6, "Mateo 27:52-53" (centro.gd y basilica.gd): Josefa y Espe, la gente que escapó, la lluvia y desde dónde
## se vuelve. Las tandas, los que pelean y el guardado son los del Cap. 5; por dónde va la historia está en partida.c6.

const CENTRO := 24
const BASILICA := 25

func _init() -> void:
	cual = "c6"
	hoja_gente = "cap6"

func archivo() -> String:
	return ["centro", "basilica"][numero - CENTRO]

func acomodar() -> void:
	j.nena.refugio = INF
	j.nena.queda = ""
	j.nena.mientras = ""
	j.nena.hondo = 0.0
	j.nena.pose = ""
	super()

func vuelve_a_su_modo() -> bool:
	if j.partida.pistola:
		j.partida.balas = maxi(j.partida.balas, j.ajustes.cap6_minimas)
	else:
		j.partida.balas38 = maxi(j.partida.balas38, j.ajustes.cap6_minimas38)
	return super()

## Un poseído que entra con su tanda. Acá no hay perro: no hace falta la hoja de los mordidos.
func _uno(nombre: String, tipo: String, x: float, tanda := "", cara := -1, ve := 170.0, en := "piso", entre := Vector2(-400, 6400)) -> Poseido:
	var z := _pone_uno(nombre, tipo, en, x, cara, entre, ve)
	z.set_meta("tanda", tanda)
	return z

func paso(dt: float) -> void:
	super(dt)
	if _agua:
		_agua.visible = exterior()
		_gotas.visible = _agua.visible
	if not j.en_portada():
		j.sonido.sigue("lluvia", j.josefa.centro(), j.ajustes.lluvia_vol if exterior() else j.ajustes.lluvia_adentro)

func ocupado() -> bool:
	return j.josefa.estado == "hace"

func muro() -> Vector4:
	return Vector4.ZERO
