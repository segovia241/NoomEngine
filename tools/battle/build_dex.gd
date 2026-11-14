extends SceneTree
## Genera los resources del Dex (res://data/dex/<tabla>/<id>.tres) desde los JSON de
## Showdown de tools/battle/data/gen9, y addons/nova_battle/effects/battle_events.gd.
##   node tools/battle/export_data.js        (solo si cambia Showdown; requiere Node)
##   godot --headless --editor --path . --quit   (registra las clases nuevas)
##   godot --headless --editor --path . --script res://tools/battle/build_dex.gd
## (--editor es necesario para que cada .tres reciba su UID)
## Después, regenerar las plantillas: tools/battle/build_template.gd

func _initialize() -> void:
	var t := Time.get_ticks_msec()
	var builder = load("res://tools/battle/dex_builder.gd").new()
	builder.build_all()
	for e in builder.errors:
		push_error(e)
	print("Dex generado en %s (%d errores, %.1f s)" % [builder.out_dir, builder.errors.size(), (Time.get_ticks_msec() - t) / 1000.0])
	quit(1 if not builder.errors.is_empty() else 0)
