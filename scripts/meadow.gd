extends Node2D

@export var target: int = 8
@export var map_size: Vector2i = Vector2i(24, 14)
@export var grass_atlas: Vector2i = Vector2i(1, 0)
@export var path_atlas: Vector2i = Vector2i(3, 0)

@onready var ground: TileMapLayer = $Ground
@onready var entities: Node2D = $Entities
@onready var items: Node2D = $Entities/Items
@onready var exit: Area2D = $Entities/Exit
@onready var player: Node2D = $Entities/Player
@onready var hud_panel: Control = $UI/HudPanel
@onready var collect_label: Label = $UI/HudPanel/CollectLabel
@onready var hint_label: Label = $UI/HintLabel
@onready var win_panel: Control = $UI/WinPanel
@onready var win_label: Label = $UI/WinPanel/WinLabel
@onready var replay_button: Button = $UI/WinPanel/ReplayButton
@onready var next_button: Button = $UI/WinPanel/NextButton
@onready var title_button: Button = $UI/WinPanel/TitleButton
@onready var mute_label: Label = $UI/MuteLabel
@onready var pause_panel: Control = $UI/PausePanel
@onready var resume_button: Button = $UI/PausePanel/ResumeButton
@onready var pause_restart_button: Button = $UI/PausePanel/RestartButton
@onready var pause_title_button: Button = $UI/PausePanel/TitleButton
@onready var bgm: AudioStreamPlayer = $Audio/BGM
@onready var sfx: AudioStreamPlayer = $Audio/SFX

const FOOD_TEXTURES: Array[Texture2D] = [
	preload("res://assets/items/ninja-food/Onigiri.png"),
	preload("res://assets/items/ninja-food/FortuneCookie.png"),
	preload("res://assets/items/ninja-food/Honey.png"),
	preload("res://assets/items/ninja-food/Fish.png"),
]
const COLLECTIBLE_SCENE: PackedScene = preload("res://scenes/collectible.tscn")
const BGM_PEACEFUL: AudioStream = preload("res://assets/audio/music/peaceful.ogg")
const BGM_SUNNY: AudioStream = preload("res://assets/audio/music/sunny.ogg")
const TITLE_SCENE := "res://scenes/title.tscn"

var _count: int = 0
var _won: bool = false
var _level: int = 1
var _bgm_pre_pause_db: float = -8.0
var _start_msec: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	bgm.process_mode = Node.PROCESS_MODE_ALWAYS
	$UI.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_panel.visible = false
	win_panel.visible = false
	win_panel.pivot_offset = Vector2(120, 80)
	_level = Settings.selected_level
	_apply_level_config()
	_apply_settings_from_autoload()
	_build_ground()
	_place_obstacles()
	_assign_food_icons()
	replay_button.pressed.connect(_on_replay_pressed)
	next_button.pressed.connect(_on_next_level)
	title_button.pressed.connect(_go_title)
	resume_button.pressed.connect(_set_paused.bind(false))
	pause_restart_button.pressed.connect(_reload)
	pause_title_button.pressed.connect(_go_title)
	_refresh_hud()
	_refresh_hint()
	_maybe_show_first_tip()
	_refresh_mute_label()
	exit.activated.connect(_on_exit_activated)
	_play_bgm(BGM_SUNNY if Settings.sunny_track else BGM_PEACEFUL)
	_start_msec = Time.get_ticks_msec()

func _apply_level_config() -> void:
	next_button.visible = false
	if _level >= 2:
		target = 12
		map_size = Vector2i(28, 16)
		player.position = Vector2(48, 128)
		exit.position = Vector2(416, 128)
		_spawn_extra_collectibles([
			Vector2(144, 96), Vector2(240, 64), Vector2(336, 160), Vector2(380, 96),
		])
	else:
		target = 8
		map_size = Vector2i(24, 14)

func _spawn_extra_collectibles(positions: Array) -> void:
	for pos in positions:
		var c: Area2D = COLLECTIBLE_SCENE.instantiate()
		c.position = pos
		items.add_child(c)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if _won:
			return
		_set_paused(not get_tree().paused)
		get_viewport().set_input_as_handled()
		return
	if get_tree().paused:
		return
	if event.is_action_pressed("ui_accept") and _won:
		_reload()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_R:
				if _won:
					_reload()
			KEY_M:
				_toggle_mute()
			KEY_BRACKETLEFT:
				_adjust_bgm(-2.0)
			KEY_BRACKETRIGHT:
				_adjust_bgm(2.0)
			KEY_N:
				_toggle_bgm_track()

