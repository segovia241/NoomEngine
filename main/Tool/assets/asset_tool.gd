extends Control
class_name AssetImportTool

## Pestaña «Recursos»: importar sprites de combate (fijos o animados), sprites del mapa, iconos
## de menú, gritos e iconos de objetos al proyecto abierto, de uno en uno o por lotes.
##   1. Suelta archivos o carpetas en la ventana (o «Añadir archivos / carpeta»).
##   2. Nova detecta qué es cada uno y a qué especie u objeto va (NovaAssetImporter) y lo enseña
##      en la vista previa: verde bien, amarillo con aviso, gris se salta, rojo no se puede.
##   3. «Importar». Al ejecutar el proyecto, Godot importa lo nuevo.
## Opcional: el tipo de todos, «a estas especies» (cada archivo a las que digas: «pikachu, eevee»,
## «1-151», «gen 3», «todas») o «solo estas especies» como filtro, y la variante.

const STATUS_COLORS := {
	NovaAssetImporter.Status.OK: Color(0.55, 0.9, 0.55),
	NovaAssetImporter.Status.WARN: Color(1.0, 0.85, 0.4),
	NovaAssetImporter.Status.SKIP: Color(0.6, 0.6, 0.6),
	NovaAssetImporter.Status.ERROR: Color(1.0, 0.45, 0.45),
}
const STATUS_TEXT := {
	NovaAssetImporter.Status.OK: "Bien", NovaAssetImporter.Status.WARN: "Aviso",
	NovaAssetImporter.Status.SKIP: "Se salta", NovaAssetImporter.Status.ERROR: "No se puede",
}
const KIND_ORDER := [NovaAssetImporter.Kind.AUTO, NovaAssetImporter.Kind.FRONT, NovaAssetImporter.Kind.BACK,
	NovaAssetImporter.Kind.ANIM_FRONT, NovaAssetImporter.Kind.ANIM_BACK, NovaAssetImporter.Kind.OVERWORLD,
	NovaAssetImporter.Kind.ICON, NovaAssetImporter.Kind.CRY, NovaAssetImporter.Kind.ITEM_ICON]

## Archivos y carpetas añadidos.
var sources := PackedStringArray()
## Filas de la vista previa (NovaAssetImporter.plan).
var rows: Array = []

var coverage_label: Label
var drop_label: Label
var only_missing: CheckBox
var kind_option: OptionButton
var mode_option: OptionButton
var species_edit: LineEdit
var shiny_check: CheckBox
var female_check: CheckBox
var forms_check: CheckBox
var tree: Tree
var row_species: LineEdit
var row_kind: OptionButton
var row_shiny: CheckBox
var row_female: CheckBox
var row_box: HBoxContainer
var summary_label: Label
var import_button: Button
var files_dialog: FileDialog
var dir_dialog: FileDialog
var req_dialog: AcceptDialog

var _importer: NovaAssetImporter
var _selected := -1


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	visibility_changed.connect(func() -> void:
		if is_visible_in_tree():
			refresh_coverage())
	refresh_coverage.call_deferred()
	get_window().files_dropped.connect(_on_files_dropped)


func _exit_tree() -> void:
	if get_window().files_dropped.is_connected(_on_files_dropped):
		get_window().files_dropped.disconnect(_on_files_dropped)


func _project() -> String:
	return NovaProject.path_project


func _make_importer() -> NovaAssetImporter:
	var imp := NovaAssetImporter.new(_project())
	imp.only_missing = only_missing.button_pressed
	imp.force_kind = KIND_ORDER[kind_option.selected]
	var text := species_edit.text.strip_edges()
	if mode_option.selected == 1:
		imp.targets = NovaAssetImporter.parse_species(text)
	elif not text.is_empty():
		imp.only_species = NovaAssetImporter.parse_species(text)
	imp.shiny = shiny_check.button_pressed
	imp.female = female_check.button_pressed
	imp.include_forms = forms_check.button_pressed
	return imp


# ---------------------------------------------------------------------------
# Interfaz
# ---------------------------------------------------------------------------

