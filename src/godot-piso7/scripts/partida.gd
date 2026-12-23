class_name Partida
extends RefCounted
## Lo que se lleva y lo que ya pasó en los pisos hechos en Godot. Va y vuelve del resto del juego (index.html) como un texto JSON.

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
var hecho := {} ## lo que se usa una sola vez o pasa una sola vez: botiquin, agua, pilas, pilasHn, aguaHn, botiquin6, entro6A, entro6B
var tomado := {} ## lo que se sacó de las piezas: vgPistola, vgCargador, vgPilas
var visto := {} ## textos que salen una sola vez, y muertos6: qué poseídos del 6 ya no están

const _CAMPOS := ["vidas", "vida", "balas", "armada", "bateria", "pilas", "botiquines", "linterna", "pistola", "barreta", "llaves", "apagado", "puerta_b", "puerta_a", "banio", "piso6", "puerta_6a", "cap4", "etapa", "hecho", "tomado", "visto"]

func a_dic() -> Dictionary:
	var d := {}
	for c: String in _CAMPOS:
		d[c] = get(c)
	return d

## Copia lo que venga y deja lo demás como está.
func de_dic(d: Dictionary) -> void:
	for c: String in _CAMPOS:
		if d.has(c) and d[c] != null:
			set(c, type_convert(d[c], typeof(get(c))))
