extends Control

@onready var start_button: Button = $Panel/StartButton
@onready var challenge_button: Button = $Panel/ChallengeButton
@onready var credits_button: Button = $Panel/CreditsButton
@onready var quit_button: Button = $Panel/QuitButton
@onready var title_label: Label = $Panel/TitleLabel
@onready var subtitle: Label = $Panel/Subtitle
@onready var preview: Sprite2D = $Preview/Sprite2D

const MAIN_SCENE := "res://scenes/main.tscn"
const CREDITS_SCENE := "res://scenes/credits.tscn"
const FRAME := 16

var _anim_t: float = 0.0
var _frame: int = 0

func _ready() -> void:
	start_button.pressed.connect(_on_start)
	challenge_button.pressed.connect(_on_challenge)
	credits_button.pressed.connect(_on_credits)
	quit_button.pressed.connect(_on_quit)
	if OS.has_feature("web"):
		quit_button.visible = false
	_refresh_challenge_button()
	_refresh_subtitle()
	start_button.grab_focus()
	_pulse_title()
	_setup_preview()

func _process(delta: float) -> void:
	if preview == null or preview.texture == null:
		return
	_anim_t += delta
	if _anim_t >= 0.18:
		_anim_t = 0.0
		_frame = (_frame + 1) % 4
		preview.region_rect = Rect2(0, _frame * FRAME, FRAME, FRAME)

func _pulse_title() -> void:
	title_label.pivot_offset = title_label.size / 2.0
	var tw := create_tween().set_loops()
	tw.tween_property(title_label, "scale", Vector2(1.04, 1.04), 0.9).set_trans(Tween.TRANS_SINE)
	tw.tween_property(title_label, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_SINE)

func _setup_preview() -> void:
	preview.texture = preload("res://assets/characters/ninja-boy/Walk.png")
	preview.region_enabled = true
	preview.region_rect = Rect2(0, 0, FRAME, FRAME)
	preview.scale = Vector2(3, 3)

func _refresh_challenge_button() -> void:
	if Settings.challenge_unlocked:
		challenge_button.disabled = false
		challenge_button.text = "挑战关（12 收集）"
	else:
		challenge_button.disabled = true
		challenge_button.text = "挑战关（先通普通关）"

func _refresh_subtitle() -> void:
	var parts: PackedStringArray = ["收集食物 · 打开出口 · 通关"]
	if Settings.best_time_normal > 0.0:
		parts.append("普通最佳 %.1fs" % Settings.best_time_normal)
	if Settings.best_time_challenge > 0.0:
		parts.append("挑战最佳 %.1fs" % Settings.best_time_challenge)
	subtitle.text = " · ".join(parts)

func _on_start() -> void:
	Settings.selected_level = 1
	get_tree().change_scene_to_file(MAIN_SCENE)

func _on_challenge() -> void:
	if not Settings.challenge_unlocked:
		return
	Settings.selected_level = 2
	get_tree().change_scene_to_file(MAIN_SCENE)

func _on_credits() -> void:
	get_tree().change_scene_to_file(CREDITS_SCENE)

func _on_quit() -> void:
	get_tree().quit()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") and start_button.has_focus():
		_on_start()
