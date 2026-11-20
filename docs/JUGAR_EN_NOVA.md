# Jugar dentro de Nova (pestaña «Jugar»)

La pestaña **Jugar** de las herramientas ejecuta el juego entero y lo muestra **dentro de la ventana de
Nova**, sin abrir otra ventana encima. Se juega con el teclado y el ratón de Nova; el sonido sale del
juego como siempre.

## Uso
1. Abre un proyecto (o activa **«Sandbox de la plantilla»**, el mismo interruptor de la pestaña
   Escenas: `docs/SANDBOX.md`).
2. Elige la escena de inicio: **«Escena principal (pantalla de título)»**, una de las escenas de la
   plantilla (mapa de prueba, mochila, combate...) o cualquier `.tscn` del proyecto.
3. **Ejecutar**. Como el botón Run: guarda lo pendiente, sincroniza el sandbox si está activado,
   importa el proyecto y lanza el juego. En unos segundos aparece la imagen.
4. **Haz clic en la imagen** para darle el foco (se marca con un borde azul). Mientras lo tiene,
   **todas** las teclas van al juego (también F5, Tab, Escape...). Haz clic fuera para devolver el
   teclado a Nova; las teclas que estuvieran pulsadas se sueltan en el juego.

| Botón | Qué hace |
|---|---|
| Ejecutar / Ejecutar de nuevo | Lanza el juego (si ya estaba en marcha, lo cierra antes) |
| Parar | Cierra el juego |
| Reiniciar | Lo cierra y lo vuelve a lanzar con la misma escena |
| Pausa / Seguir | `get_tree().paused` en el juego |
| Recargar escena | `reload_current_scene()` sin cerrar el juego (lo que guarden los autoloads sigue) |
| Silenciar | Silencia el bus Master del juego (se recuerda al relanzar) |
| x0.25 … x4 | Velocidad (`Engine.time_scale`) |
| Escala entera | Escala 1x, 2x, 3x... en píxeles de la pantalla (si no cabe ni 1x, o desactivada: ajustada a la vista). Siempre sin suavizar y manteniendo la proporción |
| Ventana aparte | Jugar como siempre, en su ventana (el Run de la barra superior) |
| Consola del juego | Panel plegable con la salida (stdout y stderr) del juego |

Arriba a la derecha: fotogramas por segundo que llegan a Nova (si la imagen no cambia, el juego no la
manda: puede marcar 0 en una pantalla quieta), los fps del juego, el retraso de la imagen, el tiempo de
ida y vuelta de un mensaje, y lo que cuesta capturar (en el juego) y pintar (en Nova) cada fotograma.

El juego se para al pulsar Parar, al cerrar Nova, o al cambiar de
proyecto. Si Nova se cierra de golpe, el juego ve que se corta la conexión y se cierra solo.

**Proyectos antiguos.** Los proyectos creados antes de esta pestaña no llevan el addon. Al pulsar
Ejecutar, Nova ofrece instalarlo: copia `addons/nova_embed/` y añade el autoload `NovaEmbed` a su
`project.godot`. No cambia nada al jugar fuera de Nova.

**Mandos.** No se reenvían desde Nova: el juego los lee directamente del sistema (aunque su ventana
esté escondida), así que funcionan igual y no llegan repetidos.

## Arquitectura
Godot 4.7 no deja meter la ventana de otro proceso en la nuestra desde GDScript
(`DisplayServer.embed_process`, lo que usa la pestaña Game del editor, no está expuesto) y otro
proyecto no se puede cargar en el proceso de Nova (cada uno tiene su `res://`). Por eso el juego corre
en su propio proceso, con la ventana escondida, y **transmite sus fotogramas** a Nova por TCP local:

