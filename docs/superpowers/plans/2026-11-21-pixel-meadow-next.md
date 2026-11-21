# Pixel Meadow — 下一步计划（v1.1 → v1.2）

> 当前状态：可通关原型 + 四向角色 + BGM/SFX。本计划聚焦「更像一款完整小游戏」的下一刀。

**Goal:** 在不大改玩法的前提下，补齐 HUD 观感、场景一致性、回放流程，并收敛素材风格。

**Architecture:** 继续单关 `Meadow`；UI 用 Ninja/Kenney 九宫格；音频已有播放器可扩展；主流程加「再玩一次」。

**Tech Stack:** Godot 4.4、现有 CC0（Ninja Adventure + Kenney Tiny Town）

## Global Constraints

- 继续只用 **CC0**，新资源写入 `assets/licenses/`
- 保持一关收集 → 出口 → 通关，不引入战斗
- 像素：**最近邻**；逻辑格 **16×16**

---

## 优先级总览

| 优先级 | 主题 | 为什么现在做 |
|--------|------|--------------|
| P0 | 通关后再玩一次 | 没有重启就谈不上「一局游戏」 |
| P0 | HUD 底板（九宫格 UI） | 纯 Label 太像调试界面 |
| P1 | 出口/装饰更明确 | 出口辨识度、场景不空 |
| P1 | 收集物种类变化 | 8 个同图太单调 |
| P2 | 素材风格统一评估 | Tiny Town + Ninja 混搭，决定保留或换图 |
| P2 | 音量/静音与曲目 | 可玩性打磨 |

---

### Task A: 通关后再玩一次（P0）

**Files:**
- Modify: `scripts/meadow.gd`、`scenes/meadow.tscn`（或小 `ui/win_panel`）
- Optional: Autoload `game_state.gd`（若要跨场景；本关内重启可先不用）

**做法建议：**
- 通关后显示按钮「再玩一次」→ `get_tree().reload_current_scene()`
- 或按 `R` / `ui_accept` 重开（先做一种即可）

**验证：**
- [ ] 通关后能立刻重开关卡
- [ ] 计数归零、出口重新锁定、BGM 正常

---

### Task B: HUD 用九宫格底板（P0）

**Files:**
- Import: `D:\Download\kenney_pixel-ui-pack.zip` → `assets/ui/`
- Modify: `scenes/meadow.tscn` UI（`NinePatchRect` + Label）

**验证：**
- [ ] 左上角计数有面板底板，整数倍缩放不糊
- [ ] 通关文字可读、不挡操作提示

---

### Task C: 出口与场景可读性（P1）

**Files:**
- Modify: `scenes/exit.tscn`（改用更明显的门/拱门图块或 Ninja 物件）
- Modify: `scripts/meadow.gd` 装饰列表（围栏、路牌、花）

**验证：**
- [ ] 未解锁时知道出口大概在哪（或解锁后一眼能认）
- [ ] 树木/装饰不误挡关键路径过死

---

### Task D: 多种收集物（P1）

**Files:**
- Modify: `scenes/collectible.tscn` 或做 `collectible` 变体
- Use: `assets/items/ninja-food/*` 已有多图

**做法建议：**
- `@export` 纹理，在 Meadow 里 8 个实例设不同图
- 或随机从数组抽一张

**验证：**
- [ ] 至少 3 种外观
- [ ] 拾取逻辑与音效不变

---

### Task E: 风格统一决策（P2）

**选项：**
1. **保持混搭**（现状）：Tiny Town 地 + Ninja 角色/食物/音频  
2. **地块也偏 Ninja**：若包内有草地/村庄 Tile，逐步替换 Ground  
3. **角色改回 Kenney 系**：需另找四向 Kenney/同风格包  

**产出：** 在 `docs/superpowers/specs/` 记一条决策即可，再开实现任务。

---

### Task F: 音频打磨（P2）

- BGM 音量滑条或静音（`[` / `]` 或菜单）
- 通关时可切短 jingle（已有 success）
- 备选曲 `sunny.ogg` 按氛围切换

---

## 建议实施顺序

1. Task A（再玩一次）  
2. Task B（HUD）  
3. Task D（多种食物）  
4. Task C（出口/装饰）  
5. Task E / F 按兴趣  

每完成一块可单独 commit。

## 明确暂不做

- 战斗、背包、多地图、对话、存档云同步  
- 把整个 Ninja Adventure zip 原样塞进仓库（只保留用到的文件）
