# Mendoza Invadida: Camino al portal (GuardianesJuego)

Juego de plataformas 2D en pixel art, situado en Mendoza. Esta carpeta usa la
plantilla Claude Code Game Studios (MIT, ver `CCGS-LICENSE`). Brief del juego:
`design/game-brief.md`. Idioma del proyecto: español rioplatense.

## Claude Code Game Studios -- Game Studio Agent Architecture

Indie game development managed through 49 coordinated Claude Code subagents.
Each agent owns a specific domain, enforcing separation of concerns and quality.

## Technology Stack

- **Engine**: Godot 4.8 (gráficos Compatibility, exportado a web) y Blender para los modelos y la luz calculada. La versión de reserva es Web (Canvas 2D y WebGL2, JavaScript sin bundler ni librerías)
- **Language**: GDScript (Godot 4.8): el juego entero vive en `src/godot-piso7/` y se publica ya exportado en `godot/`; `index.html`, en la raíz, solo lo carga y pone los botones de arriba. La versión anterior, en JavaScript, está entera en `js.html` (la clásica, en `clasico.html`)
- **Version Control**: Git with trunk-based development
- **Build System**: ninguno. Se publica tal cual con GitHub Pages; para probar en local: `python3 -m http.server` y abrir http://localhost:8000
- **Asset Pipeline**: personajes en `arte/personajes.px.js` (pxl: esqueleto con poses); el build genera `arte/out/personajes.png` + `.json`, que se copian a `arte/` (y el build imprime `MUZZLE`, que va en `js.html`). Ramírez mutado (Cap. 3) tiene paleta propia y va en su hoja aparte: `arte/mutado.px.js` → `arte/mutado.png` + `.json`. Los vecinos de la bajada del Cap. 4 (familia, Claudio, la rubia) van en `arte/vecinos.px.js` → `arte/vecinos.png` + `.json`; el build imprime `VECINOS_CEL`, que va en `js.html`. Los agarres de cada enemigo (la mujer se cuelga de la espalda, el gordo aprieta, Nélida tira de la muñeca) van en `arte/agarres.px.js` → `tools/arte/agarres.sh`; las fichas están en `CFG.agarre`. Música en `music/camino` y `music/ente`. `mendoza_pixel_pack/` es solo de `clasico.html`.
- **Render**: Canvas 2D a 216 px de alto + un shader WebGL (niebla, bloom, rayos de luna, reflejos). Calidad adaptable en el celu, sin grano.
- **2.5D (por defecto; `?2d` en la dirección lo apaga, y sin WebGL2 también se ve plano)**: `dos5d/motor.js` (WebGL2: ambientes modelados en 3D con texturas pixel art, luces y aire volumétrico), `dos5d/kit.js` (piezas compartidas) y un archivo por ambiente: `piso7/6/5/1.js`, `pb.js`, `escalera.js`, `piezas.js` (primera persona), `valle.js` (Caps. 1 y 2 a pie), `vuelo.js` y `portada.js` (el menú: el edificio Gómez, la Ciudad y los viajes de cámara a cada capítulo; el menú sigue siendo HTML en `js.html`; la cordillera, `arte/25/sierra-*.png`, sale de `tools/arte/cordillera.py`). La lógica del juego no cambia: el plano z=0 cae 1:1 sobre los píxeles del canvas, así que choques, mira y HUD son los de siempre. Una zona sin modelar se dibuja con el 2D. Los valores de ajuste están en `CFG.d25`.
- **Sprites del 2.5D**: `arte/25/*.png` y sus mapas de normales `*-n.png` salen de `arte/*.png` con `python3 tools/arte/sprites25.py` (numpy, scipy, Pillow). Si cambia una hoja de `arte/`, hay que volver a correrlo.
- **`godot/`**: el juego entero (portada y Caps. 1 a 11; del 5 en adelante existen solo acá) hecho en Godot 4.8 y Blender, ya exportado a web. Es el que se juega. Si el teléfono no tiene WebGL2 o Godot no arranca, y con `?js`, `?2d` o `?piso7=js` en la dirección, se abre `js.html`: la versión anterior, que se conserva y no se sigue cambiando salvo que Cris lo pida. El código, los modelos y las pruebas están en `src/godot-piso7/` (ver su README); los once capítulos y Tunuyán se juegan en vista isométrica (`iso_valle/`, `iso/`, `iso_edificio/`, `iso_cap5/`, `iso_cap6/`, `iso_cap7/`, `iso_cap8/`, `iso_nave/` (9), `iso_sueno/` (10) e `iso_nodriza/` (11), en `src/godot-piso7/`, cada una con su README; `iso_inventario/` les suma a todas menos la 10 el inventario, heredando de cada una); los Caps. 1 y 2 (`iso_valle/`), los pisos 6 y 5 de los Caps. 3 y 4 (`iso_edificio/`), la calle del Cap. 5 (`juego_cap5.gd`), la calle del Cap. 6 (`iso_cap6/`), Tunuyán (`iso/`, menos la noche), el Cap. 8, el Cap. 9 a pie, partes del Cap. 11 y la parte de Tomero del Cap. 7 (`iso_cap7/scripts/juego_tomero.gd`) se juegan con el sigilo y los zombies de `iso_sigilo/`; la portada sigue de costado, y la versión de costado de los Caps. 1 a 7 se abre con `?costado` (ahí el 7 es el de antes, con el cruce y el mecatrónico). Los nombres y el orden de los capítulos no se cambian (pedido de Cris). Se rehace con su `herramientas/exportar_web.sh` y se copia `salida/web/` acá. Los diálogos y muchos dibujos todavía salen de `js.html` y `arte/` con los exportadores: un cambio de texto de los Caps. 1 a 4 se hace en `LINES` de `js.html` y se vuelve a exportar; los del 5 en adelante están en `src/godot-piso7/datos/dialogos-cap5.json`, `dialogos-cap6.json`, `dialogos-cap7.json` y `dialogos-tunuyan.json` (la misión escondida, entre el 2 y el 3). Cada carpeta isométrica tiene su copia en `datos/`: el texto se cambia en los dos lados. Los Caps. 7 a 11 isométricos tienen sus textos solo en su `datos/dialogos.json`.
- **Lo que sigue en esta lista (Asset Pipeline, Render, 2.5D)** es de `js.html`; donde dice `index.html` ahora es `js.html`. De ahí salen también los personajes, la música y los sonidos que usa Godot.
- **`original/`**: copia congelada del juego de antes del 2.5D, para comparar. No se toca.