```
 Nova (pestaña Jugar: main/Tool/play/)                Juego (autoload NovaEmbed: addons/nova_embed/)
 ────────────────────────────────────                ─────────────────────────────────────────────
 TCPServer 127.0.0.1:<puerto libre>  ◀── conecta ──   StreamPeerTCP (si hay --nova-embed=<puerto>:<token>)
 ProjectRunner propio (global=false) ── lanza ──▶     godot --path <proyecto> [escena] --display-driver x11
   importa, sincroniza el sandbox,                          --resolution 64x64 -- --nova-embed=<puerto>:<token>
   recoge stdout/stderr (consola)
 comprueba el token del HELLO        ◀── HELLO ───    {token, versión, ancho, alto, pid, escena}
 NovaGameView pinta el último        ◀── FRAME ───    viewport raíz tras cada dibujado (frame_post_draw)
 confirma cada fotograma             ─── ack ───▶     como mucho 2 sin confirmar (el retraso no crece)
 estado y fps                        ◀── INFO ────    cada 0,5 s
 entrada con el foco en la vista     ─── EVENT ──▶    Input.parse_input_event
 botones                             ─── CONTROL ▶    pausa, recargar, salir, silenciar, velocidad
```

- **Nova:** `main/Tool/play/play_tool.gd` (`PlayTool`, la pestaña) y `main/Tool/play/game_view.gd`
  (`NovaGameView`, la imagen y la entrada). Lanza el juego con un `ProjectRunner` propio
  (`global = false`: sin botón, sin grupo, sin F5; `capture_output = true`: `OS.execute_with_pipe`),
  así comparte con el Run de siempre la importación previa, la sincronización del sandbox y la
  elección del ejecutable. El interruptor del sandbox es el de la pestaña Escenas
  (`SceneRunnerTool.sandbox_enabled()`), y la lista de escenas sale de `SceneRunnerTool.list_scenes()`.
- **Juego:** `addons/nova_embed/nova_embed.gd`, autoload `NovaEmbed` de cada proyecto
  (`NovaProjectManager.ADDON_AUTOLOADS` lo escribe en `project.godot`; el addon está en
  `NovaTemplateSource.SOURCE_ADDON_DIRS`). **Sin `--nova-embed` se quita en `_ready`** y no cuesta nada.
  Con él: `Engine.set_meta("nova_embed", true)` (las opciones del juego, p. ej. pantalla completa, no
  tocan la ventana), `Engine.max_fps = 60` si no había límite, y `process_mode = ALWAYS` (sigue
  funcionando en pausa).
- **Protocolo:** `addons/nova_embed/nova_embed_protocol.gd`, el mismo archivo en los dos lados (con
  `preload`).

## Protocolo
Cada paquete: `[u8 tipo][u32 tamaño, little endian][datos]`.

| Tipo | Sentido | Datos |
|---|---|---|
| 1 `HELLO` | juego → Nova | `var_to_bytes(Dictionary)`: `token`, `version`, `width`, `height`, `pid`, `scene` |
| 2 `FRAME` | juego → Nova | `[u16 ancho][u16 alto][u8 formato de Image][u8 compresión][u32 tamaño sin comprimir][f64 hora unix de la captura][u32 número]` + píxeles |
| 3 `INFO` | juego → Nova | `Dictionary`: `fps`, `paused`, `muted`, `speed`, `scene`, `capture_us`, `sent`, `same`, `busy`, `forced`, `can_draw`, `pong` |
| 10 `EVENT` | Nova → juego | `Dictionary` de un evento (`t`: `key`, `mb`, `mm`, `touch`, `drag`, `jb`, `jm`); posiciones en píxeles del juego |
| 11 `CONTROL` | Nova → juego | `Dictionary` con `cmd`: `ack`, `pause`, `restart`, `quit`, `mute`, `speed`, `ping`, `release_all`, `show_window`, `refresh` |

- Los `Dictionary` van con `var_to_bytes` **sin objetos**: nunca se instancian objetos ni scripts del
  otro lado. El token (aleatorio en cada ejecución) evita que otro programa local se haga pasar por el
  juego; el servidor solo escucha en 127.0.0.1 y acepta una conexión.