func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)
	add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	margin.add_child(root)

	# Cabecera: título, qué tiene el proyecto y requisitos.
	var head := HBoxContainer.new()
	root.add_child(head)
	var title := Label.new()
	title.text = "Importar recursos"
	title.add_theme_font_size_override("font_size", 22)
	head.add_child(title)
	coverage_label = Label.new()
	coverage_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coverage_label.modulate = Color(1, 1, 1, 0.7)
	coverage_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_child(coverage_label)
	var req := Button.new()
	req.text = "Requisitos de las imágenes"
	req.pressed.connect(_show_requirements)
	head.add_child(req)

	# Zona para soltar.
	var drop := PanelContainer.new()
	drop.custom_minimum_size = Vector2(0, 86)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.12, 0.13, 0.16)
	sb.border_color = Color(0.4, 0.55, 0.9, 0.8)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	drop.add_theme_stylebox_override("panel", sb)
	root.add_child(drop)
	var drop_box := VBoxContainer.new()
	drop_box.alignment = BoxContainer.ALIGNMENT_CENTER
	drop.add_child(drop_box)
	drop_label = Label.new()
	drop_label.text = "Suelta aquí archivos o carpetas: sprites, animados, sprites del mapa, iconos, gritos, iconos de objetos.\nSe detecta solo qué es cada uno y a qué especie u objeto va (Essentials, PokemonGodotPersonal, pokebw2 o tus nombres)."
	drop_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	drop_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	drop_box.add_child(drop_label)
	var drop_buttons := HBoxContainer.new()
	drop_buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	drop_box.add_child(drop_buttons)
	_button(drop_buttons, "Añadir archivos…", func() -> void: files_dialog.popup_centered_ratio(0.7))
	_button(drop_buttons, "Añadir carpeta…", func() -> void: dir_dialog.popup_centered_ratio(0.7))
	_button(drop_buttons, "Vaciar", func() -> void:
		sources = PackedStringArray()
		replan())

	# Opciones.
	var opts := HBoxContainer.new()
	opts.add_theme_constant_override("separation", 12)
	root.add_child(opts)
	only_missing = CheckBox.new()
	only_missing.text = "Solo lo que falta"
	only_missing.tooltip_text = "No sobrescribir lo que el proyecto ya tiene."
	only_missing.button_pressed = true
	only_missing.toggled.connect(func(_on: bool) -> void: replan())
	opts.add_child(only_missing)
	opts.add_child(_label("Tipo:"))
	kind_option = OptionButton.new()
	for k in KIND_ORDER:
		kind_option.add_item(NovaAssetImporter.KIND_NAMES[k])
	kind_option.tooltip_text = "Automático: lo decide por la carpeta, el nombre y el tamaño."
	kind_option.item_selected.connect(func(_i: int) -> void: replan())
	opts.add_child(kind_option)
	mode_option = OptionButton.new()
	mode_option.add_item("Especie según el nombre del archivo; solo estas:")
	mode_option.add_item("Cada archivo a estas especies:")
	mode_option.item_selected.connect(func(_i: int) -> void: replan())
	opts.add_child(mode_option)
	species_edit = LineEdit.new()
	species_edit.placeholder_text = "(todas)  ej.: pikachu, eevee · 1-151 · gen 3 · todas · base"
	species_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	species_edit.text_submitted.connect(func(_t: String) -> void: replan())
	species_edit.focus_exited.connect(replan)
	opts.add_child(species_edit)
	shiny_check = CheckBox.new()
	shiny_check.text = "Variocolor"
	shiny_check.tooltip_text = "Para los archivos que no digan su variante (o con «a estas especies»)."
	shiny_check.toggled.connect(func(_on: bool) -> void: replan())
	opts.add_child(shiny_check)
	female_check = CheckBox.new()
	female_check.text = "Hembra"
	female_check.toggled.connect(func(_on: bool) -> void: replan())
	opts.add_child(female_check)
	forms_check = CheckBox.new()
	forms_check.text = "Formas"
	forms_check.tooltip_text = "Importar también las formas (Mega, regionales...)."
	forms_check.button_pressed = true
	forms_check.toggled.connect(func(_on: bool) -> void: replan())
	opts.add_child(forms_check)

	# Vista previa.
	tree = Tree.new()
	tree.columns = 5
	tree.column_titles_visible = true
	for i in 5:
		tree.set_column_title(i, ["", "Archivo", "Tipo", "Especie / objeto", "Destino y notas"][i])
	tree.set_column_expand(0, false)
	tree.set_column_custom_minimum_width(0, 34)
	tree.set_column_expand_ratio(1, 2)
	tree.set_column_expand_ratio(4, 3)
	tree.hide_root = true
	tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tree.item_selected.connect(_on_row_selected)
	tree.item_edited.connect(_on_row_edited)
	root.add_child(tree)

	# Corregir la fila elegida.
	row_box = HBoxContainer.new()
	row_box.add_theme_constant_override("separation", 10)
	row_box.visible = false
	root.add_child(row_box)
	row_box.add_child(_label("Fila elegida:"))
	row_species = LineEdit.new()
	row_species.placeholder_text = "Especie u objeto (nombre, «pikachu-alola», número...)"
	row_species.custom_minimum_size.x = 260
	row_box.add_child(row_species)
	row_kind = OptionButton.new()
	for k in KIND_ORDER.slice(1):
		row_kind.add_item(NovaAssetImporter.KIND_NAMES[k])
	row_box.add_child(row_kind)
	row_shiny = CheckBox.new()
	row_shiny.text = "Variocolor"
	row_box.add_child(row_shiny)
	row_female = CheckBox.new()
	row_female.text = "Hembra"
	row_box.add_child(row_female)
	_button(row_box, "Cambiar", _apply_row_edit)

	# Pie.
	var foot := HBoxContainer.new()
	root.add_child(foot)
	summary_label = Label.new()
	summary_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	foot.add_child(summary_label)
	import_button = Button.new()
	import_button.text = "Importar"
	import_button.custom_minimum_size = Vector2(200, 42)
	import_button.disabled = true
	import_button.pressed.connect(import_now)
	foot.add_child(import_button)

	# Diálogos.
	files_dialog = FileDialog.new()
	files_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILES
	files_dialog.access = FileDialog.ACCESS_FILESYSTEM
	files_dialog.filters = PackedStringArray(["*.png, *.webp, *.jpg, *.ogg, *.wav, *.mp3 ; Imágenes y audio"])
	files_dialog.files_selected.connect(func(paths: PackedStringArray) -> void: add_sources(paths))
	add_child(files_dialog)
	dir_dialog = FileDialog.new()
	dir_dialog.file_mode = FileDialog.FILE_MODE_OPEN_DIR
	dir_dialog.access = FileDialog.ACCESS_FILESYSTEM
	dir_dialog.dir_selected.connect(func(path: String) -> void: add_sources(PackedStringArray([path])))
	add_child(dir_dialog)
	req_dialog = AcceptDialog.new()
	req_dialog.title = "Requisitos de las imágenes y el audio"
	add_child(req_dialog)
	_refresh_summary()


