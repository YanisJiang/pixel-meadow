# 导出检查清单

## 通用

- [x] Godot 4.4，主场景为 `res://scenes/title.tscn`
- [x] 项目设置：窗口 640×360，拉伸 `canvas_items`，缩放模式 `integer`
- [x] 默认纹理过滤：最近邻
- [ ] F5 / 导出包完整走一遍：标题 → 游玩 → Esc 暂停 → 通关 → 再玩 / 回标题
- [ ] 确认 `user://settings.cfg` 在改静音 / 通关后会生成（导出后路径随平台变化）

## Windows 桌面

- [x] 项目已有导出预设 `Windows Desktop`（`export_presets.cfg`）
- [x] 已安装 Export Template 4.4.1 并成功导出 → `build/windows/PixelMeadow.exe`
- [ ] 导出后运行 exe，确认像素不糊、音频正常（请你本机点一遍）
- [ ] 「退出」按钮可关闭游戏

## Web（HTML5）

- [x] 项目已有导出预设 `Web`
- [x] 已安装模板并成功导出 → `build/web/`
- [ ] 浏览器里测：开始、暂停、通关（需 http 服务，见 `export-notes.md`）
- [x] 「退出」在 Web 上已隐藏
- [ ] 注意浏览器自动播放音频策略（需一次点击后才播 BGM）

## 发布前

- [x] README 键位与致谢仍准确
- [x] `build/` 不进 git；Godot 一般只打包引用资源
- [ ]（可选）自定义窗口/exe 图标
