//
//  Color+Theme.swift
//  FilmLab
//
//  暗房极简主义 — 色彩体系
//  主背景 #1A1A1C → 模拟暗房墙壁
//  安全灯红 #CC2A2A → 全局强调色
//

import SwiftUI

extension Color {

    // MARK: - 背景层级

    /// 主背景 — 暗房墙壁般的深灰黑
    static let darkroomWall = Color(hex: "1A1A1C")
    /// 次级卡片表面
    static let darkroomCard = Color(hex: "242426")
    /// Sheet 背景（比卡片略亮）
    static let darkroomSheet = Color(hex: "2C2C2E")

    // MARK: - 功能色

    /// 安全灯红 — 计时器 / 警告 / 删除 / 全局强调色
    static let safelightRed = Color(hex: "CC2A2A")
    /// 定影绿 — 定影步骤标识
    static let fixerGreen = Color(hex: "2E8B57")
    /// 显影蓝 — 显影步骤标识
    static let developerBlue = Color(hex: "3B82F6")
    /// 水温橙 — 温度相关元素
    static let waterTempOrange = Color(hex: "F59E0B")

    // MARK: - 文本层级

    /// 高对比度但不刺眼
    static let textPrimary = Color(hex: "E5E5E7")
    /// 次级文本
    static let textSecondary = Color(hex: "98989E")
    /// 最低优先级文本
    static let textTertiary = Color(hex: "6C6C70")
}

// MARK: - Hex 初始化器

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
