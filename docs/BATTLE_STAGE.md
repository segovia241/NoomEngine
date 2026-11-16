# Escenario de combate

El escenario es la plantilla visual y sonora de todos los combates, individuales, dobles y
triples: fondo, suelos, música y cámara. Viaja en cada proyecto que crea Nova. En el proyecto
se pueden editar los escenarios que trae y crear otros nuevos.

## Clases (addons/nova_battle/stage/)

| Clase | Qué es |
|---|---|
| `BattleBackdrop` (Resource) | Los 3 sprites: `background` (fondo), `player_base` (suelo del jugador) y `enemy_base` (suelo del rival), con desplazamientos opcionales y `mirror_edges` |
| `BattleStage` (Resource) | El escenario: `backdrop` (un `BattleBackdrop`), `music`, `music_volume_db`, `camera_enabled` y `camera` (ajustes) |
| `BattleCameraSettings` (Resource) | Ajuste fino de la cámara: zooms de cada encuadre, tiempos, curva y balanceo en reposo |
| `BattleStageView` (Node2D, `@tool`) | Dibuja un `BattleStage`, coloca a los Pokémon por puesto, toca la música y mueve la cámara. En el editor se ve al momento |
| `BattleCamera` (Node) | La cámara dinámica; la crea `BattleStageView` (`view.camera`) |

## En el proyecto generado

| Ruta | Qué es |
|---|---|
| `data/battle_stages/<id>.tres` | Los escenarios (51 de Essentials). El id es el nombre del archivo |
| `data/battle_backdrops/<id>.tres` | Fondo + suelos de cada escenario (se pueden reutilizar en varios) |
| `graphics/battlebacks/` | `<n>_bg.png` (512×288), `<n>_base0.png` (jugador, 512×64), `<n>_base1.png` (rival, 256×128) |
| `audio/bgm/battle_wild.ogg`, `battle_trainer.ogg` | Música de combate (los del Alto Mando y Campeón usan la de entrenador) |
| `graphics/pokemon/front/`, `back/` | Sprites por id de Showdown (`pikachu.png`). La plantilla trae 6 de muestra; sin sprite se dibuja una silueta con el nombre |
| `data/battle/pokemon_metrics.json` | Desplazamientos de los sprites (`PBS/pokemon_metrics.txt` de Essentials) |
| `scenes/battle/battle_stage_preview.tscn` | Vista previa sin combate (F6) |
| `scenes/battle/battle_scene.tscn` | El combate de la plantilla, ya dibujado sobre el escenario |

### Ver un escenario sin combate
Abrir `scenes/battle/battle_stage_preview.tscn` y pulsar F6. Controles:
- ←/→: cambiar de escenario.
- ↑/↓: individual, dobles o triples.
- A: ataque de ejemplo.
- B: plano general.
- Select: activar o desactivar la cámara.
- Start: música.

En el editor, el nodo `Stage` enseña el escenario sin ejecutar nada.

### Mover elementos con el editor
Todo lo visual del combate son nodos de `scenes/battle/battle_scene.tscn` (y del escenario en
`battle_stage_preview.tscn`). Se seleccionan en el árbol de la escena y se mueven con el ratón o
con el inspector, sin tocar código.

| Nodo | Qué mueve |
|---|---|
| `Stage/World/PlayerSpot` (Marker2D) | El suelo del jugador y sus Pokémon (centro de abajo) |
| `Stage/World/FoeSpot` (Marker2D) | El suelo del rival y sus Pokémon (centro) |
| `Stage/World/Background` | El fondo (su textura la pone el escenario) |
| `Hud/FoeDataBox`, `Hud/PlayerDataBox` | Cuadros de PS (`scenes/battle/battle_databox.tscn`: estilos, colores de la barra, PS en número o en %) |
| `Hud/BottomBar` | La franja de abajo |
| `Hud/MessageBox` / `MessageLabel` | Caja de mensajes |
| `Hud/CommandPanel` / `CommandItems` | Acciones (LUCHAR, MOCHILA…) y movimientos. Las etiquetas de ejemplo se sustituyen al jugar |
| `Hud/PartyPanel` / `PartyItems` | Elegir Pokémon del equipo |

- **Siluetas en el editor:** en cada puesto se ven siluetas de ejemplo
  (`BattleStageView.editor_preview`). Siguen a los marcadores al moverlos, y
  `player_side_size`/`foe_side_size` enseñan los puestos de dobles y triples.
- **Suelos:** si se mueve un suelo (`PlayerBase`, `EnemyBase`) en vez de su marcador, la
  posición vuelve a calcularse al cambiar de escenario. Para ajustar un suelo concreto, usa los
  offsets del `BattleBackdrop`.
- **Camera:** solo desplaza `World`; los nodos de `Hud` no se mueven.
- **Si la escena no tiene `World`:** se crea por código en las posiciones de Essentials.
- **Menús en el inspector:** fuente, colores y marca del cursor se cambian en `BattleScene`,
  grupo *Menús*.

### Crear un escenario nuevo
1. Poner las imágenes en `graphics/battlebacks/`.
2. En el FileSystem, en `data/battle_stages/`, hacer clic derecho > Create New > Resource >
   **BattleStage**.
3. En el inspector, en `Backdrop`, elegir New BattleBackdrop y arrastrar el fondo y los dos
   suelos. Para reutilizar uno, cargar un `.tres` de `data/battle_backdrops/`.
4. Elegir la música.

Para usarlo en un combate, hay tres formas: `GameState.battle_stage_id = "mi_escenario"` antes
de abrir el combate (por ejemplo, desde el mapa), la propiedad `stage` de la escena de combate o
`BattleStage.load_id("mi_escenario")` desde código.