- **Píxeles:** por defecto `RGBA8` sin comprimir (lo más barato). Opciones del juego, después del
  `--`: `--nova-embed-format=rgb8|rgba8`, `--nova-embed-compress=none|fastlz|zstd|deflate`
  (`PlayTool.extra_embed_args`). Los fotogramas iguales al anterior no se mandan.
- **Ratón y táctil:** Nova pasa la posición a píxeles del juego (`NovaGameView.to_game`); el juego la
  pasa a coordenadas de su ventana con `get_window().get_final_transform()` antes de
  `Input.parse_input_event`, así funciona con cualquier tamaño de ventana y modo de estirado. Los
  eventos de ratón que Nova emula desde el táctil no se mandan (el juego emula los suyos).
- **Control de flujo:** el juego no manda un fotograma si ya hay 2 sin confirmar (`busy` en INFO);
  Nova solo descomprime y pinta el último de los que lleguen juntos, pero los confirma todos.

## La ventana real del juego
El juego necesita una ventana para dibujar (con `--headless` no hay render). Para que no estorbe:
1. Nova la lanza con **`--resolution 64x64`** (nace pequeña) y, en Linux con X11 o XWayland
   (`DISPLAY`), con **`--display-driver x11`** (`PlayTool.window_args()`).
2. En el `_ready` del autoload (lo antes posible) el juego la **minimiza** y la deja **sin foco**
   (`unfocusable`), **sin bordes** y **sin ratón** (`mouse_passthrough`). Con el estirado `viewport`
   (el de la plantilla) el viewport raíz se dibuja a la resolución base aunque la ventana mida 64x64;
   con otros modos se pone a la resolución base.
3. Minimizada, `window_can_draw()` es false y Godot deja de dibujar: el juego **fuerza el dibujado**
   con `RenderingServer.force_draw(false)` en cada `_process` (sin presentar en pantalla) y pone el
   viewport raíz en `VIEWPORT_UPDATE_ALWAYS`; la captura se hace en `frame_post_draw`.
4. Nova recupera el foco de su ventana y de la vista durante el primer segundo, por si la ventana del
   juego se lo llevó al nacer.

**Comprobado aquí (Arch, KDE Plasma en Wayland, el juego por XWayland, Mesa radeonsi):** con `xprop`,
la ventana del juego aparece (64x64, estado Normal y con foco) unos **≤ 0,25 s** y pasa a Iconic /
`_NET_WM_STATE_HIDDEN`; Nova conserva el foco (`has_focus()` siempre true). La imagen llega dentro de
Nova, se juega (el jugador se mueve con las flechas en `map_test`) y la ventana minimizada sigue
dibujando a 60 fps. KWin no respeta `--position` fuera de la pantalla (la coloca él), por eso se
minimiza en vez de moverla. Queda como ventana minimizada en la barra de tareas mientras se juega
(Godot no deja marcarla «sin barra de tareas»). Si se restaura a mano, `NovaEmbed` la vuelve a
minimizar (orden `show_window` para verla al depurar, o `--nova-embed-window=show`).

**Otras plataformas (sin comprobar):**
- **Wayland nativo** (sin XWayland, `DISPLAY` vacío): Godot usa su driver de Wayland. Ahí no se puede
  colocar la ventana y el compositor puede dejar de mandar «frame callbacks» a una ventana minimizada;
  `force_draw` debería seguir dibujando el viewport (no presenta), pero no está probado.
- **Windows:** no se fuerza driver. Una ventana minimizada tiene área cliente 0×0 y Godot no la dibuja;
  `force_draw` + `VIEWPORT_UPDATE_ALWAYS` deberían bastar (el viewport no depende del tamaño de la
  ventana con el estirado `viewport`). No está probado. Ojo con el cortafuegos: solo es 127.0.0.1.
