# Pixel Meadow 实现计划

> **给代理执行时：** 必用子技能 `superpowers:subagent-driven-development`（推荐）或 `superpowers:executing-plans`，按任务逐步实现。步骤用 checkbox（`- [ ]`）跟踪。  
> **给人自己做：** 按任务顺序勾选即可；每步验证通过再进入下一步。

**Goal:** 在 Godot 4.4 中做出可通关的顶视角草地收集小关，并跑通 CC0 像素资源管线。

**Architecture:** 单关卡场景 `Meadow`：TileMap 地面、玩家 `CharacterBody2D`、多个 `Collectible`、锁定态 `Exit`、CanvasLayer HUD。收集信号汇总到 `meadow.gd`，达标后 `exit.unlock()`，进入出口显示通关。

**Tech Stack:** Godot 4.4、GDScript、Kenney CC0 像素资源、TileMapLayer

## Global Constraints

- 引擎：Godot **4.4**（与现有 `project.godot` 一致）
- 许可：所用美术均为 **CC0**，记录在 `assets/licenses/`
- 像素：导入 **关闭 Filter**；世界格 **16×16**；整数倍缩放
- 玩法：收集目标默认 **8**；无战斗/无失败；v1 不做 Autoload `game_state`
- 语言：场景节点名用英文（与设计一致）；玩家可见文案可用中文

---

## 文件结构（将创建 / 修改）

| 路径 | 职责 |
|------|------|
| `assets/tiles/` | 地形图块 |
| `assets/characters/` | 玩家精灵 |
| `assets/items/` | 收集物精灵 |
| `assets/ui/` | （可选）HUD 素材 |
| `assets/audio/` | （可选）音效 |
| `assets/licenses/kenney.md` | 来源与 CC0 记录 |
| `project.godot` | 输入映射、主场景、窗口/拉伸 |
| `scenes/player.tscn` + `scripts/player.gd` | 玩家移动与朝向 |
| `scenes/collectible.tscn` + `scripts/collectible.gd` | 拾取并发信号 |
| `scenes/exit.tscn` + `scripts/exit.gd` | 解锁与通关触发 |
| `scenes/meadow.tscn` + `scripts/meadow.gd` | 关卡、计数、HUD、解锁出口 |
| `scenes/main.tscn` | 入口，实例化 Meadow |

---

### Task 1: 资源目录、Kenney 下载与许可记录

**Files:**
- Create: `assets/tiles/`、`assets/characters/`、`assets/items/`、`assets/ui/`、`assets/audio/`、`assets/licenses/`
- Create: `assets/licenses/kenney.md`
- Create: 将下载的 PNG 拷入对应子目录（具体文件名以你下载的包为准，见步骤）

**Interfaces:**
- Consumes: 无
- Produces: 项目内可引用的精灵路径；许可文档

- [ ] **Step 1: 创建目录**

在项目根（`D:\Workspace\pixel-meadow`）建好上表中的 `assets/` 子目录。

- [ ] **Step 2: 下载 Kenney 包**

1. 打开 https://kenney.nl/assets  
2. 下载并解压（建议优先）：  
   - **Tiny Town**（顶视角地块/装饰）  
   - 若角色不足，再下 **Roguelike RPG Pack** 或同站其它顶视角角色包  
3. 从包中挑出并复制到项目（保持文件名清晰即可）：  
   - 草地/泥土等图块 → `assets/tiles/`  
   - 玩家顶视角精灵（至少一张；有四向更好）→ `assets/characters/`  
   - 果实/宝石/苹果一类小图标 → `assets/items/`  
4. **不要**混入非 Kenney、非 CC0 的素材。

- [ ] **Step 3: 写许可记录**

创建 `assets/licenses/kenney.md`，内容示例（按你实际下载修改包名与日期）：

```markdown
# Kenney 资源

- 许可：CC0 1.0（可商用，可不署名）
- 来源：https://kenney.nl/assets
- 已用资源包：
  - Tiny Town — 下载日期：2026-11-20
  - （其它包名）— 下载日期：…
- 说明：本项目仅使用上述包中的文件，未修改许可条款。
```

- [ ] **Step 4: Godot 中设置像素导入**

