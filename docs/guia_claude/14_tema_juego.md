# El tema del juego: cómo está hecho y trampas

Uso y variantes: [`docs/TEMA_JUEGO.md`](../TEMA_JUEGO.md). Aquí, el proceso.

## Por qué un generador

`themes/juego.tres` y sus iconos (`graphics/ui/theme/*.png`) los escribe
`tools/rpg/build_game_theme.py` (sin dependencias: `pngio.py` para los PNG). Así la paleta está en un
sitio (`PALETA`) y los iconos son dibujos de caracteres en el propio script, como el resto de
gráficos de la plantilla, que entran por `tools/` (el sandbox no devuelve PNG nuevos a la
plantilla). El `.tres` se escribe como texto: Nova no importa `_templates/`, así que no se puede
cargar allí con rutas `res://` del proyecto y guardarlo con `ResourceSaver`.

## Trampas

- **La letra sin suavizado no se puede poner en el `.tres`.** El suavizado es del `FontFile` (de su
  importación) y la plantilla no lleva archivos `.import`. `GameTheme.get_theme()` duplica el tema y
  su letra y le quita el suavizado, el *hinting* y el subpíxel (lo mismo que `BattleHud._pixel_font`
  y la pantalla de nombres). Por eso el menú se tematiza por código y no con `theme =` en la escena.
- **`power_clear.ttf` solo se ve nítida a 13 y a 16** (a 15 se deforman letras). 13 es el del HUD.
- **Un `CanvasLayer` corta la herencia del tema:** la tienda y guardar son `CanvasLayer`, así que se
  aplica a cada panel. Por lo mismo, la escena de evolución que abre el menú de depuración (en su
  propio `CanvasLayer`) no hereda el tema, y está bien.
- **`SpinBox` pone a su campo la variante interna `SpinBoxInnerLineEdit`.** El tema la define
  (como un `LineEdit`) para que no se mezcle con la del tema por defecto.
- **Hijos internos con sus *overrides*:** el `TabBar` de un `TabContainer` lleva tamaños propios;
  la prueba solo mira que no haya *overrides* en los controles del menú (no en los internos, que se
  llaman `@...`).
- **El fondo del PC:** `storage_screen.tscn` se editó en el sandbox con una imagen que solo estaba en
  `.sandbox/scenes/storage/ui/backgroun_storage.png` (los PNG nuevos no vuelven a la plantilla), así
  que en los proyectos salía un *Parse Error*. La imagen está ahora en
  `graphics/ui/storage/storage_background.png` y la escena apunta allí.

## Probar

`tests/test_game_theme.tscn` crea un proyecto desde la plantilla y, dentro, abre el menú de
depuración (con sus desplegables y todas sus pestañas) y comprueba que todo `Control` y `Window`
(también los internos y los `PopupMenu`) toma el tema y la letra del juego, que las variantes
usadas existen, la tienda y guardar con `PanelMensaje`, y que la escena del PC carga con su fondo.

Capturas: el menú de depuración y las pantallas se pueden capturar con ventana en el sandbox
forzando el dibujado (`RenderingServer.force_draw`), como `tools/dev/capture/screens.gd.txt`.