func _apply_settings_from_autoload() -> void:
	bgm.volume_db = Settings.bgm_db
	if Settings.muted:
		bgm.stop()
	_refresh_mute_label()

func _build_ground() -> void:
	var texture: Texture2D = preload("res://assets/tiles/tiny-town/tilemap_packed.png")
	var source := TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = Vector2i(16, 16)
	var tileset := TileSet.new()
	tileset.add_source(source, 0)
	for x in range(12):
		for y in range(11):
			var coords := Vector2i(x, y)
			if not source.has_tile(coords):
				source.create_tile(coords)
	ground.tile_set = tileset
	for x in range(map_size.x):
		for y in range(map_size.y):
			var atlas := grass_atlas
			if y == map_size.y / 2 and x > 1 and x < map_size.x - 2:
				atlas = path_atlas
			ground.set_cell(Vector2i(x, y), 0, atlas)

func _place_obstacles() -> void:
	var tree_cells: Array[Vector2i] = [
		Vector2i(2, 1), Vector2i(3, 2), Vector2i(8, 1), Vector2i(18, 2), Vector2i(21, 1),
		Vector2i(1, 10), Vector2i(5, 12), Vector2i(14, 12), Vector2i(20, 11), Vector2i(22, 9),
	]
	var flower_cells: Array[Vector2i] = [
		Vector2i(6, 4), Vector2i(12, 3), Vector2i(19, 5), Vector2i(4, 8), Vector2i(15, 9),
	]
	var fence_cells: Array[Vector2i] = [
		Vector2i(10, 0), Vector2i(11, 0), Vector2i(12, 0), Vector2i(13, 0),
	]
	var sign_cells: Array[Vector2i] = [Vector2i(21, 7)]
	if _level >= 2:
		tree_cells.append_array([Vector2i(25, 2), Vector2i(26, 12), Vector2i(4, 14)])
		flower_cells.append_array([Vector2i(22, 6), Vector2i(17, 13)])
		sign_cells = [Vector2i(25, 8)]
	var tree_atlas := Vector2i(1, 1)
	var flower_atlas := Vector2i(4, 1)
	var fence_atlas := Vector2i(8, 4)
	var sign_atlas := Vector2i(9, 7)
	for cell in tree_cells:
		_spawn_static_decor(cell, tree_atlas, true)
	for cell in flower_cells:
		_spawn_static_decor(cell, flower_atlas, false)
	for cell in fence_cells:
		_spawn_static_decor(cell, fence_atlas, true)
	for cell in sign_cells:
		_spawn_static_decor(cell, sign_atlas, false)

func _spawn_static_decor(cell: Vector2i, atlas: Vector2i, blocking: bool) -> void:
	if cell.x < 0 or cell.y < 0 or cell.x >= map_size.x or cell.y >= map_size.y:
		return
	var root: Node2D
	if blocking:
		root = StaticBody2D.new()
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(10, 10)
		shape.shape = rect
		root.add_child(shape)
	else:
		root = Node2D.new()
	root.position = Vector2(cell.x * 16 + 8, cell.y * 16 + 8)
	var sprite := Sprite2D.new()
	sprite.texture = preload("res://assets/tiles/tiny-town/tilemap_packed.png")
	sprite.region_enabled = true
	sprite.region_rect = Rect2(atlas.x * 16, atlas.y * 16, 16, 16)
	sprite.centered = true
	root.add_child(sprite)
	entities.add_child(root)

func _assign_food_icons() -> void:
	var i := 0
	for child in items.get_children():
		if not child.has_signal("collected"):
			continue
		var tex: Texture2D = FOOD_TEXTURES[i % FOOD_TEXTURES.size()]
		child.set("icon", tex)
		if child.has_node("Sprite2D"):
			child.get_node("Sprite2D").texture = tex
		if not child.collected.is_connected(_on_collected):
			child.collected.connect(_on_collected)
		i += 1

func _on_collected() -> void:
	if _won:
		return
	_count += 1
	_refresh_hud()
	_pulse_hud()
	_refresh_hint()
	_play_sfx(preload("res://assets/audio/sfx/coin.wav"))
	if _count >= target:
		exit.unlock()
		hint_label.text = "出口已亮起，走过去通关"

