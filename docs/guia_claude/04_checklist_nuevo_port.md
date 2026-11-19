# Lista de comprobación para un port nuevo desde pokebw2

Copiar esta lista al empezar (por ejemplo: entrenadores que te ven, Centro Pokémon que cura,
estaciones, horda, nadar en aguas profundas…).

## Antes de escribir código
- [ ] `git status` limpio y **rama nueva** (`claude-<sistema>`); no trabajar en `main`.
- [ ] Leer `docs/RPG_BASE.md` y el doc del sistema más cercano en `docs/`.
- [ ] Localizar en pokebw2 las funciones y constantes (`grep -rn` en `../pokebw2/src`) y apuntar
      archivo + nombre de función. Mirar también pokeemerald si B2W2 no tiene gráfico/animación
      2D equivalente.
- [ ] Localizar recursos: datos en `res/field/…`, audio en `res/sound/sequences/…`, gráficos en
      `res/graphics/…`. Comprobar si ya se extrajeron (tabla en `02_audio_pokebw2.md`, `ls
      _templates/project_base/...`).

## Extracción
- [ ] Script `tools/rpg/build_<sistema>.py` con docstring «origen → destino» de cada archivo.
- [ ] Reutilizar `nds_sseq`, `nds_sequence`, `png_rgba`, `nitro_screen`, `nitro_bca`,
      `import_*_sprites.py`. Nada de dependencias nuevas de pip.
- [ ] Salida solo a `_templates/project_base/`; recursos `.tres` escritos por el script.
- [ ] Escuchar/mirar el resultado antes de seguir.

## Motor y plantilla
- [ ] Código en `addons/nova_rpg/<sistema>/` con `class_name` y comentarios citando pokebw2.
- [ ] El motor **emite señales**; la plantilla (`map_test.gd`, etc.) decide qué hacer.
- [ ] Mapas: tocar `tools/rpg/town_builder.gd` (y `OUTPUTS` de `build_town_maps.gd` si hay
      archivos nuevos), no los `.tscn`.
- [ ] Textos visibles en `translations/nova.csv`.

## Cerrar
- [ ] Regenerar plantilla: `godot --headless --editor --path . --script res://tools/battle/build_template.gd`.
- [ ] Prueba nueva `tests/test_<sistema>.{gd,tscn}` + añadirla a `tests/run_all.sh`.
- [ ] Pasar la prueba nueva y las relacionadas (`test_town_travel`, `test_encounter`,
      `test_project_template`, …); idealmente `tests/run_all.sh` en segundo plano.
- [ ] `docs/<SISTEMA>.md` (funcional) y nota de proceso en esta carpeta si hubo algo no obvio.
- [ ] Commit en español con lista de cambios (estilo de `git log`), solo cuando el usuario lo pida.
