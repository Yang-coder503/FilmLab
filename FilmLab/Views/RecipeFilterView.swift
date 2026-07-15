import SwiftUI
import SwiftData

enum ProcessMode: String, CaseIterable {
  case normal = "正常"
  case push1  = "迫冲 +1"
  case push2  = "迫冲 +2"
  case pull1  = "减冲 -1"

  var icon: String {
    switch self {
    case .normal: "equal"
    case .push1:  "arrow.up"
    case .push2:  "arrow.up.2"
    case .pull1:  "arrow.down"
    }
  }
}

struct RecipeFilterView: View {
  let film: FilmStock

  @State private var selectedMode: ProcessMode = .normal
  @State private var selectedDeveloperId: UUID? = nil

  private var availableDevelopers: [Developer] {
    var seen = Set<UUID>()
    return film.recipes.compactMap { recipe in
      guard let dev = recipe.developer, seen.insert(dev.id).inserted else { return nil }
      return dev
    }
  }

  private var matchedRecipes: [DevelopmentRecipe] {
    let modeFiltered: [DevelopmentRecipe]
    switch selectedMode {
    case .normal:
      modeFiltered = film.recipes.filter { $0.iso == film.iso }
    case .push1:
      modeFiltered = film.recipes.filter { $0.iso == film.iso * 2 }
    case .push2:
      modeFiltered = film.recipes.filter { $0.iso == film.iso * 4 }
    case .pull1:
      modeFiltered = film.recipes.filter { $0.iso == film.iso / 2 }
    }
    if let devId = selectedDeveloperId {
      return modeFiltered.filter { $0.developer?.id == devId }
    }
    return modeFiltered
  }

  var body: some View {
    VStack(spacing: 16) {
      // 步骤 1：选择迫冲/减冲
      filterSection("迫冲 / 减冲", icon: "gauge.with.dots.needle.33percent") {
        Picker("迫冲模式", selection: $selectedMode) {
          // 逐个写 tag，避免 HStack 导致 tag 映射错位
          Text("正常").tag(ProcessMode.normal)
          Text("迫冲 +1").tag(ProcessMode.push1)
          Text("迫冲 +2").tag(ProcessMode.push2)
          Text("减冲 -1").tag(ProcessMode.pull1)
        }
        .pickerStyle(.segmented)
        .labelsHidden()
      }

      // 步骤 2：选择显影液
      filterSection("显影液", icon: "drop") {
        ScrollView(.horizontal, showsIndicators: false) {
          HStack(spacing: 8) {
            developerChip(name: "全部", id: nil, isSelected: selectedDeveloperId == nil)
            ForEach(availableDevelopers) { dev in
              developerChip(
                name: dev.name,
                id: dev.id,
                isSelected: selectedDeveloperId == dev.id
              )
            }
          }
          .padding(.horizontal, 2)
        }
      }

      // 步骤 3：匹配结果
      if matchedRecipes.isEmpty {
        noResultView
      } else {
        VStack(alignment: .leading, spacing: 8) {
          HStack {
            Image(systemName: "checkmark.circle.fill")
              .foregroundStyle(.green)
            Text("找到 \(matchedRecipes.count) 条方案")
              .font(.subheadline)
              .foregroundStyle(.secondary)
            Spacer()
          }
          .padding(.horizontal, 4)

          ForEach(matchedRecipes) { recipe in
            RecipeProcessCard(recipe: recipe, boxISO: film.iso)
          }
        }
      }
    }
  }

  private var noResultView: some View {
    ContentUnavailableView(
      "该组合暂无数据",
      systemImage: "questionmark.folder",
      description: Text("试试调整迫冲档位或选择其他显影液")
    )
    .padding(.top, 20)
  }

  private func filterSection(_ title: String, icon: String, content: () -> some View) -> some View {
    VStack(alignment: .leading, spacing: 8) {
      Label(title, systemImage: icon)
        .font(.subheadline)
        .fontWeight(.semibold)
        .foregroundStyle(.secondary)
      content()
    }
  }

  private func developerChip(name: String, id: UUID?, isSelected: Bool) -> some View {
    Button {
      withAnimation(.easeInOut(duration: 0.2)) {
        selectedDeveloperId = id
      }
    } label: {
      Text(name)
        .font(.subheadline)
        .fontWeight(isSelected ? .semibold : .regular)
        .padding(.horizontal, 14)
        .padding(.vertical, 7)
                .background(isSelected ? Color.safelightRed : Color.darkroomCard)
        .foregroundStyle(isSelected ? .white : .primary)
        .clipShape(Capsule())
    }
    .buttonStyle(.plain)
  }
}

#Preview {
  RecipeFilterView(film: FilmStock(brand: "Ilford", name: "HP5 Plus", iso: 400))
}
