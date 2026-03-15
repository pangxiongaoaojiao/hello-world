import SwiftUI

struct EmotionDashboardView: View {
    @StateObject private var viewModel = EmotionViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                GroupBox("当前情绪") {
                    if let prediction = viewModel.currentPrediction {
                        VStack(spacing: 8) {
                            Text(prediction.emotion.emoji)
                                .font(.system(size: 56))
                            Text(prediction.emotion.rawValue)
                                .font(.title2.bold())
                            Text("置信度：\(Int(prediction.confidence * 100))%")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                    } else {
                        Text("等待识别结果...")
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 24)
                    }
                }

                GroupBox("最近趋势") {
                    if viewModel.recentPredictions.isEmpty {
                        Text("暂无数据")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(viewModel.recentPredictions.prefix(5)) { item in
                            HStack {
                                Text("\(item.emotion.emoji) \(item.emotion.rawValue)")
                                Spacer()
                                Text("\(Int(item.confidence * 100))%")
                                    .foregroundStyle(.secondary)
                            }
                            .font(.subheadline)
                        }
                    }
                }

                Button(viewModel.isRunning ? "停止识别" : "开始识别") {
                    viewModel.isRunning ? viewModel.stop() : viewModel.start()
                }
                .buttonStyle(.borderedProminent)

                if viewModel.permissionDenied {
                    Text("需要摄像头权限，请到系统设置开启。")
                        .font(.footnote)
                        .foregroundStyle(.red)
                }
            }
            .padding()
            .navigationTitle("DogMood")
        }
        .task {
            await viewModel.setup()
        }
    }
}

#Preview {
    EmotionDashboardView()
}
