# Shaders (acabado moderno del mapa)

Efectos que renuevan el aspecto del mapa sin tocar el pixel art: las casillas y los sprites son
los mismos, y el centro de la pantalla queda nítido píxel a píxel. Cada efecto tiene su **flag**,
que se ve y se cambia en el menú **DEBUG > Shaders**: se aplica al momento en el mapa de debajo y
se guarda con la partida. Los flags de shaders son los de `GameFlags` que empiezan por `shader_`;
la pestaña Flags no los enseña.

## Efectos

| Flag | Qué hace | Por defecto |
|---|---|---|
| `shader_overworld` | Interruptor general de todo el acabado | Sí |
| `shader_overworld_strength` | Intensidad de los efectos de pantalla (0–100) | 100 |
| `shader_character_shadows` | **Sombras suaves** bajo el jugador, los NPC y los Pokémon seguidores: una elipse difuminada en el suelo, detrás del sprite, que no sube con los saltos | Sí |
| `shader_clouds` | **Sombras de nubes** que cruzan el mapa despacio. Van ancladas al mundo: se quedan en su sitio al andar | Sí |
| `shader_sunrays` | **Rayos de sol** diagonales desde arriba a la izquierda que se mueven suavemente | Sí |
| `shader_water` | **Agua viva:** destellos en cruz que aparecen y se apagan, y líneas de oleaje sobre el agua | Sí |
| `shader_particles` | **Partículas de luz** flotando en el aire: motas cálidas de día y luciérnagas verdosas que parpadean de noche (con el día y noche encendido) | Sí |
| `shader_depth` | **Desenfoque de profundidad** (tilt-shift) en las franjas de arriba y abajo | Sí |
| `shader_grading` | **Resplandor** suave en lo muy claro, **color** (sombras algo frías, luces algo cálidas, un poco más de saturación y contraste) y **viñeta** | Sí |
| `shader_daynight` | **Día y noche:** amanecer, día, atardecer y noche. De noche, todo azulado y las luces cálidas brillan. Los rayos de sol se vuelven anaranjados al amanecer y al atardecer, y desaparecen de noche | No |
| `shader_daynight_hour` | Hora fija para el día y noche (0–23; -1 = el reloj del sistema) | -1 |
| `shader_night_light` | De noche, **halo de luz alrededor del jugador** | Sí |

Cada flag tiene su propiedad del proyecto en `nova_rpg/shaders/…` (por ejemplo,
`nova_rpg/shaders/clouds`).

## Personalizar
- **Los valores de cada efecto** son parámetros de
  `addons/nova_rpg/shaders/overworld_modern.gdshader`, agrupados por efecto: cobertura, tamaño,
  velocidad y color de las nubes; fuerza y ángulo de los rayos; destellos y oleaje del agua;
  colores del día y noche y radio de la luz; franja y radio del desenfoque; resplandor; color;
  viñeta. Se cambian en un `ShaderMaterial` propio, que se pone en `RpgMap.post_fx_material`.
- **Sombras de personajes:** `ObjectEvent.soft_shadow_alpha` (opacidad) y `soft_shadow_width`
  (ancho respecto al sprite).
- **Un mapa sin el acabado** (interiores, por ejemplo): `RpgMap.post_fx = false`.

## Cómo va
- **Efectos de pantalla:** `RpgPostFX`, una capa (`CanvasLayer` 6) por encima del mapa y de la
  vista de la cámara (5), y por debajo de la caja de mensajes (10) y del menú (11), así que los
  textos no cambian. Cada fotograma le pasa al shader:
  - dónde está la cámara en el mundo y su zoom, para anclar las nubes y el agua al mapa;
  - dónde está el jugador en pantalla, para la luz de noche;
  - la hora.
- **Desenfoque y resplandor:** toman varias muestras alrededor de cada píxel en vez de usar
  mipmaps, para que funcionen con el renderizador de compatibilidad de los proyectos.
- **Sombras de personajes:** dentro de `ObjectEvent`, así que las tiene cualquier personaje del
  mapa.
- **Partículas:** `RpgAmbientParticles` (`CPUParticles2D` en el mundo, alrededor de la cámara).
- **Quién lo pone:** `RpgMap.refresh_post_fx()` pone o quita todo según los flags. La pestaña
  Shaders lo llama al cambiar un flag.

## Añadir un efecto nuevo
1. **El efecto:** en el shader (con su interruptor `use_…` y su grupo de parámetros) o como nodo
   aparte.
2. **Su flag:** en `GameFlags.defs`, con el nombre empezando por `shader_`. Sale solo en
   DEBUG > Shaders.
3. **Conectarlo:**
   - un efecto del shader: su interruptor en `RpgPostFX.TOGGLES`;
   - un nodo aparte: ponerlo y quitarlo en `RpgMap.refresh_post_fx()`.
