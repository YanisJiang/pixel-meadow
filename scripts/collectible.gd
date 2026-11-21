extends Area2D

signal collected

@export var icon: Texture2D

@onready var sprite: Sprite2D = $Sprite2D

var _taken: bool = false

func _ready() -> void:
	if icon != null:
		sprite.texture = icon
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if _taken:
		return
	if not body.is_in_group("player"):
		return
	_taken = true
	set_deferred("monitoring", false)
	collected.emit()
	var tw := create_tween()
	tw.tween_property(sprite, "scale", Vector2(1.45, 1.45), 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(sprite, "modulate:a", 0.0, 0.16)
	tw.tween_callback(queue_free)
