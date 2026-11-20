# Pixel Meadow — 设计说明

**日期：** 2026-11-20  
**项目：** `pixel-meadow`（`D:\Workspace\pixel-meadow`）  
**引擎：** Godot 4.4  
**状态：** 已审阅确认；实现计划见 `docs/superpowers/plans/2026-11-20-pixel-meadow.md`

## 1. 目标

在 Godot 里练一套**稳定的 CC0 像素美术管线**：Kenney 风格统一、目录与导入规则清楚，并做出一小段可玩闭环。玩法尽量简单，把精力放在美术与结构上。

## 2. 玩家体验（v1）

顶视角像素草地。走动，捡起 **8** 个果实/宝石（若地图显得空，可降到 5），解锁**出口**，走进出口通关。一局大约 **1–3 分钟**。无失败条件（无伤害、无倒计时）。

### 操作

- 移动：WASD + 方向键（`move_left` / `move_right` / `move_up` / `move_down`）

### 胜利条件

1. 已收集数量 ≥ 目标数  
2. 玩家进入已解锁的出口  

### v1 不做

战斗、复杂背包、对话、多地图、存读档、敌人、复杂特效。HUD 只保留收集计数。

## 3. 美术与资源管线

### 来源

主用 **Kenney** 顶视角 / 自然系资源包（CC0）。尽量同一作者，保证色板、描边、比例一致。可选 Kenney 音效包里的短音效。

每个包都记到 `assets/licenses/`（包名、链接、CC0、下载日期）。

### 项目目录

```
assets/
  tiles/          # 地形 / 图块表
  characters/     # 玩家精灵 / 精灵表
  items/          # 可收集物
  ui/             # HUD 框 / 数字（如需要）
  audio/          # 可选：拾取 / 通关音效
  licenses/       # 来源与许可记录
```

### 导入规范（Godot）

- 像素图：**关闭 Filter**；按整数倍缩放（2× / 3×）
- 世界网格：**16×16**，与图块对齐
- 碰撞：树/石用静态碰撞；收集物与出口用 `Area2D`
- 绘制顺序：地面 TileMap → 装饰/遮挡 → 实体；开启 **Y-sort**，让树正确挡在玩家前后

### 最小美术清单（管线算跑通）

1. 可走的草地 TileMap  
2. 玩家朝向（优先四向；第一版也可用单向 + 翻转）  
3. 一种收集物 × N  
4. 出口外观  
5. HUD：`已收集 / 目标`  
6. `assets/licenses/` 下的来源记录  

## 4. Godot 架构

### 场景树

```
Main (Node)                         # 入口；GameState 以后再加
└── Meadow (Node2D)                 # 唯一关卡
    ├── Ground (TileMapLayer)
    ├── Obstacles (TileMapLayer 和/或静态装饰)
    ├── Items (Node2D)              # 多个 Collectible 实例
    ├── Exit (Area2D)               # 初始关闭 monitoring + 隐藏；达标后解锁
    ├── Player (CharacterBody2D)
    └── UI (CanvasLayer)
        └── CollectLabel (Label)    # 例如 "3 / 8"
```

### 脚本职责

| 脚本              | 挂载节点      | 职责 |
|-------------------|---------------|------|
| `player.gd`       | Player        | 移动、朝向 / 动画 |
| `collectible.gd`  | Collectible   | 碰到玩家 → 发信号 → `queue_free` |
| `exit.gd`         | Exit          | `unlock()` 开启监测并显示；进入后通关 |
| `meadow.gd`       | Meadow        | `target = 8`、计数、HUD、调用 Exit.unlock()、通关提示 |
| `game_state.gd`   | Autoload      | **v1 可选**；需要「再玩一次」时再加 |

### 数据流

1. Collectible 检测到玩家 → 发出 `collected`  
2. Meadow 计数 +1，更新 Label  
3. `count >= target` → 显示并解锁 Exit  
4. 玩家进入 Exit → 显示通关（v1 用 CanvasLayer 上的 Label 即可）

### 输入映射

项目设置 → 输入映射：

- `move_left`、`move_right`、`move_up`、`move_down`  
- 按键：A/D/W/S 与 左/右/上/下  

## 5. 成功标准

- [ ] 在本仓库用 Godot 4.4 能直接运行  
- [ ] 一张草地关可玩通（收集 → 出口 → 通关）  
- [ ] 所用美术均为 CC0，并写在 `assets/licenses/`  
- [ ] 像素导入规范已落实（整数倍缩放不发糊）  
- [ ] 脚本职责与上表一致、各管一事  

## 6. 以后再说（明确不属于 v1）

- 第二片区域 / 三块相连地图  
- Autoload GameState + 重新开始  
- 若第一版用静态朝向，再补四向行走动画  
- 在不混搭风格的前提下增加 Kenney 装饰  

## 7. 决策记录

| 议题     | 选择                         |
|----------|------------------------------|
| 目的     | 练 CC0 美术管线              |
| 画风     | 像素 2D                      |
| 镜头     | 顶视角                       |
| 玩法     | 探索 / 收集                  |
| 题材     | 自然草地（Kenney 风格统一）  |
| 引擎     | Godot 4                      |
| 范围     | 单片草地地图（方案 1）       |
| 项目名   | `pixel-meadow`               |
