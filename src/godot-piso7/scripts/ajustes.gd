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
	"abrazo": {"grito": "¡TE ESTÁ APRETANDO!", "pide": "toques", "cuanto": 6.0, "afloja": 1.2, "primera": 1.5, "cada": 1.5, "quita": 0.4, "danio": 1, "lejos": 9.0, "ella": "abrazado", "el": "abraza", "niveles": false, "cae": "", "suelta": "empuja", "pega": 0.14, "dura": 0.43, "fuerza": 22.0, "levanta": false, "viene": true, "atras": 8.0, "duele": "golpe"},
	"muneca": {"grito": "¡TIRÁ PARA ATRÁS! ¡TE TIENE DE LA MUÑECA!", "pide": "tiron", "cuanto": 3.0, "afloja": 0.5, "primera": 1.3, "cada": 1.3, "danio": 1, "lejos": 21.0, "ella": "muneca", "el": "tironea", "niveles": false, "cae": "", "suelta": "zafa", "pega": 0.14, "dura": 0.45, "fuerza": 20.0, "levanta": false, "viene": true, "atras": 16.0},
	"sujeta": {"grito": "¡TE AGARRÓ DE ATRÁS! ¡SACUDITE!", "pide": "lados", "cuanto": 4.0, "afloja": 0.8, "primera": 1.9, "cada": 1.5, "danio": 1, "lejos": 9.0, "ella": "sujeto", "el": "sujeta", "niveles": false, "cae": "", "suelta": "sacude", "pega": 0.18, "dura": 0.5, "fuerza": 52.0, "levanta": false, "viene": true, "espalda": true},
	"masa": {"grito": "¡TE ARRASTRA! ¡TIRÁ PARA ATRÁS!", "pide": "tiron", "cuanto": 5.0, "afloja": 0.7, "primera": 1.9, "cada": 1.4, "danio": 1, "lejos": 0.0, "ella": "palza", "el": "", "niveles": false, "cae": "", "suelta": "zafa", "pega": 0.14, "dura": 0.45, "fuerza": 0.0, "levanta": false, "viene": true, "atras": 26.0, "duele": "golpe"},
	"tentaculo_piso": {"grito": "¡TE ARRASTRA! ¡SACÁTELO DEL PIE!", "pide": "toques", "cuanto": 6.0, "afloja": 1.0, "primera": 99.0, "cada": 99.0, "danio": 0, "lejos": 0.0, "ella": "parrastra", "el": "", "niveles": false, "cae": "", "suelta": "ppatea", "pega": 0.21, "dura": 0.42, "fuerza": 0.0, "levanta": true, "viene": true, "espalda": true},
	"tentaculo_alza": {"grito": "¡TE LEVANTA! ¡SACUDITE!", "pide": "lados", "cuanto": 5.0, "afloja": 0.8, "primera": 99.0, "cada": 99.0, "danio": 0, "lejos": 0.0, "ella": "palza", "el": "", "niveles": false, "cae": "", "suelta": "zafa", "pega": 0.14, "dura": 0.45, "fuerza": 0.0, "levanta": false, "viene": true}}

@export_group("Cosas")
@export var bateria := 300.0 ## segundos que dura la linterna con pilas nuevas
@export var bateria_baja := 0.2 ## desde qué parte de la carga empieza a titilar
@export var bateria_minimo := 0.3 ## cuánto alumbra sin pilas
@export var botiquin_cura := 3
@export var agua_cura := 1
@export var ascensor_cada := Vector2(9, 16) ## cada cuántos segundos se oye el ruido del hueco
@export var musica_vol := 0.565 ## lo mismo que en el juego de siempre (lo mide herramientas/grabar_sonidos.js)
@export var encuentro_juntos := 45.7 ## el segundo de "encuentro" donde las dos melodías suenan a la vez: por ahí arranca al irse
@export var musica_despeja := 0.3 ## cuánto queda de lo que suena cuando un tiro de lejos se tiene que oír
@export var horda_de_fondo := 0.4 ## cuánto queda de la música de la horda cuando suenan las campanas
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

