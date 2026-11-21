# 导出笔记（v1.5）

Godot：**4.4.1.stable**  
预设文件：`export_presets.cfg`（Windows Desktop → `build/windows/PixelMeadow.exe`；Web → `build/web/index.html`）

## 本机结果（2026-11-21）

| 目标 | 结果 | 说明 |
|------|------|------|
| Windows | **成功** | `build/windows/PixelMeadow.exe`（约 96MB，embed PCK）；进程可启动 |
| Web | **成功** | `build/web/index.html` 等；需本地/静态服务器打开，勿直接双击 html |

### 命令行导出

```text
Godot_v4.4.1-stable_win64_console.exe --headless --path . --export-release "Windows Desktop" build/windows/PixelMeadow.exe
Godot_v4.4.1-stable_win64_console.exe --headless --path . --export-release "Web" build/web/index.html
```

Web 本地试玩示例：

```text
cd build/web
python -m http.server 8080
```

浏览器打开 `http://127.0.0.1:8080/`。

## 已知注意点

- **主场景：** `res://scenes/title.tscn`
- **Web：** 标题「退出」已隐藏；BGM 需玩家先点「开始」
- **像素：** `canvas_items` + `integer` 缩放 + 最近邻
- **手柄：** `move_*` 已绑十字键与左摇杆
- **headless `--quit-after`：** 可能 ObjectDB leaked WARNING，本机/导出包游玩无影响
- **`build/`** 已在 `.gitignore`，不进仓库；发给朋友时打包整个 `build/windows/` 或 `build/web/` 即可
- **图标 / 文件信息：** 当前未改 exe 图标与版本资源（`modify_resources=false`，免 rcedit）；要自定义图标再开并配置 rcedit

## 仍建议你本机点一遍

- 双击 exe：标题 → 普通关 → Esc → 通关 → 挑战解锁 → 退出
- Web：点开始后 BGM、暂停、通关
