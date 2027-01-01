class_name Iso7Ajustes
## Los números del Cap. 7 en vista isométrica. Lo que no está acá sale de Iso6Ajustes (Josefa) y de Iso5Ajustes (Tomero). Metros, segundos y metros por segundo.

# Los dos autos
const AUTO_VEL := 7.5
const AUTO_ACELERA := 2.6
const AUTO_FRENA := 4.2
const AUTO_ENTRE := 9.0 ## cuánto más atrás va el segundo
const ALBA := 0.5 ## cuánto amaneció en la parte de Josefa: 0 noche, 1 día

# Los drones
const TANDAS := [2, 2, 3] ## cuántos bajan cada vez
const DRON_VIDA := 7.0
const DRON_VEL := 4.2 ## dando vueltas
const DRON_RADIO := 5.2
const DRON_ALTO := 2.9
const DRON_CADA := Vector2(1.6, 3.4) ## entre un ataque y otro
const DRON_APUNTA := 1.05 ## cuánto avisa antes del rayo
const DRON_ACIERTA := 0.95 ## a cuánto del centro de la luz lastima
const DRON_BAJA := 7.5 ## la velocidad con que se tira encima
const DRON_ALCANCE_MANO := 2.4 ## más arriba que esto, la barreta no llega
const DRON_A_ELLA := 0.45 ## de cada diez veces, cuántas va por Josefa
const CAJA38 := 12 ## las balas que le alcanza la voluntaria

# Los voluntarios con Josefa. Las armas son las de IsoSAjustes.ARMAS
const V_VOLANDO := 0.8 ## a un dron que vuela le aciertan menos: esto multiplica la puntería
const V_ESQUIVA := 0.6 ## de las veces que la luz roja les cae encima, cuántas se corren
const V_LEJOS := 4.0 ## cuánto se alejan del punto entre el auto y Josefa
const V_POCAS38 := 3 ## con estas o menos, la voluntaria le lleva balas a Josefa
const V_LE_DA := 6
const V_VECES := 3 ## y cuántas veces puede

# La luz que se la lleva
const LUZ_BAJA := 2.0 ## lo que tarda en llegar
const LUZ_TARDA := 4.2 ## lo que tarda en recorrerla de los pies a la cabeza

## Dónde está el modelo de alguien: el del capítulo, o el del 6 o el del 5.
static func modelo(cual: String, primero := "") -> String:
	for c in [primero, "iso_cap7", "iso_cap6", "iso_cap5"]: if c != "": var r := "res://%s/modelos/%s.glb" % [c, cual]; if ResourceLoader.exists(r): return r
	return ""

# Tomero y Clara
const CLARA_PASO := 1.9 ## va herida: lo más rápido que puede
const CLARA_ESCAPA := 2.5 ## y cuando corren
const HORDA_HAY := Vector2(3, 11) ## en el quinto: cuántos hay a la vez, al principio y al final
const HORDA_CRECE := 26.0
const HORDA_CADA := Vector2(2.4, 0.9)
const HORDA_DURA := Vector2(24.0, 48.0) ## lo que hay que aguantar, como poco y como mucho, hasta que suena la campana
const FRAILE := {"vida": 13.0, "vel": 1.05, "corre": 2.1}
const PUERTA_TARDA := 20.0 ## lo que tardan los vecinos en abrir
