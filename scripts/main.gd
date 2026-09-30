extends Control

@onready var create_dialog: ConfirmationDialog = $ConfirmationDialog
@onready var button_2: Button = $Control/HBoxContainer/OpenProject
@onready var button: Button = $Control/HBoxContainer/NewProject


func _ready() -> void:
	button.pressed.connect(_on_create_project_pressed)
	button_2.pressed.connect(_on_open_project_pressed)
	create_dialog.project_created.connect(_on_project_created)


func _on_create_project_pressed() -> void:
	create_dialog.popup_centered_ratio(0.5)


func _on_open_project_pressed() -> void:
	print("Abrir proyecto — pendiente")


func _on_project_created(path: String, project_name: String) -> void:
	print("Proyecto creado: ", project_name)
	print("Ruta: ", path)
	# Aquí luego cargas el editor del proyecto:
	# get_tree().change_scene_to_file("res://scenes/editor.tscn")