func _label(text: String) -> Label:
	var l := Label.new()
	l.text = text
	return l


func _button(parent: Control, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.pressed.connect(action)
	parent.add_child(b)
	return b


func _show_requirements() -> void:
	var lines: Array = []
	for k in KIND_ORDER.slice(1):
		lines.append("• %s: %s" % [NovaAssetImporter.KIND_NAMES[k], NovaAssetImporter.REQUIREMENTS[k]])
	lines.append("")
	lines.append("Nombres: el de la especie («pikachu», «PIKACHU», «Pikachu-Alola», «025») o el del objeto («POTION»). «_shiny» o una carpeta «shiny»: variocolor; «_female»: hembra; «_1», «_2»: formas de Essentials. Con «Cada archivo a estas especies» el nombre da igual.")
	req_dialog.dialog_text = "\n".join(lines)
	req_dialog.popup_centered(Vector2i(820, 0))


# ---------------------------------------------------------------------------
# Archivos y plan
# ---------------------------------------------------------------------------

func _on_files_dropped(files: PackedStringArray) -> void:
	if is_visible_in_tree():
		add_sources(files)


func add_sources(paths: PackedStringArray) -> void:
	for p in paths:
		if not sources.has(p):
			sources.append(p)
	replan()


## Vuelve a calcular la vista previa con las opciones actuales.
func replan() -> void:
	_selected = -1
	row_box.visible = false
	if _project().is_empty():
		rows = []
		summary_label.text = "Abre un proyecto (o «Probar plantilla» en la pantalla de inicio)."
		_fill_tree()
		return
	_importer = _make_importer()
	rows = _importer.plan(sources)
	_fill_tree()
	_refresh_summary()


func _fill_tree() -> void:
	tree.clear()
	var root := tree.create_item()
	for i in rows.size():
		var r: Dictionary = rows[i]
		var it := tree.create_item(root)
		it.set_cell_mode(0, TreeItem.CELL_MODE_CHECK)
		it.set_editable(0, r["status"] != NovaAssetImporter.Status.ERROR)
		it.set_checked(0, r.get("include", true) and r["status"] in [NovaAssetImporter.Status.OK, NovaAssetImporter.Status.WARN])
		it.set_text(1, String(r["source"]).get_file())
		it.set_tooltip_text(1, r["source"])
		it.set_text(2, NovaAssetImporter.KIND_NAMES[r["kind"]])
		it.set_text(3, NovaAssetImporter.describe_row(r))
		var notes: Array = r["notes"] + r.get("info", [])
		var dest := String(r["dest"])
		it.set_text(4, (dest + ("   · " if not notes.is_empty() and not dest.is_empty() else "")) + " · ".join(notes))
		it.set_tooltip_text(4, "%s\n%s" % [STATUS_TEXT[r["status"]], "\n".join(notes)])
		for c in range(1, 5):
			it.set_custom_color(c, STATUS_COLORS[r["status"]])
		it.set_metadata(0, i)


func _on_row_edited() -> void:
	var it := tree.get_edited()
	if it == null:
		return
	var i: int = it.get_metadata(0)
	rows[i]["include"] = it.is_checked(0)
	if rows[i]["include"] and rows[i]["status"] == NovaAssetImporter.Status.SKIP:
		# Marcar a mano algo que se saltaba (p. ej. «ya existe»): se sobrescribe.
		rows[i]["status"] = NovaAssetImporter.Status.WARN
	_refresh_summary()


func _on_row_selected() -> void:
	var it := tree.get_selected()
	if it == null:
		return
	_selected = it.get_metadata(0)
	var r: Dictionary = rows[_selected]
	row_box.visible = true
	row_species.text = String(r["target"])
	row_kind.selected = maxi(0, KIND_ORDER.find(r["kind"]) - 1)
	row_shiny.button_pressed = r["shiny"]
	row_female.button_pressed = r["female"]


## Corrige la fila elegida con lo que se ha puesto abajo y la vuelve a comprobar.
func _apply_row_edit() -> void:
	if _selected < 0 or _importer == null:
		return
	var r: Dictionary = rows[_selected]
	var kind: int = KIND_ORDER[row_kind.selected + 1]
	var text := row_species.text.strip_edges()
	r["kind"] = kind
	r["target"] = BattleStageView.sprite_id(text) if kind == NovaAssetImporter.Kind.ITEM_ICON else NovaAssetImporter.resolve_species(text)
	r["shiny"] = row_shiny.button_pressed
	r["female"] = row_female.button_pressed
	var was := _selected
	rows[was] = _importer.refresh_row(r)
	_fill_tree()
	_refresh_summary()


func _refresh_summary() -> void:
	var counts := {}
	var to_import := 0
	for r in rows:
		counts[r["status"]] = int(counts.get(r["status"], 0)) + 1
		if r.get("include", true) and r["status"] in [NovaAssetImporter.Status.OK, NovaAssetImporter.Status.WARN]:
			to_import += 1
	if rows.is_empty():
		summary_label.text = "Nada que importar todavía." if not _project().is_empty() else summary_label.text
	else:
		summary_label.text = "%d archivos: %d bien, %d con aviso, %d se saltan, %d no se pueden." % [rows.size(),
			counts.get(NovaAssetImporter.Status.OK, 0), counts.get(NovaAssetImporter.Status.WARN, 0),
			counts.get(NovaAssetImporter.Status.SKIP, 0), counts.get(NovaAssetImporter.Status.ERROR, 0)]
	import_button.text = "Importar (%d)" % to_import
	import_button.disabled = to_import == 0


func refresh_coverage() -> void:
	if _project().is_empty():
		coverage_label.text = "Sin proyecto abierto."
		return
	var c := NovaAssetImporter.new(_project()).coverage()
	coverage_label.text = "El proyecto tiene, de %d especies: %d sprites · %d animados · %d de mapa · %d iconos · %d gritos   |   %d/%d objetos con icono" % [
		c["species"], c["front"], c["animated"], c["overworld"], c["icons"], c["cries"], c["item_icons"], c["items"]]


## Importa las filas marcadas.
func import_now() -> void:
	if _importer == null:
		return
	var res := _importer.apply(rows)
	var text := "Importados %d archivos." % res["written"]
	if not res["failed"].is_empty():
		text += " Fallaron %d: %s" % [res["failed"].size(), res["failed"].slice(0, 3)]
	text += " Se cargan al ejecutar el proyecto."
	sources = PackedStringArray()
	rows = []
	_fill_tree()
	refresh_coverage()
	_refresh_summary()
	summary_label.text = text
