class_name Ajustes
extends Resource
## Todo lo que se ajusta de la prueba. Se edita en Godot abriendo datos/ajustes.tres.

@export_group("Josefa")
@export var vida := 6
@export var camina := 44.0
@export var corre := 92.0
@export var salto := 185.0
@export var gravedad := 540.0
@export var vidas := 3
@export var repta := 16.0
@export var para_tirarse := 0.45 ## segundos agachada hasta echarse al piso
@export var balas := 15 ## las que trae la pistola de Ramírez
@export var cargador := 15
@export var balas_minimas := 6 ## con las que vuelve si la alcanzan
@export var espera_tiro := 0.35
@export var alcance_tiro := 230.0
@export var danio_cerca := 3
@export var danio_lejos := 2

## Piña, gancho y patada: cuánto dura, cuándo pega, hasta dónde llega y cuánto saca.
@export var combo: Array[Dictionary] = [
	{"pose": "pjab", "dura": 0.42, "pega": 0.19, "llega": 24.0, "saca": 1, "empuja": 40.0},
	{"pose": "pgancho", "dura": 0.5, "pega": 0.23, "llega": 24.0, "saca": 2, "empuja": 60.0},
	{"pose": "ppatada", "dura": 0.58, "pega": 0.23, "llega": 30.0, "saca": 2, "empuja": 120.0}]
@export var barreta_llega := 8.0
@export var barreta_saca := 1

@export_group("Pelea")
@export var empujon := 48.0 ## cuánto lo manda para atrás, con aire
@export var empujon_llega := 50.0 ## desde qué distancia lo alcanza
@export var atras := 28.0 ## cuánto retrocede el paso atrás
@export var atras_libre := 0.24 ## segundos en los que no la pueden tocar
@export var pausa := 0.25 ## entre un empujón o un paso atrás y el siguiente
@export var desbalance_saca := 1 ## cuánto más saca un golpe cuando él quedó mal parado
@export var remate_cerca := 90.0 ## desde qué distancia se puede rematar
@export var remate_zoom := 1.18 ## cuánto se acerca la cámara en el remate
@export var agarre_zoom := 1.14 ## y cuando la tienen agarrada
## El aire: pegar, empujar y retroceder cansan. Sin aire empuja menos, pega más lento y le cuesta más zafarse.
@export var aire_pega := 0.07
@export var aire_empuja := 0.3
@export var aire_atras := 0.2
@export var aire_vuelve := 0.36 ## cuánto recupera por segundo, si no está haciendo fuerza
@export var aire_poco := 0.28 ## desde acá está agitada

## Cómo agarra cada enemigo (ver agarre.gd). Para sumar otro alcanza con su ficha, sus dibujos y que avise que la agarró.
@export var agarres: Dictionary = {
	"ramirez_frente": {"grito": "¡SACÁTELO DE ENCIMA!", "pide": "toques", "cuanto": 4.0, "afloja": 0.9, "primera": 1.1, "cada": 1.2, "danio": 1, "lejos": 40.0, "ella": "ptiene", "el": "ptiene", "cae": "", "suelta": "pempuja", "pega": 0.19, "dura": 0.54, "fuerza": 62.0, "levanta": false},
	"ramirez_techo": {"grito": "¡SACÁTELO DE ENCIMA!", "pide": "lados", "cuanto": 5.0, "afloja": 0.9, "primera": 1.4, "cada": 1.3, "danio": 1, "lejos": 17.0, "ella": "pabajo", "el": "pencima", "cae": "ptumba", "suelta": "ppatea", "pega": 0.21, "dura": 0.42, "fuerza": 70.0, "levanta": true},
	"cuello": {"grito": "¡SACÁTELO DE ENCIMA!", "pide": "toques", "cuanto": 3.0, "afloja": 0.8, "primera": 0.9, "cada": 1.05, "danio": 1, "lejos": 14.0, "ella": "agarrado", "el": "muerde", "niveles": false, "cae": "", "suelta": "empuja", "pega": 0.14, "dura": 0.43, "fuerza": 40.0, "levanta": false, "viene": true},
	"espalda": {"grito": "¡SACUDITE, LA TENÉS EN LA ESPALDA!", "pide": "lados", "cuanto": 4.0, "afloja": 0.7, "primera": 1.1, "cada": 1.2, "danio": 1, "lejos": 10.0, "ella": "colgado", "el": "cuelga", "niveles": false, "cae": "", "suelta": "sacude", "pega": 0.18, "dura": 0.5, "fuerza": 34.0, "levanta": false, "viene": true, "espalda": true},
	"muneca": {"grito": "¡TIRÁ PARA ATRÁS! ¡TE TIENE DE LA MUÑECA!", "pide": "tiron", "cuanto": 3.0, "afloja": 0.5, "primera": 1.3, "cada": 1.3, "danio": 1, "lejos": 21.0, "ella": "muneca", "el": "tironea", "niveles": false, "cae": "", "suelta": "zafa", "pega": 0.14, "dura": 0.45, "fuerza": 20.0, "levanta": false, "viene": true, "atras": 16.0}}

