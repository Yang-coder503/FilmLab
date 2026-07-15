//
//  DevelopmentTimer.swift
//  FilmLab
//
//  暗房冲洗计时器引擎 — @Observable 状态驱动
//  精度：Date() 差值用于计时，Timer 仅驱动 UI 刷新
//

import Foundation
import Observation

// MARK: - 冲洗步骤类型

enum StepType: String, Codable, CaseIterable, Identifiable {
    case prewash = "预湿"
    case develop = "显影"
    case stop    = "停显"
    case fix     = "定影"
    case wash    = "水洗"
    case dry     = "干燥"

    var id: String { rawValue }

    /// 步骤命名色 — 与暗房化学逻辑一致
    var colorName: String {
        switch self {
        case .prewash: "textSecondary"
        case .develop: "developerBlue"
        case .stop:    "safelightRed"
        case .fix:     "fixerGreen"
        case .wash:    "cyan"
        case .dry:     "waterTempOrange"
        }
    }

    /// SF Symbol
    var icon: String {
        switch self {
        case .prewash: "drop.fill"
        case .develop: "flask.fill"
        case .stop:    "stop.fill"
        case .fix:     "square.on.square"
        case .wash:    "shower.fill"
        case .dry:     "fanblades.fill"
        }
    }
}

// MARK: - 单步配置

struct TimerStep: Identifiable, Equatable {
    let id = UUID()
    let stepType: StepType
    let durationSeconds: Int
    let targetTemp: Double?
    /// 可选自定义标签（如显影液名称 + 稀释比）
    let label: String

    init(stepType: StepType, durationSeconds: Int, targetTemp: Double? = nil, label: String? = nil) {
        self.stepType = stepType
        self.durationSeconds = durationSeconds
        self.targetTemp = targetTemp
        self.label = label ?? stepType.rawValue
    }
}

// MARK: - 计时器引擎

@Observable
final class DevelopmentTimer {
    // MARK: - 公开状态

    private(set) var steps: [TimerStep]
    private(set) var currentStepIndex = 0
    private(set) var elapsedSeconds = 0
    private(set) var isRunning = false
    private(set) var isCompleted = false

    /// 最后一步已走过 → 整个会话完成
    private(set) var showCompletion = false

    // MARK: - 搅拌提醒

    var agitationInterval: Int = 60      // 秒
    private(set) var shouldAgitate = false

    // MARK: - 计算属性

    var currentStep: TimerStep {
        guard !steps.isEmpty else { return TimerStep(stepType: .develop, durationSeconds: 0) }
        return steps[min(currentStepIndex, steps.count - 1)]
    }

    var remainingSeconds: Int {
        max(0, currentStep.durationSeconds - elapsedSeconds)
    }

    var isLastStep: Bool {
        currentStepIndex >= steps.count - 1
    }

    var progressFraction: Double {
        guard currentStep.durationSeconds > 0 else { return 0 }
        return min(Double(elapsedSeconds) / Double(currentStep.durationSeconds), 1.0)
    }

    /// 距下一次搅拌提醒的秒数
    var secondsToNextAgitation: Int {
        agitationInterval - (elapsedSeconds % agitationInterval)
    }

    /// 总耗时（所有步骤累加）
    var totalDurationSeconds: Int {
        steps.reduce(0) { $0 + $1.durationSeconds }
    }

    // MARK: - 内部

    private var startDate: Date?
    private var accumulatedSeconds = 0
    private var displayTimer: Timer?
    private var lastAgitationTrigger = 0

    // MARK: - 构造

    init(steps: [TimerStep], agitationInterval: Int = 60) {
        self.steps = steps
        self.agitationInterval = agitationInterval
    }

