# Editor de mapas (pestaña «Mapas»)

La pestaña **Mapas** de Nova edita los mapas del proyecto abierto (las escenas `.tscn` cuya raíz es
un `RpgMap`), como Porymap para pokeemerald. Sustituye a las pestañas «Layout Map» y «Maps», que
están ocultas y se borrarán al acabar la fase 4. Diseño completo y plan por fases:
`docs/EDITOR_MAPAS_DISENO.md`; firmas entre piezas: `main/Tool/editor_mapas/CONTRATOS.md`.

Esta guía cubre la **fase 1** (pintar). Eventos, cabecera, conexiones, encuentros, tileset y región
llegan en fases posteriores: sus pestañas internas ya están, con un aviso de en qué fase llegan.

## Disposición

```
┌ Lista ──────┬ Mapa · Eventos · Cabecera · … ─────────────────┬ Paleta ─────────┐
│ buscador    │ Guardar · Guardar todo · Deshacer · Rehacer ·   │ tileset y       │
│ Grupos /    │ Puntero Lápiz Cubo Rectángulo Borrador          │ selección       │
│ Secciones / │ Cuentagotas Mover · Rejilla Borde Colisión ·    │ Metatiles |     │
│ Carpetas    │ Copiar tiles de…                                │ Colisión        │
│ ● ○ ◌ * ⚠   │ ┌ lienzo ───────────────────────────────────┐   │                 │
│             │ └───────────────────────────────────────────┘   │                 │
│             │ Casilla 5, 5 · metatile 0x00D · MB_TALL_GRASS · col 0 elev 3 · Zoom 200 % │
└─────────────┴─────────────────────────────────────────────────┴─────────────────┘
```

## Lista de mapas

- Todos los mapas del proyecto, por **grupos** (los de `data/mapas/indice.json`), **secciones** o
  **carpetas**, con buscador.
- Marcas: ● el mapa activo, ○ abierto, ◌ sin abrir, `*` con cambios sin guardar, ⚠ con error.
- **Clic** (o Intro): abrir. Si el activo tiene cambios, pregunta: guardar, descartar, dejarlo sin
  guardar (sigue abierto con su `*`) o cancelar.
- **Clic derecho**: nuevo mapa (también el botón «+» y Ctrl+N), duplicar, copiar sus tiles al mapa
  abierto (se deshace con Ctrl+Z), renombrar (actualiza los warps y conexiones de los demás mapas),
  borrar (a la papelera; avisa de quién lo nombra), mover de grupo y gestionar grupos.
- Si un mapa cambia en disco fuera de Nova, se recarga solo; si además tiene cambios en Nova,
  pregunta (recargar, sobrescribir con lo de Nova o dejarlo).

## Lienzo

- **Rueda**: zoom en el puntero. Mayús + rueda: desplazar en horizontal.
- **Desplazar**: botón central, Espacio + arrastrar o la herramienta Mover (M).
- Rejilla (Ctrl+G), cursor (C) y borde alrededor del mapa (casilla «Borde» de la barra).
- El cursor tiene el tamaño de la selección cuando pintas con el lápiz; la vista previa enseña lo
  que se va a pintar antes de soltar.
- La barra de estado enseña la casilla bajo el ratón, su metatile y comportamiento (`MB_…`), su
  colisión y elevación, el zoom y el último aviso.

## Paleta

- **Metatiles**: con un tileset de metatiles (los convertidos de Esmeralda), todos sus metatiles
  (primario y, tras la separación, secundario). Pulsar elige uno; arrastrar, un rectángulo (un
  patrón). Buscar por id (`0x61`) o por etiqueta o comportamiento (`hierba`, `TALL_GRASS`).
- **Modo capa**: el desplegable de capa elige una capa del mapa (por ejemplo `Buildings`, de 8 px,
  en `map_test`) y enseña su atlas: entonces se pintan celdas sueltas de esa capa, en su rejilla
  (de 8 en 8 píxeles si la capa es de 8 px). «Metatiles (B · M · T)» vuelve al modo metatile.
- **Pintar colisión sugerida**: al pintar un metatile, también su colisión y elevación (las del
  tileset).
- **Colisión**: el selector de permisos (pasable / bloqueado por elevación) y la opacidad de la
  capa de colisión. Elegir esta pestaña (o la casilla «Colisión» de la barra) pasa al modo
  Colisión: las herramientas pintan permisos en vez de metatiles.

## Herramientas

| Herramienta | Atajo | Qué hace |
|---|---|---|
| Lápiz | N | Pinta la selección. Con un patrón, lo estampa encajado en su rejilla al arrastrar. Ctrl: línea recta. |
| Puntero | P | No pinta: arrastrar marca una zona. |
| Cubo | B | Rellena la zona contigua igual a la casilla pulsada. Ctrl + clic: relleno mágico (todas las iguales del mapa). |
| Cuentagotas | E | Toma lo de la casilla (o un rectángulo arrastrando) como selección. |
| Mover | M | Arrastrar desplaza la vista. |
| Rectángulo | R | Arrastrar dibuja un rectángulo; al soltar se rellena con la selección. |
| Borrador | D | Vacía casillas: el bloque entero (modo metatile), la celda de la capa (modo capa) o el permiso (Colisión). Ctrl: línea recta. |

- **Clic derecho** con el lápiz, el cubo o el rectángulo hace de cuentagotas.
- **Esc** en mitad de un trazo lo cancela (deshace lo pintado del trazo).
- Cada trazo es **una** entrada del historial.

## Atajos

Solo con la pestaña visible y sin el foco en un campo de texto.

| Acción | Atajo |
|---|---|
| Herramientas | N, P, B, E, M, R, D |
| Guardar / guardar todo | Ctrl+S / Ctrl+Shift+S |
| Deshacer / rehacer | Ctrl+Z / Ctrl+Y o Ctrl+Shift+Z |
| Nuevo mapa | Ctrl+N |
| Pestañas internas | Ctrl+1 … Ctrl+7 (Ctrl+T tileset, Ctrl+M región) |
| Zoom + / − / 100 % / ajustar | Ctrl++ (Ctrl+=) / Ctrl+− / Ctrl+0 / Ctrl+9 |
| Rejilla / cursor | Ctrl+G / C |
| Cancelar el trazo | Esc |

## Guardar

- **Guardar** (Ctrl+S) escribe el mapa activo; **Guardar todo** (Ctrl+Shift+S), todos los que
  tienen cambios. Solo se reescribe lo que cambió: pintar una casilla cambia una línea del `.tscn`
  (el `tile_map_data` de la capa) y deshacer y guardar deja el archivo como estaba, byte a byte.
- Si el archivo cambió en disco desde que se abrió, pregunta antes de sobrescribirlo.
- Al cerrar Nova con mapas sin guardar, pregunta (guardar todo y salir, salir sin guardar o
  cancelar).
- Las escenas de mapa de la plantilla (`emerald_town`, `route_1`…) ya no las genera `tools/`: se
  editan solo aquí (decisión 6 del diseño).

## Pruebas

```
timeout 1200 godot --headless --path . res://tests/test_editor_mapas_fase1.tscn
```

`tests/test_editor_mapas_fase1.gd` recorre la pestaña entera (lista → abrir → paleta → lápiz en el
lienzo → guardar → jugar la casilla en otro Godot → deshacer). Cada pieza tiene además su prueba
(`test_editor_mapas_ui_lienzo`, `_ui_paleta`, `_herramientas`, `_ui_pestana`); todas están en el
bloque `EDITOR_MAPAS` de `tests/run_all.sh`.
