class_name IsoNAjustes
## Los números de la misión de la nave. Los de Tomero, las armas y los poseídos son los del Cap. 5 (iso_cap5/scripts/ajustes.gd).

const GIRO := 45.0 ## la ruta sube hacia la derecha de la pantalla
const ANCHA := 1.25 ## cuánto se abre la cámara manejando

# La camioneta
const ACELERA := 5.6
const FRENA := 9.0
const TOPE := 9.8
const TOPE_HONDA := 4.0 ## fuera de la huella
const AGARRA := 2.6 ## cuánto tarda en enderezarse: menos, más patina
const GIRA := 1.55
const AGUANTE := 10.0
const ATROPELLA := 4.0 ## a qué velocidad los voltea
const TIRA_CADA := 0.42
const TIRA_LEJOS := 17.0

# A pie
const COPOS := 11000 ## los que hay en la tormenta; al principio se ve una mínima parte
const FAROL := 6.5 ## hasta dónde alumbra el farol
const VIENEN := Vector2(4.5, 8.0) ## en el viento blanco, cada cuántos segundos sale otro
const VIENEN_HASTA := 5 ## cuántos a la vez
const HONDA_FRENA := 0.40 ## cuánto más lento se va en la nieve honda
const DESPIERTA := 5.5 ## a cuántos metros se levantan los congelados
const VIDA_HELADO := 0.8 ## más quebradizos
const VEL_HELADO := 0.85

# El dron
const DRON_ALTO := 7.0
const DRON_RADIO := 2.5 ## el redondel de luz
const DRON_VEL := 3.4
const DRON_TARDA := 0.75 ## segundos en la luz hasta que te descubre
const DRON_CADA := 2.4 ## entre descarga y descarga