对每个用到的 PNG：在 Godot 文件系统中选中 → Import → **Filter = Off** → Reimport。  
（可多选后批量改。）

- [ ] **Step 5: 验证**

- `assets/` 下各子目录非空（至少 tiles / characters / items / licenses）  
- 在编辑器里预览一张图，放大后像素块清晰、无模糊滤波  

- [ ] **Step 6: 提交（可选，你本地决定是否 commit）**

```bash
git add assets
git commit -m "chore: add CC0 Kenney assets and license notes"
```

---

### Task 2: 项目设置（输入、显示、主场景占位）

**Files:**
- Modify: `project.godot`

**Interfaces:**
- Consumes: 无  
- Produces: 动作名 `move_left` / `move_right` / `move_up` / `move_down`

- [ ] **Step 1: 配置输入映射**

项目 → 项目设置 → 输入映射，添加：

| 动作 | 键 |
|------|-----|
| `move_left` | A, Left |
| `move_right` | D, Right |
| `move_up` | W, Up |
| `move_down` | S, Down |

（也可用文本编辑 `project.godot` 的 `[input]` 段；优先用编辑器 UI，避免格式错误。）

- [ ] **Step 2: 像素友好窗口（推荐）**

项目设置 → 显示 → 窗口，建议：

- 视口宽高：例如 `640` × `360`（或 `480` × `270`）  
- 拉伸模式：`canvas_items`  
- 拉伸宽高比：`keep`  
- 拉伸缩放模式：`integer`（若 4.4 有该选项则打开，便于整数倍放大）

- [ ] **Step 3: 验证**

运行空场景或任意临时场景，在「项目设置 → 输入映射」能看到四个 `move_*` 动作。

- [ ] **Step 4: 提交（可选）**

```bash
git add project.godot
git commit -m "chore: configure input map and pixel-friendly window"
```

---

### Task 3: 玩家场景与移动

**Files:**
- Create: `scripts/player.gd`
- Create: `scenes/player.tscn`

**Interfaces:**
- Consumes: `move_*` 输入动作  
- Produces: 可实例化的 `Player`（`CharacterBody2D`），组名建议 `player`（供收集物检测）

- [ ] **Step 1: 写 `scripts/player.gd`**

```gdscript
extends CharacterBody2D

@export var speed: float = 120.0

@onready var sprite: Sprite2D = $Sprite2D

func _physics_process(_delta: float) -> void:
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = dir * speed
	move_and_slide()
	_update_facing(dir)

func _update_facing(dir: Vector2) -> void:
	if dir == Vector2.ZERO:
		return
	# 第一版：仅左右翻转；若有四向精灵表，可在此换成 AnimationPlayer
	if absf(dir.x) >= absf(dir.y):
		sprite.flip_h = dir.x < 0.0
```

- [ ] **Step 2: 搭 `scenes/player.tscn`**

根节点：`CharacterBody2D`，命名 `Player`  
子节点：

1. `Sprite2D` — Texture 设为 `assets/characters/` 下玩家图；居中偏移按美术调整  
2. `CollisionShape2D` — `RectangleShape2D` 或 `CircleShape2D`，大小约贴合脚底（小于整张图）

选中根节点 → Node → Groups → 添加组 **`player`**。

- [ ] **Step 3: 临时验证场景**

新建临时 `scenes/_player_test.tscn`：放一个 `Player` 实例 + 纯色背景。设为临时主场景或直接运行该场景（F6）。

- [ ] **Step 4: 验证**

- WASD / 方向键可四向移动  
- 左右移动时 `flip_h` 变化  
- 像素不发糊  

通过后可删 `_player_test.tscn`，或留着不提交。

- [ ] **Step 5: 提交（可选）**

```bash
git add scripts/player.gd scenes/player.tscn
git commit -m "feat: add top-down player movement"
```

---

### Task 4: 收集物

**Files:**
- Create: `scripts/collectible.gd`
- Create: `scenes/collectible.tscn`

**Interfaces:**
- Consumes: 物理层上带组 `player` 的身体  
- Produces: 信号 `collected`；拾取后 `queue_free()`

- [ ] **Step 1: 写 `scripts/collectible.gd`**

