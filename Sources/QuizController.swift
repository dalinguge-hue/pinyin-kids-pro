import Foundation
import SwiftUI

// MARK: - 错题回顾

struct ReviewItem: Identifiable {
    let id: String
    let prompt: String
    let display: String
    let displayMode: DisplayMode
    let correctAnswer: String
    let explanation: String
}

// MARK: - 一次闯关的会话数据

struct QuizSession {
    struct Item: Identifiable {
        let id: String
        let question: Question
        let options: [String]
    }

    let level: Level
    var items: [Item]
    var index: Int
    var selected: String?
    var results: [String: Bool]

    init(level: Level, items: [Item]) {
        self.level = level
        self.items = items
        self.index = 0
        self.selected = nil
        self.results = [:]
    }

    static func make(level: Level) -> QuizSession {
        let items: [Item] = level.questions.map { question in
            Item(id: question.id, question: question, options: question.options.shuffled())
        }
        return QuizSession(level: level, items: items)
    }

    var current: Item? {
        guard index >= 0, index < items.count else { return nil }
        return items[index]
    }
}

// MARK: - 闯关控制器

final class QuizController: ObservableObject {
    @Published private(set) var level: Level?
    @Published private(set) var session: QuizSession?
    @Published private(set) var finished = false
    @Published private(set) var stars = 0
    @Published private(set) var review: [ReviewItem] = []
    @Published private(set) var shakeTrigger: CGFloat = 0
    @Published private(set) var round = 0

    private var model: AppModel?
    private var audio: AudioEngine?
    private var configured = false
    private var generation = 0
    private var pending: [DispatchWorkItem] = []
    private var praiseCursor = 0
    private var comfortCursor = 0

    private let praiseFallbacks = ["答对啦，真棒！", "太厉害了！", "完全正确！", "真聪明，又对啦！"]
    private let comfortFallbacks = ["没关系，再听一遍就记住啦。", "差一点点，我们一起看一看。"]

    func configure(level: Level, model: AppModel, audio: AudioEngine) {
        if configured, self.level?.id == level.id { return }
        configured = true
        self.level = level
        self.model = model
        self.audio = audio
        start(level: level)
    }

    var currentItem: QuizSession.Item? {
        session?.current
    }

    var totalCount: Int {
        session?.items.count ?? 0
    }

    var correctCount: Int {
        guard let current = session else { return 0 }
        return current.items.filter { current.results[$0.id] == true }.count
    }

    // MARK: - 生命周期

    private func start(level: Level) {
        generation += 1
        cancelPending()
        finished = false
        stars = 0
        review = []
        shakeTrigger = 0
        praiseCursor = 0
        comfortCursor = 0
        round += 1
        session = QuizSession.make(level: level)
        let token = generation
        schedule(after: 0.55, generation: token) { [weak self] in
            self?.speakPrompt()
        }
    }

    func retry() {
        guard let level = level else { return }
        audio?.stopAll()
        withAnimation(.easeInOut(duration: 0.25)) {
            start(level: level)
        }
    }

    func stop() {
        generation += 1
        cancelPending()
        audio?.stopAll()
    }

    // MARK: - 定时任务

    private func schedule(after delay: TimeInterval, generation token: Int, _ block: @escaping () -> Void) {
        let item = DispatchWorkItem { [weak self] in
            guard let self = self, self.generation == token else { return }
            block()
        }
        pending.append(item)
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: item)
    }

    private func cancelPending() {
        pending.forEach { $0.cancel() }
        pending.removeAll()
    }

    // MARK: - 朗读

    func speakPrompt() {
        guard let question = currentItem?.question, let audio = audio, let model = model else { return }
        audio.speak(key: question.promptAudio, fallback: question.prompt, enabled: model.narrationOn)
    }

    func speakExplanation() {
        guard let question = currentItem?.question, session?.selected != nil,
              let audio = audio, let model = model else { return }
        audio.speak(key: question.explanationAudio, fallback: question.explanation, enabled: model.narrationOn)
    }

    // MARK: - 作答

    func choose(_ option: String) {
        guard let current = session, current.selected == nil, let item = currentItem,
              let model = model, let audio = audio else { return }

        let question = item.question
        let isCorrect = (option == question.correct)

        withAnimation(.easeInOut(duration: 0.22)) {
            session?.selected = option
            session?.results[question.id] = isCorrect
        }

        if isCorrect {
            Haptics.notify(.success)
            audio.playSFX("sfx_correct", enabled: model.soundOn, volume: 0.85)
        } else {
            Haptics.notify(.warning)
            audio.playSFX("sfx_wrong", enabled: model.soundOn, volume: 0.85)
            withAnimation(.linear(duration: 0.42)) {
                shakeTrigger += 1
            }
        }

        let token = generation
        let questionID = question.id

        // 先给一句短反馈
        schedule(after: 0.24, generation: token) { [weak self] in
            guard let self = self, let audio = self.audio, let model = self.model else { return }
            guard self.currentItem?.id == questionID, self.session?.selected == option else { return }
            if isCorrect {
                let number = (self.praiseCursor % self.praiseFallbacks.count) + 1
                self.praiseCursor += 1
                audio.speak(
                    key: "praise_\(number)",
                    fallback: self.praiseFallbacks[number - 1],
                    enabled: model.narrationOn
                )
            } else {
                let number = (self.comfortCursor % self.comfortFallbacks.count) + 1
                self.comfortCursor += 1
                audio.speak(
                    key: "comfort_\(number)",
                    fallback: self.comfortFallbacks[number - 1],
                    enabled: model.narrationOn
                )
            }
        }

        // 再讲清知识点
        schedule(after: 1.75, generation: token) { [weak self] in
            guard let self = self, let audio = self.audio, let model = self.model else { return }
            guard self.currentItem?.id == questionID, self.session?.selected == option else { return }
            audio.speak(key: question.explanationAudio, fallback: question.explanation, enabled: model.narrationOn)
        }
    }

    func next() {
        guard let current = session, current.selected != nil else { return }
        audio?.stopVoice()

        if current.index + 1 < current.items.count {
            generation += 1
            cancelPending()
            let nextIndex = current.index + 1
            withAnimation(.easeInOut(duration: 0.25)) {
                session?.index = nextIndex
                session?.selected = nil
            }
            let token = generation
            schedule(after: 0.45, generation: token) { [weak self] in
                self?.speakPrompt()
            }
        } else {
            finish()
        }
    }

    // MARK: - 结算

    private func finish() {
        guard let current = session, let level = level, let model = model else { return }
        generation += 1
        cancelPending()
        audio?.stopVoice()

        let total = max(current.items.count, 1)
        let correct = current.items.filter { current.results[$0.id] == true }.count
        let earned: Int
        if correct == total {
            earned = 3
        } else if correct >= total - 1 {
            earned = 2
        } else {
            earned = 1
        }

        model.complete(level: level, results: current.results)

        let items: [ReviewItem] = current.items.compactMap { item in
            guard current.results[item.id] == false else { return nil }
            let question = item.question
            return ReviewItem(
                id: question.id,
                prompt: question.prompt,
                display: question.display,
                displayMode: question.displayMode,
                correctAnswer: question.correct,
                explanation: question.explanation
            )
        }

        withAnimation(.spring(response: 0.45, dampingFraction: 0.86)) {
            self.stars = earned
            self.review = items
            self.round += 1
            self.finished = true
        }
    }
}
