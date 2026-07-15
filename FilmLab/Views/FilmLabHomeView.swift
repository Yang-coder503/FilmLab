//
//  FilmLabHomeView.swift
//  FilmLab
//
//  暗房导航主控台 — 选择工作模块入口
//  架构：Action Grid → 各功能模块
//

import SwiftUI
import SwiftData

// MARK: - 导航路由

enum AppRoute: Hashable {
    case shooting(type: String?)
    case develop(type: String?)
    case library(type: String?)
    case settings
}

// MARK: - 主控台

struct FilmLabHomeView: View {
    @Query(sort: \FilmStock.brand) private var films: [FilmStock]
    @State private var showSettings = false

    private var filmCount: Int { films.count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    brandHeader
                    actionGrid
                    footerInfo
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 20)
            }
            .background(Color.darkroomWall)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    NavigationLink(value: AppRoute.settings) {
                        Image(systemName: "gearshape.fill")
                            .foregroundStyle(Color.textSecondary)
                    }
                }
            }
            .navigationDestination(for: AppRoute.self) { route in
                destination(for: route)
            }
        }
    }

    // MARK: - 品牌区

    private var brandHeader: some View {
        VStack(spacing: 4) {
            HStack(spacing: 10) {
                Image(systemName: "camera.aperture")
                    .font(.title)
                    .foregroundStyle(Color.safelightRed)
                Text("FilmLab")
                    .font(.darkroomTitle)
                    .foregroundStyle(Color.textPrimary)
            }
            Text("胶片暗房工作流管理")
                .font(.darkroomCaption)
                .foregroundStyle(Color.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    // MARK: - 操作卡片网格

    private var actionGrid: some View {
        LazyVGrid(
            columns: [GridItem(.flexible()), GridItem(.flexible())],
            spacing: 14
        ) {
            ActionCard(
                icon: "camera.fill",
                iconColor: .developerBlue,
                title: "拍摄日志",
                subtitle: "记录每卷胶卷的\n曝光参数与拍摄笔记",
                route: .shooting(type: nil)
            )
            ActionCard(
                icon: "flask.fill",
                iconColor: .safelightRed,
                title: "冲洗中心",
                subtitle: "引导显影/停显/定影\n全流程计时",
                route: .develop(type: nil)
            )
            ActionCard(
                icon: "film.fill",
                iconColor: .fixerGreen,
                title: "胶卷库",
                subtitle: "浏览胶卷型号与\n显影配方数据库",
                route: .library(type: nil)
            )
            ActionCard(
                icon: "gearshape.fill",
                iconColor: .waterTempOrange,
                title: "设置",
                subtitle: "数据管理、外观\n与应用信息",
                route: .settings
            )
        }
    }

    // MARK: - 底部统计

    private var footerInfo: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(Color.safelightRed)
                .frame(width: 6, height: 6)
            Text("共收录 \(filmCount) 款胶卷")
                .font(.darkroomCaption)
                .foregroundStyle(Color.textTertiary)
        }
        .padding(.top, 8)
    }

    // MARK: - 路由跳转

    @ViewBuilder
    private func destination(for route: AppRoute) -> some View {
        switch route {
        case .shooting(let type):
            ShootingLogView(filmType: type)
        case .develop(let type):
            DevelopCenterView(filmType: type)
        case .library(let type):
            ContentView(preselectedType: type)
        case .settings:
            SettingsView()
        }
    }
}

// MARK: - 操作卡片组件

struct ActionCard: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    let route: AppRoute

    var body: some View {
        NavigationLink(value: route) {
            VStack(alignment: .leading, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(iconColor.opacity(0.12))
                        .frame(width: 44, height: 44)
                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundStyle(iconColor)
                }
                Text(title)
                    .font(.darkroomSubheadline)
                    .foregroundStyle(Color.textPrimary)
                Text(subtitle)
                    .font(.darkroomCaption)
                    .foregroundStyle(Color.textTertiary)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.regularMaterial)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(.white.opacity(0.06), lineWidth: 0.5)
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview("FilmLabHomeView") {
    FilmLabHomeView()
        .modelContainer(for: [FilmStock.self, Developer.self, DevelopmentRecipe.self], inMemory: true)
        .preferredColorScheme(.dark)
}
