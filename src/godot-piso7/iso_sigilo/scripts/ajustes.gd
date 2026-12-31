class_name IsoSAjustes
## Los números de la muestra de sigilo. Metros, segundos y radianes. Los de la pelea siguen en iso_cap5/scripts/ajustes.gd.

# Lo que ven
const VE := 12.0 ## hasta dónde ven a uno parado, bien iluminado
const OSCURO := 0.5 ## qué parte de eso queda sin ninguna luz cerca
const AGACHADO := 0.5 ## y qué parte, agachado
const EN_EL_PASTO := 0.4 ## agachado en pasto alto
const ABRE := 0.95 ## para cada lado de adonde mira la cabeza
const DE_REOJO := 1.5 ## hasta acá, un poco
const ALTO_AGACHADO := 0.8 ## lo que tapa a uno agachado: un auto sí, un cordón no
const VE_HORDA := 30.0 ## los que vienen en horda: ya saben que está
const CON_EL_PERRO := 0.45 ## qué parte ven los que están encima del perro
const LUZ_CADA := 0.15

# Lo que oyen
const RUIDO_VIDRIO := 7.5 ## pisar vidrios
const RUIDO_VIDRIO_AGACHADO := 3.0
const RUIDO_BOTELLA := 16.0
const RUIDO_AHORCA := 2.6
const PARED := 0.6 ## cuánto baja un ruido con algo en el medio
const VAN := 3 ## cuántos van a mirar; los demás se quedan mirando para ese lado
const CONTAGIA := 7.0 ## hasta dónde oyen el quejido del que vio a alguien

# Cómo reaccionan
const ATENTO := Vector2(0.5, 1.2) ## cuánto tarda en ir desde que oyó
const REGISTRA := 2 ## cuántos lugares más mira antes de calmarse
const OLVIDA := 6.0

# Cómo se mueven
const GIRA := 1.5 ## radianes por segundo, sin apuro
const GIRA_SIGUE := 2.9
const CABEZA := 1.2 ## cuánto puede girar la cabeza
const CORREN := 0.3 ## de cada diez, cuántos corren
const RENGOS := 0.35 ## y cuántos renguean
const TROPIEZA := 0.6 ## la chance al pisar un cuerpo; en un cordón, la cuarta parte
const SE_CAE := 0.3 ## de los que tropiezan

# Lo que hace Tomero
const POR_ATRAS := 1.6 ## desde dónde lo puede agarrar
const AHORCA := 2.0
const CONO_DURA := 2.8 ## cuánto se muestra lo que ve uno, al aparecer
const LANZA_LEJOS := 11.0
const ALARMA := 16.0
