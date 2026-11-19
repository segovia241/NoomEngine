# Clima del mapa

Los climas de Black 2 / White 2 (pokebw2 `include/system/zone_weather.h`, efectos de
`src/ov075`–`ov078`) en el mapa. Los pone `RpgWeather` (`addons/nova_rpg/weather/`), que
`RpgMap` crea en `refresh_weather()`.

Cada clima son **partículas en el mundo** (píxeles nítidos, ancladas al mapa, alrededor de la
cámara) y una **capa de pantalla** (`weather_overlay.gdshader`: oscuridad, tinte, niebla, vetas de
viento y relámpagos) encima del mapa y sus shaders (capa 7) y debajo de los textos (capa 10).

## Climas

| `RpgWeather.Kind` | Nombre | B2W2 | Qué hace | Sonido |
|---|---|---|---|---|
| `CLEAR` | Despejado | 0 | Nada | — |
| `RAIN` | Lluvia | 2 | Gotas inclinadas que salpican en el suelo | Lluvia en bucle |
| `THUNDERSTORM` | Tormenta eléctrica | 6 | Más lluvia, el cielo se oscurece y caen relámpagos | Lluvia fuerte y truenos |
| `GUSTY_RAIN` | Lluvia con ráfagas | 7 | Calma y luego ráfagas de viento que tumban la lluvia | Lluvia y ráfaga |
| `SNOW` | Nieve | 1 | Copos que caen meciéndose | — |
| `FLUTTER` | Copos grandes | 5 | Copos grandes que revolotean | — |
| `BLIZZARD` | Ventisca | 4 | Copos que cruzan rápido sobre una bruma que se desplaza | — |
| `DIAMOND_DUST` | Polvo de diamante | 8 | Destellos que flotan | — |
| `SANDSTORM` | Tormenta de arena | 3 | Granos desde la izquierda; la velocidad sigue un ciclo de 320 fotogramas, como en B2W2, pero más lenta (70–200 px/s; B2W2 mueve 6–20 px por fotograma) | — |
| `FOG` | Niebla | 9–14 | Niebla blanco rosada (0x7f5f) que se desplaza | — |
| `SUNNY` | Sol intenso | — | La pantalla se aclara hacia un blanco cálido, más arriba que abajo, y late despacio; los rayos de sol se ven el doble de fuertes | — |

**Sol intenso:** B2W2 no tiene un clima de sol fuerte en el mapa: su `WEATHER_SUNNY` es el
despejado. Este sale de pokeemerald, `WEATHER_DROUGHT` (la sequía del despertar de Groudon). Allí
la pantalla se aclara en 6 escalones de 6 fotogramas y luego late con un seno de unos 43
fotogramas por vuelta (`DroughtStateRun`). Es el mismo clima que en los juegos recientes se llama
«sol intenso».

Con mal tiempo (todo menos `CLEAR`, `DIAMOND_DUST` y `SUNNY`) no hay rayos de sol ni partículas de luz de los
[shaders](SHADERS.md) (`RpgWeather.blocks_sun()`).

## Sonidos

En pokebw2 solo suenan los climas de lluvia (`src/ov076/weather_rain.c`); nieve, arena y niebla no
tienen sonido, y en pokeemerald tampoco. `tools/rpg/build_weather_sounds.py [ruta de pokebw2]`
convierte las muestras (IMA ADPCM, que Godot no importa) a `.ogg` en
`_templates/project_base/audio/sfx/weather/` con la nota de su secuencia. Necesita `ffmpeg`.

Suenan en su propio bus, **Weather** (`RpgWeather.WEATHER_BUS`), con su volumen en las Opciones
(«CLIMA», `GameSettings` `volume_weather`), aparte del de los efectos. Por defecto está a la mitad.

| Archivo | Secuencia | Muestra |
|---|---|---|
| `rain.ogg` | `SEQ_SE_FLD_31` (bucle) | `wb_fld_rain` |
| `rain_heavy.ogg` | `SEQ_SE_FLD_32` (bucle, tormenta) | `wb_fld_rain_small` |
| `thunder.ogg` | `SEQ_SE_FLD_33` | `wb_fld_thunder1` |
| `thunder_far.ogg` | trueno lejano | `wb_fld_thunder2` |
| `gust.ogg` | `SEQ_SE_FLD_99` (ráfaga) | `wb_fld_toppu02` |

## Usar y personalizar

- **El clima de un mapa:** la propiedad `weather` de `RpgMap` en el inspector. En la plantilla,
  el Pueblo de Prueba tiene lluvia y la Ruta 1 sol intenso.
- **Cambio de clima con fundido:** al pasar andando a un mapa conectado, el nodo del clima pasa al
  mapa nuevo y cambia con un fundido de `RpgMap.weather_fade_time` segundos (1,5 por defecto):
  - las partículas viejas dejan de salir y se desvanecen, y las nuevas aparecen;
  - la capa de pantalla pasa poco a poco a la del nuevo clima;
  - el sonido de ambiente baja y sube.

  Desde código: `set_weather(kind, intensidad, segundos_de_fundido)`.
- **Forzarlo en el juego:** menú **DEBUG > Clima**, un botón por clima y la intensidad. Son los
  flags `weather_override` (-1 = el del mapa, 0–10 = `Kind`) y `weather_intensity` (0–100), que se
  guardan con la partida y tienen sus propiedades en `nova_rpg/weather/…`.
- **Desde código:** `map.weather_node.set_weather(RpgWeather.Kind.SNOW, 0.6, 1.0)`; `strike()` lanza un
  relámpago. Señales `weather_changed(kind)` y `lightning`.
- **Otros sonidos:** `sounds` (`Kind` → `AudioStream` en bucle), `thunder_sounds` y `gust_sound`,
  antes de añadir el nodo.

## Prueba

`tests/test_weather.tscn` crea un proyecto nuevo y prueba dentro (`tests/data/weather_probe.gd.txt`)
cada clima, la intensidad, los relámpagos, la relación con los shaders y la pestaña Clima. Usa la
plantilla (`_templates/nova_template.novatpl`): tras cambiar el addon, regenérala con
`godot --headless --editor --path . --script res://tools/battle/build_template.gd`.
