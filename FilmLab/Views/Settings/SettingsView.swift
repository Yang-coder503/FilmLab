//
//  SettingsView.swift
//  FilmLab
//
//  设置 — 数据管理、外观与应用信息
//  当前为基础结构，后续扩展数据导出/备份功能
//

import SwiftUI

struct SettingsView: View {
    var body: some View {
        List {
            // 数据管理
            Section {
                SettingsRow(
                    icon: "arrow.triangle.2.circlepath.doc",
                    iconColor: .developerBlue,
                    title: "数据管理",
                    subtitle: "导入 / 导出 / 备份"
                )
                SettingsRow(
                    icon: "icloud",
                    iconColor: .developerBlue,
                    title: "iCloud 同步",
                    subtitle: "跨设备同步数据"
                )
            } header: {
                Label("数据", systemImage: "cylinder.split.1x2")
            }

            // 外观
            Section {
                SettingsRow(
                    icon: "paintpalette.fill",
                    iconColor: .fixerGreen,
                    title: "外观",
                    subtitle: "暗房极简主义 · 深色模式"
                )
                SettingsRow(
                    icon: "textformat",
                    iconColor: .fixerGreen,
                    title: "字体",
                    subtitle: "SF Pro / SF Mono"
                )
            } header: {
                Label("外观", systemImage: "paintbrush.fill")
            }

            // 关于
            Section {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.safelightRed.opacity(0.12))
                            .frame(width: 36, height: 36)
                        Image(systemName: "camera.aperture")
                            .foregroundStyle(Color.safelightRed)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text("FilmLab")
                            .font(.darkroomBody)
                            .foregroundStyle(Color.textPrimary)
                        Text("v0.2 · 暗房工作流管理")
                            .font(.darkroomCaption)
                            .foregroundStyle(Color.textTertiary)
                    }
                }
            } header: {
                Label("关于", systemImage: "info.circle.fill")
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.darkroomWall)
        .navigationTitle("设置")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
#endif
    }
}

// MARK: - 设置行组件

struct SettingsRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(iconColor.opacity(0.12))
                    .frame(width: 32, height: 32)
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundStyle(iconColor)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.darkroomBody)
                    .foregroundStyle(Color.textPrimary)
                Text(subtitle)
                    .font(.darkroomCaption)
                    .foregroundStyle(Color.textTertiary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(Color.textTertiary)
        }
        .padding(.vertical, 4)
    }
}

#Preview("SettingsView") {
    NavigationStack {
        SettingsView()
    }
    .preferredColorScheme(.dark)
}
