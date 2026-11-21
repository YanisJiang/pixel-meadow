extends Area2D

signal activated

@onready var sprite: CanvasItem = $Sprite2D

var _activated: bool = false
var _unlocked: bool = false

func _ready() -> void:
	monitoring = false
	visible = true
	# 锁定态：半透明，仍能看到出口位置
	modulate = Color(0.45, 0.5, 0.65, 0.85)
	body_entered.connect(_on_body_entered)

func unlock() -> void:
	if _unlocked:
		return
	_unlocked = true
	modulate = Color.WHITE
	monitoring = true
	var base := scale
	scale = base * 0.85
	var tw := create_tween()
	tw.tween_property(self, "scale", base * 1.12, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "scale", base, 0.1)
	for body in get_overlapping_bodies():
		_try_activate(body)

func _on_body_entered(body: Node2D) -> void:
	_try_activate(body)

func _try_activate(body: Node2D) -> void:
	if not _unlocked or _activated:
		return
	if body.is_in_group("player"):
		_activated = true
		activated.emit()
