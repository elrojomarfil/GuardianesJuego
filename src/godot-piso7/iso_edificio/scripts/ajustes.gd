class_name IsoEAjustes
## Los números para ajustar la muestra. Metros, segundos y metros por segundo. Los de la pelea salen del piso 7 publicado (scripts/ajustes.gd), pasados a metros.

const PPM := 26.0 ## píxeles por metro, los mismos de los personajes del juego
const ALTO := 190.0 ## alto del dibujo chico, más o menos: se redondea para que cada píxel sea un cuadrado entero
const ALTO_CELU := 200.0
const ANGULO := -48.0
const GIRO := 45.0
const VISTAS := [1.0, 1.45, 2.0] ## las tres de la lupa
const ACERCA := 0.4
const MOTAS := 70 ## el polvo que flota adelante de cada ventana
const BAJA := 0.32 ## a qué alto quedan las paredes que tapan

# Josefa
const CAMINA := 1.6
const CORRE := 3.4
const APUNTANDO := 0.95
const TROTA := 2.2 ## Josefa, si corre mientras apunta o tira
const VIDAS := 6
const BATERIA := 300.0 ## segundos
const TITILA := 0.2 ## por debajo de esto, la linterna titila
const LUZ_MIN := 0.3 ## y nunca alumbra menos que esto
const NOCHE := 0.42 ## lo que se distingue cerca de ella sin ninguna luz
const LINTERNA_MIN := 0.55

# La pistola
const BALAS := 15
const CARGADOR := 15
const ENTRE_TIROS := 0.36
const RECARGA := 1.2
const ALCANCE := 14.0
const ABRE := 1.6 ## grados para cada lado, apuntando un rato
const ABRE_MAL := 9.0
const AFINA := 0.7
const DANIO := 1.0
const DANIO_MAL := 1.6 ## si está mal parado
const CULATAZO := 0.6
const EMPUJON_LEJOS := 1.6

# Ramírez
const R_VIDA := 16.0
const R_PISO := 2.75
const R_TECHO := 2.15
const R_RENGO := 0.68 ## con poca vida
const R_ALCANZA := 1.35
const R_PAUSA := 1.15
const R_TRAS_EMPUJON := 0.8 ## lo que tarda en volver a entrar
const R_SUBE := 4.5 ## después de tanto en el piso, trepa
const R_ACECHA := 1.15 ## arriba de ella, antes de caer: el aviso
const R_DESCOLOCA := 1.1
const R_AGARRA := 0.4
const R_RENDIDO := 4.0
const R_OLVIDA := 3.2
const SIGNO := 1.1

# Los poseídos del 6
const POSEIDO := {
	"poseido": {"vida": 5.0, "vel": 1.05, "corre": 2.4, "agarre": "cuello", "agarra": 0.55, "ve": 7.0},
	"mujer": {"vida": 4.0, "vel": 1.25, "corre": 3.0, "agarre": "espalda", "agarra": 0.6, "ve": 7.0},
	"gordo": {"vida": 8.0, "vel": 0.85, "corre": 1.75, "agarre": "abrazo", "agarra": 0.7, "ve": 6.5},
	"esposa": {"vida": 3.5, "vel": 1.25, "corre": 3.0, "agarre": "espalda", "agarra": 0.65, "ve": 7.0, "duerme": "come", "siente": 1.9},
	"marido": {"vida": 4.5, "vel": 1.0, "corre": 2.2, "agarre": "cuello", "agarra": 0.55, "ve": 7.0, "duerme": "tirado", "siente": 2.3},
	"encargado": {"vida": 9.0, "vel": 0.95, "corre": 1.9, "agarre": "cuello", "agarra": 0.0, "ve": 9.0, "duro": true, "lejos": 1.35, "siente": 0.0},
	"viejita": {"vida": 6.0, "vel": 1.0, "corre": 2.3, "agarre": "muneca", "agarra": 0.65, "ve": 9.0},
}
# El sigilo (lo demás, en iso_sigilo/scripts/ajustes.gd)
const P_VE_MAS := 1.0 ## lo que se le suma a "ve" de cada uno: con la linterna de frente la ven desde donde la veían antes
const AGACHADA := 0.9 ## a cuánto camina
const TAPA := 0.4 ## lo que alumbra la linterna tapada con la mano
const LUZ_NADA := 0.08 ## cuánto se la ve en lo oscuro, de 0 a 1
const LUZ_LINTERNA := 0.8
const LUZ_TAPADA := 0.15
const LUZ_LUNA := 0.35
const LUZ_CHICA := 0.9 ## lo que suman las luces del lugar
const RUIDO_CORRE := 8.0
const RUIDO_CAMINA := 3.0
const RUIDO_AGACHADA := 0.9
const AGUA_CAMINA := 5.0
const AGUA_AGACHADA := 1.8
const PASO_OYE := 0.19 ## cuánto suma cada paso a lo que oyen
const SIENTE_AGACHADA := 0.45 ## por adelante, a cuánto de lo suyo la siente la que come
const SIENTE_ATRAS := 0.5 ## por atrás y agachada, tiene que tocarla
const P_OLVIDA := 6.0
const P_DUDA := 3.5
const P_DUDA_CAMINA := 0.7
const NELIDA_SIENTE := 2.45 ## a esta distancia se da vuelta
const TIRO_FIRME := 2.0 ## con la mira cerrada del todo, el tiro saca el doble
const BARRETAZO := 1.6
const BARRETA_LEJOS := 1.75
const AGUA := 2 ## cuánta vida da lo de la alacena de Hernán
const BOTIQUIN_NELIDA := 4
## Cómo agarra cada uno y cómo se zafa: a los toques, con la palanca a los lados, o tirando para atrás. cede: cuánto pierde por segundo.
const AGARRES := {
	"frente": {"grito": "¡SACÁTELO DE ENCIMA!", "pide": "toques", "toques": 6.0, "cede": 0.16, "muerde": 1.3, "ella": "agarrada"},
	"encima": {"grito": "¡SACUDITE!", "pide": "lados", "toques": 6.0, "cede": 0.16, "muerde": 1.3, "ella": "agarrada"},
	"cuello": {"grito": "¡SACÁTELO DE ENCIMA!", "pide": "toques", "toques": 5.0, "cede": 0.16, "muerde": 1.2, "ella": "agarrada"},
	"abrazo": {"grito": "¡TE ESTÁ APRETANDO!", "pide": "toques", "toques": 6.0, "cede": 0.2, "muerde": 1.5, "ella": "agarrada"},
	"espalda": {"grito": "¡SACUDITE, LA TENÉS EN LA ESPALDA!", "pide": "lados", "toques": 5.0, "cede": 0.14, "muerde": 1.3, "ella": "colgada"},
	"tobillo": {"grito": "¡TE ARRASTRA! ¡SACÁTELO DEL PIE!", "pide": "toques", "toques": 6.0, "cede": 0.16, "muerde": 99.0, "ella": "muneca"},
	"muneca": {"grito": "¡TIRÁ PARA ATRÁS! ¡TE TIENE DE LA MUÑECA!", "pide": "tiron", "toques": 5.0, "cede": 0.12, "muerde": 1.4, "ella": "muneca"},
}

