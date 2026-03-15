# DogMood iOS App 架构设计

## 目标
通过摄像头采集狗狗视频，使用视觉特征（动作、耳朵位置、尾巴摆动、姿态、嘴部张合等）估计情绪，并在界面上实时展示：
- 开心
- 无聊
- 郁闷
- 紧张
- 放松

## MVP 范围
1. 实时摄像头取流。
2. 检测画面中的狗并持续跟踪同一只狗。
3. 从每一帧或滑动窗口提取特征。
4. 输出情绪标签 + 置信度。
5. UI 显示当前情绪与最近趋势。

## 推荐技术栈
- **UI**: SwiftUI
- **视频输入**: AVFoundation (`AVCaptureSession`)
- **视觉处理**: Vision + Core ML
- **模型部署**: `.mlmodel`（可先用规则引擎/Mock 模型占位）
- **异步**: Swift Concurrency (`Task`, `@MainActor`)

## 模块划分
- `CameraManager`: 负责相机权限、会话、帧回调。
- `DogEmotionAnalyzer`: 帧级或序列级分析，输出 `EmotionPrediction`。
- `EmotionViewModel`: 管理状态、节流、趋势统计。
- `EmotionDashboardView`: 展示实时情绪。

## 训练与数据建议
1. 收集多犬种、多场景视频，标注情绪标签。
2. 标注行为特征（如尾巴摆动频率、身体姿态）。
3. 使用时序模型（例如 CNN+LSTM / Transformer）提升稳定性。
4. 在端侧使用滑动窗口平滑结果，减少抖动。

## 风险与注意事项
- 情绪标签具有主观性，建议在 UI 中展示“概率/置信度”，避免绝对判断。
- 避免用于医疗诊断结论。
- 明确隐私策略：默认本地推理，不上传视频。
