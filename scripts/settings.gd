extends Node

const PATH := "user://settings.cfg"

var muted: bool = false
var bgm_db: float = -8.0
var sunny_track: bool = false
## 1 = 普通关，2 = 挑战关（不写入磁盘，仅本次会话）
var selected_level: int = 1
var challenge_unlocked: bool = false
## 最佳通关秒数；0 = 尚未通关
var best_time_normal: float = 0.0
var best_time_challenge: float = 0.0
var seen_tip: bool = false

func _ready() -> void:
	load_from_disk()

func load_from_disk() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	muted = bool(cfg.get_value("audio", "muted", muted))
	bgm_db = float(cfg.get_value("audio", "bgm_db", bgm_db))
	sunny_track = bool(cfg.get_value("audio", "sunny_track", sunny_track))
	challenge_unlocked = bool(cfg.get_value("progress", "challenge_unlocked", challenge_unlocked))
	best_time_normal = float(cfg.get_value("progress", "best_time_normal", best_time_normal))
	best_time_challenge = float(cfg.get_value("progress", "best_time_challenge", best_time_challenge))
	seen_tip = bool(cfg.get_value("progress", "seen_tip", seen_tip))

func save_to_disk() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "muted", muted)
	cfg.set_value("audio", "bgm_db", bgm_db)
	cfg.set_value("audio", "sunny_track", sunny_track)
	cfg.set_value("progress", "challenge_unlocked", challenge_unlocked)
	cfg.set_value("progress", "best_time_normal", best_time_normal)
	cfg.set_value("progress", "best_time_challenge", best_time_challenge)
	cfg.set_value("progress", "seen_tip", seen_tip)
	cfg.save(PATH)

## 若更快则更新并保存；返回是否刷新纪录
func record_win(level: int, seconds: float) -> bool:
	var improved := false
	if level >= 2:
		if best_time_challenge <= 0.0 or seconds < best_time_challenge:
			best_time_challenge = seconds
			improved = true
	else:
		challenge_unlocked = true
		if best_time_normal <= 0.0 or seconds < best_time_normal:
			best_time_normal = seconds
			improved = true
	save_to_disk()
	return improved