    /// 从 DevelopmentRecipe 自动构建
    convenience init(recipe: DevelopmentRecipe) {
        var steps: [TimerStep] = []

        // 显影核心步骤
        steps.append(TimerStep(
            stepType: .develop,
            durationSeconds: recipe.timeSeconds,
            targetTemp: recipe.temperatureCelsius,
            label: (recipe.developer?.name ?? "显影液") + " \(recipe.dilution)"
        ))

        // 停显
        if let stop = recipe.stopBathSeconds, stop > 0 {
            steps.append(TimerStep(stepType: .stop, durationSeconds: stop, targetTemp: recipe.temperatureCelsius))
        }

        // 定影
        if let fix = recipe.fixerSeconds, fix > 0 {
            steps.append(TimerStep(stepType: .fix, durationSeconds: fix))
        }

        // 水洗
        if let wash = recipe.washSeconds, wash > 0 {
            steps.append(TimerStep(stepType: .wash, durationSeconds: wash))
        }

        // 干燥（默认 30 分钟，配方通常不指定）
        steps.append(TimerStep(stepType: .dry, durationSeconds: 1800))

        self.init(steps: steps)
    }

    deinit {
        displayTimer?.invalidate()
    }

    // MARK: - 控制方法

    func start() {
        guard !isRunning, !isCompleted else { return }
        isRunning = true
        startDate = Date()
        lastAgitationTrigger = elapsedSeconds
        shouldAgitate = false
        startDisplayTimer()
    }

    func pause() {
        guard isRunning else { return }
        isRunning = false
        accumulatedSeconds = elapsedSeconds
        startDate = nil
        displayTimer?.invalidate()
        displayTimer = nil
    }

    func resume() {
        start()
    }

    func togglePause() {
        isRunning ? pause() : resume()
    }

    /// 跳到下一步
    func skipToNextStep() {
        displayTimer?.invalidate()
        displayTimer = nil

        guard !isLastStep else {
            // 最后一步已完成
            elapsedSeconds = currentStep.durationSeconds
            showCompletion = true
            isRunning = false
            isCompleted = true
            return
        }

        currentStepIndex += 1
        elapsedSeconds = 0
        accumulatedSeconds = 0
        lastAgitationTrigger = 0
        shouldAgitate = false

        if isRunning {
            startDate = Date()
            startDisplayTimer()
        }
    }

    /// 跳转到指定步骤
    func jumpToStep(_ index: Int) {
        guard index >= 0, index < steps.count else { return }
        displayTimer?.invalidate()
        displayTimer = nil
        currentStepIndex = index
        elapsedSeconds = 0
        accumulatedSeconds = 0
        lastAgitationTrigger = 0
        shouldAgitate = false
        if isRunning {
            startDate = Date()
            startDisplayTimer()
        }
    }

    /// 重头开始
    func reset() {
        displayTimer?.invalidate()
        displayTimer = nil
        currentStepIndex = 0
        elapsedSeconds = 0
        accumulatedSeconds = 0
        isRunning = false
        isCompleted = false
        showCompletion = false
        shouldAgitate = false
        startDate = nil
    }

    /// 标记当前步骤已完成（与 skip 的区别：不强制跳到下一步）
    func completeCurrentStep() {
        elapsedSeconds = currentStep.durationSeconds
    }

    // MARK: - 内部

    private func startDisplayTimer() {
        displayTimer?.invalidate()
        displayTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    private func tick() {
        guard isRunning, let start = startDate else { return }

        let newElapsed = accumulatedSeconds + Int(Date().timeIntervalSince(start))
        let clamped = min(newElapsed, currentStep.durationSeconds)

        if clamped != elapsedSeconds {
            elapsedSeconds = clamped

            // 搅拌触发检测
            let stepSecond = elapsedSeconds
            if agitationInterval > 0, stepSecond > 0,
               stepSecond / agitationInterval > lastAgitationTrigger / agitationInterval {
                shouldAgitate = true
                lastAgitationTrigger = stepSecond
                // 1.5 秒后自动复位
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
                    self?.shouldAgitate = false
                }
            }
        }

        // 自动跳到下一步
        if elapsedSeconds >= currentStep.durationSeconds {
            skipToNextStep()
        }
    }
}
