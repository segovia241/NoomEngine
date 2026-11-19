# NoomEngine (Nova)

Antes de portar o modificar sistemas o recursos de Black 2 / White 2 (encuentros, música, sonidos,
gráficos, mapas), lee `docs/guia_claude/README.md`: explica de dónde sale cada recurso
(`../pokebw2`, `../pokeemerald`, `../LA BASE DE SKY`, `../PokemonGodotPersonal-main`), qué scripts
de `tools/` lo extraen y el orden para regenerar y probar.

Scripts de eventos (`.pks`, el lenguaje de Poryscript; `addons/nova_script`): uso en
`docs/SCRIPTING.md` y `docs/SCRIPTING_REFERENCIA.md`, proceso y cómo ampliarlo en `docs/guia_claude/05_scripting.md`.

Qué falta para un juego jugable (comparado con B2W2, por fases): `docs/MVP.md`.

Reglas básicas:
- Lo de `_templates/project_base/` es generado por `tools/`: cambia el script, no el resultado.
- Tras tocar `addons/` o `_templates/project_base/`, regenera la plantilla:
  `godot --headless --editor --path . --script res://tools/battle/build_template.gd`.
- Cada sistema tiene su prueba en `tests/` (y en `tests/run_all.sh`).
- Código, comentarios, docs y commits en español. `../pokebw2` es de solo lectura.