@export_group("Cosas")
@export var bateria := 300.0 ## segundos que dura la linterna con pilas nuevas
@export var bateria_baja := 0.2 ## desde qué parte de la carga empieza a titilar
@export var bateria_minimo := 0.3 ## cuánto alumbra sin pilas
@export var botiquin_cura := 3
@export var agua_cura := 1
@export var ascensor_cada := Vector2(9, 16) ## cada cuántos segundos se oye el ruido del hueco
@export var musica_vol := 0.565 ## lo mismo que en el juego de siempre (lo mide herramientas/grabar_sonidos.js)
@export var musica_pieza := 0.4 ## cuánto queda de la música adentro de las piezas
@export var de_costado := 0.75 ## cuánto se corren los sonidos hacia su lado: 0 todo al medio, 1 del todo a un parlante
@export var ascensor_adentro := 0.55 ## en el 7 A se oye menos
@export var apagon_solo := 30.0 ## si no mira por la ventana, la luz se corta sola a los tantos segundos

@export_group("Ramírez")
@export var r_vida := 22
@export var r_piso := 74.0
@export var r_trepa := 64.0
@export var r_techo := 58.0
@export var r_gravedad := 640.0
@export var r_tiempo_piso := 2.6
@export var r_alcance := 36.0
@export var r_pausa := 0.9
@export var r_acecha := 0.55
@export var r_pega := 0.45 ## lo que tarda en bajar la garra: es el tiempo para correrse o empujarlo
@export var r_agarra := 0.5 ## lo que tarda en tirarse a agarrarla
@export var r_agarra_alcance := 50.0
@export var r_descoloca := 0.9 ## cuánto queda mal parado cuando le erra o lo empujan contra la pared
@export var r_rengo := 0.68 ## a qué velocidad anda cuando está por morirse
@export var r_barra := false ## la barra con su vida: sin ella, se nota en cómo anda
@export var r_rendido := 4.0 ## cuánto espera el remate antes de morirse solo

@export_group("Poseídos")
@export var p_alcance := 20.0
@export var p_pega := 0.36 ## lo que tarda en llegar el manotazo
@export var p_pausa := 1.4
@export var p_grune_cada := Vector2(4.5, 9)
@export var nelida_ve := 64.0 ## a esta distancia se da vuelta doña Nélida
@export var agua_hernan := 2
@export var botiquin_nelida := 4

@export_group("Luz")
@export var ambiente := Vector3(0.06, 0.066, 0.108)
@export var cielo := Vector3(0.018, 0.021, 0.038)
@export var luna_color := Vector3(0.5, 0.64, 1.05)
@export var luna_dir := Vector3(-34, 80, -150)
## Cuánto se nota la luz que rebota y los rincones oscuros que calculó Blender.
@export var rebote := 0.75
@export var rincones := 1.0
@export var luna_volumen := 0.0042
@export var linterna_color := Vector3(1.0, 0.933, 0.824)
@export var linterna_fuerza := 4.2
@export var linterna_largo := 330.0
@export var linterna_volumen := 0.006
@export var hacia_fondo := 0.3
@export var linterna_aire := 300.0 ## hasta dónde se ve el haz en el aire
@export var linterna_sombra := 0.9 ## cuánto oscurece lo que se cruza en el haz
@export var cartel_salida := 0.6 ## la luz verde de SALIDA

@export_group("Escalera")
@export var escalera_camina := 34.0 ## píxeles por segundo en los palieres
@export var escalera_pasos := 2.6 ## pisadas por segundo en los tramos
@export var escalera_ambiente := Vector3(0.075, 0.08, 0.125)

@export_group("Cámara")
@export var ojo_y := 84.0
@export var sigue := 0.4
@export var deriva := 5.0
@export var mira := 14.0
