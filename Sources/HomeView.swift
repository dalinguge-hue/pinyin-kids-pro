import Foundation
import SwiftUI

// MARK: - 首页

struct HomeView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var audio: AudioEngine
    @Environment(\.horizontalSizeClass) private var hSize

    let onPreview: (String) -> Void
    let onStart: (String) -> Void

    @State private var showParent = false

    private var isRegular: Bool { hSize == .regular }

    private var columns: [GridItem] {
        let count = isRegular ? 3 : 2
        return Array(repeating: GridItem(.flexible(), spacing: 16, alignment: .top), count: count)
    }

    private var progress: CGFloat {
        guard model.activeMaxStars > 0 else { return 0 }
        return CGFloat(model.activeTotalStars) / CGFloat(model.activeMaxStars)
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                header

                switcherBar

                HeroCard(
                    level: model.recommended,
                    stars: model.stars(for: model.recommended.id),
                    allMastered: model.activeAllMastered,
                    isRegular: isRegular,
                    onPreview: { onPreview(model.recommended.id) },
                    onStart: { onStart(model.recommended.id) }
                )

                sectionHeader

                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(model.activeLevels) { level in
                        Button(action: { onPreview(level.id) }) {
                            LevelCard(
                                level: level,
                                stars: model.stars(for: level.id),
                                isRecommended: level.id == model.recommended.id,
                                showsRecommended: !model.activeAllMastered
                            )
                        }
                        .buttonStyle(PressableStyle(scale: 0.975))
                    }
                }

                footer
            }
            .padding(.horizontal, isRegular ? 36 : 20)
            .padding(.top, isRegular ? 36 : 24)
            .padding(.bottom, 48)
            .frame(maxWidth: 1000, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .sheet(isPresented: $showParent) {
            ParentView()
                .environmentObject(model)
                .environmentObject(audio)
        }
    }

    // MARK: 顶部

    private var header: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 6) {
                Text("\(model.subject.title)闯关")
                    .font(.rounded(isRegular ? 40 : 34, .heavy))
                    .foregroundColor(Theme.ink)
                Text("\(model.book.title) · 每天一关，只要 5 分钟")
                    .font(.rounded(isRegular ? 16 : 14, .medium))
                    .foregroundColor(Theme.inkSoft)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }
            Spacer(minLength: 8)

            if model.streak > 0 {
                StreakPill(days: model.streak, practicedToday: model.practicedToday)
            }

            Button(action: {
                Haptics.impact(.light)
                showParent = true
            }) {
                HStack(spacing: 6) {
                    Image(systemName: "chart.bar.fill")
                        .font(.system(size: 15, weight: .bold))
                    if isRegular {
                        Text("家长看板")
                            .font(.rounded(14, .bold))
                    }
                }
                .foregroundColor(Theme.primaryDeep)
                .padding(.horizontal, isRegular ? 16 : 17)
                .frame(height: 50)
                .background(Capsule().fill(Color.white))
                .shadow(color: Theme.shadow, radius: 10, x: 0, y: 5)
            }
            .buttonStyle(PressableStyle(scale: 0.94))
            .accessibilityLabel("家长看板")
        }
    }

    // MARK: 学科 / 册次切换

    private var switcherBar: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                ForEach(Subject.allCases, id: \.self) { item in
                    let active = model.subject == item
                    Button(action: {
                        guard model.subject != item else { return }
                        Haptics.impact(.light)
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                            model.subject = item
                        }
                    }) {
                        HStack(spacing: 7) {
                            Image(systemName: item.iconName)
                                .font(.system(size: 15, weight: .bold))
                            Text(item.title)
                                .font(.rounded(isRegular ? 17 : 16, .bold))
                        }
                        .foregroundColor(active ? .white : Theme.inkSoft)
                        .frame(maxWidth: .infinity)
                        .frame(height: isRegular ? 50 : 46)
                        .background(
                            ZStack {
                                if active {
                                    Capsule().fill(
                                        LinearGradient(
                                            colors: [Color(hex: 0xFFB23F), Theme.primary],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                } else {
                                    Capsule().fill(Color.white.opacity(0.72))
                                }
                            }
                        )
                        .shadow(color: active ? Theme.primary.opacity(0.28) : Color.clear, radius: 10, x: 0, y: 5)
                    }
                    .buttonStyle(PressableStyle(scale: 0.97))
                }
            }

            HStack(spacing: 8) {
                ForEach(GradeBook.allCases, id: \.self) { item in
                    let active = model.book == item
                    Button(action: {
                        guard model.book != item else { return }
                        Haptics.impact(.light)
                        withAnimation(.easeInOut(duration: 0.2)) {
                            model.book = item
                        }
                    }) {
                        Text(item.shortTitle)
                            .font(.rounded(13.5, .bold))
                            .foregroundColor(active ? Theme.primaryDeep : Theme.inkSoft)
                            .padding(.horizontal, 16)
                            .frame(height: 36)
                            .background(
                                Capsule()
                                    .fill(active ? Color.white : Color.white.opacity(0.5))
                            )
                            .overlay(
                                Capsule().stroke(active ? Theme.primary.opacity(0.55) : Color.clear, lineWidth: 1.5)
                            )
                    }
                    .buttonStyle(PressableStyle(scale: 0.95))
                }

                Spacer(minLength: 6)

                Text("共 \(model.activeLevels.count) 关 · \(model.activeLevels.reduce(0) { $0 + $1.questions.count }) 题")
                    .font(.rounded(13, .semibold))
                    .foregroundColor(Theme.inkSoft)
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Color.white.opacity(0.55)))
    }

    // MARK: 全部关卡标题

    private var sectionHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("全部关卡")
                    .font(.rounded(23, .bold))
                    .foregroundColor(Theme.ink)
                Spacer()
                Text("已得 \(model.activeTotalStars) / \(model.activeMaxStars) 颗星")
                    .font(.rounded(14, .semibold))
                    .foregroundColor(Theme.inkSoft)
            }

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.9))
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0xFFB23F), Theme.primary],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .scaleEffect(x: max(0.02, min(1.0, progress)), y: 1, anchor: .leading)
            }
            .frame(height: 8)
            .animation(.easeInOut(duration: 0.35), value: progress)
        }
    }

    // MARK: 底部提示

    private var footer: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "lightbulb.fill")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Theme.accent)
                .padding(.top, 2)
            Text("每天一关就够了。做错的题，答对一次就会从错题本里消失，不用一次做很多。")
                .font(.rounded(13, .medium))
                .foregroundColor(Theme.inkSoft)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.white.opacity(0.65)))
    }
}

