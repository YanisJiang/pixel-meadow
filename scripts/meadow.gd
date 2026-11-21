extends Node2D

@export var target: int = 8
@export var map_size: Vector2i = Vector2i(24, 14)
@export var grass_atlas: Vector2i = Vector2i(1, 0)
@export var path_atlas: Vector2i = Vector2i(3, 0)

@onready var ground: TileMapLayer = $Ground
@onready var entities: Node2D = $Entities
@onready var items: Node2D = $Entities/Items
@onready var exit: Area2D = $Entities/Exit
@onready var collect_label: Label = $UI/CollectLabel
@onready var win_label: Label = $UI/WinLabel
@onready var hint_label: Label = $UI/HintLabel
@onready var bgm: AudioStreamPlayer = $Audio/BGM
@onready var sfx: AudioStreamPlayer = $Audio/SFX

var _count: int = 0
var _won: bool = false

func _ready() -> void:
	_build_ground()
	_place_obstacles()
	win_label.visible = false
	_refresh_hud()
	_refresh_hint()
	for child in items.get_children():
		if child.has_signal("collected"):
			child.collected.connect(_on_collected)
	exit.activated.connect(_on_exit_activated)
	if bgm.stream:
		bgm.play()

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
		Vector2i(3, 2), Vector2i(8, 3), Vector2i(18, 2),
		Vector2i(5, 10), Vector2i(14, 11), Vector2i(20, 9),
		Vector2i(10, 5), Vector2i(16, 7),
	]
	var decor_cells: Array[Vector2i] = [
		Vector2i(6, 4), Vector2i(12, 3), Vector2i(19, 5), Vector2i(4, 8),
	]
	var tree_atlas := Vector2i(1, 1)
	var flower_atlas := Vector2i(4, 1)
	for cell in tree_cells:
		_spawn_static_decor(cell, tree_atlas, true)
	for cell in decor_cells:
		_spawn_static_decor(cell, flower_atlas, false)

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

func _on_collected() -> void:
	if _won:
		return
	_count += 1
	_refresh_hud()
	_refresh_hint()
	_play_sfx(preload("res://assets/audio/sfx/coin.wav"))
	if _count >= target:
		exit.unlock()
		hint_label.text = "出口已出现，走过去通关"

func _on_exit_activated() -> void:
	if _won:
		return
	_won = true
	win_label.visible = true
	win_label.text = "通关！"
	hint_label.text = ""
	_play_sfx(preload("res://assets/audio/sfx/success.wav"))

func _play_sfx(stream: AudioStream) -> void:
	sfx.stream = stream
	sfx.play()

func _refresh_hud() -> void:
	collect_label.text = "%d / %d" % [_count, target]

func _refresh_hint() -> void:
	if _won:
		return
	if _count >= target:
		hint_label.text = "出口已出现，走过去通关"
	else:
		hint_label.text = "收集食物打开出口"
