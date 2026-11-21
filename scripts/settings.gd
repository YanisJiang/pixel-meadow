extends Node

const PATH := "user://settings.cfg"

var muted: bool = false
var bgm_db: float = -8.0
var sunny_track: bool = false

func _ready() -> void:
	load_from_disk()

func load_from_disk() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	muted = bool(cfg.get_value("audio", "muted", muted))
	bgm_db = float(cfg.get_value("audio", "bgm_db", bgm_db))
	sunny_track = bool(cfg.get_value("audio", "sunny_track", sunny_track))

func save_to_disk() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "muted", muted)
	cfg.set_value("audio", "bgm_db", bgm_db)
	cfg.set_value("audio", "sunny_track", sunny_track)
	cfg.save(PATH)
