# DogMood Web（HTML 版）

你提到希望把 iOS 原生思路改成 **HTML 网页版**，并且可以在 iPhone Safari 里“添加到主屏幕”像 App 一样使用。

这个仓库现在提供了一个可直接运行的 **PWA 风格 Demo**：
- 调用摄像头（浏览器权限）
- 实时输出狗狗情绪（演示算法）
- 显示置信度与最近趋势
- 支持 Safari 添加到主屏幕后以独立窗口启动

## 目录
- `web/index.html`：页面结构
- `web/styles.css`：样式
- `web/app.js`：摄像头与情绪演示逻辑
- `web/manifest.json`：PWA 配置
- `web/sw.js`：离线缓存 Service Worker

## 本地运行
```bash
cd /workspace/hello-world
python3 -m http.server 8000
```
然后访问：`http://localhost:8000/web/`

## iPhone 上测试（Safari）
1. 让 iPhone 和你的电脑在同一局域网。
2. 电脑上启动服务后，查到电脑局域网 IP（例如 `192.168.1.23`）。
3. 在 iPhone Safari 打开：`http://192.168.1.23:8000/web/`
4. 允许摄像头权限。
5. 点分享按钮 -> **添加到主屏幕**。
6. 从主屏幕图标进入，即可像 App 一样使用（本质是网页）。

## 说明
- 当前情绪识别是演示算法（基于视频帧亮度与变化做启发式估计），用于跑通交互流程。
- 如果你要更真实的识别效果，下一步可以把 `web/app.js` 的 `estimateEmotion()` 改为后端模型推理（或在端侧接入 WebAssembly / WebGPU 模型）。
