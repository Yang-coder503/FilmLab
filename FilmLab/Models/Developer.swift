//
//  Developer.swift
//  FilmLab
//

import Foundation
import SwiftData

/// 显影液形态
enum DeveloperForm: String, Codable, CaseIterable {
  case powder = "粉剂"
  case liquid = "液体"
  case stock = "原液"
}

/// 显影液
@Model
final class Developer {
  @Attribute(.unique) var id: UUID
  var name: String              // 名称，如 D-76、Rodinal
  var manufacturer: String?     // 生产商
  var form: String              // 形态，存 rawValue
  var descriptionText: String?  // 描述

  @Relationship(deleteRule: .cascade) var recipes: [DevelopmentRecipe]

  init(
    id: UUID = UUID(),
    name: String,
    manufacturer: String? = nil,
    form: DeveloperForm = .liquid,
    descriptionText: String? = nil
  ) {
    self.id = id
    self.name = name
    self.manufacturer = manufacturer
    self.form = form.rawValue
    self.descriptionText = descriptionText
    self.recipes = []
  }
}
