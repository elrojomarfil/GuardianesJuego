class_name Iso6Ajustes
## Los números para ajustar la muestra. Metros, segundos y metros por segundo.

const PPM := 26.0 ## píxeles por metro, los mismos de los personajes del juego
const ALTO := 360.0 ## alto del dibujo chico, más o menos: se redondea para que cada píxel sea un cuadrado entero
const ALTO_CELU := 310.0 ## en el teléfono, un poco más de cerca
const ALTO_DENTRO := 240.0 ## adentro de la iglesia, más cerrado
const BAJA := 0.32 ## a qué alto quedan las paredes que tapan
const ANGULO := -48.0 ## cuánto mira para abajo la cámara
const GIRO := 45.0
const ASOL := Vector3(0.72, 0.62, 0.34) ## dónde está la luna: recién salida, al este. Si cambia, cambiarlo en herramientas/calles.py
const NOCHE_LUZ := {"sol": Color("b4c4ec"), "fuerza": 0.70, "sombra": Color("5a6490"), "sombra_fuerza": 0.62, "aire": Color("6484d0"), "bruma": Color("1c2644"), "rayos": 0.10, "niebla": 0.22}

const VISTAS := [1.0, 1.45, 2.0] ## las tres de la lupa: cuánto más grande se ve todo. Se redondea para que cada píxel siga siendo un cuadrado entero
const ACERCA := 0.4 ## segundos que tarda cada paso

# Josefa a pie
const CAMINA := 1.75
const CORRE := 3.7
const APUNTANDO := 1.05
const TROTA := 2.2 ## Josefa, si corre mientras apunta o tira
const AGACHADA := 0.9 ## a cuánto camina agachada
const VIDAS := 6
const BOTIQUIN := 3 ## cuánto cura uno

# La pistola y el .38
const BALAS := 15 ## las que entran en la pistola
const TAMBOR := 6
const SUELTAS := 9 ## con las que empieza, además de la pistola cargada
const SUELTAS38 := 6
const MINIMAS := 10 ## las de la pistola con las que se vuelve si la alcanzan
const MINIMAS38 := 8
const RUBIA := 14 ## las que da la rubia
const CAJONERA := 6 ## las del .38 que hay en la sacristía
const ENTRE_TIROS := 0.36
const REVOLVER_ESPERA := 0.5
const RECARGA := 1.2
const ALCANCE := 15.0
const ABRE := 1.6 ## grados para cada lado, apuntando un rato
const ABRE_MAL := 9.0
const AFINA := 0.7
const DANIO := 2.6
const TIRO_FIRME := 2.0 ## con la mira cerrada del todo, el tiro saca el doble
const REVOLVER_DANIO := 1.5
const RUIDO_TIRO := 34.0

# El sigilo, en la calle (lo demás, en iso_sigilo/scripts/ajustes.gd)
const LUZ_NADA := 0.12 ## cuánto se la ve de 0 a 1 donde no hay ningún farol, de noche
const LUZ_ALBA := 0.5 ## y cuánto más, cuando ya es de día
const LUZ_FAROL := 0.62 ## lo que suman los faroles
const RUIDO_CORRE := 9.0
const RUIDO_CAMINA := 3.6
const RUIDO_AGACHADA := 1.0
const LLUVIA_TAPA := 0.4 ## con la lluvia fuerte, qué parte de los pasos no se oye

# De cerca
const BARRETAZO := 3.6 ## y tira al piso
const BARRETA_LEJOS := 1.75
const EMPUJON_LEJOS := 1.6

# Los que van con Josefa y los que pelean en la nave
const SIGUEN_PEGA := 1.7
const SIGUEN_CADA := 1.5
const FRAILE_DANIO := 4.0
const ESPE_VIDAS := 4
const ESPE_SANA := 11.0 ## segundos sin que la toquen para recuperar uno
const ESPE_CORRE := 3.6

# La puerta principal y la horda: los números del Cap. 6 publicado (src/godot-piso7/scripts/ajustes.gd)
const BANCOS := 3
const BANCO_TARDA := 1.7
const AGUANTA := 10.0 ## segundos que aguanta la puerta sin nada, y cuántos suma cada banco
const AGUANTA_BANCO := 11.0
const SOSTIENE := 0.3 ## cuánto se recupera al sostenerla con el cuerpo
const CEDE := 0.1 ## y cuánto se gasta para siempre cada vez
const HORDA_DURA := 80.0 ## cuándo no se puede más
const HORDA_ROMPE := 0.55 ## a esta parte la puerta cede igual, por más que la sostengan
const HORDA_CADA := Vector2(3.4, 1.7)
const HORDA_JUNTOS := Vector2(4, 9)
const HORDA_ATRAS := 9 ## los que llenan la nave por atrás, sin llegar a pelear. En la publicada son 22, dibujados; acá son cuerpos enteros
const HORDA_ATRAS_CADA := 1.6
const HORDA_DEMORA := Vector2(16.0, 2.5) ## si no se va a la sacristía: cuándo empiezan a adelantarse los de atrás, y cada cuánto
const HERIDOS := [14.0, 21.0, 58.0] ## a los cuántos segundos dejan de quejarse los heridos, y cuándo se levanta cada uno
const TIRONES := 4
const SOGA_VUELVE := 1.3
const TIROS_FRAILE := [5, 6, 7, 8, 8] ## cuántos tiros de la pistola se oyeron ya antes de la primera campanada y con cada una: ocho, y nada más
const TIRO_TRAS_CAMPANA := 0.75
const CAMPANA_CADA := 3.0
const ANOCHECE := [0.35, 0.55, 0.7, 0.85] ## la hora al despertarse y con cada pregunta: 0 tarde, 1 noche

# Los poseídos
const ZOMBIE := {
	"poseido": {"vida": 7.0, "vel": 1.15, "corre": 2.5},
	"mujer": {"vida": 6.0, "vel": 1.25, "corre": 2.8},
	"gordo": {"vida": 12.0, "vel": 0.9, "corre": 1.7},
	"viejita": {"vida": 5.0, "vel": 0.8, "corre": 1.5},
	"marido": {"vida": 8.0, "vel": 1.1, "corre": 2.4},
	"esposa": {"vida": 6.0, "vel": 1.2, "corre": 2.7},
}
const VE := 11.0 ## hasta dónde ven, de frente
const VIENEN_CORREN := 0.6 ## de los que ya saben dónde está (la horda), cuántos corren
const AGARRE := 0.4 ## de cada diez manotazos, cuántos terminan en agarre
const AGARRE_SUELTA := 9.0 ## toques para zafarse
const AGARRE_MUERDE := 1.7
