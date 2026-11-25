#!/usr/bin/env bash
# Ejecuta todas las pruebas de Godot. Uso: tests/run_all.sh
cd "$(dirname "$0")/.." || exit 1
rc=0
for t in test_battle_prng test_battle_core test_battle_resources test_battle_native test_battle_ai test_battle_validator test_battle_state test_battle_dex_mods test_battle_dex_full test_battle_species test_tileset_importer test_battle_scene test_battle_sim test_battle_sim_manual test_battle_sim_manual_doubles test_battle_lab test_battle_mechanics test_battle_sim_fuzz test_rpg_movement test_layout_collision test_start_menu_battle test_battle_stage test_battle_sequence test_battle_fx test_combate_doble test_party_screen test_summary_screen test_nombre_lugar test_battle_exp test_level_up test_olvidar_movimiento test_bw2_effects test_evolution test_pokedex test_bag test_capture test_huida test_climas_combate test_megaevolucion test_debug_battle test_followers test_encounter test_sandbox test_assets test_storage test_shaders test_weather test_start_menu test_ability_popup test_battle_end test_perder_centro test_map_battles test_pks_compiler test_scripting test_field_events test_town_travel test_wild_encounters test_tool_tab test_play_tab test_nova_theme test_project_template test_mvp_screens test_trainer_sprites test_rpg_input_toques test_gender_select test_name_input test_seasons test_emerald_tileset test_new_game_intro test_eleccion_inicial test_bw2_overworld test_game_theme test_dinamax test_mecanicas_combate; do
	echo "=== $t"
	timeout 3000 tests/godot_limitado.sh --headless --path . "res://tests/$t.tscn" 2>&1 | grep -E "FAIL|RESULTADO" 
	[ "${PIPESTATUS[0]}" -eq 0 ] || rc=1
done
# Editor de mapas (docs/EDITOR_MAPAS_DISENO.md): una prueba por línea; cada paquete añade la suya.
EDITOR_MAPAS=(
	test_editor_mapas_tscn
	test_editor_mapas_modelo_tileset
	test_editor_mapas_historial
	test_editor_mapas_modelo_proyecto
	test_editor_mapas_modelo_mapa
	test_editor_mapas_ui_lienzo
	test_editor_mapas_ui_paleta
	test_editor_mapas_herramientas
	test_editor_mapas_ui_pestana
	test_editor_mapas_fase1
	test_editor_mapas_eventos
	test_editor_mapas_ui_inspector
	test_editor_mapas_pks
	test_editor_mapas_jugar
	test_editor_mapas_fase2
	test_mapa3d_bw2
	test_editor_mapas_3d
	test_suelo3d_bw2
	test_warps3d_bw2
	test_mensajes_bw2
	test_terreno_editable_3d
	test_personajes_3d
	test_nuevo_mapa_3d
	test_tiles3d
	test_ruta_tiles3d
)
for t in "${EDITOR_MAPAS[@]}"; do
	echo "=== $t"
	timeout 1800 tests/godot_limitado.sh --headless --path . "res://tests/$t.tscn" 2>&1 | grep -E "FAIL|RESULTADO"
	[ "${PIPESTATUS[0]}" -eq 0 ] || rc=1
done
exit $rc
