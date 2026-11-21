extends CharacterBody2D

@export var speed: float = 200

@onready var sprite: Sprite2D = $Sprite2D

func _physics_process(_delta: float) -> void:
	var dir:=Input.get_vector("move_left","move_right","move_up","move_down")
	velocity = speed * dir
	move_and_slide()
	_update_face(dir)

func _update_face(dir:Vector2)->void:
	if dir==Vector2.ZERO:
		return
	if absf(dir.x) > absf(dir.y):
		sprite.flip_h = dir.x<0.0