// MARK: - 今日推荐卡片

struct HeroCard: View {
    let level: Level
    let stars: Int
    let allMastered: Bool
    let isRegular: Bool
    let onPreview: () -> Void
    let onStart: () -> Void

    private var palette: LevelPalette { LevelPalette.named(level.palette) }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 32, style: .continuous)
        HStack(spacing: isRegular ? 28 : 12) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Text(allMastered ? "全部三颗星 · 自由练习" : "今日推荐")
                        .font(.rounded(13, .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color.white.opacity(0.22)))
                    if stars > 0 {
                        StarsRow(count: stars, size: 13)
                    }
                }

                VStack(alignment: .leading, spacing: 5) {
                    Text("第 \(level.index) 关 · \(level.title)")
                        .font(.rounded(isRegular ? 31 : 23, .heavy))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.62)
                    Text(level.subtitle)
                        .font(.rounded(isRegular ? 17 : 14, .semibold))
                        .foregroundColor(.white.opacity(0.9))
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                }

                HStack(spacing: 10) {
                    Button(action: {
                        Haptics.impact(.light)
                        onPreview()
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "eye.fill")
                                .font(.system(size: 13, weight: .bold))
                            Text("先看看")
                                .font(.rounded(isRegular ? 15 : 14, .bold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, isRegular ? 18 : 12)
                        .frame(height: isRegular ? 48 : 44)
                        .background(Capsule().fill(Color.white.opacity(0.20)))
                        .overlay(Capsule().stroke(Color.white.opacity(0.35), lineWidth: 1))
                    }
                    .buttonStyle(PressableStyle(scale: 0.95))

                    Button(action: {
                        Haptics.impact(.light)
                        onStart()
                    }) {
                        HStack(spacing: 7) {
                            Image(systemName: "play.fill")
                                .font(.system(size: 13, weight: .bold))
                            Text("开始闯关")
                                .font(.rounded(isRegular ? 16 : 15, .bold))
                        }
                        .foregroundColor(palette.deep)
                        .padding(.horizontal, isRegular ? 20 : 14)
                        .frame(height: isRegular ? 48 : 44)
                        .background(Capsule().fill(Color.white))
                        .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 4)
                    }
                    .buttonStyle(PressableStyle(scale: 0.95))
                }
                .padding(.top, 2)
            }

            Spacer(minLength: 0)

            if isRegular {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.16))
                        .overlay(Circle().stroke(Color.white.opacity(0.30), lineWidth: 1.5))
                    Text(level.symbol)
                        .font(.rounded(64, .heavy))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.4)
                        .padding(10)
                }
                .frame(width: 146, height: 146)
                .overlay(alignment: .topTrailing) {
                    if stars > 0 {
                        StarsRow(count: stars, size: 11, spacing: 1)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(Color.white.opacity(0.92)))
                            .offset(x: 4, y: -6)
                    }
                }
            }
        }
        .padding(isRegular ? 30 : 22)
        .background(
            ZStack {
                shape.fill(
                    LinearGradient(
                        colors: [palette.start, palette.end],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                Circle()
                    .fill(Color.white.opacity(0.10))
                    .frame(width: 280, height: 280)
                    .offset(x: isRegular ? 320 : 170, y: -130)
                Circle()
                    .fill(Color.white.opacity(0.08))
                    .frame(width: 190, height: 190)
                    .offset(x: isRegular ? -340 : -190, y: 140)
            }
        )
        .clipShape(shape)
        .shadow(color: palette.shadow, radius: 22, x: 0, y: 12)
    }
}