@export_group("Capítulo 4")
@export var e_vida := 3 ## Espe: corazones
@export var e_camina := 34.0
@export var e_corre := 84.0
@export var e_lejos := 64.0 ## desde qué distancia corre para alcanzarla
@export var e_cerca := 16.0
@export var e_detras := 24.0
@export var e_peligro := 115.0 ## a qué distancia de algo se asusta
@export var e_calma := 1.4
@export var e_mordida := 1.25 ## cada cuánto la muerden mientras la tienen
@export var e_suelta := 1.9 ## cuánto tarda en soltarse sola
@export var e_respiro := 1.3 ## cuánto la dejan en paz después
@export var e_huye := 90.0
@export var e_paraliza := 0.6
@export var e_ganas := 1.6 ## cuánto más rápido van los poseídos por ella
@export var e_salto := 110.0 ## de más cerca que esto se le tiran encima, a e_embiste
@export var e_embiste := 130.0
@export var agua_ruido := 2.2 ## corriendo por el agua la oyen desde más lejos
@export var pareja_come := 46.0 ## a qué distancia se levanta cada uno de los del 5 B
@export var pareja_tirado := 64.0
@export var pareja_otro := 0.7
@export var pareja_oye := 320.0
@export var pareja_balas := 20
@export var alfajor := 2
@export var ducto_vida := 6 ## con cuánta vida se escapa Ramírez por el ducto
@export var r_vida5 := 16 ## el Ramírez del pasillo del 5
@export var ducto_corre := 150.0
@export var ducto_salto := 0.42
@export var revolver_balas := 18
@export var revolver_espera := 0.5

@export var m_vida := 26 ## lo del ascensor
@export var m_rehen := 7 ## el tentáculo que tiene a Espe
@export var m_tentaculo := 5
@export var m_dreno := 7.0 ## cada cuánto la lastima mientras la tiene
@export var m_alto := Vector2(640, 107)
@export var m_amaga := 0.8
@export var m_clavado := 0.7
@export var m_radio := 20.0
@export var m_vuelve := 7.0
@export var m_cae := 1.1
@export var m_tiembla := 2.6
@export var alcance_hall := 380.0

@export_subgroup("La bajada del 5 a la planta baja")
@export var b_rapido := 1.65
@export var b_corre := 1.3
@export var b_espe := 0.45 ## cuántos segundos atrás viene Espe
@export var b_aparece := 2.2 ## cuándo aparece el cuadrúpedo
@export var b_rincones: Array[float] = [200.0, 350.0] ## a qué altura la acorrala: el palier del 3º y el descanso entre el 2º y el 1º
@export var b_aguanta: Array[int] = [2, 3] ## los tiros que hacen falta para que se vaya, cada vez
@export var b_bicho_vel := 175.0 ## píxeles por segundo, por las paredes
@export var b_bicho_radio := 19.0 ## qué tan grande es para los tiros
@export var b_muerde := 3 ## los corazones que le saca si no le pega antes de que salte
@export var b_avisa := 0.85 ## lo que se queda agazapado antes de saltar
@export var b_ayuda := 0.55 ## a cuántos radianes la mano se va sola para el lado del cuadrúpedo
@export var b_mira_vel := 13.0
@export var b_espera := 0.35
@export var b_final_vida := 4
@export var b_final_dura := 3.4
@export var b_final_sigue := 2.2
@export var f_antes := 1.0 ## el forcejeo por la rubia
@export var f_sale := 0.38
@export var f_dura := 3.5
@export var f_golpe := 0.13
@export var f_cae := 0.3
@export var f_tiros: Array[float] = [0.55, 0.95]
@export var f_levanta := 1.5
@export var f_sigue := 2.05
@export var f_pierde := 1.3
@export var f_llevan := 1.7