```gdscript
extends Area2D

signal collected

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		collected.emit()
		queue_free()
```

- [ ] **Step 2: 搭 `scenes/collectible.tscn`**

根：`Area2D`，命名 `Collectible`  
子节点：

1. `Sprite2D` — `assets/items/` 下果实/宝石  
2. `CollisionShape2D` — 圆形或矩形，覆盖精灵

确认 `Area2D` 的 **Monitoring** 勾选；Collision 层/掩码能碰到 Player（默认层通常即可；若碰不到，把 Player 与 Collectible 掩码对上）。

- [ ] **Step 3: 验证**

在临时场景放 Player + 一个 Collectible：走过应消失。  
（信号是否被监听在 Task 6 验证。）

- [ ] **Step 4: 提交（可选）**

```bash
git add scripts/collectible.gd scenes/collectible.tscn
git commit -m "feat: add collectible pickup area"
```

---

### Task 5: 出口

**Files:**
- Create: `scripts/exit.gd`
- Create: `scenes/exit.tscn`

**Interfaces:**
- Consumes: `unlock()` 由 Meadow 调用  
- Produces: 信号 `activated`（玩家进入已解锁出口时）

- [ ] **Step 1: 写 `scripts/exit.gd`**

```gdscript
extends Area2D

signal activated

@onready var sprite: CanvasItem = $Sprite2D

func _ready() -> void:
	monitoring = false
	visible = false
	body_entered.connect(_on_body_entered)

func unlock() -> void:
	visible = true
	monitoring = true

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		activated.emit()
```

- [ ] **Step 2: 搭 `scenes/exit.tscn`**

根：`Area2D`，命名 `Exit`  
子节点：`Sprite2D`（门/路牌/发光地砖一类）+ `CollisionShape2D`。

- [ ] **Step 3: 验证（编辑器）**

运行含 Exit 的临时场景：一开始不可见。在远程调试或临时按钮里调 `unlock()` 后应显示；玩家走进应能触发（完整通关在 Task 6）。

- [ ] **Step 4: 提交（可选）**

```bash
git add scripts/exit.gd scenes/exit.tscn
git commit -m "feat: add lockable exit area"
```

---

### Task 6: 草地关卡 Meadow（图块 + 逻辑接线）

**Files:**
- Create: `scripts/meadow.gd`
- Create: `scenes/meadow.tscn`

**Interfaces:**
- Consumes: `Collectible.collected`、`Exit.activated`、`Exit.unlock()`  
- Produces: HUD 文案 `已收集 / 目标`；通关 Label

- [ ] **Step 1: 写 `scripts/meadow.gd`**

```gdscript
extends Node2D

@export var target: int = 8

@onready var items: Node2D = $Items
@onready var exit: Area2D = $Exit
@onready var collect_label: Label = $UI/CollectLabel
@onready var win_label: Label = $UI/WinLabel

var _count: int = 0
var _won: bool = false

func _ready() -> void:
	win_label.visible = false
	_refresh_hud()
	for child in items.get_children():
		if child.has_signal("collected"):
			child.collected.connect(_on_collected)
	exit.activated.connect(_on_exit_activated)

func _on_collected() -> void:
	if _won:
		return
	_count += 1
	_refresh_hud()
	if _count >= target:
		exit.unlock()

func _on_exit_activated() -> void:
	if _won:
		return
	_won = true
	win_label.visible = true
	win_label.text = "通关！"

func _refresh_hud() -> void:
	collect_label.text = "%d / %d" % [_count, target]
```

- [ ] **Step 2: 搭 `scenes/meadow.tscn` 节点树**

按设计文档：

```
Meadow (Node2D) + meadow.gd
├── Ground (TileMapLayer)     # 绘草地；有碰撞层则配置可行走/阻挡
├── Obstacles（可选 TileMapLayer 或静态精灵+碰撞）
├── Items (Node2D)
│   └── Collectible × 8       # 实例化 scenes/collectible.tscn，散落放置
├── Exit                      # 实例 scenes/exit.tscn
├── Player                    # 实例 scenes/player.tscn
└── UI (CanvasLayer)
    ├── CollectLabel (Label)  # 左上角
    └── WinLabel (Label)      # 居中，默认隐藏
```

