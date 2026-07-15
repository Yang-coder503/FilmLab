import SwiftUI

struct CalculatorView: View {
  @Environment(\.dismiss) private var dismiss

  @State private var minutes: Int
  @State private var seconds: Int
  @State private var standardTemp: Double
  @State private var actualTemp: Double
  @State private var useCelsius: Bool = true

  /// 从配方快捷进入时预填参数
  init(
    prefillMinutes: Int = 6,
    prefillSeconds: Int = 30,
    prefillTemp: Double = 20
  ) {
    _minutes = State(initialValue: prefillMinutes)
    _seconds = State(initialValue: prefillSeconds)
    _standardTemp = State(initialValue: prefillTemp)
    _actualTemp = State(initialValue: prefillTemp)
  }

  // 结果
  private var factor: Double {
    let std = useCelsius ? standardTemp : celsiusFromF(standardTemp)
    let act = useCelsius ? actualTemp : celsiusFromF(actualTemp)
    let diff = act - std
    return pow(1.1, -diff)
  }

  private var adjustedSeconds: Int {
    let total = minutes * 60 + seconds
    return max(Int(round(Double(total) * factor)), 1)
  }

  private var adjMinutes: Int { adjustedSeconds / 60 }
  private var adjSeconds: Int { adjustedSeconds % 60 }

  var body: some View {
    NavigationStack {
      ScrollView {
        VStack(spacing: 20) {
          // 温度单位切换
          HStack {
            Spacer()
            Picker("单位", selection: $useCelsius) {
              Text("°C").tag(true)
              Text("°F").tag(false)
            }
            .pickerStyle(.segmented)
            .frame(width: 100)
          }

          // 输入区
          VStack(spacing: 16) {
            inputGroup("基准时间") {
              HStack(spacing: 12) {
                HStack {
                  Picker("分", selection: $minutes) {
                    ForEach(0..<60) { Text("\($0)").tag($0) }
                  }
#if os(iOS)
                  .pickerStyle(.wheel)
                  .frame(width: 60)
                  .clipped()
#endif
                  Text("分").foregroundStyle(.secondary)
                }
                HStack {
                  Picker("秒", selection: $seconds) {
                    ForEach(0..<60) { Text("\($0)").tag($0) }
                  }
#if os(iOS)
                  .pickerStyle(.wheel)
                  .frame(width: 60)
                  .clipped()
#endif
                  Text("秒").foregroundStyle(.secondary)
                }
              }
            }

            inputGroup("基准温度") {
              temperatureSlider(value: $standardTemp)
            }

            inputGroup("实际温度") {
              temperatureSlider(value: $actualTemp)
            }
          }

          // 结果
          VStack(spacing: 8) {
            Text("换算结果")
              .font(.subheadline)
              .fontWeight(.semibold)
              .foregroundStyle(.secondary)
              .frame(maxWidth: .infinity, alignment: .leading)

            HStack(alignment: .center, spacing: 4) {
              Text("\(adjMinutes)")
                .font(.system(size: 56, weight: .bold, design: .rounded))
                .foregroundStyle(Color.safelightRed)
              Text("分")
                .font(.title3)
                .foregroundStyle(.secondary)
              Text("\(adjSeconds)")
                .font(.system(size: 56, weight: .bold, design: .rounded))
                .foregroundStyle(.blue)
              Text("秒")
                .font(.title3)
                .foregroundStyle(.secondary)
            }
            .padding(.vertical, 8)

            HStack(spacing: 16) {
              Label("补偿系数 ×\(factor, specifier: "%.2f")", systemImage: "arrow.left.arrow.right")
              Label("温差 \(abs(actualTemp - standardTemp), specifier: "%.0f")°\(useCelsius ? "C" : "F")", systemImage: "thermometer")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
          }
          .padding()
          .background(.regularMaterial)
          .cornerRadius(12)

          // 参考说明
          VStack(alignment: .leading, spacing: 6) {
            Label("换算原理", systemImage: "info.circle")
              .font(.caption)
              .foregroundStyle(.tertiary)
            Text("温度每偏离基准 1°C，显影时间调整约 10%。高于基准则缩短时间，低于则延长。")
              .font(.caption)
              .foregroundStyle(.tertiary)
            Text("公式：调整时间 = 基准时间 × 1.1^(基准温度 − 实际温度)")
              .font(.caption2)
              .foregroundStyle(.quaternary)
          }
          .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding()
      }
      .navigationTitle("温度/时间换算")
      .toolbar {
        ToolbarItem(placement: .confirmationAction) {
          Button("完成") { dismiss() }
        }
      }
    }
  }

  // MARK: - 组件

  private func inputGroup(_ title: String, content: () -> some View) -> some View {
    VStack(alignment: .leading, spacing: 8) {
      Text(title)
        .font(.subheadline)
        .fontWeight(.semibold)
        .foregroundStyle(.secondary)
      content()
    }
    .padding()
    .background(.regularMaterial)
    .cornerRadius(12)
  }

  private func temperatureSlider(value: Binding<Double>) -> some View {
    VStack(spacing: 4) {
      let display = useCelsius ? value.wrappedValue : fFromCelsius(value.wrappedValue)
      Text("\(display, specifier: "%.0f")°\(useCelsius ? "C" : "F")")
        .font(.title2)
        .fontWeight(.medium)
        .monospacedDigit()

      let bounds = useCelsius ? 10.0...35.0 : 50.0...95.0
      Slider(value: value, in: bounds, step: 0.5)
        .tint(.developerBlue)
    }
  }

  // MARK: - 温度换算

  private func celsiusFromF(_ f: Double) -> Double { (f - 32) * 5 / 9 }
  private func fFromCelsius(_ c: Double) -> Double { c * 9 / 5 + 32 }
}

#Preview {
  CalculatorView()
}
