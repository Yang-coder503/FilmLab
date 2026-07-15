import SwiftUI

struct CanisterColors {
  let body: Color
  let accent: Color
  let cap: Color
  let rim: Color
}

let canisterThemes: [String: CanisterColors] = [
  // --- CineStill ---
  "cinestill-400d": CanisterColors(
    body: Color(red: 124/255, green: 66/255, blue: 166/255),
    accent: Color(red: 196/255, green: 118/255, blue: 69/255),
    cap: Color(red: 190/255, green: 200/255, blue: 210/255),
    rim: Color(red: 50/255, green: 50/255, blue: 50/255)
  ),
  "cinestill-50d": CanisterColors(
    body: Color(red: 35/255, green: 146/255, blue: 228/255),
    accent: Color(red: 9/255, green: 107/255, blue: 180/255),
    cap: Color(red: 190/255, green: 200/255, blue: 210/255),
    rim: Color(red: 50/255, green: 50/255, blue: 50/255)
  ),
  "cinestill-800t": CanisterColors(
    body: Color(red: 227/255, green: 1/255, blue: 47/255),
    accent: Color(red: 184/255, green: 2/255, blue: 40/255),
    cap: Color(red: 50/255, green: 30/255, blue: 20/255),
    rim: Color(red: 20/255, green: 10/255, blue: 5/255)
  ),

  // --- Fujifilm ---
  "fujifilm-acros-100": CanisterColors(
    body: Color(red: 6/255, green: 165/255, blue: 73/255),
    accent: Color(red: 10/255, green: 155/255, blue: 60/255),
    cap: Color(red: 200/255, green: 210/255, blue: 220/255),
    rim: Color(red: 40/255, green: 40/255, blue: 40/255)
  ),
  "fujifilm-c400": CanisterColors(
    body: Color(red: 21/255, green: 160/255, blue: 79/255),
    accent: Color(red: 8/255, green: 166/255, blue: 82/255),
    cap: Color(red: 200/255, green: 210/255, blue: 220/255),
    rim: Color(red: 40/255, green: 40/255, blue: 40/255)
  ),
  "fujifilm-premium-400": CanisterColors(
    body: Color(red: 153/255, green: 62/255, blue: 167/255),
    accent: Color(red: 8/255, green: 164/255, blue: 67/255),
    cap: Color(red: 200/255, green: 210/255, blue: 220/255),
    rim: Color(red: 40/255, green: 40/255, blue: 40/255)
  ),
  "fujifilm-provia-100": CanisterColors(
    body: Color(red: 20/255, green: 57/255, blue: 171/255),
    accent: Color(red: 18/255, green: 160/255, blue: 74/255),
    cap: Color(red: 200/255, green: 210/255, blue: 220/255),
    rim: Color(red: 40/255, green: 40/255, blue: 40/255)
  ),

  // --- Ilford ---
  "ilford-fp4-plus": CanisterColors(
    body: Color(red: 35/255, green: 145/255, blue: 232/255),
    accent: Color(red: 255/255, green: 255/255, blue: 50/255),
    cap: Color(red: 190/255, green: 200/255, blue: 210/255),
    rim: Color(red: 50/255, green: 50/255, blue: 50/255)
  ),
  "ilford-hp5-plus": CanisterColors(
    body: Color(red: 9/255, green: 162/255, blue: 71/255),
    accent: Color(red: 252/255, green: 255/255, blue: 53/255),
    cap: Color(red: 190/255, green: 200/255, blue: 210/255),
    rim: Color(red: 50/255, green: 50/255, blue: 50/255)
  ),

  // --- Kodak ---
  "kodak-tri-x-400": CanisterColors(
    body: Color(red: 252/255, green: 196/255, blue: 77/255),
    accent: Color(red: 243/255, green: 203/255, blue: 56/255),
    cap: Color(red: 220/255, green: 200/255, blue: 180/255),
    rim: Color(red: 100/255, green: 80/255, blue: 50/255)
  ),
  "kodak-e100": CanisterColors(
    body: Color(red: 23/255, green: 59/255, blue: 169/255),
    accent: Color(red: 40/255, green: 80/255, blue: 200/255),
    cap: Color(red: 200/255, green: 210/255, blue: 220/255),
    rim: Color(red: 40/255, green: 40/255, blue: 40/255)
  ),
  "kodak-gold-200": CanisterColors(
    body: Color(red: 254/255, green: 193/255, blue: 68/255),
    accent: Color(red: 248/255, green: 202/255, blue: 46/255),
    cap: Color(red: 220/255, green: 200/255, blue: 180/255),
    rim: Color(red: 120/255, green: 95/255, blue: 50/255)
  ),
  "kodak-portra-400": CanisterColors(
    body: Color(red: 255/255, green: 197/255, blue: 56/255),
    accent: Color(red: 235/255, green: 184/255, blue: 69/255),
    cap: Color(red: 220/255, green: 200/255, blue: 180/255),
    rim: Color(red: 120/255, green: 95/255, blue: 50/255)
  ),

  // --- Leica ---
  "leica-monopan": CanisterColors(
    body: Color(red: 39/255, green: 16/255, blue: 0/255),
    accent: Color(red: 231/255, green: 0/255, blue: 53/255),
    cap: Color(red: 80/255, green: 80/255, blue: 85/255),
    rim: Color(red: 20/255, green: 10/255, blue: 5/255)
  ),

  // --- Phoenix ---
  "phoenix-blue": CanisterColors(
    body: Color(red: 5/255, green: 58/255, blue: 124/255),
    accent: Color(red: 184/255, green: 169/255, blue: 44/255),
    cap: Color(red: 200/255, green: 210/255, blue: 220/255),
    rim: Color(red: 40/255, green: 40/255, blue: 40/255)
  ),
  "phoenix-red": CanisterColors(
    body: Color(red: 213/255, green: 0/255, blue: 30/255),
    accent: Color(red: 255/255, green: 38/255, blue: 63/255),
    cap: Color(red: 200/255, green: 210/255, blue: 220/255),
    rim: Color(red: 40/255, green: 40/255, blue: 40/255)
  ),
]

