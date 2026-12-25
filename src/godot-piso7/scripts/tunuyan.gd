class_name Tunuyan
extends Cap5
## Lo que comparten los dos lugares de Tunuyán (pueblo.gd y casa.gd), la misión escondida entre el Cap. 2 y el 3: aparece solo si el Tomero se llevó el
## mapa de los vecinos. No tiene número en la pantalla; adentro es el capítulo 8 y por dónde va está en partida.c8. Las tandas, los que pelean y el
## guardado son los del Cap. 5. Los dibujos salen de arte/tunuyan.px.js y arte/caballo.px.js.

const PUEBLO := 27
const CASA := 28
const CAPITULO := 8

func _init() -> void:
	cual = "c8"
	hoja_gente = "tunuyan"

func archivo() -> String:
	return ["pueblo", "casa"][numero - PUEBLO]

## Un poseído que entra con su tanda. Acá no hay perro: no hace falta la hoja de los mordidos.
func _uno(nombre: String, tipo: String, x: float, tanda := "", cara := -1, ve := 170.0, en := "piso", entre := Vector2(-400, 6400)) -> Poseido:
	var z := _pone_uno(nombre, tipo, en, x, cara, entre, ve)
	z.set_meta("tanda", tanda)
	return z

## Algo de la hoja del caballo: él, los animales secos o lo que se lleva en brazos.
func _de_la_hoja_del_caballo(que: String, hace: String, x: float, lejos: float, en := "piso") -> Gente:
	hoja_gente = "caballo"
	var g := _cosa(que, x, lejos, en, hace)
	hoja_gente = "tunuyan"
	return g

const MANIAS := ["agacha", "cabecea", "mira"]
var _mania := 0
var _mania_t := 2.5 ## cuánto falta para que el caballo parado haga algo

## Lo que hace un caballo cuando está parado: cada tanto baja la cabeza y resopla, cabecea o mira para el costado. La cola la mueve siempre.
func _se_entretiene(g: Gente, dt: float, pre := "") -> void:
	if g.haciendo != pre + "quieto":
		if not g.haciendo.trim_prefix(pre) in MANIAS:
			g.hace(pre + "quieto")
		return
	_mania_t -= dt
	if _mania_t <= 0.0:
		_mania_t = randf_range(2.2, 5.0)
		_mania = (_mania + 1 + randi() % 2) % MANIAS.size() # nunca dos veces lo mismo
		var que: String = MANIAS[_mania]
		g.hace(pre + que, true, func() -> void: g.hace(pre + "quieto"))
		if que != "mira":
			j.despues(0.8 if que == "agacha" else 0.25, func() -> void: if g.haciendo == pre + que and g.visible: j.sonido.toca_en("bufido", g.x, 0.35))

func vuelve_a_su_modo() -> bool:
	j.tomero.lleva = ""
	return super()

func ocupado() -> bool:
	return j.josefa.estado == "hace"

## La luz de afuera, sin faroles prendidos. alba: 0 la noche, 0.5 cuando sale o se pone el sol, 1 el día.
func _luz_del_campo(alba: float, horizonte: float) -> Dictionary:
	return _luz_de_afuera(alba, Vector3(54, 60, 34), Vector3.ZERO, horizonte)