@export_group("Capítulos 1 y 2")
@export var escopeta_cartuchos := 15
@export var escopeta_espera := 0.75
@export var escopeta_alcance := 150.0
@export var escopeta_perdigones := 5
@export var escopeta_abre := 0.09 ## radianes entre un perdigón y el siguiente
@export var escopeta_cerca := 3
@export var escopeta_lejos := 1
@export_subgroup("La recortada (Cap. 5, se corta en la ferretería)")
@export var recortada_perdigones := 7
@export var recortada_abre := 0.13
@export var recortada_alcance := 100.0 ## llega menos que la entera (150)
@export var recortada_pegado := 65.0 ## hasta acá pega de lleno y voltea; con la entera, 50
@export var recortada_cerca := 6
@export var recortada_lejos := 2
@export var recortada_corta := 2.67 ## cuánto tarda en cortarla, cuatro idas y vueltas de la sierra
@export_subgroup("")
@export var caja_cartuchos := 8 ## la caja que hay antes del Ente
@export var cartuchos_del_galpon := 6
@export var cartuchos_minimos := 5 ## con los que vuelve si lo alcanzan
@export var poseido_ve := 170.0
@export var agua_corre := 80.0
@export var ola_corre := 170.0
@export var ola_saca := 17
@export var volante_vueltas := 3
@export var volante_vuelta := 0.5 ## segundos cada media vuelta
@export var volante_paso := 2.513
@export var volante_z := -50.0 ## hasta dónde se arrima, desde el camino
@export var volante_va := 190.0
@export var campera := 0.08 ## cuánto daño ataja
@export var bidon_vel := 0.85

@export_subgroup("La avioneta")
@export var cap2_x := 2290.0 ## donde empieza el Cap. 2
@export var cap2_cartuchos := 10 ## los que tiene si se empieza directo ahí
@export var refuerzos_ven := 420.0 ## los que vienen con el segundo bidón ven de lejos
@export var bidones := 2 ## los que entran en el tanque
@export var carga := 3.2 ## segundos en volcar uno
@export var carga_z := 85.0 ## hasta dónde se arrima
@export var nodriza_x := 2470.0 ## al pasar de acá se la ve salir de la nube
@export var nave_sale := 480.0 ## los segundos que tarda en salir de la nube
@export var rayos_luna := 0.3 ## los rayos de la luna entre las nubes
@export var rayos_sol := 0.5 ## los del sol, al amanecer yendo a Tunuyán
@export var relampago := 1.0 ## cuánto llega al valle el resplandor de la tormenta
@export var nodriza_dice := 4.0
@export var calienta := 1.6 ## lo que espera el motor antes de carretear
@export var carreteo := 40.0
@export var despegue := 58.0 ## cuánto acelera
@export var despega_z := 560.0 ## a qué altura de la pista deja el suelo
@export var trepada := 26.0

@export_subgroup("El vuelo")
@export var vuelo_largo_n := 8600.0
@export var vuelo_largo_s := 7000.0
@export var vuelo_vel := Vector2(45, 115) ## la más lenta y la más rápida
@export var vuelo_vel_aterriza := 70.0
@export var vuelo_toque := 70.0 ## bajando más rápido que esto, rebota
@export var vuelo_huella := 420.0
@export var vuelo_techo := 40.0
@export var vuelo_suelo := 178.0
@export var vuelo_bajo := 136.0 ## de acá para abajo el motor se calienta mucho más
@export var vuelo_cae := 24.0
@export var vuelo_sustenta := 22.0
@export var vuelo_trepa := 72.0
@export var vuelo_pica := 50.0
@export var vuelo_cae_aletas := 30.0
@export var vuelo_cae_humo := 14.0
@export var vuelo_bajada := 34.0
@export var vuelo_termica := 30.0
@export var vuelo_calor_vel := 7.0
@export var vuelo_calor_trepa := 8.0
@export var vuelo_calor_termica := 6.0
@export var vuelo_calor_bajo := 18.0
@export var vuelo_frio := 5.0
@export var vuelo_frio_pica := 6.0
@export var vuelo_frio_aletas := 16.0
@export var vuelo_humo_hasta := 85.0

