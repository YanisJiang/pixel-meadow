# Pixel Meadow — 下一步计划（v1.1 → v1.2）

> **状态：A–F 已实现（2026-11-21）**。详见下方勾选。

**Goal:** 在不大改玩法的前提下，补齐 HUD 观感、场景一致性、回放流程，并收敛素材风格。

---

### Task A: 通关后再玩一次（P0）— [x]

- 通关面板 +「再玩一次」按钮 → `reload_current_scene()`
- 通关后也可按 `R` / `Enter`

### Task B: HUD 九宫格底板（P0）— [x]

- 已导入 Kenney Pixel UI `panel.png`
- 计数 `NinePatchRect` + 通关面板

### Task C: 出口与场景可读性（P1）— [x]

- 出口锁定时半透明显示位置；解锁后变亮并可进入
- 出口改用更大的门洞 region；树木/花/围栏/路牌装饰，小路保持畅通

### Task D: 多种收集物（P1）— [x]

- 8 个实例循环使用 Onigiri / FortuneCookie / Honey / Fish

### Task E: 风格统一决策（P2）— [x]

- 决策文档：`docs/superpowers/specs/2026-11-21-art-style-decision.md`
- **保持混搭**（Tiny Town 地 + Ninja 角色/音频/食物）

### Task F: 音频打磨（P2）— [x]

- `M` 静音 / 取消静音
- `[` `]` 调节 BGM 音量
- `N` 在 Peaceful / Sunny 间切换
- 右上角显示状态

---

## 操作速查

| 键 | 作用 |
|----|------|
| WASD | 移动 |
| M | 静音 |
| [ / ] | BGM 音量减/增 |
| N | 切换 BGM |
| R / Enter | 通关后再玩一次 |
