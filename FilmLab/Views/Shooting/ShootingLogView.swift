//
//  ShootingLogView.swift
//  FilmLab
//
//  拍摄日志 — 记录每卷胶卷的曝光参数
//  当前为占位结构，后续实现完整 CRUD
//

import SwiftUI

struct ShootingLogView: View {
    let filmType: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // 占位插图
                placeholderIcon

                // 标题说明
                placeholderText

                // 预览——新建拍摄条目占位
                DarkroomCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("新建拍摄记录", systemImage: "plus.circle.fill")
                            .font(.darkroomHeadline)
                            .foregroundStyle(Color.developerBlue)

                        VStack(alignment: .leading, spacing: 8) {
                            fieldRow(icon: "camera.fill", label: "相机", placeholder: "如 Leica M6")
                            fieldRow(icon: "camera.lens", label: "镜头", placeholder: "如 Summicron 35mm f/2")
                            fieldRow(icon: "speedometer", label: "ISO", placeholder: filmType != nil ? "使用 \(filmType!) 胶卷" : "选择胶卷后自动填入")
                            fieldRow(icon: "number", label: "张数", placeholder: "36 / 24 / 12")
                        }
                    }
                }

                Spacer()
            }
            .padding()
        }
        .background(Color.darkroomWall)
        .navigationTitle("拍摄日志")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
#endif
    }

    // MARK: - 组件

    private var placeholderIcon: some View {
        ZStack {
            Circle()
                .fill(Color.developerBlue.opacity(0.08))
                .frame(width: 100, height: 100)

            Image(systemName: "camera.viewfinder")
                .font(.system(size: 44))
                .foregroundStyle(Color.developerBlue.opacity(0.5))
        }
        .padding(.top, 32)
    }

    private var placeholderText: some View {
        VStack(spacing: 6) {
            Text("即将推出")
                .font(.darkroomHeadline)
                .foregroundStyle(Color.developerBlue)

            Text("记录每卷胶卷的相机、镜头、曝光参数与拍摄笔记\n装卷向导与逐帧记录功能正在开发中")
                .font(.darkroomBody)
                .foregroundStyle(Color.textTertiary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
        }
    }

    private func fieldRow(icon: String, label: String, placeholder: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(Color.textTertiary)
                .frame(width: 20)

            Text(label)
                .font(.darkroomCaption)
                .foregroundStyle(Color.textSecondary)
                .frame(width: 40, alignment: .leading)

            Text(placeholder)
                .font(.darkroomCaption)
                .foregroundStyle(Color.textTertiary)

            Spacer()
        }
    }
}

#Preview("ShootingLogView") {
    NavigationStack {
        ShootingLogView(filmType: "黑白")
    }
    .preferredColorScheme(.dark)
}