func _on_exit_activated() -> void:
	if _won:
		return
	_won = true
	_set_paused(false)
	var seconds := (Time.get_ticks_msec() - _start_msec) / 1000.0
	var improved := Settings.record_win(_level, seconds)
	win_panel.visible = true
	win_panel.scale = Vector2(0.85, 0.85)
	win_panel.modulate.a = 0.0
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(win_panel, "modulate:a", 1.0, 0.2)
	tw.parallel().tween_property(win_panel, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var record_tag := " · 新纪录！" if improved else ""
	if _level == 1:
		win_label.text = "普通关通关！%.1fs%s" % [seconds, record_tag]
		next_button.visible = true
		hint_label.text = "可挑战下一关，或回标题"
	else:
		win_label.text = "挑战通关！%.1fs%s" % [seconds, record_tag]
		next_button.visible = false
		hint_label.text = "再玩一次或回标题"
	_play_sfx(preload("res://assets/audio/sfx/success.wav"))

func _maybe_show_first_tip() -> void:
	if Settings.seen_tip or _level != 1:
		return
	hint_label.text = "收集食物 → 出口亮起 → 走进去"
	Settings.seen_tip = true
	Settings.save_to_disk()
	get_tree().create_timer(4.0).timeout.connect(_refresh_hint)

func _pulse_hud() -> void:
	hud_panel.scale = Vector2.ONE
	var tw := create_tween()
	tw.tween_property(hud_panel, "scale", Vector2(1.08, 1.08), 0.08)
	tw.tween_property(hud_panel, "scale", Vector2.ONE, 0.12)

func _on_replay_pressed() -> void:
	_reload()

func _on_next_level() -> void:
	Settings.selected_level = 2
	_set_paused(false)
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _reload() -> void:
	_set_paused(false)
	get_tree().reload_current_scene()

func _go_title() -> void:
	_set_paused(false)
	get_tree().change_scene_to_file(TITLE_SCENE)

func _set_paused(value: bool) -> void:
	if value:
		_bgm_pre_pause_db = bgm.volume_db
		bgm.volume_db = minf(_bgm_pre_pause_db - 6.0, _bgm_pre_pause_db)
	else:
		if not Settings.muted:
			bgm.volume_db = Settings.bgm_db
	get_tree().paused = value
	pause_panel.visible = value
	if value:
		resume_button.grab_focus()

func _play_bgm(stream: AudioStream) -> void:
	bgm.stream = stream
	bgm.volume_db = Settings.bgm_db
	if not Settings.muted:
		bgm.play()

func _play_sfx(stream: AudioStream) -> void:
	if Settings.muted:
		return
	sfx.stream = stream
	sfx.play()

func _toggle_mute() -> void:
	Settings.muted = not Settings.muted
	if Settings.muted:
		bgm.stop()
	elif bgm.stream:
		bgm.play()
	Settings.save_to_disk()
	_refresh_mute_label()

func _adjust_bgm(delta_db: float) -> void:
	Settings.bgm_db = clampf(Settings.bgm_db + delta_db, -40.0, 0.0)
	if not Settings.muted:
		bgm.volume_db = Settings.bgm_db
	Settings.save_to_disk()
	_refresh_mute_label()

func _toggle_bgm_track() -> void:
	Settings.sunny_track = not Settings.sunny_track
	var stream := BGM_SUNNY if Settings.sunny_track else BGM_PEACEFUL
	var pos := bgm.get_playback_position()
	_play_bgm(stream)
	if not Settings.muted and bgm.stream and bgm.stream.get_length() > pos:
		bgm.seek(pos)
	Settings.save_to_disk()
	_refresh_mute_label()

func _refresh_hud() -> void:
	var tag := "挑战" if _level >= 2 else "普通"
	collect_label.text = "%s %d/%d" % [tag, _count, target]

func _refresh_hint() -> void:
	if _won:
		return
	if _count >= target:
		hint_label.text = "出口已亮起，走过去通关"
	else:
		hint_label.text = "收集食物 · Esc暂停 · M静音 [ ]音量 N切歌"

func _refresh_mute_label() -> void:
	var track := "Sunny" if Settings.sunny_track else "Peaceful"
	if Settings.muted:
		mute_label.text = "静音 · %s" % track
	else:
		mute_label.text = "BGM %.0fdB · %s" % [Settings.bgm_db, track]
