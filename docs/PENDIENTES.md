# Pendientes por revisar

Cosas que faltan o que quedaron a medias. Al resolver una, se borra de aquí.

## Evolución
- **Movimientos de evolución exclusivos:** no se enseñan; solo los de su nivel.
- **Métodos de contador y evento:** el juego tiene que darles valor; hasta entonces no se cumplen
  (`LevelWalk`, `LevelCoins`, `LevelUseMoveCount`, `BattleDealCriticalHit`, `Event`…, con
  `Evolutions.register_check`).

## Seguidores
- **Aliado en combate del NPC acompañante:** `pair_trainer()` da su entrenador, pero el combate
  todavía no lo pone a tu lado en dobles.
- **Variocolor de mapa que falta en la fuente:** unas 40 especies de PokemonGodotPersonal no traen
  `overworld_shiny.png`; se copia la normal, así que en el mapa no se ven variocolores.
