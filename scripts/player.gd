extends CharacterBody2D

@export var speed: float = 120.0
@export var anim_fps: float = 8.0

@onready var sprite: Sprite2D = $Sprite2D

## Walk.png: 4 columns (down, up, left, right) × 4 rows (idle, stepA, idle, stepB)
const COL_DOWN := 0
const COL_UP := 1
const COL_LEFT := 2
const COL_RIGHT := 3
const FRAME := 16

var _dir_col: int = COL_DOWN
var _anim_time: float = 0.0
var _frame_row: int = 0

func _ready() -> void:
	_set_frame(_dir_col, 0)

func _physics_process(delta: float) -> void:
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = dir * speed
	move_and_slide()
	_update_animation(dir, delta)

func _update_animation(dir: Vector2, delta: float) -> void:
	if dir != Vector2.ZERO:
		if absf(dir.x) >= absf(dir.y):
			_dir_col = COL_RIGHT if dir.x > 0.0 else COL_LEFT
		else:
			_dir_col = COL_DOWN if dir.y > 0.0 else COL_UP
		_anim_time += delta
		var frame_dur := 1.0 / anim_fps
		if _anim_time >= frame_dur:
			_anim_time = 0.0
			_frame_row = (_frame_row + 1) % 4
		_set_frame(_dir_col, _frame_row)
	else:
		_anim_time = 0.0
		_frame_row = 0
		_set_frame(_dir_col, 0)

func _set_frame(col: int, row: int) -> void:
	sprite.region_enabled = true
	sprite.region_rect = Rect2(col * FRAME, row * FRAME, FRAME, FRAME)