- **macOS:** igual que Windows, y además App Nap puede frenar un proceso sin ventana visible (bajarían
  los fps). No está probado.
Si en alguna plataforma no llegan fotogramas, la línea de estado y la INFO del juego lo dicen
(`can_draw` false y `forced` 0 = no dibuja); «Ventana aparte» sigue funcionando.

## Rendimiento medido
En esta máquina (AMD Renoir integrada, GL Compatibility), juego a 640×360, Nova a 1024×576
(`tests/test_play_tab.gd` con `NOVA_PLAY_BENCH=1`, escena con algo moviéndose en cada fotograma; y
`map_test` jugando):

| Formato / compresión | fps en Nova | Retraso de la imagen | Captura en el juego | Pintado en Nova |
|---|---|---|---|---|
| RGBA8 sin comprimir (por defecto) | 60 | 5–7 ms | 0,7–1,5 ms | 0,3–0,4 ms |
| RGB8 sin comprimir | 60 | 6 ms | 1,1–1,6 ms (convierte) | 0,3 ms |
| RGB8 + FastLZ | 60 | 4 ms | 1,2 ms | 0,4 ms |
| RGB8 + Zstd | 60 | 4 ms | 2,0 ms | 0,4 ms |
| RGB8 + Deflate | 60 | 4 ms | 4,7 ms | 1,1 ms |

- `map_test` (lluvia, NPCs): 60 fps sostenidos en Nova, retraso 5–7 ms, captura 1,3–1,5 ms.
- Retraso = hora de llegada a Nova − hora de la captura en el juego (no cuenta el último refresco de
  pantalla de Nova). Ida y vuelta de un mensaje: 7–22 ms (el juego lo atiende en su `_process`, una
  vez por fotograma de 16 ms). Retraso de la entrada ≈ medio fotograma de Nova + hasta un fotograma del
  juego + un fotograma de captura: unos 20–35 ms de tecla a imagen.
- Ancho de banda sin comprimir: 640×360×4 = 900 KB por fotograma, ~55 MB/s a 60 fps, de sobra en
  localhost. Para resoluciones grandes, `fastlz` reduce mucho el tráfico con poco coste.
- Lección aprendida: con los paquetes pequeños (fotogramas comprimidos) hacía falta `set_no_delay`
  **después** de conectar (antes no tiene efecto) y mandar cabecera y datos en una sola escritura; si
  no, Nagle + el ACK retardado de TCP bajaban a ~20 fps.

## Pruebas
`tests/test_play_tab.gd` (en `tests/run_all.sh`): la pestaña existe; un proyecto nuevo lleva el addon y
el autoload; lanza una escena sonda en modo embebido y comprueba que llegan fotogramas de 640×360 con
su contenido (fondo azul y cuadro rojo), que una tecla mandada desde Nova llega (la sonda la escribe
por stdout, que se lee en la consola de la pestaña, y el cuadro se pone verde en la imagen), que un clic
en la vista llega en las coordenadas del juego, pausa / silencio / velocidad, que Parar y cambiar de
proyecto matan el proceso, que sin `--nova-embed` el addon no hace nada, y la instalación en un
proyecto antiguo. Nova va en `--headless`, pero el juego sí abre su ventana (escondida): hace falta una
sesión gráfica. Sin `DISPLAY` ni `WAYLAND_DISPLAY` el juego se lanza `--headless` y solo se comprueban
la conexión, la entrada y Parar (la prueba lo explica). Si llegan conexión pero no fotogramas, imprime
la INFO del juego (`can_draw`, `forced`) para ver si es que la ventana no dibuja (pantalla bloqueada,
sin compositor...).
```
godot --headless --path . res://tests/test_play_tab.tscn
NOVA_PLAY_BENCH=1 godot --headless --path . res://tests/test_play_tab.tscn   # y mide formatos
```
