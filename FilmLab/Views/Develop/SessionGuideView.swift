//
//  SessionGuideView.swift
//  FilmLab
//
//  冲洗会话引导界面
//  步骤时间线 → 当前步骤高亮 + 倒计时 → 自动/手动切换
//

import SwiftUI

// MARK: - 主导界面

struct SessionGuideView: View {
    @State private var timer: DevelopmentTimer
    @State private var showFullScreen = false
    @State private var pageLoaded = false

    private let filmName: String

    init(timer: DevelopmentTimer, filmName: String = "") {
        self._timer = State(initialValue: timer)
        self.filmName = filmName
    }

    var body: some View {
        ZStack {
            Color.darkroomWall.ignoresSafeArea()

            VStack(spacing: 0) {
                // 顶部会话信息
                sessionInfoHeader

                // 步骤时间线
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(Array(timer.steps.enumerated()), id: \.element.id) { index, step in
                                StepRowView(
                                    step: step,
                                    index: index,
                                    currentIndex: timer.currentStepIndex,
                                    elapsedSeconds: index == timer.currentStepIndex ? timer.elapsedSeconds : nil,
                                    isCompleted: timer.isCompleted
                                )
                                .id(step.id)
                                .onTapGesture {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                        timer.jumpToStep(index)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                    }
                    .onChange(of: timer.currentStepIndex) { _, newIndex in
                        guard timer.steps.indices.contains(newIndex) else { return }
                        withAnimation(.easeInOut(duration: 0.3)) {
                            proxy.scrollTo(timer.steps[newIndex].id, anchor: .center)
                        }
                    }
                }

                // 底部控制栏
                SessionControlBar(timer: timer)
            }

            // 全屏计时器 overlay
            if showFullScreen {
                TimerFullScreenView(
                    timer: timer,
                    onDismiss: { withAnimation(.easeOut(duration: 0.3)) { showFullScreen = false } }
                )
                .transition(.opacity.combined(with: .scale(scale: 0.95)))
                .zIndex(100)
            }
        }
#if os(iOS)
        .navigationBarHidden(true)
        .statusBarHidden(showFullScreen)
#endif
        .onAppear {
            withAnimation(.easeOut(duration: 0.4)) { pageLoaded = true }
        }
    }

    // MARK: - 顶部信息栏

    private var sessionInfoHeader: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(filmName.isEmpty ? "冲洗会话" : filmName)
                    .font(.darkroomHeadline)
                    .foregroundStyle(Color.textPrimary)

                HStack(spacing: 6) {
                    Text("步骤 \(timer.currentStepIndex + 1)/\(timer.steps.count)")
                        .font(.darkroomCaption)
                        .foregroundStyle(Color.textTertiary)

                    if !timer.isCompleted {
                        Text("总计 \(formatDuration(timer.totalDurationSeconds))")
                            .font(.darkroomCaption)
                            .foregroundStyle(Color.textTertiary)
                    }
                }
            }

            Spacer()

            // 全屏按钮
            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    showFullScreen = true
                }
            } label: {
                Image(systemName: "arrow.up.left.and.arrow.down.right")
                    .font(.title3)
                    .foregroundStyle(Color.textSecondary)
                    .padding(10)
                    .background(Circle().fill(.regularMaterial))
            }
            .buttonStyle(.plain)
            .disabled(timer.showCompletion)
            .opacity(timer.showCompletion ? 0.3 : 1)
        }
        .padding(.horizontal, 16)
        .padding(.top, safeAreaTop)
        .padding(.bottom, 8)
        .background(.ultraThinMaterial)
    }

    private var safeAreaTop: CGFloat {
#if os(iOS)
        let scenes = UIApplication.shared.connectedScenes
        let windowScene = scenes.first as? UIWindowScene
        let window = windowScene?.windows.first
        return window?.safeAreaInsets.top ?? 44
#else
        return 16
#endif
    }
}

// MARK: - 步骤行

