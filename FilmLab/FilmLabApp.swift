//
//  FilmLabApp.swift
//  FilmLab
//
//  Created by Mac on 2026/6/5.
//

import SwiftUI
import SwiftData

@main
struct FilmLabApp: App {
  var sharedModelContainer: ModelContainer = {
    let schema = Schema([
      FilmStock.self,
      Developer.self,
      DevelopmentRecipe.self,
    ])
    let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

    do {
      return try ModelContainer(for: schema, configurations: [modelConfiguration])
    } catch {
      fatalError("无法创建 ModelContainer: \(error)")
    }
  }()

  var body: some Scene {
    WindowGroup {
        FilmLabHomeView()
        .preferredColorScheme(.dark)
        .tint(.safelightRed)
    }
    .modelContainer(sharedModelContainer)
  }
}
