import SwiftUI
import SwiftData

struct ContentView: View {
  init(preselectedType: String? = nil) {
      _selectedType = State(initialValue: preselectedType)
  }
  @Query(sort: \FilmStock.brand) private var films: [FilmStock]
  @Environment(\.modelContext) private var modelContext

  @State private var searchText = ""
  @State private var showCalculator = false
  @State private var selectedType: String? = nil



  var filteredFilms: [FilmStock] {
    films.filter { film in
      // 类型筛选
      if let type = selectedType, type != "全部", film.type != type { return false }
      // 搜索筛选
      if searchText.isEmpty { return true }
      return film.displayName.localizedCaseInsensitiveContains(searchText)
        || film.brand.localizedCaseInsensitiveContains(searchText)
        || film.name.localizedCaseInsensitiveContains(searchText)
    }
  }

  var body: some View {
    NavigationSplitView {
      if selectedType == nil {
        typeSelectionView
          .navigationTitle("胶卷库")
      } else {
        listContent
          .navigationTitle(selectedType ?? "胶卷库")
          .searchable(text: $searchText, prompt: "搜索胶卷品牌或型号…")
#if os(iOS)
          .navigationBarTitleDisplayMode(.large)
#endif
          .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
              Button {
                withAnimation { selectedType = nil; searchText = "" }
              } label: {
                HStack(spacing: 4) {
                  Image(systemName: "chevron.left")
                  Text("类型选择")
                }
                .font(.subheadline)
                .foregroundStyle(.developerBlue)
              }
            }
            ToolbarItem(placement: .primaryAction) {
              Button {
                showCalculator = true
              } label: {
                Label("换算器", systemImage: "arrow.left.arrow.right.circle")
              }
            }
          }
      }
    } detail: {
      Text("选择一款胶卷查看参数")
        .foregroundStyle(.secondary)
    }
    .onAppear {
      SeedDataLoader.loadIfNeeded(modelContext: modelContext)
    }
    .sheet(isPresented: $showCalculator) {
      CalculatorView()
    }
  }

  @ViewBuilder
  private var listContent: some View {
    if filteredFilms.isEmpty {
      ContentUnavailableView(
        searchText.isEmpty ? "暂无胶卷数据" : "未找到\"\(searchText)\"",
        systemImage: searchText.isEmpty ? "film.stack" : "magnifyingglass",
        description: Text(searchText.isEmpty ? "首次启动正在加载数据…" : "试试其他关键词")
      )
    } else {
      List(filteredFilms) { film in
          NavigationLink {
            FilmDetailView(film: film)
          } label: {
            FilmRowView(film: film)
          }
        }
      }
    }
  }
}
  // MARK: - 类型选择

  @ViewBuilder
  private var typeSelectionView: some View {
    ScrollView {
      VStack(spacing: 16) {
        // 标题
        VStack(spacing: 6) {
          ZStack {
            Circle()
              .fill(Color.developerBlue.opacity(0.08))
              .frame(width: 72, height: 72)
            Image(systemName: "film.stack")
              .font(.system(size: 32))
              .foregroundStyle(Color.developerBlue.opacity(0.6))
          }
          Text("选择胶卷类型")
            .font(.darkroomHeadline)
            .foregroundStyle(Color.textPrimary)
          Text("浏览各类型胶卷及其显影配方")
            .font(.darkroomCaption)
            .foregroundStyle(Color.textTertiary)
        }
        .padding(.top, 24)

        // 类型卡片
        typeCard(type: "黑白", icon: "circle.lefthalf.fill", color: .textPrimary, count: films.filter { $0.type == "黑白" }.count)
        typeCard(type: "彩色负片", icon: "circle.righthalf.fill", color: .developerBlue, count: films.filter { $0.type == "彩色负片" }.count)
        typeCard(type: "反转片", icon: "sparkles", color: .safelightRed, count: films.filter { $0.type == "反转片" }.count)

        // 全部胶卷
        Button {
          withAnimation(.easeInOut(duration: 0.25)) {
            selectedType = "全部"
          }
        } label: {
          HStack {
            Image(systemName: "rectangle.stack.fill")
              .font(.title3)
              .foregroundStyle(Color.textSecondary)
            VStack(alignment: .leading, spacing: 2) {
              Text("全部胶卷")
                .font(.darkroomBody.weight(.medium))
                .foregroundStyle(Color.textPrimary)
              Text("共 \(films.count) 款，不限类型")
                .font(.darkroomCaption)
                .foregroundStyle(Color.textTertiary)
            }
            Spacer()
            Image(systemName: "chevron.right")
              .font(.caption)
              .foregroundStyle(Color.textTertiary)
          }
          .padding()
          .background(
            RoundedRectangle(cornerRadius: 12)
              .fill(.regularMaterial)
          )
          .overlay(
            RoundedRectangle(cornerRadius: 12)
              .stroke(.white.opacity(0.06), lineWidth: 0.5)
          )
        }
        .buttonStyle(.plain)

        Spacer()
      }
      .padding(.horizontal, 16)
    }
  }

  // MARK: - 类型卡片

  private func typeCard(type: String, icon: String, color: Color, count: Int) -> some View {
    Button {
      withAnimation(.easeInOut(duration: 0.25)) {
        selectedType = type
      }
    } label: {
      HStack(spacing: 14) {
        ZStack {
          RoundedRectangle(cornerRadius: 12)
            .fill(color.opacity(0.12))
            .frame(width: 48, height: 48)
          Image(systemName: icon)
            .font(.title2)
            .foregroundStyle(color)
        }

        VStack(alignment: .leading, spacing: 2) {
          Text(type)
            .font(.darkroomBody.weight(.medium))
            .foregroundStyle(Color.textPrimary)
          Text("\(count) 款胶卷")
            .font(.darkroomCaption)
            .foregroundStyle(Color.textTertiary)
        }

        Spacer()

        Image(systemName: "chevron.right")
          .font(.caption)
          .foregroundStyle(Color.textTertiary)
      }
      .padding()
      .background(
        RoundedRectangle(cornerRadius: 14)
          .fill(.regularMaterial)
      )
      .overlay(
        RoundedRectangle(cornerRadius: 14)
          .stroke(color.opacity(0.15), lineWidth: 0.5)
      )
    }
    .buttonStyle(.plain)
  }