struct StepRowView: View {
    let step: TimerStep
    let index: Int
    let currentIndex: Int
    /// 仅当前步骤传入计时数据
    let elapsedSeconds: Int?
    let isCompleted: Bool

    private var isCurrent: Bool { index == currentIndex && !isCompleted }
    private var isPast: Bool { index < currentIndex || (index == currentIndex && isCompleted) }

    private var progressFraction: Double {
        guard step.durationSeconds > 0, let elapsed = elapsedSeconds else { return 0 }
        return min(Double(elapsed) / Double(step.durationSeconds), 1.0)
    }

    var body: some View {
        HStack(spacing: 14) {
            // 左侧状态指示器
            statusIndicator

            // 中间信息
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 8) {
                    // 步骤图标
                    Image(systemName: step.stepType.icon)
                        .font(.caption)
                        .foregroundStyle(statusColor)

                    Text(step.label)
                        .font(.darkroomBody)
                        .fontWeight(isCurrent ? .semibold : .regular)
                        .foregroundStyle(isPast ? Color.textTertiary : Color.textPrimary)
                }

                if isCurrent, let _ = elapsedSeconds {
                    // 倒计时 — 大幅字体
                    Text(formatTime(step.durationSeconds - progressSeconds))
                        .font(.timerSecondary)
                        .foregroundStyle(statusColor)
                        .contentTransition(.numericText())
                }

                HStack(spacing: 10) {
                    Text(formatDuration(step.durationSeconds))
                        .font(.darkroomCaption)
                        .foregroundStyle(Color.textTertiary)

                    if let temp = step.targetTemp {
                        HStack(spacing: 3) {
                            Image(systemName: "thermometer")
                                .font(.caption2)
                            Text("\(temp, specifier: "%.1f")°C")
                                .font(.darkroomCaption)
                        }
                        .foregroundStyle(Color.waterTempOrange)
                    }
                }
            }

            Spacer()

            // 右侧状态
            if isPast {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(Color.fixerGreen)
                    .transition(.scale(scale: 0.3).combined(with: .opacity))
            } else if !isCurrent {
                // 未开始的步骤 — 序号
                Text("\(index + 1)")
                    .font(.darkroomCaption)
                    .foregroundStyle(Color.textTertiary)
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(Color.darkroomCard))
            }
        }
        .padding(16)
        .background {
            if isCurrent {
                RoundedRectangle(cornerRadius: 14)
                    .fill(.regularMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(statusColor.opacity(0.3), lineWidth: 1)
                    )
            } else {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.darkroomCard.opacity(0.4))
            }
        }
        .overlay(alignment: .bottom) {
            if isCurrent {
                ProgressView(value: progressFraction)
                    .tint(statusColor)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 6)
            }
        }
        .scaleEffect(isCurrent ? 1.02 : 1.0)
        .animation(.easeInOut(duration: 0.3), value: isCurrent)
        .opacity(isPast ? 0.55 : 1.0)
    }

    private var progressSeconds: Int {
        elapsedSeconds ?? 0
    }

    private var statusColor: Color {
        switch step.stepType {
        case .prewash: .textSecondary
        case .develop: .developerBlue
        case .stop:    .safelightRed
        case .fix:     .fixerGreen
        case .wash:    .cyan
        case .dry:     .waterTempOrange
        }
    }

    @ViewBuilder
    private var statusIndicator: some View {
        if isCurrent && !isCompleted {
            ZStack {
                Circle()
                    .stroke(statusColor.opacity(0.3), lineWidth: 3)
                    .frame(width: 32, height: 32)

                Circle()
                    .trim(from: 0, to: progressFraction)
                    .stroke(statusColor, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .frame(width: 32, height: 32)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 0.15), value: progressFraction)
            }
        } else {
            ZStack {
                Circle()
                    .fill(isPast ? Color.fixerGreen.opacity(0.15) : Color.darkroomCard)
                    .frame(width: 32, height: 32)

                Image(systemName: isPast ? "checkmark" : step.stepType.icon)
                    .font(.caption2)
                    .foregroundStyle(isPast ? Color.fixerGreen : Color.textTertiary)
            }
        }
    }
}

