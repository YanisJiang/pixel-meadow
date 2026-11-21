# Pixel Meadow

Godot 4.4 顶视角像素小品：在草地里收集食物，打开出口通关。

美术与音频均为 **CC0**（Kenney Tiny Town / Pixel UI + Ninja Adventure）。

## 要求

- Godot **4.4+**
- 打开本仓库文件夹即可运行

## 怎么玩

1. 运行项目（主场景为标题）
2. **开始游戏（普通）** 收集 8 个，或 **挑战关** 收集 12 个
3. **WASD / 方向键 / 手柄** 移动
4. 出口亮起后走进去通关；普通关通关后可进挑战关

### 快捷键

| 键 | 作用 |
|----|------|
| Esc | 暂停 / 继续 |
| M | 静音 |
| [ / ] | BGM 音量减 / 增 |
| N | 切换 Peaceful / Sunny |
| R / Enter | 通关后再玩一次 |

音频偏好会写入 `user://settings.cfg`。

标题页可打开 **致谢**。Web 导出时「退出」按钮会隐藏。

## 工程结构（简）

- `scenes/title.tscn` — 标题
- `scenes/credits.tscn` — 致谢
- `scenes/main.tscn` — 进关入口（实例化 Meadow）
- `scenes/meadow.tscn` — 关卡（`Settings.selected_level` 切换普通/挑战）
- `assets/` — 图、音、许可记录
- `docs/superpowers/` — 设计与计划文档

## 致谢

- [Kenney](https://kenney.nl) — Tiny Town、Pixel UI Pack 等（CC0）
- [Pixel-boy / AAA — Ninja Adventure](https://pixel-boy.itch.io/ninja-adventure-asset-pack)（CC0）

详见 `assets/licenses/`。

## 导出提示

见 `docs/export-checklist.md`。
