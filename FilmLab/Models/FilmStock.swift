//
//  FilmStock.swift
//  FilmLab
//

import Foundation
import SwiftData

/// 胶卷类型
enum FilmType: String, Codable, CaseIterable {
  case bw = "黑白"
  case colorNegative = "彩色负片"
  case slide = "反转片"
}

/// 胶卷格式
enum FilmFormat: String, Codable, CaseIterable {
  case format135 = "135"
  case format120 = "120"
  case sheet = "页片"
}

/// 胶卷
@Model
final class FilmStock {
  @Attribute(.unique) var id: UUID
  var brand: String          // 品牌，如 Ilford、Kodak
  var name: String           // 型号，如 HP5 Plus
  var iso: Int               // 标称 ISO
  var type: String           // 胶卷类型，存 rawValue
  var formats: [String]      // 格式列表
  var introduction: String?  // 简介
  var imageName: String?     // 对应 Assets 中的图片名

  @Relationship(deleteRule: .cascade) var recipes: [DevelopmentRecipe]

  var displayName: String {
    "\(brand) \(name)"
  }

  init(
    id: UUID = UUID(),
    brand: String,
    name: String,
    iso: Int,
    type: FilmType = .bw,
    formats: [FilmFormat] = [.format135],
    introduction: String? = nil,
    imageName: String? = nil
  ) {
    self.id = id
    self.brand = brand
    self.name = name
    self.iso = iso
    self.type = type.rawValue
    self.formats = formats.map(\.rawValue)
    self.introduction = introduction
    self.imageName = imageName
    self.recipes = []
  }
}
