import Foundation
import SwiftUI

// MARK: - 背景

struct AppBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Theme.bgTop, Theme.bgBottom],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(Color(hex: 0xFFD9A8).opacity(0.55))
                .frame(width: 440, height: 440)
                .blur(radius: 95)
                .offset(x: 190, y: -330)
            Circle()
                .fill(Color(hex: 0xFFC2A0).opacity(0.40))
                .frame(width: 480, height: 480)
                .blur(radius: 110)
                .offset(x: -230, y: 390)
        }
        .ignoresSafeArea()
    }
}

// MARK: - 按钮按压效果

struct PressableStyle: ButtonStyle {
    var scale: CGFloat = 0.97

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1.0)
            .opacity(configuration.isPressed ? 0.94 : 1.0)
            .animation(.easeOut(duration: 0.13), value: configuration.isPressed)
    }
}

// MARK: - 答错抖动

struct ShakeEffect: GeometryEffect {
    var amount: CGFloat = 7
    var shakesPerUnit: CGFloat = 2.0
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        let translation = amount * sin(animatableData * .pi * shakesPerUnit)
        return ProjectionTransform(CGAffineTransform(translationX: translation, y: 0))
    }
}

// MARK: - 星星

struct StarsRow: View {
    let count: Int
    var size: CGFloat = 16
    var spacing: CGFloat = 3

    var body: some View {
        HStack(spacing: spacing) {
            ForEach(0..<3, id: \.self) { index in
                Image(systemName: "star.fill")
                    .font(.system(size: size, weight: .bold))
                    .foregroundColor(index < count ? Theme.star : Theme.starOff)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(count) 颗星，共 3 颗")
    }
}

// MARK: - 朗读按钮

struct SpeakerButton: View {
    var size: CGFloat = 48
    var tint: Color = Theme.primaryDeep
    var background: Color = Color(hex: 0xFFF0E2)
    var label: String = "再读一遍"
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "speaker.wave.2.fill")
                .font(.system(size: size * 0.40, weight: .bold))
                .foregroundColor(tint)
                .frame(width: size, height: size)
                .background(Circle().fill(background))
        }
        .buttonStyle(PressableStyle(scale: 0.92))
        .accessibilityLabel(label)
    }
}

// MARK: - 圆形图标按钮

struct CircleIconButton: View {
    let systemName: String
    var size: CGFloat = 48
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: size * 0.36, weight: .bold))
                .foregroundColor(Theme.ink)
                .frame(width: size, height: size)
                .background(Circle().fill(Color.white))
                .shadow(color: Theme.shadow, radius: 10, x: 0, y: 5)
        }
        .buttonStyle(PressableStyle(scale: 0.92))
    }
}

// MARK: - 大按钮

struct BigActionButton: View {
    enum Kind {
        case primary
        case secondary
    }

    let title: String
    var systemImage: String? = nil
    var kind: Kind = .primary
    var height: CGFloat = 60
    var fontSize: CGFloat = 19
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                if let icon = systemImage {
                    Image(systemName: icon)
                        .font(.system(size: fontSize - 1, weight: .bold))
                }
                Text(title)
                    .font(.rounded(fontSize, .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundColor(foreground)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(backgroundView)
            .shadow(color: shadowColor, radius: 12, x: 0, y: 7)
        }
        .buttonStyle(PressableStyle(scale: 0.975))
    }

    private var foreground: Color {
        switch kind {
        case .primary: return .white
        case .secondary: return Theme.ink
        }
    }

    @ViewBuilder
    private var backgroundView: some View {
        switch kind {
        case .primary:
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0xFF9A52), Theme.primary],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        case .secondary:
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(Theme.divider, lineWidth: 1.5)
                )
        }
    }

    private var shadowColor: Color {
        switch kind {
        case .primary: return Theme.primary.opacity(0.30)
        case .secondary: return Theme.shadow
        }
    }
}

// MARK: - 连续天数

struct StreakPill: View {
    let days: Int
    let practicedToday: Bool

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "flame.fill")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(Color(hex: 0xFF8A3D))
            Text(caption)
                .font(.rounded(13, .bold))
                .foregroundColor(Color(hex: 0xC2541A))
                .lineLimit(1)
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 9)
        .background(Capsule().fill(Color(hex: 0xFFF0E2)))
    }

    private var caption: String {
        practicedToday ? "连续 \(days) 天" : "已连续 \(days) 天"
    }
}
