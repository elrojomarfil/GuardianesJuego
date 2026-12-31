class_name SuAjustes
## Los números del sueño. Metros, segundos y metros por segundo.

const PPM := 26.0 ## píxeles por metro, los de todo el juego
const ALTO := 360.0
const ALTO_CELU := 310.0
const CAMINA := 1.75
const CORRE := 4.3

# El blanco
const TREN_A := 58.0 ## cuántos metros anda antes de que aparezcan los rieles
const SILBATOS := [16.0, 38.0] ## a los cuántos metros se oye
const LEJOS_AL_EMPEZAR := 9.0 ## a cuánto vienen los otros pasos
const LEJOS_AL_FINAL := 2.6
const TARDA := 0.42 ## cuánto tardan en frenar después que ella

# El tren
const VEL_TREN := 11.0

# Las ruinas
const ARMA := 0.75 ## cuánto se arma por segundo caminando
const CAE := 1.25 ## y cuánto se cae por segundo quieta
const PASO := 0.78 ## qué tan armado tiene que estar un arco para cruzarlo

# La mesa
const MESA_MUDA := false ## sin las dos líneas (sin decidir)

# El Callao
const VIDAS := 5
const GOLPE_LEJOS := 2.3
const AVISO := 1.25 ## segundos entre la sombra en el suelo y el cañonazo
const RADIO := 1.7

# La casa del dibujo
const DIBUJO_VEL := 170.0 ## píxeles del dibujo por segundo
const DIBUJO_CERCA := 11.0
