import Foundation
import SwiftUI

// MARK: - 先看看（预习）

struct PreviewView: View {
    let levelID: String
    let onBack: () -> Void
    let onStart: () -> Void

    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var audio: AudioEngine
    @Environment(\.horizontalSizeClass) private var hSize
    @State private var activeAudio: String?

    private var isRegular: Bool { hSize == .regular }

    private var itemColumns: [GridItem] {
        let count = isRegular ? 4 : 3
        return Array(repeating: GridItem(.flexible(), spacing: 12, alignment: .top), count: count)
    }

    /// 数学知识卡文字较长，每行少放一列
    private func itemGrid(level: Level) -> [GridItem] {
        if level.subject == .math {
            let count = isRegular ? 3 : 2
            return Array(repeating: GridItem(.flexible(), spacing: 12, alignment: .top), count: count)
        }
        return itemColumns
    }

    var body: some View {
        Group {
            if let level = model.levels.first(where: { $0.id == levelID }) {
                content(level)
            } else {
                VStack(spacing: 16) {
                    Text("没有找到这一关")
                        .font(.rounded(20, .bold))
                        .foregroundColor(Theme.ink)
                    BigActionButton(title: "返回首页", kind: .secondary, action: onBack)
                        .frame(maxWidth: 280)
                }
            }
        }
    }

