extends Node2D

@export var target: int = 8
@export var map_size: Vector2i = Vector2i(24, 14)
@export var grass_atlas: Vector2i = Vector2i(1, 0)
@export var path_atlas: Vector2i = Vector2i(3, 0)
@export var bgm_volume_db: float = -8.0

@onready var ground: TileMapLayer = $Ground
@onready var entities: Node2D = $Entities
@onready var items: Node2D = $Entities/Items
@onready var exit: Area2D = $Entities/Exit
@onready var collect_label: Label = $UI/HudPanel/CollectLabel
@onready var hint_label: Label = $UI/HintLabel
@onready var win_panel: Control = $UI/WinPanel
@onready var win_label: Label = $UI/WinPanel/WinLabel
@onready var replay_button: Button = $UI/WinPanel/ReplayButton
@onready var mute_label: Label = $UI/MuteLabel
@onready var bgm: AudioStreamPlayer = $Audio/BGM
@onready var sfx: AudioStreamPlayer = $Audio/SFX

const FOOD_TEXTURES: Array[Texture2D] = [
	preload("res://assets/items/ninja-food/Onigiri.png"),
	preload("res://assets/items/ninja-food/FortuneCookie.png"),
	preload("res://assets/items/ninja-food/Honey.png"),
	preload("res://assets/items/ninja-food/Fish.png"),
]

const BGM_PEACEFUL: AudioStream = preload("res://assets/audio/music/peaceful.ogg")
const BGM_SUNNY: AudioStream = preload("res://assets/audio/music/sunny.ogg")

var _count: int = 0
var _won: bool = false
var _muted: bool = false
var _bgm_sunny: bool = false
var _saved_bgm_db: float = -8.0
var _saved_sfx_db: float = -4.0

func _ready() -> void:
	_saved_bgm_db = bgm_volume_db
	_saved_sfx_db = sfx.volume_db
	bgm.volume_db = _saved_bgm_db
	_build_ground()
	_place_obstacles()
	_assign_food_icons()
	win_panel.visible = false
	replay_button.pressed.connect(_on_replay_pressed)
	_refresh_hud()
	_refresh_hint()
	_refresh_mute_label()
	for child in items.get_children():
		if child.has_signal("collected"):
			child.collected.connect(_on_collected)
	exit.activated.connect(_on_exit_activated)
	_play_bgm(BGM_PEACEFUL)

func _unhandled_input(event: InputEvent) -> void:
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
	# 树木：靠边，中间小路保持畅通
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
	var sign_cells: Array[Vector2i] = [
		Vector2i(21, 7), # 靠近出口提示
	]
	var tree_atlas := Vector2i(1, 1)
	var flower_atlas := Vector2i(4, 1)
	var fence_atlas := Vector2i(9, 3)
	var sign_atlas := Vector2i(10, 8)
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
		i += 1

func _on_collected() -> void:
	if _won:
		return
	_count += 1
	_refresh_hud()
	_refresh_hint()
	_play_sfx(preload("res://assets/audio/sfx/coin.wav"))
	if _count >= target:
		exit.unlock()
		hint_label.text = "出口已亮起，走过去通关"

func _on_exit_activated() -> void:
	if _won:
		return
	_won = true
	win_panel.visible = true
	win_label.text = "通关！"
	hint_label.text = "按 R 或点击按钮再玩一次"
	_play_sfx(preload("res://assets/audio/sfx/success.wav"))

func _on_replay_pressed() -> void:
	_reload()

func _reload() -> void:
	get_tree().reload_current_scene()

func _play_bgm(stream: AudioStream) -> void:
	bgm.stream = stream
	if not _muted:
		bgm.play()

func _play_sfx(stream: AudioStream) -> void:
	if _muted:
		return
	sfx.stream = stream
	sfx.play()

func _toggle_mute() -> void:
	_muted = not _muted
	if _muted:
		bgm.stop()
	else:
		if bgm.stream:
			bgm.play()
	_refresh_mute_label()

func _adjust_bgm(delta_db: float) -> void:
	_saved_bgm_db = clampf(_saved_bgm_db + delta_db, -40.0, 0.0)
	if not _muted:
		bgm.volume_db = _saved_bgm_db
	_refresh_mute_label()

func _toggle_bgm_track() -> void:
	_bgm_sunny = not _bgm_sunny
	var stream := BGM_SUNNY if _bgm_sunny else BGM_PEACEFUL
	var pos := bgm.get_playback_position()
	_play_bgm(stream)
	if not _muted and bgm.stream.get_length() > pos:
		bgm.seek(pos)
	_refresh_mute_label()

func _refresh_hud() -> void:
	collect_label.text = "%d / %d" % [_count, target]

func _refresh_hint() -> void:
	if _won:
		return
	if _count >= target:
		hint_label.text = "出口已亮起，走过去通关"
	else:
		hint_label.text = "收集食物打开出口 · M静音 [ ]音量 N切歌"

func _refresh_mute_label() -> void:
	var track := "Sunny" if _bgm_sunny else "Peaceful"
	if _muted:
		mute_label.text = "静音 · 曲目 %s" % track
	else:
		mute_label.text = "BGM %.0fdB · %s" % [_saved_bgm_db, track]