> **Note**: Engine-specialist agents exist for Godot, Unity, and Unreal with
> dedicated sub-specialists. Use the set matching your engine.

## Project Structure

@.claude/docs/directory-structure.md

## Engine Version Reference

<!-- ENGINE-REFERENCE-IMPORT: the line under this comment is engine-specific,
     and there is none until an engine is set. /setup-engine, the grow's record
     step and /project-settings (engine.name) write
     @docs/engine-reference/<engine>/VERSION.md here for the chosen engine. Skills
     that need the pinned version read that file on demand either way. -->
@docs/engine-reference/web/VERSION.md


## Technical Preferences

`project.yaml` at the repo root is the primary config store — engine, specialists,
naming, platform, performance, modes. Skills resolve it via `resolve_config`
(see `.claude/docs/config-resolution.md`).

`.claude/docs/technical-preferences.md` is the **legacy fallback**, read on demand
when a key is absent from `project.yaml`. It is not imported here: before
`/setup-engine` runs it is almost entirely `[TO BE CONFIGURED]` placeholders, and
after it runs `project.yaml` holds the real values.

## Coordination Rules

@.claude/docs/coordination-rules.md

## Collaboration Protocol

**User-driven collaboration, not autonomous execution.**
Every task follows: **Question -> Options -> Decision -> Draft -> Approval**

- Agents MUST ask "May I write this to [filepath]?" before using Write/Edit tools
  (exempt: `active.md` appends, agent memory, a subagent's new file at the path
  its orchestrating skill named; see `.claude/rules/agent-memory.md`)
- Agents MUST show drafts or summaries before requesting approval
- Multi-file changes require explicit approval for the full changeset
- No commits without user instruction
- A skipped or dismissed question is not an answer: act on nothing, re-ask in
  plain text and wait
- Started outside this file's folder? Warn first: hooks, deny rules and the
  ask-first mode load only when Claude Code starts here

See `docs/COLLABORATIVE-DESIGN-PRINCIPLE.md` for full protocol and examples.

> **First session?** Say "make me a game" (`/prototype`), or run `/start` to begin
> the guided onboarding flow.

## Coding Standards

@.claude/docs/coding-standards.md

## Context Management

Read `.claude/docs/context-management.md` on demand — it is a reference, not
session context. Two of its conventions are load-bearing and cited by name
elsewhere in the repo, so they are restated here rather than lost:

- **`production/session-state/active.md` is the session checkpoint.** The file is
  the memory, not the conversation. Read it first after any compaction, crash, or
  `/clear`.
- **Helpers in `.claude/scripts/` emit observations, never verdicts.** A script
  that scores or judges will eventually contradict a mode or override it cannot
  see. (Cited by `artifact-check.sh` and `adr-dep-graph.sh`.)
