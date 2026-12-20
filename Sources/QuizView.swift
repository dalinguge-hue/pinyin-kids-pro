import Foundation
import SwiftUI

// MARK: - 闯关页

struct QuizView: View {
    let levelID: String
    let onExit: () -> Void

    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var audio: AudioEngine
    @Environment(\.horizontalSizeClass) private var hSize
    @StateObject private var controller = QuizController()
    @State private var showExitAlert = false

    private var isRegular: Bool { hSize == .regular }

    var body: some View {
        ZStack {
            if let level = model.levels.first(where: { $0.id == levelID }) {
                if controller.finished {
                    ResultView(
                        level: level,
                        stars: controller.stars,
                        correctCount: controller.correctCount,
                        total: controller.totalCount,
                        review: controller.review,
                        onRetry: { controller.retry() },
                        onHome: { onExit() }
                    )
                    .id("result-\(controller.round)")
                    .transition(.opacity.combined(with: .scale(scale: 0.97)))
                } else if let session = controller.session {
                    quizContent(level: level, session: session)
                        .transition(.opacity)
                }
            } else {
                VStack(spacing: 16) {
                    Text("没有找到这一关")
                        .font(.rounded(20, .bold))
                        .foregroundColor(Theme.ink)
                    BigActionButton(title: "返回首页", kind: .secondary, action: onExit)
                        .frame(maxWidth: 260)
                }
            }
        }
        .onAppear {
            if let level = model.levels.first(where: { $0.id == levelID }) {
                controller.configure(level: level, model: model, audio: audio)
            }
        }
        .onDisappear {
            controller.stop()
        }
        .alert("退出本关？", isPresented: $showExitAlert) {
            Button("继续闯关", role: .cancel) { }
            Button("退出", role: .destructive) {
                audio.stopAll()
                onExit()
            }
        } message: {
            Text("这关还没做完，退出后需要重新开始。")
        }
    }

    // MARK: - 闯关主体