说明（Godot 4.4）：

1. 用 **TileSet** 把 `assets/tiles/` 做成图块集，赋给 `Ground`。  
2. 画一块约可走 20–40 秒的小地图；树/石要么画在 Obstacles 并加物理层，要么单独 `StaticBody2D`。  
3. 根节点或实体父节点开启 **Y Sort Enabled**（需要遮挡时）。  
4. `Items` 下必须正好便于数清：**8** 个 Collectible（若改 `target`，数量与之一致）。  
5. Exit、Player 用「实例化子场景」，不要复制节点丢脚本引用。

- [ ] **Step 3: 验证**

按 F5/F6 运行 Meadow：

1. HUD 显示 `0 / 8`  
2. 捡 1 个 → `1 / 8`，该物消失  
3. 捡满 8 个 → 出口出现  
4. 走进出口 → 显示「通关！」  
5. 树/石挡住移动（若已做碰撞）  

- [ ] **Step 4: 提交（可选）**

```bash
git add scripts/meadow.gd scenes/meadow.tscn
git commit -m "feat: assemble meadow collect-and-exit level"
```

---

### Task 7: 入口 Main 与项目主场景

**Files:**
- Create: `scenes/main.tscn`
- Modify: `project.godot`（主场景路径）

**Interfaces:**
- Consumes: `scenes/meadow.tscn`  
- Produces: 打开项目按 F5 即进草地关

- [ ] **Step 1: 建 `scenes/main.tscn`**

根节点 `Main`（`Node`），子节点实例化 `meadow.tscn`（可保留实例名为 `Meadow`）。

- [ ] **Step 2: 设主场景**

项目 → 项目设置 → 应用 → 主场景 → 选 `res://scenes/main.tscn`。

- [ ] **Step 3: 端到端验证（对照设计成功标准）**

- [ ] Godot 4.4 打开本仓库 F5 可玩  
- [ ] 收集 → 出口 → 通关 完整闭环  
- [ ] `assets/licenses/` 有记录  
- [ ] 像素 Filter 关闭、整数倍观感正常  
- [ ] 脚本拆分符合设计表（player / collectible / exit / meadow）  

- [ ] **Step 4: 提交（可选）**

```bash
git add scenes/main.tscn project.godot
git commit -m "feat: set main scene entry for pixel-meadow"
```

---

### Task 8（可选）: 音效与小打磨

**Files:**
- Modify: `assets/audio/`、`assets/licenses/kenney.md`  
- Modify: `scripts/meadow.gd` 或 `collectible.gd`（播音效用）

**Interfaces:**
- Consumes: CC0 短音效  
- Produces: 拾取/通关反馈（非必须）

- [ ] **Step 1:** 从 Kenney 音频包拷贝 1–2 个短音效到 `assets/audio/`，更新 `kenney.md`。  
- [ ] **Step 2:** 在 `Collectible` 或 `Meadow` 上加 `AudioStreamPlayer`，于 `_on_collected` / `_on_exit_activated` 播放。  
- [ ] **Step 3:** 再跑通一局确认无报错。  

---

## 计划自检（对照设计说明）

| 设计要求 | 对应任务 |
|----------|----------|
| CC0 目录与 licenses | Task 1 |
| 像素导入 / 16×16 | Task 1、Task 6 |
| 输入映射 | Task 2 |
| 玩家移动 | Task 3 |
| 收集物信号 | Task 4 |
| 出口 unlock | Task 5 |
| Meadow 计数 / HUD / 通关 | Task 6 |
| 主场景可运行 | Task 7 |
| 成功标准清单 | Task 7 Step 3 |
| game_state Autoload | 明确不做（符合 v1） |

---

## 你怎么执行

你说了会自己动手：直接打开本计划，从 **Task 1** 勾到 **Task 7** 即可。

若改由我在本对话里代做，可选：

1. **Subagent-Driven（推荐）** — 每任务开新子代理，任务间复查  
2. **Inline Execution** — 本会话按计划连续做，设检查点  

需要我代做时告诉我选 1 还是 2；自己做则按文档推进即可。