// MARK: - 单行显示

struct FilmRowView: View {
  let film: FilmStock

  var body: some View {
    HStack(spacing: 12) {
      FilmThumbnail(imageName: film.imageName, size: 44)

      VStack(alignment: .leading, spacing: 2) {
        Text(film.brand)
          .font(.caption)
          .foregroundStyle(Color.textSecondary)
        Text(film.name)
          .font(.body)
          .fontWeight(.medium)
      }
      Spacer()
      Text("ISO \(film.iso)")
        .font(.caption)
        .foregroundStyle(.secondary)
      Text(film.type)
        .font(.caption2)
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .background(.tertiary.opacity(0.3))
        .cornerRadius(4)
    }
    .padding(.vertical, 2)
  }
}

// MARK: - 胶卷暗盒组件

struct FilmThumbnail: View {
  let imageName: String?
  var size: CGFloat = 44

  var body: some View {
    FilmCanisterView(imageName: imageName, size: size)
  }
}

// MARK: - 详情页

struct FilmDetailView: View {
  let film: FilmStock

  var body: some View {
    ScrollView {
      VStack(spacing: 16) {
        filmHeader

        if film.recipes.isEmpty {
          ContentUnavailableView(
            "暂无显影方案",
            systemImage: "tray",
            description: Text("后续将从数据库导入")
          )
        } else {
          RecipeFilterView(film: film)
        }
      }
      .padding()
    }
    .navigationTitle(film.displayName)
#if os(iOS)
    .navigationBarTitleDisplayMode(.inline)
#endif
  }

  private var filmHeader: some View {
    VStack(spacing: 8) {
      FilmThumbnail(imageName: film.imageName, size: 120)

      HStack(spacing: 12) {
        VStack(alignment: .leading, spacing: 2) {
          Text(film.brand).font(.title3).fontWeight(.semibold)
          Text(film.name).font(.title3)
        }
      }
      HStack(spacing: 12) {
        Label("ISO \(film.iso)", systemImage: "camera")
        Label(film.type, systemImage: "film")
        Label(film.formats.joined(separator: "/"), systemImage: "rectangle.split.3x3")
      }
      .font(.caption)
      .foregroundStyle(.secondary)
    }
    .frame(maxWidth: .infinity)
    .padding(.bottom, 4)
  }
}

// MARK: - 单条方案卡片：完整流程时间线

struct RecipeProcessCard: View {
  let recipe: DevelopmentRecipe
  var boxISO: Int = 400
  @State private var showCalculator = false

  private var isPushPull: Bool { recipe.iso != boxISO }

  /// 计算迫冲档位：ISO 翻倍=+1档，翻两番=+2档
  private var pushStops: Int {
    guard isPushPull else { return 0 }
    if recipe.iso > boxISO {
      // 800/400=2→+1档, 1600/400=4→+2档
      return Int(log2(Double(recipe.iso) / Double(boxISO)))
    } else {
      return -Int(log2(Double(boxISO) / Double(recipe.iso)))
    }
  }

  private var pushLabel: String? {
    guard isPushPull else { return nil }
    let stops = pushStops
    if stops > 0 { return "迫冲 +\(stops) 档" }
    return "减冲 \(-stops) 档"
  }