    private func quizContent(level: Level, session: QuizSession) -> some View {
        let palette = LevelPalette.named(level.palette)
        let answered = session.selected != nil
        return VStack(spacing: 0) {
            topBar(level: level, session: session)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    if let item = session.current {
                        questionCard(item: item, palette: palette)
                        optionsGrid(item: item, session: session)

                        if answered {
                            feedbackPanel(item: item, session: session)
                                .transition(.move(edge: .bottom).combined(with: .opacity))

                            BigActionButton(
                                title: session.index + 1 < session.items.count ? "下一题" : "看看成绩",
                                systemImage: "arrow.right",
                                action: {
                                    Haptics.impact(.light)
                                    controller.next()
                                }
                            )
                            .frame(maxWidth: 460)
                            .padding(.top, 2)
                        } else {
                            Text("点上面的卡片，选一个答案")
                                .font(.rounded(14, .medium))
                                .foregroundColor(Theme.inkFaint)
                                .padding(.top, 4)
                        }
                    }
                }
                .padding(.horizontal, isRegular ? 36 : 20)
                .padding(.top, 8)
                .padding(.bottom, 44)
                .frame(maxWidth: 880, alignment: .leading)
                .frame(maxWidth: .infinity)
                .animation(.easeInOut(duration: 0.24), value: answered)
            }
        }
    }

    // MARK: - 顶部栏

    private func topBar(level: Level, session: QuizSession) -> some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                CircleIconButton(systemName: "chevron.left", action: requestExit)
                    .accessibilityLabel("返回")

                VStack(alignment: .leading, spacing: 2) {
                    Text(level.title)
                        .font(.rounded(20, .heavy))
                        .foregroundColor(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text("第 \(session.index + 1) / \(session.items.count) 题")
                        .font(.rounded(13, .semibold))
                        .foregroundColor(Theme.inkSoft)
                }

                Spacer(minLength: 6)

                HStack(spacing: 5) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Theme.success)
                    Text("\(controller.correctCount)")
                        .font(.rounded(14, .bold))
                        .foregroundColor(Theme.ink)
                }
                .padding(.horizontal, 12)
                .frame(height: 36)
                .background(Capsule().fill(Color.white))
                .shadow(color: Theme.shadow, radius: 8, x: 0, y: 4)
                .accessibilityLabel("已经答对 \(controller.correctCount) 题")
            }

            progressBar(session: session)
        }
        .padding(.horizontal, isRegular ? 36 : 20)
        .padding(.top, isRegular ? 24 : 14)
        .padding(.bottom, 6)
        .frame(maxWidth: 880)
        .frame(maxWidth: .infinity)
    }

    private func progressBar(session: QuizSession) -> some View {
        HStack(spacing: 6) {
            ForEach(session.items.indices, id: \.self) { index in
                Capsule()
                    .fill(segmentColor(index: index, session: session))
                    .frame(maxWidth: .infinity)
                    .frame(height: 8)
                    .animation(.easeInOut(duration: 0.25), value: session.results[session.items[index].id])
            }
        }
    }

    private func segmentColor(index: Int, session: QuizSession) -> Color {
        let item = session.items[index]
        if let isCorrect = session.results[item.id] {
            return isCorrect ? Theme.success : Theme.danger.opacity(0.85)
        }
        return index == session.index ? Theme.primary : Color.white.opacity(0.92)
    }

    // MARK: - 题目卡片

    private func questionCard(item: QuizSession.Item, palette: LevelPalette) -> some View {
        let question = item.question
        let shape = RoundedRectangle(cornerRadius: 30, style: .continuous)

        return VStack(spacing: 14) {
            if question.displayMode == .char {
                Text(question.display)
                    .font(.system(size: isRegular ? 126 : 96, weight: .heavy, design: .rounded))
                    .foregroundColor(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(minHeight: isRegular ? 140 : 110)
            } else if question.displayMode == .equation {
                Text(question.display)
                    .font(.rounded(isRegular ? 58 : 34, .heavy))
                    .foregroundColor(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.42)
                    .frame(minHeight: isRegular ? 104 : 80)
                    .padding(.horizontal, 4)
            } else {
                Text(question.prompt)
                    .font(.rounded(isRegular ? 34 : 26, .heavy))
                    .foregroundColor(Theme.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.72)
                    .frame(minHeight: isRegular ? 104 : 84)
                    .padding(.horizontal, 4)
            }

            if question.displayMode != .none {
                Text(question.prompt)
                    .font(.rounded(isRegular ? 20 : 17, .semibold))
                    .foregroundColor(Theme.inkSoft)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }

            SpeakerButton(
                size: isRegular ? 52 : 46,
                tint: palette.deep,
                background: palette.soft,
                label: "再读一遍题目",
                action: { controller.speakPrompt() }
            )
            .padding(.top, 2)
        }
        .padding(.vertical, isRegular ? 26 : 20)
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity)
        .background(
            ZStack {
                shape.fill(Color.white)
                shape.fill(
                    LinearGradient(
                        colors: [palette.soft.opacity(0.8), Color.white.opacity(0.0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
        )
        .overlay(shape.stroke(palette.end.opacity(0.12), lineWidth: 1.5))
        .shadow(color: Theme.shadow, radius: 16, x: 0, y: 8)
    }

    // MARK: - 选项

    private func optionsGrid(item: QuizSession.Item, session: QuizSession) -> some View {
        let columns = [
            GridItem(.flexible(), spacing: 14),
            GridItem(.flexible(), spacing: 14)
        ]
        return LazyVGrid(columns: columns, spacing: 14) {
            ForEach(item.options, id: \.self) { option in
                optionButton(option: option, item: item, session: session)
            }
        }
    }

    private func optionButton(option: String, item: QuizSession.Item, session: QuizSession) -> some View {
        let question = item.question
        let answered = session.selected != nil
        let isCorrect = option == question.correct
        let isSelected = option == session.selected
        let isWrongSelected = answered && isSelected && !isCorrect
        let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)

        let background: Color
        let border: Color
        let foreground: Color
        var iconName: String? = nil

        if !answered {
            background = Color.white
            border = Color.clear
            foreground = Theme.ink
        } else if isCorrect {
            background = Theme.successSoft
            border = Theme.success
            foreground = Theme.success
            iconName = "checkmark.circle.fill"
        } else if isWrongSelected {
            background = Theme.dangerSoft
            border = Theme.danger
            foreground = Theme.danger
            iconName = "xmark.circle.fill"
        } else {
            background = Color.white
            border = Color.clear
            foreground = Theme.inkFaint
            iconName = nil
        }

        let dimmed = answered && !isCorrect && !isWrongSelected
        let fontSize = optionFontSize(option)

        return Button(action: {
            controller.choose(option)
        }) {
            ZStack(alignment: .topTrailing) {
                Text(option)
                    .font(.rounded(fontSize, .bold))
                    .foregroundColor(foreground)
                    .lineLimit(2)
                    .minimumScaleFactor(0.5)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 18)
                    .frame(maxWidth: .infinity, minHeight: isRegular ? 104 : 88)

                if let iconName = iconName {
                    Image(systemName: iconName)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(foreground)
                        .padding(10)
                }
            }
            .background(
                shape
                    .fill(background)
                    .shadow(color: dimmed || answered ? Color.clear : Theme.shadow, radius: 10, x: 0, y: 5)
            )
            .overlay(shape.stroke(border, lineWidth: 3))
            .opacity(dimmed ? 0.55 : 1.0)
            .modifier(ShakeEffect(animatableData: isWrongSelected ? controller.shakeTrigger : 0))
        }
        .buttonStyle(PressableStyle(scale: 0.97))
        .disabled(answered)
        .accessibilityLabel("选项 \(option)")
    }

    private func optionFontSize(_ option: String) -> CGFloat {
        let base: CGFloat
        switch option.count {
        case 1: base = 42
        case 2: base = 38
        case 3: base = 32
        case 4: base = 30
        case 5: base = 28
        default: base = 25
        }
        return isRegular ? base : max(21, base - 4)
    }

    // MARK: - 讲解面板

    private func feedbackPanel(item: QuizSession.Item, session: QuizSession) -> some View {
        let question = item.question
        let isCorrect = session.selected == question.correct
        let accent = isCorrect ? Theme.success : Color(hex: 0xC0661A)
        let soft = isCorrect ? Theme.successSoft : Color(hex: 0xFFF3E4)
        let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)

        return HStack(alignment: .top, spacing: 12) {
            Image(systemName: isCorrect ? "checkmark.seal.fill" : "lightbulb.fill")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(accent)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 6) {
                Text(isCorrect ? "答对啦！" : "再记一下")
                    .font(.rounded(19, .heavy))
                    .foregroundColor(accent)
                Text(question.explanation)
                    .font(.rounded(16, .medium))
                    .foregroundColor(Theme.ink)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 4)

            SpeakerButton(
                size: 44,
                tint: accent,
                background: Color.white.opacity(0.9),
                label: "再听一遍讲解",
                action: { controller.speakExplanation() }
            )
        }
        .padding(16)
        .background(shape.fill(soft))
        .overlay(shape.stroke(accent.opacity(0.20), lineWidth: 1.5))
    }

    // MARK: - 返回

    private func requestExit() {
        Haptics.impact(.light)
        if let session = controller.session, !session.results.isEmpty {
            showExitAlert = true
        } else {
            audio.stopAll()
            onExit()
        }
    }
}