// MARK: - 底部控制栏

struct SessionControlBar: View {
    let timer: DevelopmentTimer

    var body: some View {
        VStack(spacing: 0) {
            Divider().background(.white.opacity(0.06))

            HStack(spacing: 16) {
                // 重置
                Button {
                    withAnimation { timer.reset() }
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.title3)
                        .foregroundStyle(Color.textSecondary)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(.regularMaterial))
                }
                .buttonStyle(.plain)
                .disabled(timer.steps.isEmpty)

                Spacer()

                // 主按钮
                if timer.isCompleted {
                    completedButton
                } else if timer.isRunning {
                    pauseButton
                } else if timer.elapsedSeconds > 0 {
                    resumeButton
                } else {
                    startButton
                }

                Spacer()

                // 跳过
                Button {
                    withAnimation { timer.skipToNextStep() }
                } label: {
                    Image(systemName: "forward.fill")
                        .font(.title3)
                        .foregroundStyle(Color.textSecondary)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(.regularMaterial))
                }
                .buttonStyle(.plain)
                .disabled(timer.isCompleted || timer.steps.isEmpty)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(.ultraThinMaterial)
        }
    }

    private var startButton: some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { timer.start() }
        } label: {
            Label("开始", systemImage: "play.fill")
                .font(.darkroomBody.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 32)
                .padding(.vertical, 14)
                .background(Capsule().fill(Color.developerBlue))
        }
        .buttonStyle(.plain)
    }

    private var pauseButton: some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { timer.pause() }
        } label: {
            Label("暂停", systemImage: "pause.fill")
                .font(.darkroomBody.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 32)
                .padding(.vertical, 14)
                .background(Capsule().fill(Color.waterTempOrange))
        }
        .buttonStyle(.plain)
    }

    private var resumeButton: some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { timer.resume() }
        } label: {
            Label("继续", systemImage: "play.fill")
                .font(.darkroomBody.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 32)
                .padding(.vertical, 14)
                .background(Capsule().fill(Color.developerBlue))
        }
        .buttonStyle(.plain)
    }

    private var completedButton: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
            Text("已完成")
                .font(.darkroomBody.weight(.semibold))
        }
        .foregroundStyle(Color.fixerGreen)
        .padding(.horizontal, 32)
        .padding(.vertical, 14)
        .background(Capsule().fill(Color.fixerGreen.opacity(0.12)))
    }
}

// MARK: - 全屏计时器

struct TimerFullScreenView: View {
    let timer: DevelopmentTimer
    let onDismiss: () -> Void

