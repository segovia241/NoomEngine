# Caja de mensajes (como B2W2)

La caja de mensajes del juego (`RpgMessageBox`, `addons/nova_rpg/rpg_message_box.gd`) replica la de
Pokémon Black 2 / White 2 (pokebw2: `src/ov036/talkmsgwin.c`, `src/ov036/field_msgbg.c`,
`src/system/printsys.c`, `src/system/text_speed.c`) con sus gráficos y su fuente, y cada aspecto es
un **estilo** que se puede cambiar o crear. La usan los scripts `.pks` (`msgbox`, `message`…), los
PNJ del mapa 2D y los del mapa 3D.

![Diálogo](screenshots/mensajes_dialogo.png)

## Cómo funciona (como B2W2)
- **Marco** de piezas de 8×8 de B2W2, colocadas como en el juego: diálogo normal, de **pinchos**
  (gritos) y **ondulado** (pensamientos); **carteles** (4 estilos, con bordes laterales de 2 piezas);
  ventana del **sistema**.
- **Quién habla**: la caja va **abajo si quien habla está en la mitad de arriba** de la pantalla y
  arriba si está abajo (`ActorMsgWin_CreateAtAutoPos`), con una **cola** hacia él, que sale del borde
  por el hueco de la pieza de cola, y **se abre creciendo desde la punta de la cola** (8 fotogramas de
  la DS) y se cierra encogiendo (4).
- **Texto** con la fuente de B2W2 (`res/fonts/font/00`: 12×15, líneas de 16 píxeles), letra a letra a
  la velocidad de Opciones: lenta, una letra cada 3 fotogramas de la DS; media, una cada uno; rápida,
  dos por fotograma. Con A o B mientras escribe, va más deprisa.
- **Dos líneas**: con las dos llenas espera a A con la **flecha** (que sube y baja 0, 1 y 2 píxeles
  cada 4 fotogramas) y la caja **sube una línea** (4 píxeles por fotograma de la DS). Un párrafo en
  blanco (`\n\n`) es otra **página**: la caja se limpia.
- **Carteles**: entran y salen **deslizándose** desde abajo (12 píxeles por fotograma de la DS).
- Todo en píxeles de la DS a ×2 (el escenario de 320×180 de Nova en 640×360).

## Estilos (`EstiloMensajeBW2`)
Los de la plantilla, en `data/mensajes/` (los genera `tools/rpg/build_bw2_mensajes.py` con los
gráficos de `graphics/ui/mensajes/`):

| Estilo | Para qué |
|---|---|
| `dialogo` | Hablar (por defecto): marco normal, cola, sitio automático |
| `grito` | Marco de pinchos |
| `pensamiento` | Marco ondulado |
| `cartel_0` … `cartel_3` | Carteles (los 4 colores de B2W2), se deslizan, sin cola |
| `sistema` | Mensajes del sistema |

Cada estilo es un `.tres` que se edita en el inspector: textura y tipo de marco, color de fondo,
cola (y su color de borde), fuente y colores de **letra, sombra y tercer color** (la fuente de B2W2
lleva la letra en rojo, la sombra en verde y el tercero en azul, y la caja los pinta con estos
colores), líneas y alto de línea, margen, posición (abajo, arriba o automática), ancho, separación del
borde, abrir creciendo y sus fotogramas, deslizar y su velocidad, la flecha y un sonido al pulsar A.
**Uno nuevo**: duplica un `.tres` de `data/mensajes/`, cámbialo y úsalo por su nombre.

## Usarlos
- **Scripts `.pks`**: `msgbox(Texto, MSGBOX_SIGN)` sale como cartel; los demás `msgbox` y `message`,
  como diálogo con la cola hacia el objeto del script (si no es el jugador).
  `msgstyle("grito")` cambia el estilo de los mensajes siguientes del script; `msgstyle("")` vuelve
  al de cada tipo.
- **Mapa 3D**: cada NPC (`Personaje3DBW2`) tiene `estilo_mensaje`.
- **Código**: `caja.show_message(texto, hold, "nombre_del_estilo", quien)`, donde `quien` es un
  `Node2D`, un `Node3D` o un `Callable` que devuelve el punto en la pantalla (640×360);
  `RpgMessageBox.estilo_por_nombre(nombre)` da el estilo.

Prueba: `tests/test_mensajes_bw2.gd`.
