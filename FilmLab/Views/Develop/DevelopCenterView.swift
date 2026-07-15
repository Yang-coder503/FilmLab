//
//  DevelopCenterView.swift
//  FilmLab
//
//  冲洗中心 — 选择配方 → 启动暗房计时引导
//

import SwiftUI
import SwiftData

struct DevelopCenterView: View {
    let filmType: String?

    @Query(sort: \Developer.name) private var developers: [Developer]
    @Query(sort: \DevelopmentRecipe.iso) private var allRecipes: [DevelopmentRecipe]

    @State private var selectedRecipe: DevelopmentRecipe?
    @State private var showSession = false
    @State private var sessionTimer: DevelopmentTimer?
    @State private var sessionFilmName = ""

    /// 第一步过滤：匹配显影配方
    private var availableRecipes: [DevelopmentRecipe] {
        guard let type = filmType else { return allRecipes }
        return allRecipes.filter { recipe in
            recipe.film?.type == type || type.isEmpty
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // 标题区
                headerSection

                if availableRecipes.isEmpty {
                    emptyState
                } else {
                    // 配方列表
                    VStack(alignment: .leading, spacing: 10) {
                        Label("可用配方 (\(availableRecipes.count))", systemImage: "list.clipboard")
                            .font(.darkroomCaption)
                            .foregroundStyle(Color.textSecondary)
                            .padding(.horizontal, 4)

                        ForEach(availableRecipes) { recipe in
                            recipeCard(recipe)
                        }
                    }

                    // 标准流程参考
                    processFlowGuide
                }

                Spacer(minLength: 40)
            }
            .padding()
        }
        .background(Color.darkroomWall)
        .navigationTitle("冲洗中心")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .sheet(isPresented: $showSession) {
            if let timer = sessionTimer {
                SessionGuideView(timer: timer, filmName: sessionFilmName)
                    .preferredColorScheme(.dark)
                    .interactiveDismissDisabled()
            }
        }
    }

    // MARK: - 头部

    private var headerSection: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(Color.developerBlue.opacity(0.08))
                    .frame(width: 72, height: 72)
                Image(systemName: "flask.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(Color.developerBlue.opacity(0.6))
            }

            Text("选择配方开始冲洗")
                .font(.darkroomHeadline)
                .foregroundStyle(Color.textPrimary)

            if let type = filmType {
                Text("当前筛选: \(type) 胶卷")
                    .font(.darkroomCaption)
                    .foregroundStyle(Color.textTertiary)
            }
        }
        .padding(.top, 8)
    }

    // MARK: - 空状态

    private var emptyState: some View {
        VStack(spacing: 16) {
            ContentUnavailableView(
                "暂无可用配方",
                systemImage: "tray",
                description: Text("导入胶卷数据后，配方将自动加载")
            )

            // 即使没有配方也显示流程参考
            processFlowGuide
        }
    }

    // MARK: - 配方卡片

    private func recipeCard(_ recipe: DevelopmentRecipe) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // 标题行
            HStack {
                Image(systemName: "gearshape.2")
                    .foregroundStyle(Color.developerBlue)

                Text(recipe.developer?.name ?? "显影液")
                    .font(.darkroomBody.weight(.semibold))
                    .foregroundStyle(Color.textPrimary)

                Text(recipe.dilution)
                    .font(.darkroomCaption)
                    .foregroundStyle(Color.textSecondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.textTertiary.opacity(0.15))
                    .cornerRadius(4)

                Spacer()

                if recipe.isPushPull {
                    Text(recipe.isoDisplay)
                        .font(.darkroomCaption)
                        .foregroundStyle(Color.waterTempOrange)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.waterTempOrange.opacity(0.12))
                        .cornerRadius(4)
                }
            }

            // 参数行
            HStack(spacing: 16) {
                paramBadge(icon: "clock", text: recipe.timeDisplay, color: .developerBlue)
                if let stop = recipe.stopBathSeconds {
                    paramBadge(icon: "stop.fill", text: "停显 \(stop / 60)'", color: .safelightRed)
                }
                if let fix = recipe.fixerSeconds {
                    paramBadge(icon: "square.on.square", text: "定影 \(fix / 60)'", color: .fixerGreen)
                }
                paramBadge(icon: "thermometer", text: "\(Int(recipe.temperatureCelsius))°C", color: .waterTempOrange)
            }

            // 来源
            if let source = recipe.source {
                Text(source)
                    .font(.caption2)
                    .foregroundStyle(Color.textTertiary)
            }

            // 开始按钮
            Button {
                startSession(with: recipe)
            } label: {
                Label("开始冲洗", systemImage: "play.fill")
                    .font(.darkroomBody.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Capsule().fill(Color.developerBlue))
            }
            .buttonStyle(.plain)
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 14).fill(.regularMaterial))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(.white.opacity(0.06), lineWidth: 0.5)
        )
    }

    private func paramBadge(icon: String, text: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundStyle(color)
            Text(text)
                .font(.darkroomCaption)
                .foregroundStyle(Color.textSecondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.08))
        .cornerRadius(6)
    }

    // MARK: - 标准流程参考

    private var processFlowGuide: some View {
        DarkroomCard {
            VStack(alignment: .leading, spacing: 12) {
                Label("标准冲洗流程", systemImage: "list.number")
                    .font(.darkroomHeadline)
                    .foregroundStyle(Color.safelightRed)

                stepFlowRow(icon: "drop.fill",        label: "预湿",  detail: "1-2 min",    color: .textSecondary)
                stepFlowRow(icon: "flask.fill",        label: "显影",  detail: "显影液决定", color: .developerBlue)
                stepFlowRow(icon: "stop.fill",         label: "停显",  detail: "30-60 s",    color: .safelightRed)
                stepFlowRow(icon: "square.on.square",  label: "定影",  detail: "3-5 min",    color: .fixerGreen)
                stepFlowRow(icon: "shower.fill",       label: "水洗",  detail: "5-10 min",   color: .cyan)
                stepFlowRow(icon: "fanblades.fill",    label: "干燥",  detail: "30 min+",    color: .waterTempOrange)
            }
        }
    }

    private func stepFlowRow(icon: String, label: String, detail: String, color: Color) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(color)
                .frame(width: 20)

            Text(label)
                .font(.darkroomBody)
                .foregroundStyle(Color.textPrimary)

            Spacer()

            Text(detail)
                .font(.darkroomCaption)
                .foregroundStyle(Color.textTertiary)

            Capsule()
                .fill(color.opacity(0.2))
                .frame(width: 6, height: 6)
        }
    }

    // MARK: - 启动计时会话

    private func startSession(with recipe: DevelopmentRecipe) {
        let timer = DevelopmentTimer(recipe: recipe)
        sessionTimer = timer
        sessionFilmName = recipe.film?.displayName ?? ""
        showSession = true
    }
}

#Preview("DevelopCenterView") {
    NavigationStack {
        DevelopCenterView(filmType: "黑白")
    }
    .modelContainer(for: [Developer.self, FilmStock.self, DevelopmentRecipe.self], inMemory: true)
    .preferredColorScheme(.dark)
}
