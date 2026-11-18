# Shaders (efectos de pantalla)

Efectos que se ponen sobre la imagen ya dibujada y se activan con **flags**. Los flags se ven y se
cambian en el menú **DEBUG > Shaders**: se aplican al momento en el mapa de debajo y se guardan
con la partida. Los flags de shaders son los de `GameFlags` que empiezan por `shader_`; la pestaña
Flags no los enseña.

## Mapa: acabado moderno (`shader_overworld`)
Un estilo «HD-2D» ligero, para renovar el aspecto sin perder el pixel art.
- **Siempre nítido en el centro:** el centro de la pantalla, donde va el jugador, queda nítido
  píxel a píxel. Las casillas y los sprites no cambian.
- **Desenfoque de profundidad (tilt-shift):** las franjas de arriba y abajo se desenfocan poco a
  poco, como en una maqueta.
- **Resplandor:** suave, solo en las zonas muy claras.
- **Etalonado:** sombras algo frías, luces algo cálidas, y un poco más de saturación y contraste.
- **Luz de sol** suave desde arriba a la izquierda, y **viñeta** ligera.

| Flag | Propiedad del proyecto | Por defecto |
|---|---|---|
| `shader_overworld` | `nova_rpg/shaders/overworld` | Sí |
| `shader_overworld_strength` (0–100, mezcla con la imagen original) | `nova_rpg/shaders/overworld_strength` | 100 |

**Personalizar:**
- **Los valores** (radio y franja del desenfoque, resplandor, saturación, contraste, tintes, sol y
  viñeta) son parámetros de `addons/nova_rpg/shaders/overworld_modern.gdshader`. Se cambian en un
  `ShaderMaterial` propio, que se pone en `RpgMap.post_fx_material` (inspector del mapa).
- **Un mapa sin shaders** (interiores, por ejemplo): `RpgMap.post_fx = false`.

**Cómo va:** `RpgPostFX` es una capa (`CanvasLayer` 6) por encima del mapa y de la vista de la
cámara (5), y por debajo de la caja de mensajes (10) y del menú (11). Los textos no se ven
afectados.

El desenfoque y el resplandor toman varias muestras alrededor de cada píxel en vez de usar
mipmaps, para que funcione con el renderizador de compatibilidad de los proyectos.

## Añadir un shader nuevo
1. **El shader:** en `addons/nova_rpg/shaders/`.
2. **Sus flags:** en `GameFlags.defs`, con el nombre empezando por `shader_` (un interruptor y, si
   quieres, una intensidad entera con rango). Salen solos en DEBUG > Shaders.
3. **Ponerlo y quitarlo:** donde vaya (como `RpgMap.refresh_post_fx()` con `RpgPostFX`). La
   pestaña Shaders llama a `refresh_post_fx()` de la escena actual al cambiar un flag.
