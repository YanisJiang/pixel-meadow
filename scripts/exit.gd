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
	print("Exit unlocked")
	# 若玩家已经站在出口上，body_entered 不会再发，这里补一次检测
	for body in get_overlapping_bodies():
		_try_activate(body)

func _on_body_entered(body: Node2D) -> void:
	_try_activate(body)

func _try_activate(body: Node2D) -> void:
	if _activated:
		return
	if body.is_in_group("player"):
		_activated = true
		print("Exit activated! (Task 5 OK — 通关文字要等 Task 6)")
		activated.emit()

func _unhandled_input(event: InputEvent) -> void:
	# 仅测试用：空格/回车解锁；Task 6 接好后可删掉整段
	if event.is_action_pressed("ui_accept"):
		unlock()
