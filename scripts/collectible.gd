extends Area2D

signal collected

@export var icon: Texture2D

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	if icon != null:
		sprite.texture = icon
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		collected.emit()
		queue_free()
