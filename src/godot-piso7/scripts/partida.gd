class_name Partida
extends RefCounted
## Lo que se lleva y lo que ya pasó en los pisos hechos en Godot. Va y vuelve del resto del juego (js.html) como un texto JSON.

var vidas := 3
var vida := 6.0
var balas := 0
var armada := false ## con la pistola en la mano (si no, puños o barreta)
var bateria := 300.0 ## segundos que le quedan a la linterna
var pilas := 0
var botiquines := 0
var linterna := false
var pistola := false
var barreta := false ## la de Hernán, si volvió a subir desde el 6
var llaves := false
var apagado := false ## ya se cortó la luz
var puerta_b := false
var puerta_a := false
var banio := false
var piso6 := false ## ya bajó alguna vez
var etapa := "nada" ## Ramírez: nada, toco, adentro, encerrado, vivo, muerto
var puerta_6a := false
var cap4 := false ## ya terminó el Cap. 3 alguna vez: bajar no pregunta nada
var piso5 := false
var puerta_5b := false
var espe := false ## Espe va con ella
var ramirez5 := "nada" ## el Ramírez del pasillo del 5: nada, vivo, huyo, muerto
var hall := false ## ya bajó a la planta baja
var ascensor := "nada" ## lo que vive en el ascensor: nada, vivo, muerto
var piso1 := false
var puerta_1b := false
var revolver := false
var con_revolver := false ## tiene el revólver en la mano, no la pistola
var balas38 := 0
var llaves_servicio := false
# el Tomero, Caps. 1 y 2
var escopeta := false
var con_escopeta := false ## en la mano (si no, los puños)
var cartuchos := 0
var mochila := false
var mapa := false
var campera := false
var bidon := false ## lleva uno a la espalda
var bidones := 0 ## los que ya sacó del galpón
var cargados := 0 ## los que ya volcó en la avioneta
# el Cap. 5
var fal := false
var recortada := false ## la cortó en la morsa de la ferretería (Cap. 5): más fuerte de cerca, y llega menos
var con_fal := false ## lo tiene en la mano, y no la escopeta
var balas_fal := 0
var perro := false ## va con él
var nombre_perro := "" ## el que le puso cada uno
var confianza := 0.2 ## cuánto confía el perro en él, de 0 a 1
var clara := false ## la mamá de Espe va con él
var c5 := 0 ## por dónde va (ver campamento.gd, calle.gd y hospital.gd)
var c6 := 0 ## y por dónde va el Cap. 6 (ver centro.gd y basilica.gd)
var c7 := 0 ## y el Cap. 7 (ver encuentro.gd)
var c8 := 0 ## y Tunuyán (ver tunuyan.gd)
var con_quien := "" ## a quién se eligió manejar en el 7: "tomero" o "josefa"
var hecho := {} ## lo que se usa una sola vez o pasa una sola vez: botiquin, agua, pilas, pilasHn, aguaHn, botiquin6, entro6A, entro6B
var tomado := {} ## lo que se sacó de las piezas: vgPistola, vgCargador, vgPilas
var visto := {} ## textos que salen una sola vez, y muertos6: qué poseídos del 6 ya no están

const _CAMPOS := ["vidas", "vida", "balas", "armada", "bateria", "pilas", "botiquines", "linterna", "pistola", "barreta", "llaves", "apagado", "puerta_b", "puerta_a", "banio", "piso6", "puerta_6a", "cap4", "piso5", "puerta_5b", "espe", "ramirez5", "hall", "ascensor", "piso1", "puerta_1b", "revolver", "con_revolver", "balas38", "llaves_servicio", "etapa", "escopeta", "recortada", "con_escopeta", "cartuchos", "mochila", "mapa", "campera", "bidon", "bidones", "cargados", "fal", "con_fal", "balas_fal", "perro", "nombre_perro", "confianza", "clara", "c5", "c6", "c7", "c8", "con_quien", "hecho", "tomado", "visto"]

## Josefa tiene con qué tirar: la pistola, el revólver o los dos.
func arma() -> bool:
	return pistola or revolver

func a_dic() -> Dictionary:
	var d := {}
	for c: String in _CAMPOS:
		d[c] = get(c)
	return d

## Todo como al principio del juego.
func de_cero() -> void:
	de_dic(Partida.new().a_dic())

## Copia lo que venga y deja lo demás como está.
func de_dic(d: Dictionary) -> void:
	for c: String in _CAMPOS:
		if d.has(c) and d[c] != null:
			set(c, type_convert(d[c], typeof(get(c))))