# Lo del ascensor. Cada tiro de la pistola saca 1.
const M_VIDA := 13.0
const M_REHEN := 4.0 ## el tentáculo que tiene a Espe
const M_TENTACULO := 3.0
const M_DRENO := 7.0 ## cada cuánto la lastima mientras la tiene
const M_ALTO := Vector3(8.0, 2.0, 4.6) ## por dónde la sacude
const M_AMAGA := 1.0
const M_CLAVADO := 1.0 ## lo que queda trabado después de pegar
const M_CLAVADO_DOBLE := 2.0 ## y ahí se le saca el doble
const M_RADIO := 0.72
const M_VUELVE := 7.0 ## al rato le crece otro
const M_BARRE := 2.6 ## por el piso, a buscarle el pie
const M_BARRE_DURA := 3.2
const M_ARRASTRA := 1.05
const M_MUERDE := 1.2
const M_TIEMBLA := 2.6
const M_CAE := 1.1
const PB_BALAS := 26 ## con menos que esto no se llega a la planta baja

# El .38
const TAMBOR := 6
const REVOLVER_BALAS := 18
const REVOLVER_ESPERA := 0.5
const REVOLVER_DANIO := 1.5

# La escalera
const E_CAMINA := 1.9

# El piso 5
const R5_VIDA := 13.0
const R5_HUYE := 4.0 ## con esto o menos se escapa por el ducto
const AGUA_RUIDO := 15.0 ## hasta dónde se oye correr por el agua
const PAREJA_OTRO := 0.7 ## cuánto después se levanta el otro
const BALAS_5B := 20
const ALFAJOR := 2

# Espe
const E_VIDA := 3
const E_ANDA := 1.75
const E_CORRE := 3.7
const E_DETRAS := 0.95
const E_PELIGRO := 4.0
const E_CALMA := 1.4
const E_MORDIDA := 1.25
const E_SUELTA := 1.9 ## se suelta sola
const E_RESPIRO := 1.6 ## y un rato la dejan en paz
const E_PARALIZA := 0.6

# La bajada, del 5 a la planta baja
const B_CORRE := 2.9 ## lo que corren por la escalera
const B_VECINO := 3.9
const B_ESPE := 1.05 ## cuántos metros atrás viene Espe
const B_ANDA := 4.0 ## el cuadrúpedo por la pared
const B_AVISA := 0.75 ## lo que se queda agazapado antes de saltar
const B_SALTO := 0.42
const B_ERRO := 1.15 ## lo que tarda en levantarse si Josefa se corrió
const B_AGUANTA := [3, 4, 5] ## los tiros que hacen falta cada vez que la acorrala
const B_SUBE := 2.7 ## lo que tarda en subir el último tramo
const RUBIA_DURA := 3.5
const RUBIA_TIRON := 0.13
const RUBIA_CEDE := 0.3
