extends Control

@onready var back_button: Button = $Panel/BackButton

func _ready() -> void:
	back_button.pressed.connect(_on_back)
	back_button.grab_focus()

func _on_back() -> void:
	get_tree().change_scene_to_file("res://scenes/title.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_back()