    private func content(_ level: Level) -> some View {
        let palette = LevelPalette.named(level.palette)
        return VStack(spacing: 0) {
            topBar(level: level)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {
                    header(level: level, palette: palette)

                    if !level.items.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(level.subject == .chinese ? "点一点，听发音" : "点一点，听讲解")
                                .font(.rounded(17, .bold))
                                .foregroundColor(Theme.ink)
                            LazyVGrid(columns: itemGrid(level: level), spacing: 12) {
                                ForEach(level.items) { item in
                                    SyllableTile(
                                        item: item,
                                        palette: palette,
                                        isActive: activeAudio == item.audio,
                                        action: { playItem(level: level, item: item) }
                                    )
                                }
                            }
                        }
                        replayButton(title: level.subject == .chinese ? "从头跟读一遍" : "从头听一遍", palette: palette) {
                            playIntro(level: level)
                        }
                    } else {
                        equationDemo(palette: palette)
                        replayButton(title: "听拼读口诀", palette: palette) {
                            playIntro(level: level)
                        }
                    }

                    tipCard(level: level, palette: palette)
                }
                .padding(.horizontal, isRegular ? 36 : 20)
                .padding(.top, 8)
                .padding(.bottom, 24)
                .frame(maxWidth: 900, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            bottomBar(level: level)
        }
        .onDisappear {
            audio.stopAll()
        }
    }

    // MARK: 顶部栏

    private func topBar(level: Level) -> some View {
        HStack(spacing: 12) {
            CircleIconButton(systemName: "chevron.left", action: {
                Haptics.impact(.light)
                audio.stopAll()
                onBack()
            })
            .accessibilityLabel("返回")

            VStack(alignment: .leading, spacing: 2) {
                Text("先看看")
                    .font(.rounded(20, .heavy))
                    .foregroundColor(Theme.ink)
                Text("第 \(level.index) 关 · \(level.title)")
                    .font(.rounded(13, .medium))
                    .foregroundColor(Theme.inkSoft)
            }
            Spacer()
        }
        .padding(.horizontal, isRegular ? 36 : 20)
        .padding(.top, isRegular ? 26 : 16)
        .padding(.bottom, 10)
        .frame(maxWidth: 900, alignment: .leading)
        .frame(maxWidth: .infinity)
    }

    // MARK: 关卡介绍

    private func header(level: Level, palette: LevelPalette) -> some View {
        HStack(alignment: .center, spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [palette.start, palette.end],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Text(level.symbol)
                    .font(.rounded(32, .heavy))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .padding(8)
            }
            .frame(width: 76, height: 76)
            .shadow(color: palette.shadow, radius: 12, x: 0, y: 6)

            VStack(alignment: .leading, spacing: 5) {
                Text("第 \(level.index) 关 · \(level.title)")
                    .font(.rounded(isRegular ? 28 : 22, .heavy))
                    .foregroundColor(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                Text(level.subtitle)
                    .font(.rounded(14, .semibold))
                    .foregroundColor(palette.deep)
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
        }
    }

    // MARK: 拼一拼示例

    private func equationDemo(palette: LevelPalette) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("拼一拼的样子")
                .font(.rounded(17, .bold))
                .foregroundColor(Theme.ink)
            HStack(spacing: 8) {
                demoToken("b", fill: nil, palette: palette)
                demoToken("ā", fill: nil, palette: palette)
                Text("→")
                    .font(.rounded(24, .bold))
                    .foregroundColor(Theme.inkFaint)
                Text("bā")
                    .font(.rounded(isRegular ? 34 : 28, .heavy))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .padding(.horizontal, 14)
                    .frame(minWidth: 72, minHeight: isRegular ? 68 : 60)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [palette.start, palette.end],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
                    .shadow(color: palette.shadow, radius: 10, x: 0, y: 5)
            }
            Text("前音轻短后音重，两音相连猛一碰。")
                .font(.rounded(14, .medium))
                .foregroundColor(Theme.inkSoft)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Color.white.opacity(0.75)))
    }

    private func demoToken(_ text: String, fill: Color?, palette: LevelPalette) -> some View {
        Text(text)
            .font(.rounded(isRegular ? 34 : 28, .heavy))
            .foregroundColor(palette.deep)
            .frame(minWidth: 58, minHeight: isRegular ? 68 : 60)
            .padding(.horizontal, 6)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(fill ?? Color.white)
                    .shadow(color: Theme.shadow, radius: 8, x: 0, y: 4)
            )
    }

    // MARK: 从头跟读按钮

    private func replayButton(title: String, palette: LevelPalette, action: @escaping () -> Void) -> some View {
        Button(action: {
            Haptics.impact(.light)
            action()
        }) {
            HStack(spacing: 8) {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.system(size: 14, weight: .bold))
                Text(title)
                    .font(.rounded(15, .bold))
            }
            .foregroundColor(palette.deep)
            .padding(.horizontal, 18)
            .frame(height: 46)
            .background(Capsule().fill(palette.soft))
        }
        .buttonStyle(PressableStyle(scale: 0.95))
    }

    // MARK: 小提示

    private func tipCard(level: Level, palette: LevelPalette) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "lightbulb.fill")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(palette.deep)
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: 4) {
                Text("小提示")
                    .font(.rounded(14, .bold))
                    .foregroundColor(palette.deep)
                Text(level.tip)
                    .font(.rounded(14, .medium))
                    .foregroundColor(Theme.inkSoft)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(palette.soft.opacity(0.85)))
    }

    // MARK: 底部开始按钮

    private func bottomBar(level: Level) -> some View {
        VStack(spacing: 0) {
            BigActionButton(
                title: "开始闯关 · 共 \(level.questions.count) 道题",
                systemImage: "play.fill",
                action: {
                    Haptics.impact(.light)
                    audio.stopAll()
                    onStart()
                }
            )
            .frame(maxWidth: 420)
            .padding(.top, 10)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, isRegular ? 24 : 12)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                colors: [Theme.bgBottom.opacity(0.0), Theme.bgBottom.opacity(0.96)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea(edges: .bottom)
        )
    }

    // MARK: 播放

    private func playItem(level: Level, item: SyllableItem) {
        Haptics.impact(.light)
        audio.playSFX("sfx_tap", enabled: model.soundOn, volume: 0.45)
        audio.speak(key: item.audio, fallback: item.word, enabled: model.narrationOn)
        let token = item.audio
        withAnimation(.spring(response: 0.26, dampingFraction: 0.7)) {
            activeAudio = token
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
            guard self.activeAudio == token else { return }
            withAnimation(.easeOut(duration: 0.2)) {
                self.activeAudio = nil
            }
        }
    }

    private func playIntro(level: Level) {
        Haptics.impact(.light)
        audio.speak(key: level.introAudio, fallback: level.title, enabled: model.narrationOn)
        let token = level.introAudio
        withAnimation(.easeInOut(duration: 0.2)) {
            activeAudio = token
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            guard self.activeAudio == token else { return }
            withAnimation(.easeOut(duration: 0.2)) {
                self.activeAudio = nil
            }
        }
    }
}

// MARK: - 跟读卡片

struct SyllableTile: View {
    let item: SyllableItem
    let palette: LevelPalette
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(item.text)
                    .font(.rounded(32, .heavy))
                    .foregroundColor(palette.deep)
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
                Text(item.word)
                    .font(.rounded(14, .semibold))
                    .foregroundColor(Theme.inkSoft)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .padding(.horizontal, 6)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(isActive ? palette.soft : Color.white)
                    .shadow(color: Theme.shadow, radius: 10, x: 0, y: 5)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(isActive ? palette.end.opacity(0.75) : Color.clear, lineWidth: 2.5)
            )
            .scaleEffect(isActive ? 0.96 : 1.0)
            .animation(.spring(response: 0.28, dampingFraction: 0.7), value: isActive)
        }
        .buttonStyle(PressableStyle(scale: 0.96))
        .accessibilityLabel("\(item.text)，\(item.word)")
    }
}
