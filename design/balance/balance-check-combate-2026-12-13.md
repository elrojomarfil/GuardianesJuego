# Balance Check: combate y supervivencia (nivel 1, Valle de Uco)

Hecho con la skill `/balance-check` de la plantilla Claude Code Game Studios, sobre `index.html` (bloque `CFG`).
Nota: la skill quiso leer la configuración del proyecto (`resolve_config`) con un comando de shell y no se pudo
ejecutar en esta sesión (carpeta no confiada); se usaron los valores por defecto. Eso no cambia los números de abajo.

## Fuentes leídas
- `index.html` → `CFG` (jugador, combo, escopeta, poseídos, zonas de disparo, Ente, agua, agarre, cartuchos).
- `design/registry/entities.yaml` → vacío (sin valores objetivo).
- `design/gdd/` → no existe (el proyecto trabaja en modo mínimo; el diseño está en `design/game-brief.md`, que no fija números).
- `data/` y `assets/data/` → no existen (los valores viven en `CFG`).

## Resumen: CONCERNS (hay cosas para ajustar; ninguna rompe el juego)
Además, la comparación contra objetivos queda **NOT ASSESSED — NO DATA**: no hay rangos escritos en ningún
documento. Para tenerlos hay que correr `/design-system` (o anotarlos en el brief).

## Números que salen del CFG
| Cosa | Cuenta | Resultado |
|---|---|---|
| Combo a mano (piña 1 + gancho 1 + patada 2) | 4 de daño en 1,05 s si conecta todo | ~3,8 de daño por segundo |
| Poseído viñatero (3), mujer (2), gordo (6) a las piñas | combo completo | 0,6 s / 0,3 s / 1,6 s |
| Escopeta de cerca | 3 de daño (los 5 perdigones cuentan como un solo impacto) | viñatero y mujer en 1 tiro, gordo en 2 |
| Tiro en la cabeza | mata siempre | 1 tiro a cualquier poseído |
| Cartuchos | 15 (casa) + 8 (caja antes del Ente) + 5 de yapa al revivir | 23 a 33 |
| Poseídos del nivel | 9 | ~9 tiros si se apunta a la cabeza |
| Ente: 24 de vida | ojo 6 de cerca / 4,5 de lejos, cuerpo 1, ola 13 | con la ola: 2 tiros al ojo. Sin la ola: 4 tiros al ojo |
| Jugador | 6 corazones × 3 vidas | 18 golpes para perder todo |
| Agarre | mordida 1 cada 1,05 s (la primera a los 0,6 s); se suelta con 2/3/5 toques | casi nunca muerde más de una vez |

## Estrategias que dominan
1. **Tiro a la cabeza para todo.** Mata de un tiro a cualquier poseído y sobran cartuchos (23 para 9 enemigos y un jefe
   que cae con 2 a 4 tiros al ojo). Los puños, el agarre y las piernas pierden sentido: no hace falta ahorrar.
2. **El ojo del Ente después de la ola.** Ola (13) + 2 tiros de cerca al ojo (12) = 25: la pelea dura segundos si
   abriste las compuertas. Está bien que el agua premie, pero hoy el jefe casi no llega a mostrar sus ataques.
3. **Morir da cartuchos.** Revivir te deja con al menos 5. Con 3 vidas no es infinito, pero morir a propósito
   frente al Ente sale barato.

## Recomendaciones
| Prioridad | Tema | Cambio sugerido | Efecto |
|---|---|---|---|
| Alta | Sobran cartuchos | Caja de antes del Ente de 8 → 4; escopeta de 15 → 12 | Hay que elegir cuándo tirar y cuándo pelear a mano |
| Alta | Ente muy corto con la ola | Ojo 6 → 4 de cerca (3 de lejos), o ola 13 → 10 | La pelea dura 3 o 4 ataques del Ente; la ola sigue siendo la gran ayuda |
| Media | Cabeza siempre mata | Al gordo, la cabeza solo lo mata de cerca (de lejos le saca 3) | El gordo sigue siendo "el duro" |
| Media | Cartuchos al revivir | 5 → 3, o solo si tenés 0 | Morir no conviene |
| Baja | Agarre fácil | Desgaste del forcejeo 0,8 → 1,4 por segundo | Hay que tocar rápido de verdad, sobre todo con el gordo |
| Baja | Un solo botiquín | Cura 3 de 6: está bien; agregar otro en la casa 3 cuando se abra | — |

## Valores sin rango escrito (no se juzgan)
`player.hp 6`, `vidas 3`, `combo`, `shotgun.*`, `tipos.*`, `zonas.*`, `ente.*`, `agua.*`, `agarre.*`, `cajaCartuchos`.
Ninguno tiene un objetivo escrito; los cambios de arriba son una propuesta para jugar y decidir.

Re-correr `/balance-check` después de los ajustes.