struct FilmCanisterView: View {
  let imageName: String?
  var size: CGFloat = 44

  private var colors: CanisterColors? {
    guard let name = imageName else { return nil }
    return canisterThemes[name]
  }

  var body: some View {
    if let colors = colors {
      canisterBody(colors: colors)
    } else {
      placeholderBody
    }
  }

  private func canisterBody(colors: CanisterColors) -> some View {
    let capH = size * 0.14
    let rimH = size * 0.03
    let bodyH = size - capH * 2 - rimH * 2
    let labelH = size * 0.14

    return VStack(spacing: 0) {
      capSection(height: capH, color: colors.cap, rimColor: colors.rim)
      rimLine(height: rimH, color: colors.rim)
      bodySection(height: (bodyH - labelH) / 2, color: colors.body)
      labelSection(height: labelH, color: colors.accent)
      bodySection(height: (bodyH - labelH) / 2, color: colors.body)
      rimLine(height: rimH, color: colors.rim)
      capSection(height: capH, color: colors.cap, rimColor: colors.rim)
    }
    .frame(width: size * 0.5)
    .clipShape(RoundedRectangle(cornerRadius: size * 0.08))
    .shadow(color: .black.opacity(0.2), radius: size * 0.03, x: 0, y: size * 0.02)
  }

  private var placeholderBody: some View {
    RoundedRectangle(cornerRadius: size * 0.08)
      .fill(.quaternary)
      .frame(width: size * 0.5, height: size)
      .overlay {
        Image(systemName: "film")
          .font(.caption)
          .foregroundStyle(.tertiary)
      }
  }

  // MARK: - 部件

  private func capSection(height: CGFloat, color: Color, rimColor: Color) -> some View {
    RoundedRectangle(cornerRadius: size * 0.02)
      .fill(
        LinearGradient(
          colors: [color.opacity(0.7), color, color.opacity(0.6)],
          startPoint: .leading, endPoint: .trailing
        )
      )
      .frame(height: height)
  }

  private func rimLine(height: CGFloat, color: Color) -> some View {
    color.frame(height: height)
  }

  private func bodySection(height: CGFloat, color: Color) -> some View {
    color
      .frame(height: max(height, 0))
      .overlay(
        LinearGradient(
          colors: [.white.opacity(0.08), .clear, .black.opacity(0.08)],
          startPoint: .leading, endPoint: .trailing
        )
      )
  }

  private func labelSection(height: CGFloat, color: Color) -> some View {
    color
      .frame(height: max(height, 0))
      .overlay(
        LinearGradient(
          colors: [.white.opacity(0.15), .clear, .black.opacity(0.1)],
          startPoint: .leading, endPoint: .trailing
        )
      )
  }
}