@export_subgroup("El Ente")
@export var ente_vida := 40.0
@export var ente_x := 2040.0
@export var ente_despierta := 250.0 ## a qué distancia
@export var ente_alcance := 300.0 ## de más lejos no ataca
@export var ente_vel := 15.0
@export var ente_dist := 115.0 ## a cuánto del Tomero se planta
@export var ente_max := 85.0 ## cuánto se aleja de su lugar
@export var ente_cd := 1.7 ## entre un ataque y otro; con menos vida, menos
@export var ente_ojo := 6.0
@export var ente_ojo_lejos := 0.75
@export var ente_ojo_carga := 9.0 ## en el ojo mientras junta el rayo: además se lo corta
@export var ente_ojo_cierra := 1.7 ## cuánto lo tiene cerrado después de un tiro
@export var ente_cuerpo := 1.0
@export var ente_corte := 2.0 ## lo que pierde con cada tentáculo que le cortan
@export var ente_brazo := 4 ## disparos que aguanta un tentáculo
@export var ente_pata := 2
@export var ente_brazo_vuelve := 11.0 ## lo que tarda en salirle otro
@export var ente_cortes: Array[float] = [30.0, 20.0, 10.0] ## al bajar de cada una se le cae una pata
@export var ente_agarra := 175.0 ## desde qué distancia tira a agarrar
@export var ente_amaga := 0.85 ## lo que avisa antes de tirarse
@export var ente_arrastra := 30.0 ## a qué velocidad lo lleva a la boca
@export var ente_alza := 2.6 ## cuánto lo tiene arriba antes de estrellarlo
@export var ente_muerde := 2
@export var rayo_carga := 1.7
@export var rayo_dura := 0.7
@export var rayo_saca := 2
@export var rayo_barre := 270.0
@export var acido_g := 300.0
@export var acido_charco := 3.5
@export var acido_cada := 0.7
@export var acido_quema := 1.6

@export_group("Capítulo 5")
@export var fal_balas := 20 ## con las que se lo dan: un cargador entero
@export var fal_hospital := 8 ## las que hay en la farmacia
@export var fal_minimas := 5 ## con las que vuelve si lo alcanzan
@export var fal_espera := 0.5 ## entre tiro y tiro, de a uno
@export var fal_cadencia := 675.0 ## tiros por minuto si se deja apretado: el FAL argentino tira entre 650 y 700
@export var fal_sostiene := 0.35 ## cuánto hay que tenerlo apretado para que arranque la ráfaga: antes, al soltar, sale un solo tiro
@export var fal_rafaga_luz := 0.6 ## el resplandor de cada tiro de la ráfaga: menos que el de uno solo, porque son once por segundo
@export var fal_saca := 3 ## casi todos caen de un tiro
@export var fal_alcance := 420.0
@export var fal_ruido := 2 ## cada cuántos tiros aparece otro, por el ruido
@export var lleva_vel := 0.8 ## qué tan rápido camina llevando algo entre dos
@export var perro_saca := 1 ## lo que saca el perro en cada mordida
@export var perro_tiene := Vector2(1.5, 2.2) ## cuánto tiempo lo tiene agarrado
@export var perro_descansa := Vector2(3.4, 5.6) ## y cuánto pasa hasta que ataca de nuevo
@export var perro_antojo := Vector2(4.5, 9.0) ## cada cuánto se le antoja algo: dar vueltas, adelantarse, rastrear
@export var perro_ronda := 105.0 ## a cuánto va cuando da vueltas alrededor de Tomero
@export var perro_cura := 16.0 ## tranquilo, cada cuánto se repone de una
@export var perro_mimo := 35.0 ## cada cuánto se lo puede acariciar
@export var perro_ayuda := Vector2(2.6, 1.7) ## en cuántos segundos zafa él solo a Tomero, sin confianza y con toda

