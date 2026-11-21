# 导出笔记（v1.4）

本机尚未强制打出安装包；按 `export-checklist.md` 操作即可。已知注意点：

- **主场景：** `res://scenes/title.tscn`
- **Web：** 标题「退出」已在代码里对 `OS.has_feature("web")` 隐藏；浏览器可能拦截自动播放 BGM，需玩家先点击「开始」
- **像素：** 保持 `canvas_items` + `integer` 缩放与最近邻过滤
- **手柄：** 已为 `move_*` 绑定十字键与左摇杆；UI 用方向键/手柄切换焦点（标题按钮已设 neighbor）

导出后请在本文件追加实际结果（成功/失败与 Godot 版本）。
