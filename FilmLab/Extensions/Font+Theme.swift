//
//  Font+Theme.swift
//  FilmLab
//
//  暗房极简主义 — 字体层级
//  标题: SF Pro Display, Bold
//  正文: SF Pro Text
//  计时器: SF Mono, Light
//

import SwiftUI

extension Font {

    // MARK: - 标题（SF Pro Display）

    /// 大标题 — 页面层级标题
    static let darkroomTitle = Font.system(.largeTitle, design: .default).weight(.bold)
    /// 二级标题
    static let darkroomHeadline = Font.system(.title2, design: .default).weight(.semibold)
    /// 三级标题
    static let darkroomSubheadline = Font.system(.headline, design: .default).weight(.medium)

    // MARK: - 正文（SF Pro Text）

    /// 正文
    static let darkroomBody = Font.system(.body, design: .default)
    /// 标注文字
    static let darkroomCaption = Font.system(.caption, design: .default)

    // MARK: - 计时器（SF Mono，等宽）

    /// 主计时器数字 — 96pt，超轻
    static let timerDisplay = Font.system(size: 96, weight: .ultraLight, design: .monospaced)
    /// 副计时器数字 — 48pt，超轻
    static let timerSecondary = Font.system(size: 48, weight: .ultraLight, design: .monospaced)
    /// 状态栏计时器 — 20pt
    static let timerInline = Font.system(size: 20, weight: .light, design: .monospaced)
}
