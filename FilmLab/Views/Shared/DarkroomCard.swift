//
//  DarkroomCard.swift
//  FilmLab
//
//  毛玻璃卡片组件 — 暗房极简主义的基础容器
//  模拟暗房放大机下的柔焦感
//

import SwiftUI

/// 暗房毛玻璃卡片 — 统一整个 App 的卡片风格
struct DarkroomCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding()
            .background {
                RoundedRectangle(cornerRadius: 12)
                    .fill(.regularMaterial)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(.white.opacity(0.08), lineWidth: 0.5)
            }
    }
}

/// 暗房输入区卡片 — 带标签的毛玻璃输入区域
struct DarkroomInputGroup<Content: View>: View {
    let title: String
    let icon: String?
    let content: Content

    init(title: String, icon: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.caption)
                        .foregroundStyle(Color.textSecondary)
                }
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.textSecondary)
            }

            content
        }
        .padding()
        .background {
            RoundedRectangle(cornerRadius: 12)
                .fill(.regularMaterial)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(.white.opacity(0.08), lineWidth: 0.5)
        }
    }
}

/// 暗房筛选芯片 — 胶囊形按钮
struct DarkroomChip: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(isSelected ? Color.safelightRed : Color.darkroomCard)
                .foregroundStyle(isSelected ? .white : Color.textPrimary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

#Preview("DarkroomCard") {
    DarkroomCard {
        Text("Ilford HP5 Plus\nISO 400 · 135 黑白")
    }
    .padding()
    .background(Color.darkroomWall)
    .preferredColorScheme(.dark)
}