@export var negocio_cartuchos := 3 ## los que hay en el almacén de suelas y en el de televisores
@export var negocio_balas := 4 ## las del cargador que quedó en la casa de fotos
@export var negocio_comida := 1 ## los corazones que devuelve lo del kiosco

@export var viaje_aguante := 10.0 ## los golpes que aguanta la camioneta
@export var viaje_vel := 205.0 ## a cuánto va sola, y entre cuánto y cuánto se la puede llevar
@export var viaje_min := 105.0
@export var viaje_max := 300.0
@export var viaje_acelera := 130.0
@export var viaje_frena := 240.0
@export var viaje_dobla := 170.0 ## qué tan rápido cambia de carril
@export var viaje_espera := 0.5 ## entre tiro y tiro del Tomero
@export var viaje_arregla := 3.0 ## lo que recupera con una caja
@export var viaje_premio := 4 ## balas del FAL, si llega con más de la mitad
@export var cap5_vida := 3.0 ## con la que llega al campamento si se empieza directo ahí: cansado, para que la cama sirva. Si viene del 2, con la que traía
@export var cap5_cartuchos := 8 ## los de la escopeta, si se empieza directo ahí

@export_subgroup("Rodeo: la pelea contra varios (prueba en la calle, rodeo.gd)")
@export var pelea_3d := true ## con los cuerpos animados en 3D (herramientas/pelea3d_anda.py); en falso, los dibujos de antes
@export var combo_barreta: Array[Dictionary] = [ ## con la barreta, en esa pelea: la levanta, así que tarda más, y por eso saca más
	{"pose": "pjab", "dura": 0.66, "pega": 0.28, "llega": 24.0, "saca": 2, "empuja": 60.0},
	{"pose": "pgancho", "dura": 0.78, "pega": 0.41, "llega": 24.0, "saca": 3, "empuja": 90.0},
	{"pose": "ppatada", "dura": 0.58, "pega": 0.23, "llega": 30.0, "saca": 2, "empuja": 120.0}]
@export var rodeo_golpeado := 0.42 ## lo que tarda el poseído en reponerse de una piña
@export var rodeo_clava := Vector3(0.045, 0.08, 0.11) ## cuánto se frena todo cuando entra una piña, un barretazo o el golpe que lo voltea
@export var rodeo_destello := 0.55 ## cuánto se pone blanco el que recibe, en ese instante
@export var rodeo_vida := 6 ## cuánta vida de más tienen ahí: a piñas solas no alcanza a matarlos antes de que se tiren
@export var rodeo_aguanta := 2 ## a la cuántas piñas seguidas se tira encima igual
@export var rodeo_pisa_saca := 12 ## lo que saca pisar al que está en el piso: casi siempre lo mata
@export var rodeo_espera := 29.0 ## a qué distancia espera el turno el primero de cada lado
@export var rodeo_fila := 25.0 ## y cuánto más atrás cada uno de los que siguen
@export var rodeo_vel := 32.0 ## a cuánto se mueve el que da la vuelta o se le va encima
@export var rodeo_cruza := 3.2 ## segundos entre uno que da la vuelta y otro
@export var rodeo_turno := Vector2(1.7, 1.3) ## entre un ataque y otro: si son dos, y si son más
@export var rodeo_pega := 0.74 ## lo que tarda en llegar el manotazo desde que levanta los brazos
@export var rodeo_se_tira := 42.0 ## y a cuánto se le va encima mientras tanto
@export var rodeo_aprovecha := 0.9 ## cuánto tarda otro en morderlo cuando ya lo tienen
@export var rodeo_respiro := 1.6 ## y cuánto lo dejan en paz cuando se suelta
@export var rodeo_voltea := 55.0 ## a qué velocidad tiene que ir el empujado para voltear al que choca
@export var rodeo_choque_saca := 1 ## lo que se lastiman los dos al chocar
@export var rodeo_caido := Vector2(2.0, 3.0) ## segundos en el piso