    @State private var showControls = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 20) {
                Spacer()

                // 步骤名
                Text(timer.currentStep.stepType.rawValue)
                    .font(.darkroomTitle)
                    .foregroundStyle(statusColor.opacity(0.7))

                // 主时间
                Text(formatTime(timer.remainingSeconds))
                    .font(.timerDisplay)
                    .foregroundStyle(statusColor)
                    .contentTransition(.numericText())
                    .padding(.vertical, 8)

                // 进度圆环
                ZStack {
                    Circle()
                        .stroke(statusColor.opacity(0.15), lineWidth: 5)
                    Circle()
                        .trim(from: 0, to: timer.progressFraction)
                        .stroke(statusColor, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 0.3), value: timer.progressFraction)
                }
                .frame(width: 100, height: 100)

                // 搅拌提醒
                if timer.shouldAgitate {
                    Text("搅拌!")
                        .font(.darkroomHeadline)
                        .foregroundStyle(Color.safelightRed)
                        .transition(.scale.combined(with: .opacity))
                } else if timer.secondsToNextAgitation > 0, timer.secondsToNextAgitation <= 10 {
                    Text("搅拌: \(timer.secondsToNextAgitation)s")
                        .font(.darkroomCaption)
                        .foregroundStyle(.white.opacity(0.5))
                }

                // 步骤进度
                Text("\(timer.currentStepIndex + 1) / \(timer.steps.count)")
                    .font(.darkroomCaption)
                    .foregroundStyle(.white.opacity(0.3))

                Spacer()

                // 轻触显示控制
                if showControls {
                    HStack(spacing: 40) {
                        Button {
                            withAnimation { timer.togglePause() }
                        } label: {
                            Image(systemName: timer.isRunning ? "pause.fill" : "play.fill")
                                .font(.title)
                                .foregroundStyle(.white)
                                .frame(width: 56, height: 56)
                                .background(Circle().fill(.white.opacity(0.1)))
                        }

                        Button {
                            withAnimation { timer.skipToNextStep() }
                        } label: {
                            Image(systemName: "forward.fill")
                                .font(.title)
                                .foregroundStyle(.white)
                                .frame(width: 56, height: 56)
                                .background(Circle().fill(.white.opacity(0.1)))
                        }
                    }
                    .padding(.bottom, 20)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                Button("退出全屏") { onDismiss() }
                    .font(.darkroomCaption)
                    .foregroundStyle(.white.opacity(0.25))
                    .padding(.bottom, 20)
            }
        }
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.25)) { showControls.toggle() }
        }
        .onAppear {
            setBrightness(0.05)
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                withAnimation(.easeOut(duration: 0.5)) { showControls = false }
            }
        }
        .onDisappear {
            setBrightness(0.5)
        }
        .onChange(of: timer.shouldAgitate) { _, newValue in
            if newValue { HapticService.agitationWarning() }
        }
    }

    private var statusColor: Color {
        switch timer.currentStep.stepType {
        case .prewash: .textSecondary
        case .develop: .developerBlue
        case .stop:    .safelightRed
        case .fix:     .fixerGreen
        case .wash:    .cyan
        case .dry:     .waterTempOrange
        }
    }

    private func setBrightness(_ value: CGFloat) {
#if os(iOS)
        UIScreen.main.brightness = value
#endif
    }
}

// MARK: - 触觉反馈

enum HapticService {
    static func agitationWarning() {
#if os(iOS)
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { generator.impactOccurred() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.50) { generator.impactOccurred() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) { generator.impactOccurred() }
#endif
    }
}

// MARK: - 时间格式化

func formatTime(_ seconds: Int) -> String {
    let m = max(0, seconds) / 60
    let s = max(0, seconds) % 60
    return String(format: "%d:%02d", m, s)
}

func formatDuration(_ seconds: Int) -> String {
    let m = seconds / 60
    let s = seconds % 60
    if m == 0 { return "\(s)s" }
    if s == 0 { return "\(m)min" }
    return "\(m)min \(s)s"
}

// MARK: - 预览

#Preview("SessionGuideView - 运行中") {
    let steps = [
        TimerStep(stepType: .develop, durationSeconds: 540, targetTemp: 20.0, label: "D-76 1+1"),
        TimerStep(stepType: .stop, durationSeconds: 60, targetTemp: 20.0),
        TimerStep(stepType: .fix, durationSeconds: 300),
        TimerStep(stepType: .wash, durationSeconds: 600),
        TimerStep(stepType: .dry, durationSeconds: 1800),
    ]
    let timer = DevelopmentTimer(steps: steps)
    return SessionGuideView(timer: timer, filmName: "Ilford HP5 Plus")
        .preferredColorScheme(.dark)
}

#Preview("SessionControlBar") {
    let timer = DevelopmentTimer(steps: [
        TimerStep(stepType: .develop, durationSeconds: 540, targetTemp: 20.0, label: "D-76 1+1")
    ])
    return SessionControlBar(timer: timer)
        .preferredColorScheme(.dark)
        .background(Color.darkroomWall)
}