### Desactivar la cámara
Basta con que una de estas tres opciones esté apagada:
- **Todo el proyecto:** Project Settings > `nova_battle/camera/enabled`.
- **Un escenario:** `BattleStage.camera_enabled`.
- **Una escena:** `BattleStageView.camera_enabled`.

Con la cámara apagada, el encuadre se queda siempre en el normal.

## Secuencia del combate
`scripts/battle/battle_scene.gd` convierte el registro de Showdown en una cola de pasos (mensajes y
animaciones) y espera a que acabe cada uno antes del siguiente. El orden sale de pokeemerald
(`BattleScript_HitFromAtkAnimation`, `BattleScript_FaintTarget`), Essentials
(`pbHitAndHPLossAnimation`, `Animation::BattlerDamage` y `BattlerFaint`) y B2W2
(`btlv_scu.c`, `btlv_effect.c`, `effects/010.s`).

**Ataque que hace daño:**
1. «¡X usó Y!» (el nombre del movimiento sale de `data/text/moves_es.json`).
2. La cámara va al atacante, que hace una embestida, y luego al objetivo (`camera.attack_in`).
3. **Golpe:** suena el golpe según la eficacia (normal, supereficaz o poco eficaz) y el objetivo
   parpadea. El color del parpadeo depende del ataque, como en B2W2: oscuro si es físico y claro
   si es especial.
4. A la vez baja la barra de PS: unos 0,8 s para la barra entera, con un mínimo de 0,25 s y un
   máximo de 1 s. Se espera a que acaben el golpe y la barra.
5. La cámara vuelve al encuadre normal.
6. «¡Un golpe crítico!», y después «¡Es supereficaz!» o «Es poco eficaz...». Showdown escribe
   estas líneas antes del daño; la escena las guarda y las enseña después de la barra.

**Debilitado:**
1. El grito de la especie, más grave (75 %) si no tiene uno propio `_faint`.
2. El sonido de debilitado.
3. El Pokémon se hunde bajo su suelo, recortado y desvaneciéndose, y su cuadro de PS se va.
4. «¡X se debilitó!».

**Otros pasos:**
- **Daño residual** (veneno, retroceso…): parpadeo corto y barra.
- **Curación:** sonido y barra que sube.
- **Características:** sonido de subir o bajar.
- **Cambio de Pokémon:** el anterior se retira con sonido, sale el nuevo y se oye su grito.

**Bloques `|split|`:** Showdown manda una línea privada (PS exactos) y otra pública (%). Solo se
usa la privada, para no aplicar dos veces cada salida o golpe.

**Sonidos:** en `audio/sfx/battle/` y asignados en el inspector de `BattleScene` (grupo
*Sonidos*). Los gritos van en `audio/cries/<id>.ogg` y `<id>_faint.ogg`. Los tiempos se cambian en
el grupo *Secuencia*. Para regenerarlos desde Essentials:
`python3 tools/battle/build_battle_audio.py`; con `--all`, copia todos los gritos (~19 MB).

## Posiciones (las de Essentials)
Las coordenadas son las de la escena de combate de Essentials: fondo de 512×288, punto del
jugador en (128, 304) y del rival en (384, 176). Son las posiciones por defecto de los
marcadores `PlayerSpot` y `FoeSpot`; los puestos de dobles y triples se suman a ellos.
- El suelo del jugador se coloca por su borde de abajo; el del rival, por su centro.
- Cada Pokémon se coloca por su centro de abajo, más sus métricas ×2.
- Puestos: los pares son del jugador y los impares del rival. Desplazamientos:
  - dobles: `[-48,0] [48,0] [32,16] [-32,-16]`
  - triples: `[-80,0] [80,0] [0,8] [0,-8] [80,16] [-80,-16]`
- Orden de dibujo: el de `BattlerSprite.pbSetPosition`.

## La cámara (estilo Black 2 / White 2)
No es una cámara libre: trabaja con encuadres y transiciones que lanzan los eventos del combate.
- **Encuadre normal**, al elegir acción:
  - escala 1:1, con los píxeles exactos;
  - el borde de abajo del fondo queda justo encima de la caja de mensajes;
  - los lados se completan con el fondo reflejado.
  - Con `base_zoom = 1.25` el fondo ocupa los 640 px de ancho, pero corta el cielo.
- **Presentación** (`intro()`): empieza cerca del rival y se abre al encuadre normal.
- **Ataque** (`attack(usuario, objetivo, spread)`): se acerca al atacante, mantiene, pasa al
  objetivo y vuelve. Si el ataque es a varios (`[spread]`) o no tiene objetivo, pasa al plano
  general.
- **Plano general** (`wide()`) y **acercarse a un puesto** (`focus(puesto)`).
- Al abrir el menú de acción o el de equipo, vuelve al encuadre normal (`reset()`).
- Nunca enseña nada fuera del fondo ni de sus reflejos (`clamp_center`).

Solo mueve el contenido del escenario (`view.world`); los menús no se mueven. El balanceo en
reposo viene apagado (`idle_sway = 0`), porque no está confirmado que B2W2 lo tenga.

## Regenerar desde Essentials
`python3 tools/battle/build_battle_stages.py [ruta de Essentials]` (por defecto
`../LA BASE DE SKY`). Después, volver a generar la plantilla:
`godot --headless --editor --path . --script res://tools/battle/build_template.gd`.

Prueba: `tests/test_battle_stage.tscn`. Crea un proyecto nuevo y comprueba:
- los escenarios, las posiciones y la vista previa;
- la cámara: que se mueve, que vuelve al encuadre normal y que se puede desactivar;
- crear un escenario nuevo y usarlo en el combate.
