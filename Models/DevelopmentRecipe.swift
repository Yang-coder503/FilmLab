//
//  DevelopmentRecipe.swift
//  FilmLab
//

import Foundation
import SwiftData

/// 显影方案 —— 某一款胶卷 + 某一款显影液的组合参数
@Model
final class DevelopmentRecipe {
  @Attribute(.unique) var id: UUID

  // 关联
  var film: FilmStock?
  var developer: Developer?

  // 参数
  var dilution: String       // 稀释比例，如 "1+1"、"Stock"
  var iso: Int               // 拍摄 ISO（迫冲/减冲时不同于标称 ISO）
  var timeSeconds: Int       // 显影时间（秒）
  var temperatureCelsius: Double  // 温度
  var agitation: String?     // 搅拌方式

  // 迫冲/减冲
  var isPushPull: Bool
  var pushPullStops: Int     // 0=正常, 正数=迫冲, 负数=减冲

  // 停显、定影、水洗（可选默认值）
  var stopBathSeconds: Int?
  var fixerSeconds: Int?
  var washSeconds: Int?

  // 备注
  var notes: String?
  var source: String?

  var isoDisplay: String {
    if isPushPull, pushPullStops != 0 {
      let prefix = pushPullStops > 0 ? "+" : ""
      return "ISO \(iso) (\(prefix)\(pushPullStops) stop)"
    }
    return "ISO \(iso)"
  }

  var timeDisplay: String {
    let minutes = timeSeconds / 60
    let seconds = timeSeconds % 60
    if seconds == 0 {
      return "\(minutes)min"
    }
    return "\(minutes)min \(seconds)s"
  }

  init(
    id: UUID = UUID(),
    dilution: String,
    iso: Int,
    timeSeconds: Int,
    temperatureCelsius: Double,
    agitation: String? = nil,
    isPushPull: Bool = false,
    pushPullStops: Int = 0,
    stopBathSeconds: Int? = nil,
    fixerSeconds: Int? = nil,
    washSeconds: Int? = nil,
    notes: String? = nil,
    source: String? = nil
  ) {
    self.id = id
    self.dilution = dilution
    self.iso = iso
    self.timeSeconds = timeSeconds
    self.temperatureCelsius = temperatureCelsius
    self.agitation = agitation
    self.isPushPull = isPushPull
    self.pushPullStops = pushPullStops
    self.stopBathSeconds = stopBathSeconds
    self.fixerSeconds = fixerSeconds
    self.washSeconds = washSeconds
    self.notes = notes
    self.source = source
  }
}
