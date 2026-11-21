extends Control
class_name BattleLabTool
## Battle Lab: escena de pruebas de combates individuales y dobles con el motor nativo.
## Cada lado (tú y la IA) usa un equipo aleatorio o uno creado/editado en el constructor
## (importar/exportar texto de Showdown, guardar/cargar `BattleTeam` .tres, validar contra
## cualquier formato). El combate se juega en el Battle Sim incrustado: tú eliges las
## acciones de P1 (o miras IA contra IA) con todas las mecánicas (Mega, Z, Ultra Burst,
## Dynamax/Gigamax y Tera).
##
## Abrir con F6 sobre la escena, o como pestaña «Battle Lab» de la herramienta.

const MODES: Array[String] = ["Individual", "Dobles"]
const CONTROL_LABELS: Array[String] = ["Yo contra la IA", "IA contra IA (observar)"]

var mode_opt: OptionButton
var gen_opt: OptionButton
var control_opt: OptionButton
var seed_edit: LineEdit
var start_btn: Button
var status_label: Label
var tabs: TabContainer
var player_editor: BattleTeamEditor
var ai_editor: BattleTeamEditor
var sim: BattleSimTool

var _ready_dex: bool = false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for s in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + s, 12)
	add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)
	root.add_child(_build_bar())

	tabs = TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(tabs)

	var teams := HBoxContainer.new()
	teams.name = "Equipos"
	teams.add_theme_constant_override("separation", 16)
	tabs.add_child(teams)
	player_editor = _make_editor("Tu equipo", Color("#6cb6ff"))
	teams.add_child(player_editor)
	teams.add_child(VSeparator.new())
	ai_editor = _make_editor("Equipo de la IA", Color("#ff8c6c"))
	teams.add_child(ai_editor)

	sim = load("res://main/Tool/battle_sim/BattleSim.tscn").instantiate()
	sim.name = "Combate"
	tabs.add_child(sim)
	sim.set_setup_visible(false)
	sim.battle_finished.connect(_on_battle_finished)

	_fill_gens()
	start_btn.disabled = true
	_set_status("Cargando el Dex…")
	_load_dex.call_deferred()


func _make_editor(title: String, accent: Color) -> BattleTeamEditor:
	var e := BattleTeamEditor.new()
	e.title = title
	e.accent = accent
	e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	e.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return e


func _build_bar() -> Control:
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 8)
	var title := Label.new()
	title.text = "Battle Lab"
	title.theme_type_variation = NovaEstilo.SUBTITULO
	row.add_child(title)

	mode_opt = OptionButton.new()
	for m in MODES:
		mode_opt.add_item(m)
	mode_opt.item_selected.connect(func(_i: int) -> void:
		_fill_gens()
		_configure_editors())
	row.add_child(mode_opt)

	gen_opt = OptionButton.new()
	gen_opt.item_selected.connect(func(_i: int) -> void: _configure_editors())
	row.add_child(gen_opt)

	control_opt = OptionButton.new()
	for c in CONTROL_LABELS:
		control_opt.add_item(c)
	row.add_child(control_opt)

	seed_edit = LineEdit.new()
	seed_edit.placeholder_text = "seed 1,2,3,4 (vacío = aleatoria)"
	seed_edit.custom_minimum_size.x = 220
	row.add_child(seed_edit)

	start_btn = Button.new()
	start_btn.text = "Comenzar combate"
	start_btn.theme_type_variation = NovaEstilo.BOTON_PRIMARIO
	start_btn.pressed.connect(start)
	row.add_child(start_btn)

	status_label = Label.new()
	row.add_child(status_label)
	return row


func _fill_gens() -> void:
	var prev := get_gen() if gen_opt.item_count > 0 else 9
	gen_opt.clear()
	var lowest := 3 if is_doubles() else 1
	for g in range(9, lowest - 1, -1):
		gen_opt.add_item("Gen %d" % g, g)
	gen_opt.select(gen_opt.get_item_index(clampi(prev, lowest, 9)))


func _load_dex() -> void:
	await get_tree().process_frame
	BattleTeamEditor.catalog(get_gen())
	_ready_dex = true
	_configure_editors()
	start_btn.disabled = false
	_set_status("Listo.")


func _configure_editors() -> void:
	if not _ready_dex:
		return
	for e in [player_editor, ai_editor]:
		(e as BattleTeamEditor).configure(get_gen(), is_doubles())


# ===========================================================================
# API
# ===========================================================================

func is_doubles() -> bool:
	return mode_opt.selected == 1


func get_gen() -> int:
	return gen_opt.get_item_id(gen_opt.selected)


func get_format() -> String:
	return "gen%d%scustomgame" % [get_gen(), "doubles" if is_doubles() else ""]


func set_mode(doubles: bool, gen: int = 9) -> void:
	mode_opt.select(1 if doubles else 0)
	_fill_gens()
	gen_opt.select(gen_opt.get_item_index(gen))
	_configure_editors()


## Empieza el combate con los equipos actuales. Devuelve "" o el motivo por el que no se pudo.
func start() -> String:
	if not _ready_dex:
		return "El Dex aún se está cargando."
	for e in [player_editor, ai_editor]:
		var problem := (e as BattleTeamEditor).check_ready()
		if not problem.is_empty():
			_set_status(problem, true)
			return problem
	var teams := {"p1": player_editor.get_team_for_battle(), "p2": ai_editor.get_team_for_battle()}
	var control := 1 if control_opt.selected == 0 else 0
	var names := {"p1": "Tú" if control == 1 else "IA 1", "p2": "IA" if control == 1 else "IA 2"}
	sim.start_with(get_format(), teams, control, seed_edit.text.strip_edges(), names)
	tabs.current_tab = sim.get_index()
	_set_status("Combate en curso: %s" % get_format())
	return ""


func _on_battle_finished(winner: String) -> void:
	_set_status("Empate." if winner == "-" else ("Ganador: %s" % winner if not winner.is_empty() else "Combate detenido."))


func _set_status(text: String, warn: bool = false) -> void:
	status_label.text = text
	status_label.theme_type_variation = NovaEstilo.TEXTO_ERROR if warn else NovaEstilo.TEXTO_SECUNDARIO
