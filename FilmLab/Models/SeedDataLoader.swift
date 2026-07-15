import Foundation
import SwiftData

// MARK: - JSON 解码用的中间结构

struct SeedDataJSON: Codable {
  let formatVersion: Int
  let developers: [SeedDeveloper]
  let films: [SeedFilm]
}

struct SeedDeveloper: Codable {
  let name: String
  let manufacturer: String?
  let form: String
}

struct SeedFilm: Codable {
  let brand: String
  let name: String
  let iso: Int
  let type: String
  let formats: [String]
  let introduction: String?
  let imageName: String?
  let recipes: [SeedRecipe]
}

struct SeedRecipe: Codable {
  let dilution: String
  let iso: Int
  let timeSeconds: Int
  let temperatureCelsius: Double
  let agitation: String?
  let isPushPull: Bool?
  let pushPullStops: Int?
  let stopBathSeconds: Int?
  let fixerSeconds: Int?
  let washSeconds: Int?
  let notes: String?
  let source: String?
  let developerName: String
}

// MARK: - 导入器

enum SeedDataLoader {
  /// 从 bundle 中的 JSON 文件导入种子数据
  static func loadIfNeeded(modelContext: ModelContext) {
    let currentDataVersion = 2
    let storedVersion = UserDefaults.standard.integer(forKey: "seedJSONVersion")
    guard storedVersion < currentDataVersion else { return }

    // 清空旧数据
    clearAllData(modelContext: modelContext)

    guard let seed = loadSeedJSON() else {
      print("[SeedDataLoader] 未找到 seed_data.json 或解析失败")
      return
    }

    // 1. 创建 Developer
    let devMap = importDevelopers(seed.developers, context: modelContext)

    // 2. 创建 Film + Recipe
    for f in seed.films {
      let film = FilmStock(
        brand: f.brand,
        name: f.name,
        iso: f.iso,
        type: FilmType.fromJSON(f.type),
        formats: f.formats.compactMap { FilmFormat(rawValue: $0) },
        introduction: f.introduction,
        imageName: f.imageName
      )
      modelContext.insert(film)

      var recipes: [DevelopmentRecipe] = []
      for r in f.recipes {
        let recipe = DevelopmentRecipe(
          dilution: r.dilution,
          iso: r.iso,
          timeSeconds: r.timeSeconds,
          temperatureCelsius: r.temperatureCelsius,
          agitation: r.agitation,
          isPushPull: r.isPushPull ?? false,
          pushPullStops: r.pushPullStops ?? 0,
          stopBathSeconds: r.stopBathSeconds,
          fixerSeconds: r.fixerSeconds,
          washSeconds: r.washSeconds,
          notes: r.notes,
          source: r.source
        )
        recipe.developer = devMap[r.developerName]
        recipes.append(recipe)
      }

      for recipe in recipes {
        modelContext.insert(recipe)
      }
      film.recipes = recipes
    }

    try? modelContext.save()
    UserDefaults.standard.set(currentDataVersion, forKey: "seedJSONVersion")

    let filmCount = (try? modelContext.fetchCount(FetchDescriptor<FilmStock>())) ?? 0
    let recipeCount = (try? modelContext.fetchCount(FetchDescriptor<DevelopmentRecipe>())) ?? 0
    let devCount = (try? modelContext.fetchCount(FetchDescriptor<Developer>())) ?? 0
    print("[SeedDataLoader] 导入完成: \(devCount) 显影液, \(filmCount) 胶卷, \(recipeCount) 配方")
  }

  // MARK: - 内部

  private static func clearAllData(modelContext: ModelContext) {
    for f in (try? modelContext.fetch(FetchDescriptor<FilmStock>())) ?? [] {
      modelContext.delete(f)
    }
    for d in (try? modelContext.fetch(FetchDescriptor<Developer>())) ?? [] {
      modelContext.delete(d)
    }
    for r in (try? modelContext.fetch(FetchDescriptor<DevelopmentRecipe>())) ?? [] {
      modelContext.delete(r)
    }
    try? modelContext.save()
  }

  private static func loadSeedJSON() -> SeedDataJSON? {
    guard let url = Bundle.main.url(forResource: "seed_data", withExtension: "json") else {
      return nil
    }
    guard let data = try? Data(contentsOf: url) else { return nil }
    return try? JSONDecoder().decode(SeedDataJSON.self, from: data)
  }

  private static func importDevelopers(
    _ devs: [SeedDeveloper],
    context: ModelContext
  ) -> [String: Developer] {
    var map: [String: Developer] = [:]
    for d in devs {
      let form = DeveloperForm(rawValue: d.form) ?? .liquid
      let dev = Developer(name: d.name, manufacturer: d.manufacturer, form: form)
      context.insert(dev)
      map[d.name] = dev
    }
    return map
  }
}

// MARK: - FilmType JSON 辅助

extension FilmType {
  static func fromJSON(_ raw: String) -> FilmType {
    // JSON 里直接存中文
    for t in allCases {
      if t.rawValue == raw { return t }
    }
    return .bw
  }
}