  private var isoLabel: String {
    guard isPushPull else { return "ISO \(recipe.iso)" }
    let stops = pushStops
    if stops > 0 { return "ISO \(recipe.iso) (+\(stops))" }
    return "ISO \(recipe.iso) (\(stops))"
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      // 方案标题
      HStack {
      Image(systemName: "gearshape.2")
          .foregroundStyle(Color.developerBlue)
        Text(recipe.developer?.name ?? "未知显影液")
          .font(.headline)
        Spacer()
        Text(isoLabel)
          .font(.caption)
          .padding(.horizontal, 8)
          .padding(.vertical, 3)
                  .background(isPushPull ? Color.waterTempOrange.opacity(0.15) : Color.developerBlue.opacity(0.1))
                  .foregroundStyle(isPushPull ? Color.waterTempOrange : Color.developerBlue)
          .cornerRadius(6)
      }

      // 基本参数行
      HStack(spacing: 16) {
        paramChip(icon: "drop.fill", label: recipe.dilution, color: .cyan)
        paramChip(icon: "thermometer", label: "\(Int(recipe.temperatureCelsius))°C", color: .waterTempOrange)
        if let agitation = recipe.agitation {
          paramChip(icon: "hand.raised", label: agitation, color: .purple)
        }
      }

      // 流程步骤进度条
      processStep(
        label: "显影",
       seconds: recipe.timeSeconds,
        color: .developerBlue,
       note: pushLabel
      )

      if let stop = recipe.stopBathSeconds {
        processStep(label: "停显", seconds: stop, color: .fixerGreen)
      }

      if let fix = recipe.fixerSeconds {
        processStep(label: "定影", seconds: fix, color: .waterTempOrange)
      }

      if let wash = recipe.washSeconds {
        processStep(label: "水洗", seconds: wash, color: .developerBlue.opacity(0.6))
      }

      // 来源备注
      if let source = recipe.source {
        Text("来源：\(source)")
          .font(.caption2)
          .foregroundStyle(Color.textTertiary)
      }
      if let notes = recipe.notes {
        Text(notes)
          .font(.caption)
          .foregroundStyle(.secondary)
      }

      // 换算按钮
      Button {
        showCalculator = true
      } label: {
        Label("温度/时间换算", systemImage: "arrow.left.arrow.right")
          .font(.caption)
      }
      .buttonStyle(.bordered)
      .tint(.developerBlue)
      .controlSize(.small)
    }
    .padding()
    .background(.regularMaterial)
    .cornerRadius(12)
    .sheet(isPresented: $showCalculator) {
      CalculatorView(
        prefillMinutes: recipe.timeSeconds / 60,
        prefillSeconds: recipe.timeSeconds % 60,
        prefillTemp: recipe.temperatureCelsius
      )
    }
  }

  private func processStep(label: String, seconds: Int, color: Color, note: String? = nil) -> some View {
    HStack(spacing: 10) {
      ZStack {
        RoundedRectangle(cornerRadius: 6)
          .fill(color.opacity(0.15))
          .frame(width: 44, height: 44)
        Text(seconds < 60 ? "\(seconds)\"" : "\(seconds / 60)'")
          .font(.title3)
          .fontWeight(.bold)
          .foregroundStyle(color)
      }

      VStack(alignment: .leading, spacing: 1) {
        Text(label)
          .font(.subheadline)
          .fontWeight(.medium)
        Text(formatDuration(seconds))
          .font(.caption)
          .foregroundStyle(.secondary)
      }

      Spacer()

      if let note = note {
        Text(note)
          .font(.caption)
          .foregroundStyle(color)
          .padding(.horizontal, 8)
          .padding(.vertical, 3)
          .background(color.opacity(0.1))
          .cornerRadius(6)
      }

      // 总时间占比条
      let total = totalSeconds
      if total > 0 {
        GeometryReader { geo in
          RoundedRectangle(cornerRadius: 2)
            .fill(color)
            .frame(width: geo.size.width * CGFloat(seconds) / CGFloat(total))
        }
        .frame(width: 40, height: 4)
        .opacity(0.5)
      }
    }
  }

  private var totalSeconds: Int {
    recipe.timeSeconds
    + (recipe.stopBathSeconds ?? 0)
    + (recipe.fixerSeconds ?? 0)
    + (recipe.washSeconds ?? 0)
  }

  private func paramChip(icon: String, label: String, color: Color) -> some View {
    HStack(spacing: 4) {
      Image(systemName: icon)
        .font(.caption2)
        .foregroundStyle(color)
      Text(label)
        .font(.caption)
        .foregroundStyle(.secondary)
    }
    .padding(.horizontal, 8)
    .padding(.vertical, 4)
    .background(color.opacity(0.08))
    .cornerRadius(6)
  }

  private func formatDuration(_ seconds: Int) -> String {
    let m = seconds / 60
    let s = seconds % 60
    if m == 0 { return "\(s) 秒" }
    if s == 0 { return "\(m) 分" }
    return "\(m) 分 \(s) 秒"
  }
}

#Preview {
  ContentView()
    .modelContainer(for: [FilmStock.self, Developer.self, DevelopmentRecipe.self], inMemory: true)
}
