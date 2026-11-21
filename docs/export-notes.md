# 导出笔记（v1.5）

Godot：**4.4.1.stable**  
预设文件：`export_presets.cfg`（Windows Desktop → `build/windows/PixelMeadow.exe`；Web → `build/web/index.html`）

## 本机结果（2026-11-21）

| 目标 | 结果 | 说明 |
|------|------|------|
| Windows | 未打出包 | 缺 Export Template `4.4.1.stable`（另：已关 `modify_resources`，无需 rcedit） |
| Web | 未打出包 | 同上，需先装 Export Template |

### 如何安装模板后导出

1. 编辑器：**编辑器 → 管理导出模板… → 下载并安装**（对齐 4.4.1）
2. 或命令行（模板装好后）：

```text
Godot_v4.4.1-stable_win64_console.exe --headless --path . --export-release "Windows Desktop" build/windows/PixelMeadow.exe
```

3. 勾选 `docs/export-checklist.md` 对应项，并在本文件追加实际结果

## 已知注意点

- **主场景：** `res://scenes/title.tscn`
- **Web：** 标题「退出」已对 `OS.has_feature("web")` 隐藏；浏览器可能拦截自动播放 BGM，需先点「开始」
- **像素：** `canvas_items` + `integer` 缩放 + 最近邻
- **手柄：** `move_*` 已绑十字键与左摇杆
- **headless `--quit-after`：** 可能出现 ObjectDB leaked WARNING，本机游玩无影响，视为已知无害
