extends Area2D

signal activated

@onready var sprite: CanvasItem = $Sprite2D

var _activated: bool = false

func _ready() -> void:
	monitoring = false
	visible = false
	body_entered.connect(_on_body_entered)

func unlock() -> void:
	visible = true
	monitoring = true
	for body in get_overlapping_bodies():
		_try_activate(body)

func _on_body_entered(body: Node2D) -> void:
	_try_activate(body)

func _try_activate(body: Node2D) -> void:
	if _activated:
		return
	if body.is_in_group("player"):
		_activated = true
		activated.emit()