// MARK: - 关卡卡片

struct LevelCard: View {
    let level: Level
    let stars: Int
    let isRecommended: Bool
    let showsRecommended: Bool

    private var palette: LevelPalette { LevelPalette.named(level.palette) }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 26, style: .continuous)
        ZStack(alignment: .bottomTrailing) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center, spacing: 6) {
                    Text(String(format: "%02d", level.index))
                        .font(.rounded(15, .heavy))
                        .foregroundColor(.white)
                        .frame(width: 40, height: 40)
                        .background(
                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [palette.start, palette.end],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        )
                    if showsRecommended && isRecommended {
                        Text("推荐")
                            .font(.rounded(11, .bold))
                            .foregroundColor(palette.deep)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(palette.soft))
                    }
                    Spacer(minLength: 4)
                    StarsRow(count: stars, size: 15)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(level.unit)
                        .font(.rounded(11.5, .bold))
                        .foregroundColor(palette.deep.opacity(0.85))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Text(level.title)
                        .font(.rounded(19, .bold))
                        .foregroundColor(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.66)
                    Text(level.subtitle)
                        .font(.rounded(12.5, .semibold))
                        .foregroundColor(Theme.inkSoft)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .multilineTextAlignment(.leading)
                }

                HStack(spacing: 6) {
                    Image(systemName: stars >= 3 ? "checkmark.seal.fill" : "play.circle.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(stars >= 3 ? Theme.success : palette.deep)
                    Text(stars >= 3 ? "已掌握" : (stars > 0 ? "再练一练" : "开始闯关"))
                        .font(.rounded(13, .bold))
                        .foregroundColor(stars >= 3 ? Theme.success : palette.deep)
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)

            Text(level.symbol)
                .font(.rounded(72, .heavy))
                .foregroundColor(palette.end.opacity(0.09))
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .frame(maxWidth: 120)
                .offset(x: 14, y: 18)
                .allowsHitTesting(false)
        }
        .frame(minHeight: 172, alignment: .topLeading)
        .background(
            ZStack {
                shape.fill(Theme.card)
                shape.fill(
                    LinearGradient(
                        colors: [palette.soft.opacity(0.95), Color.white.opacity(0.0)],
                        startPoint: .topTrailing,
                        endPoint: .bottomLeading
                    )
                )
            }
        )
        .overlay(
            shape.stroke(
                (isRecommended && showsRecommended) ? palette.end.opacity(0.55) : Color.clear,
                lineWidth: 2
            )
        )
        .clipShape(shape)
        .shadow(color: Theme.shadow, radius: 14, x: 0, y: 7)
    }
}