@export_subgroup("La horda del edificio, en la vuelta (asedio.gd)")
@export var asedio_hay := Vector2(3, 16) ## cuántos hay a la vez, al principio y cuando ya no se puede más
@export var asedio_crece := 36.0 ## segundos de una cosa a la otra; si viene perdiendo, la mitad
@export var asedio_cada := Vector2(2.6, 0.6) ## entre uno que llega y otro
@export var asedio_vida := 2 ## la vida de más que traen
@export var asedio_prisa := 1.5 ## cuánto más rápido caminan
@export var asedio_encima := 5 ## con cuántos cerca está en problemas, si no tiene balas
@export var asedio_rodeado := 9 ## y con cuántos está perdido, aunque tenga
@export var asedio_ahogo := 4.0 ## segundos sin dar más hasta que suenan las campanas
@export var asedio_minimo := 32.0 ## antes de esto no suenan, por mal que venga
@export var asedio_maximo := 95.0 ## y acá suenan igual
@export var asedio_se_van: Array[float] = [0.0, 0.12, 0.32, 0.58, 0.84, 1.0] ## qué parte de la horda se fue con cada campanada

@export_group("Capítulo 6")
@export var cap6_balas := Vector2i(10, 24) ## entre cuántas balas de pistola se llega
@export var cap6_minimas := 10 ## con las que vuelve si la alcanzan
@export var cap6_minimas38 := 8 ## y las del revólver, cuando ya no tiene la pistola
@export var cap6_rubia := 14 ## las que da la rubia, si se la salvó
@export var cap6_cajonera := 6 ## las del .38 que hay en la sacristía
@export var bancos := 3 ## los que hay para trabar la puerta principal
@export var banco_tarda := 1.7 ## lo que lleva arrimar uno
@export var entrada_aguanta := 10.0 ## segundos que aguanta la puerta sin nada, y cuántos suma cada banco
@export var entrada_banco := 11.0
@export var entrada_sostiene := 0.3 ## cuánto se recupera al sostenerla con el cuerpo
@export var entrada_cede := 0.1 ## y cuánto se gasta para siempre cada vez
@export var horda_dura := 80.0 ## cuándo no se puede más
@export var horda_rompe := 0.55 ## a esta parte de la horda la puerta cede igual, por más que la sostengan
@export var horda_cada := Vector2(3.4, 1.7) ## cada cuánto entra uno por la puerta vencida, al principio y al final
@export var horda_juntos := Vector2(3, 8) ## cuántos vienen a pelear a la vez, cuando cede la puerta y al final
@export var horda_atras := 22 ## y cuántos más van llenando la nave por atrás, sin llegar a pelear
@export var horda_atras_cada := 1.0
@export var horda_demora := Vector2(16.0, 2.5) ## si no se va a la sacristía: a los cuántos segundos empiezan a adelantarse los de atrás, y cada cuánto uno
@export var horda_musica := 1.25 ## cuánto sube la música con la iglesia llena ("lacrimosa" ya es más fuerte que "basilica")
@export var horda_con_campana := 0.55 ## y cuánto queda cuando suena la campana
@export var tirones := 4 ## las veces que Josefa tira de la soga
@export var campanadas := 8 ## las que oye Tomero en el Cap. 5
@export var soga_vuelve := 1.3 ## lo que tarda la soga en subir entre tirón y tirón
@export var tiros_fraile: Array[int] = [5, 6, 7, 8, 8] ## cuántos tiros de la pistola se oyeron ya antes de la primera campanada y con cada una: ocho, y nada más
@export var tiros_sacristia := Vector2(1.1, 1.4) ## cada cuánto se oyen mientras Josefa cruza la sacristía
@export var tiro_tras_campana := 0.75 ## cuánto después de cada campanada se oye el primero: así no lo tapa
@export var tiros_lejos_cada := Vector2(0.75, 0.85) ## y cuánto después el segundo, antes de la campanada que sigue
@export var tiro_lejos := 1.0 ## qué tan fuerte llegan desde el patio y la sacristía
@export var tiro_despeja := 0.8 ## segundos en que la música y la campana bajan para que se oiga
@export var tiros_cada := Vector2(1.3, 2.0) ## como mucho, uno cada tanto
@export var campana_cada := 3.0 ## segundos entre toque y toque cuando sigue sola: los de la grabación

