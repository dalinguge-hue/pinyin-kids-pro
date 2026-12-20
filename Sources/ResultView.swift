import Foundation
import SwiftUI

// MARK: - 成绩页

struct ResultView: View {
    let level: Level
    let stars: Int
    let correctCount: Int
    let total: Int
    let review: [ReviewItem]
    let onRetry: () -> Void
    let onHome: () -> Void

    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var audio: AudioEngine
    @Environment(\.horizontalSizeClass) private var hSize
    @State private var starShown = 0
    @State private var active = true

    private var isRegular: Bool { hSize == .regular }

    var body: some View {
        ZStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    badge

                    VStack(spacing: 6) {
                        Text(level.title)
                            .font(.rounded(isRegular ? 32 : 26, .heavy))
                            .foregroundColor(Theme.ink)
                        Text("第 \(level.index) 关 · 共 \(total) 道题")
                            .font(.rounded(14, .semibold))
                            .foregroundColor(Theme.inkSoft)
                    }

                    starsRow
                    scoreCard

                    if !review.isEmpty {
                        reviewSection
                    }

                    buttons
                }
                .padding(.horizontal, isRegular ? 36 : 20)
                .padding(.top, isRegular ? 40 : 28)
                .padding(.bottom, 44)
                .frame(maxWidth: 780)
                .frame(maxWidth: .infinity)
            }

            if stars >= 2 {
                ConfettiView()
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }
        }
        .onAppear {
            active = true
            starShown = 0
            runIntro()
        }
        .onDisappear {
            active = false
            audio.stopAll()
        }
    }

    // MARK: 子视图

    private var badge: some View {
        HStack(spacing: 6) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 13, weight: .bold))
            Text("闯关完成")
                .font(.rounded(14, .bold))
        }
        .foregroundColor(Theme.success)
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Capsule().fill(Theme.successSoft))
    }

    private var starsRow: some View {
        HStack(spacing: 18) {
            ForEach(0..<3, id: \.self) { index in
                Image(systemName: "star.fill")
                    .font(.system(size: CGFloat(isRegular ? 66 : 54) + CGFloat(index == 1 ? 14 : 0), weight: .bold))
                    .foregroundColor(index < starShown ? Theme.star : Theme.starOff)
                    .shadow(color: index < starShown ? Theme.star.opacity(0.35) : Color.clear,
                            radius: 12, x: 0, y: 6)
                    .scaleEffect(index < starShown ? 1.0 : 0.55)
                    .rotationEffect(.degrees(index < starShown ? 0 : -16))
                    .opacity(index < starShown ? 1.0 : 0.55)
                    .animation(.spring(response: 0.42, dampingFraction: 0.55), value: starShown)
            }
        }
        .padding(.top, 4)
        .padding(.bottom, 2)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("获得 \(stars) 颗星，共 3 颗")
    }

    private var scoreCard: some View {
        VStack(spacing: 8) {
            Text("答对 \(correctCount) / \(total) 题")
                .font(.rounded(21, .heavy))
                .foregroundColor(Theme.ink)
            Text(Self.message(stars: stars))
                .font(.rounded(15, .medium))
                .foregroundColor(Theme.inkSoft)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 18)
        .padding(.horizontal, 22)
        .frame(maxWidth: 440)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white)
                .shadow(color: Theme.shadow, radius: 14, x: 0, y: 7)
        )
    }

    private var reviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "book.fill")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(Theme.primary)
                Text("再看一眼这 \(review.count) 题")
                    .font(.rounded(18, .bold))
                    .foregroundColor(Theme.ink)
            }
            ForEach(review) { item in
                reviewRow(item)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func reviewRow(_ item: ReviewItem) -> some View {
        let title: String
        if item.displayMode == .equation {
            title = item.display.replacingOccurrences(of: "？", with: item.correctAnswer)
        } else {
            title = item.prompt
        }

        return VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.rounded(17, .bold))
                .foregroundColor(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 6) {
                Text("正确答案")
                    .font(.rounded(13, .semibold))
                    .foregroundColor(Theme.inkSoft)
                Text(item.correctAnswer)
                    .font(.rounded(16, .heavy))
                    .foregroundColor(Theme.success)
            }

            Text(item.explanation)
                .font(.rounded(14, .medium))
                .foregroundColor(Theme.inkSoft)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white)
                .shadow(color: Theme.shadow, radius: 10, x: 0, y: 5)
        )
    }

    private var buttons: some View {
        VStack(spacing: 12) {
            BigActionButton(
                title: "再练一遍",
                systemImage: "arrow.counterclockwise",
                action: {
                    Haptics.impact(.light)
                    onRetry()
                }
            )
            BigActionButton(
                title: "回到首页",
                systemImage: "house.fill",
                kind: .secondary,
                action: {
                    Haptics.impact(.light)
                    audio.stopAll()
                    onHome()
                }
            )
        }
        .frame(maxWidth: 420)
        .padding(.top, 4)
    }

    // MARK: 入场动效与声音

    private static func message(stars: Int) -> String {
        switch stars {
        case 3: return "全部正确，太棒了！"
        case 2: return "只差一点点，很厉害！"
        default: return "完成啦，多练一次会更熟练。"
        }
    }

    private func runIntro() {
        if model.soundOn {
            audio.playSFX("sfx_complete", enabled: true, volume: 0.85)
        }
        let earned = stars

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
            guard self.active else { return }
            withAnimation(.spring(response: 0.42, dampingFraction: 0.55)) {
                self.starShown = min(1, earned)
            }
            if self.model.soundOn {
                self.audio.playSFX("sfx_star", enabled: true, volume: 0.62)
            }
            Haptics.impact(.light)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
            guard self.active, earned >= 2 else { return }
            withAnimation(.spring(response: 0.42, dampingFraction: 0.55)) {
                self.starShown = 2
            }
            if self.model.soundOn {
                self.audio.playSFX("sfx_star", enabled: true, volume: 0.62)
            }
            Haptics.impact(.light)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.15) {
            guard self.active, earned >= 3 else { return }
            withAnimation(.spring(response: 0.42, dampingFraction: 0.55)) {
                self.starShown = 3
            }
            if self.model.soundOn {
                self.audio.playSFX("sfx_star", enabled: true, volume: 0.62)
            }
            Haptics.impact(.light)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.35) {
            guard self.active else { return }
            let fallback: String
            switch earned {
            case 3: fallback = "闯关成功！全部正确，三颗星，太棒啦！"
            case 2: fallback = "闯关成功！只差一道题就全对啦，真厉害！"
            default: fallback = "完成本关！多练一次，会更熟练哦。"
            }
            self.audio.speak(
                key: "result_\(earned)",
                fallback: fallback,
                enabled: self.model.narrationOn
            )
        }
    }
}
