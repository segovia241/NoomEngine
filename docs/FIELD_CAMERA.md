# Cámara del mapa (estilo Black 2 / White 2)

El mapa de Nova es 2D: TileMapLayers con casillas de 16 px. A ×1 caben 40×22 casillas en la
pantalla de 640×360 y todo se ve lejos. La cámara del mapa lo acerca a la distancia de la cámara
de B2W2, sin cambiar la proporción de la pantalla (16:9) y sin perder el pixel art.

## La cámara de B2W2
pokebw2 `res/field/cameras/setups/000.json`, la de las rutas, que aplica
`FieldCamera_CoordsLoadDefaults` (`src/ov036/field_camera.c`):

| Valor | B2W2 | En grados |
|---|---|---|
| Distancia al jugador | 237 unidades (una casilla mide 16) | |
| Inclinación (`pitch`) | 9688 / 65536 de vuelta | 53,2° |
| Medio campo de visión (`fov`) | 3640 / 65536 de vuelta | 20° (40° en total) |

En B2W2 una casilla mide 16 unidades y en Nova 16 px, así que 1 unidad = 1 px. A esa distancia,
la fila del jugador se ve a `180 / (237 · tan 20°)` = ×2,09.

## Cómo se ve en Nova
- **Zoom ×2, entero** (`RpgCameraSettings.integer_zoom`): lo hace la propia `Camera2D` del mapa,
  sin remuestrear la imagen. Cada píxel del mapa es un bloque exacto de 2×2 píxeles de pantalla;
  con el escalado entero del proyecto y el filtro al vecino más cercano, las casillas y los sprites
  se ven nítidos.
- **Qué se ve:** unas 20×11 casillas (en la DS, a 4:3, unas 14 de ancho).
- **Dentro del mapa** (`keep_inside_map`): la cámara no enseña lo que hay fuera de la capa de
  permisos, como la cámara de B2W2 se queda dentro de la zona. Cerca de un borde, el jugador deja
  de estar en el centro.
- **Sin perspectiva por defecto:** la inclinación de B2W2 haría que las filas de arriba se vieran
  más pequeñas (×0,73) y las de abajo más grandes (×1,27). Con casillas 2D eso obliga a
  remuestrear la imagen a escalas no enteras: se ve borroso y las casillas no encajan.

## Ajustes
- **Por mapa:** `RpgMap.b2w2_camera` (activarla o no) y `RpgMap.camera_settings`
  (`RpgCameraSettings`; vacío = la de las rutas de B2W2).
- **`RpgCameraSettings`:**

| Ajuste | Para qué |
|---|---|
| `distance`, `pitch_degrees`, `fov_half_degrees` | Los de B2W2 |
| `integer_zoom` | Redondear el zoom (recomendado) |
| `zoom_override` | Un zoom fijo, por ejemplo 3 para interiores |
| `keep_inside_map` | Límites del mapa |
| `center_offset` | Mueve al jugador en vertical en la pantalla |
| `perspective` | Perspectiva opcional, ver abajo |

- **En marcha:** flag `camera_b2w2` en DEBUG > Flags; con él apagado, la vista vuelve a ×1.
  Propiedad del proyecto: `nova_rpg/overworld/camera_b2w2`.
- **Colocar algo de la interfaz sobre el mapa:** `map.field_camera.map_to_screen(desplazamiento)`.

## Cámara de evento (cinemáticas)
En los eventos de los scripts, la cámara deja de seguir al jugador y se mueve sola: es la EvCamera
de B2W2 (`src/ov036/scrcmd_camera.c`), en `RpgEventCamera` (`map.event_cam()`).
- **Soltarla** (`camerafree`): la `Camera2D` pasa a `top_level` y se queda donde estaba.
- **Moverla** (`cameramoveto`, `cameramovetoxy`, `cameramoveby`): interpola su posición en N
  fotogramas (a 60 por segundo), en línea recta como B2W2 o con suavizado (`CAMERA_SMOOTH`...).
- **Volver** (`camerareturn`): va al jugador y al llegar vuelve a colgar de él; `camerabind`, de
  golpe. Al acabar el script vuelve sola.
- **Temblar** (`camerashake`): mueve el `offset` y lo deja como estaba.
- Los límites del mapa (`keep_inside_map`) siguen valiendo: cerca del borde la vista no pasa de él.

Comandos en `docs/SCRIPTING.md`; cómo son los eventos en B2W2, en `docs/guia_claude/11_eventos_mapa.md`.

## Perspectiva opcional
Con `perspective` > 0 (1 = la de B2W2), `RpgFieldCamera` deja la cámara a ×1 y una capa de
posprocesado vuelve a pintar el mapa:
- **Dónde va:** en la capa 5, por debajo de la caja de mensajes y del menú.
- **Escala por fila:** `zoom · (1 + y · tan(fov) / tan(pitch))`.
- **Sin escorzo:** cada fila avanza `1 / escala`, así que los sprites no se aplastan.

No se recomienda con casillas 2D: remuestrea la imagen y se ve borrosa. Está para mapas pensados
para ello.