@export_group("Capítulo 7")
@export var cap7_balas := 20 ## las del revólver con las que se llega, si se maneja a Josefa
@export var cap7_fal := 16 ## y a Tomero
@export var cap7_cartuchos := 6
@export var mochila_soldado := 10 ## las que da cada vez, si quedan menos que esas
@export var dron_vida := 3
@export var dron_alto := 104.0 ## a qué altura vuela
@export var dron_cada := Vector2(1.8, 3.0) ## cuánto pasa entre un ataque y otro
@export var dron_avisa := 0.75 ## lo que tarda en tirarse: es el tiempo para correrse
@export var dron_baja := 250.0
@export var dron_clavado := 0.8 ## cuánto queda abajo si le erra: ahí se le puede pegar
@export var dron_agarra := 0.4 ## qué tan seguido agarra de la muñeca en vez de golpear
@export var mec_coraza := 6 ## tiros del FAL hasta que se abre; cada vez, dos menos
@export var mec_vida := 12 ## y tiros adentro hasta que cae
@export var mec_abierto := 5.0 ## cuánto queda abierto
@export var mec_paso := 30.0
@export var mec_pausa := Vector2(1.0, 1.8)
@export var mec_llega := 84.0 ## hasta dónde alcanza la garra
@export var mec_onda := 128.0 ## y hasta dónde tira el pisotón a quien no salta
@export var companero_cada := Vector2(1.5, 2.4) ## cada cuánto tira el que acompaña

@export_group("El Conglomerado")
@export var cong_grupo := 5 ## lo que aguanta cada uno de los cinco grupos de forúnculos: dos tiros del FAL
@export var cong_punteria := 13.0 ## a cuánto de un forúnculo tiene que pasar el tiro para darle
@export var cong_llega := 126.0 ## hasta dónde alcanzan las manos
@export var cong_paso := 24.7 ## lo que avanza por segundo: con otro número, patina
@export var cong_pausa := Vector2(1.1, 1.9)
@export var cong_acompanado := 1.0 ## cuánto más espera mientras andan los que se le despegaron
@export var cong_mazazo := 2
@export var cong_revolea := 170.0 ## con cuánto envión sale el que se lo come
@export var cong_suelta := 0.62 ## con qué parte de la vida se le despegan los tres
@export var cong_cargador := 8 ## las balas que hay al lado de la planilla
@export var cong_balas := 12 ## con cuántas del FAL se vuelve a empezar la pelea, como mínimo
@export var cong_suelto_vida := Vector2i(2, 3) ## los que se arrastran y el que camina
@export var cong_suelto_paso := Vector2(24, 36)
@export var cong_suelto_llega := 27.0

