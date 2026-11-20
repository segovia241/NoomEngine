# Sistema de almacenamiento (PC) e idiomas

## Idiomas (CSV)
Los textos de la interfaz están en `translations/nova.csv`, con las columnas `keys,es,en`. Godot
importa el CSV solo (genera un `.translation` por idioma) y `NovaLanguage` los carga todos al
arrancar. En el código
se usan con `tr("CLAVE")`; en las escenas, con `TranslatedButton` (abajo).

- **Añadir un texto:** una fila nueva (`MI_CLAVE,Hola,Hello`). Los textos con comas van entre
  comillas, como en cualquier CSV.
- **Añadir un idioma:** una columna nueva (`fr`) y su entrada en `NovaLanguage.LOCALES` (para el
  menú de idioma). Su `.translation` se carga solo.
- **Elegir idioma:** `NovaLanguage.set_language("en")`. Se guarda con la partida.
  - Por defecto se usa la propiedad del proyecto `nova_rpg/language` (`es`).
  - En marcha: menú DEBUG > Flags > Idioma.
- **Ya traducido:** el almacenamiento y los nombres de los tipos (`TYPE_FIRE`…). El resto de
  pantallas se pueden ir pasando al CSV.

### Botón traducido (reutilizable)
`scenes/ui/common/translated_button.tscn` (`TranslatedButton`): un `Button` con:
- **`text_key`:** la clave del CSV; cambia solo al cambiar de idioma.
- **`text_args`:** lo que sustituye a los `%s` / `%d`.
- **`highlighted`:** lo marca elegido para los menús de mando, con `highlight_style` y
  `normal_style`.
- **Señales:** `pressed` (y `activated(clave)`).

## El PC
`scenes/storage/storage_screen.tscn` (`StorageScreen`).
- **Dónde se abre:** Start > PC en el mapa de prueba, o `StorageScreen.open_overlay(self)`.
- **Abierta sola** (F6 o la pestaña Escenas): usa la partida guardada o una de ejemplo, con
  Pokémon en la caja 1.

**Datos** (`PCStorage`, se guarda con la partida en `PlayerData.storage`):
- 24 cajas de 30 casillas (6 × 5, como B2W2), con nombre editable (`set_box_name`).
- `deposit(pkmn)` deja un Pokémon en el primer hueco y `get_at` / `set_at` acceden a cada casilla.
- `PlayerData.receive(pkmn)` pone un Pokémon nuevo en el equipo o, si está lleno, en el PC.

**Estados:**

| Estado | Qué se hace |
|---|---|
| **Cuadrícula** (`GRID`) | Mover el cursor por la caja, la cabecera y el equipo. ↑ desde la primera fila: la cabecera, donde ←/→ cambian de caja y A le pone nombre (pantalla de nombres, `rename_box`); L/R cambian de caja en cualquier momento; → desde la última columna: el equipo. A sobre un Pokémon: estado de acción. Select: lo coge directamente. B: salir |
| **Acción** (`ACTION`) | Elegir qué hacer: Mover, Datos, Mote (pantalla de nombres, `rename_pokemon`; también para el equipo), Quitar objeto (a la mochila), Liberar, Cancelar. ↑/↓ y A; B vuelve |
| **Confirmar** (`CONFIRM`) | Sí / No (liberar) |
| **Nombre** (`NAMING`) | La pantalla de nombres (`NameInputScreen`, `docs/NAME_INPUT.md`) está abierta encima; al cerrarla vuelve a la cuadrícula (`box_renamed`, `pokemon_renamed`) |

**Mover:** el Pokémon queda «en la mano» (su casilla se marca y él va dibujado sobre el cursor).
En la cuadrícula, A lo deja; si hay otro Pokémon, se cambian el sitio. B lo devuelve. El equipo no
deja huecos y no puede quedarse sin un Pokémon capaz de combatir. No hay «ordenar».

**Estado de cada casilla** (`StorageSlot`):
- `state` (vacía u ocupada);
- `hovered` (bajo el cursor: el icono se anima);
- `picked` (cogida para moverla);
- marca de objeto.

Cada estado tiene su estilo (`style_empty`, `style_filled`, `style_hovered`, `style_picked`).

**Piezas** (cada una es una escena; se cambian o se sustituyen en el editor):

| Escena | Qué es |
|---|---|
| `storage_slot.tscn` (`StorageSlot`) | Una casilla: icono de menú del Pokémon (`graphics/pokemon/icons`; si no hay, su sprite) |
| `storage_box_view.tscn` (`StorageBoxView`) | Cabecera con el nombre, las flechas y el contador, y la cuadrícula (`GridContainer`, `columns`) |
| `storage_party_view.tscn` (`StoragePartyView`) | El equipo |
| `storage_info_panel.tscn` (`StorageInfoPanel`) | Los datos del Pokémon elegido (`Label`): sprite, nombre, número, nivel, sexo, tipos, habilidad, objeto y naturaleza |
| `storage_action_menu.tscn` (`StorageActionMenu`) | El menú de acciones con `TranslatedButton` |

**Callbacks:**
- **Señales:** `opened`, `closed`, `state_changed`, `cursor_moved(área, índice)`,
  `pokemon_hovered`, `box_changed`, `action_chosen(acción, pkmn)`, `pokemon_picked`,
  `pokemon_moved(pkmn, de, a)`, `pokemon_released`, `summary_requested` e `item_taken`.
- **`actions_for`:** `func(pkmn, dónde) -> Array` con las claves del menú.
- **`on_action`:** `func(acción, pkmn, dónde) -> bool` para acciones propias (true si las hace).
- **`can_release`:** `func(pkmn) -> bool`.
- **`summary_handler`:** `func(pkmn)`.
- **`StorageInfoPanel.format_callback`:** `func(pkmn, info)` para retocar los textos.

```gdscript
var pc := StorageScreen.open_overlay(self)
pc.actions_for = func(p, w): return ["STORAGE_MOVE", "MI_ACCION", "STORAGE_CANCEL"]
pc.on_action = func(a, p, w):
	if a == "MI_ACCION":
		print("Hecho con ", p.display_name())
		return true
	return false
```

**Iconos:** la plantilla trae los de las especies de muestra. Los demás se importan con la pestaña
«Recursos» (icono de menú, `docs/ASSETS.md`).

## Capturas
`tools/dev/capture_screens.sh [CARPETA] [nombres]` saca, en el sandbox, capturas de:
- Pokémon siguiéndote;
- NPC acompañante;
- combate;
- PC;
- mochila.

Por defecto las guarda en `docs/screenshots/`. Nombres: `following_pokemon`, `npc_follower`,
`battle`, `pc_storage`, `bag`.
