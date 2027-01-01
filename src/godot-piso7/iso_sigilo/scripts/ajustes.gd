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

# Los voluntarios (scripts/voluntario.gd). Las armas: cuántas entran, cuántas llevan de más, a qué distancia les gusta tirar y hasta dónde llegan, cada cuánto tiran,
# qué parte de los tiros da en el blanco (de cerca y de lejos), cuánto hace cada uno (de cerca y de lejos), cuánto tardan en cargar y hasta dónde se oye.
const ARMAS := {
	"voluntaria": {"arma": "revolver", "entran": 6, "lleva": 12, "comodo": 5.0, "llega": 10.0, "cada": 1.35, "da": Vector2(0.85, 0.5), "danio": Vector2(2.0, 1.6), "carga": 1.9, "ruido": 10.0, "suena": "revolver"},
	"chofer": {"arma": "escopeta", "entran": 4, "lleva": 8, "comodo": 4.0, "llega": 8.0, "cada": 2.3, "da": Vector2(0.92, 0.6), "danio": Vector2(5.0, 1.6), "carga": 2.4, "ruido": 12.0, "suena": "escopeta"},
	"pibe": {"arma": "carabina", "entran": 8, "lleva": 16, "comodo": 7.5, "llega": 14.0, "cada": 1.5, "da": Vector2(0.8, 0.6), "danio": Vector2(1.4, 1.2), "carga": 2.2, "ruido": 8.0, "suena": "pistola"},
	"soldado": {"arma": "fal", "entran": 8, "lleva": 16, "comodo": 8.0, "llega": 15.0, "cada": 2.3, "da": Vector2(0.85, 0.7), "danio": Vector2(2.2, 2.2), "carga": 1.9, "ruido": 12.0, "suena": "fal"},
}
const V_PIENSA := Vector2(0.28, 0.45) ## cada cuánto vuelven a decidir
const V_ATENTOS := 15.0 ## hasta dónde le prestan atención a un zombie despierto
const V_LEJOS := 7.0 ## cuánto se alejan de Tomero para buscar un buen lugar
const V_CERCA := 1.5 ## a esta distancia pegan en vez de tirar
const V_AGARRAN := 0.35 ## de los manotazos que reciben, cuántos terminan en agarre
const V_ZAFA := 4.5 ## si nadie los ayuda, cuánto tardan en soltarse solos
const V_AYUDA := 14.0 ## desde dónde van a ayudar a uno que tienen agarrado
const V_REACCIONA := 0.7 ## y cuánto tardan en darse cuenta
const V_HERIDO := 6.0 ## después de tres golpes se quedan atrás este rato
const V_CALLADOS := 20.0 ## con Tomero agachado y alguno sin enterarse a esta distancia, no tiran: van a mano
const V_HABLA := 2.4 ## lo mínimo entre una frase y otra, entre todos
const V_REPITE := 14.0 ## y para decir lo mismo de nuevo
const V_REPARTE := 12 ## si a Tomero le quedan menos cartuchos que estos, le alcanzan los que encuentran

# Los de los cajones de la morgue (Cap. 5)
const CAJON_VIDA := 4.5 ## menos que los de la calle: salen a los tirones y de a uno
const CAJON_BRAZOS := [3.4, 6.6, 10.0] ## cuánto están los brazos solos, tanteando, antes de que salga cada uno
const CAJON_OTROS := 0.34 ## con qué parte de la vida del jefe se abren los otros tres