@export_group("Tunuyán")
@export var tunuyan_llega := 6 ## cartuchos con los que baja, como mínimo
@export var tunuyan_cartuchos := 6 ## y los que le dan los vecinos al irse
@export var caballo_paso := 48.0 ## con la palanca apenas corrida
@export var caballo_trote := 108.0 ## y a la mitad
@export var caballo_max := 214.0 ## al galope
@export var caballo_acelera := 125.0
@export var caballo_afloja := 85.0 ## si se suelta la palanca, se va parando
@export var caballo_frena := 300.0 ## la palanca para el otro lado: se sienta y resbala
@export var caballo_vuelta := 0.62 ## lo que tarda en dar la media vuelta
@export var caballo_ancho := 62.0 ## para arriba y para abajo de la palanca: a lo ancho del camino
@export var caballo_vuelta_ancho := 15.0 ## cuánto se abre hacia la cámara o hacia el fondo
@export var caballo_manos := 46.0 ## hasta dónde llega cuando se levanta de manos
@export var caballo_salta := 177.0 ## con el peso de abajo sube 32 píxeles: un metro treinta
@export var caballo_pesa := 490.0
@export var caballo_pisa := 128.0 ## desde qué velocidad se los lleva puestos
@export var caballo_espera := 0.9 ## entre un tiro y otro
@export var caballo_muerden := 1.3 ## cada cuánto muerden si lo alcanzan
@export var manada_vel := 168.0 ## la de la plaza, si se despierta: más que el trote, menos que el galope
@export var manada_pierde := 620.0 ## a qué distancia la deja atrás
@export var manada_tiro := 700.0 ## desde dónde oye un tiro
@export var tunuyan_puestero := 6 ## los cartuchos que le tira el del techo
@export var tunuyan_carro := 6 ## y los del carro de la plaza
@export var tarde_dura := 175.0 ## segundos de luz para juntar todo
@export var brazos_vel := 1.15 ## cuánto camina con algo en brazos
@export var tabla_tarda := 1.9
@export var vecino_clava := 30.0 ## cada cuánto clava una él
@export var caballo_se_asusta: Array[float] = [3.0, 19.0, 34.0, 52.0, 68.0] ## a la noche, en qué segundos grita el caballo en el corral
@export var manada_dura := 78.0 ## la noche
@export var casa_aguanta := 13.0 ## segundos que aguanta una entrada sin tapar
@export var casa_tabla := 9.0 ## y lo que suma cada tabla
@export var casa_cada := 5.2
@export var casa_juntos := 4
@export var fuego_dura := 36.0
@export var sin_fuego := 1.6 ## a oscuras empujan más fuerte

@export_group("Portada")
@export var portada_vaiven := 62.0 ## cuánto se mueve sola la cámara
@export var portada_mouse := 46.0 ## y cuánto sigue al mouse
@export var portada_viaje := 1.7 ## segundos de un viaje entre escenas
@export var portada_entrada := 2.9 ## y del de NUEVA PARTIDA
@export var portada_lluvia := 460 ## gotas
@export var portada_viento := 0.16
@export var noche_vol := 0.62 ## el fondo de noche, debajo de la música
@export var noche_baja := Vector2(0.14, 0.55) ## con la música a este nivel, el fondo baja esta parte

@export_group("Luz")
@export var ambiente := Vector3(0.06, 0.066, 0.108)
@export var cielo := Vector3(0.018, 0.021, 0.038)
@export var luna_color := Vector3(0.5, 0.64, 1.05)
@export var luna_dir := Vector3(-34, 80, -150)
## Las técnicas de las calles del centro (tecnicas.gd): cuánto se aclaran los frentes para que no pierdan detalle y cuánto oscurecen los rincones.
@export var fachadas_claras := 0.25
@export var oclusion := 0.7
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

@export_group("Neblina")
## De noche, en las calles y adentro de los lugares de los Caps. 5 a 7.
@export var neblina_calle := 0.0034 ## la que flota cerca del piso
@export var neblina_lejos := 0.0026 ## cuánto se come lo que está lejos
@export var lluvia_vol := 0.45 ## la grabación de Cris, afuera: la campana y los golpes se tienen que oír por encima
@export var lluvia_adentro := 0.16
@export var neblina_faroles := 0.034 ## cuánto se ve en el aire el cono de cada farol
@export var neblina_adentro := 0.0018
@export var salpica := 1.0 ## cuánto se ve la lluvia al pegar en el piso

@export_group("Escalera")
@export var escalera_camina := 34.0 ## píxeles por segundo en los palieres
@export var escalera_pasos := 2.6 ## pisadas por segundo en los tramos
@export var escalera_ambiente := Vector3(0.075, 0.08, 0.125)

@export_group("Cámara")
@export var ojo_y := 84.0
@export var sigue := 0.4
@export var deriva := 5.0
@export var mira := 14.0
