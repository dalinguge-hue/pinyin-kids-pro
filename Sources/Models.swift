import Foundation

// MARK: - 显示方式

enum DisplayMode: String, Codable {
    case char       // 大字 + 题干
    case equation   // 拼音算式 + 题干
    case none       // 只有题干（辨析题）
}

// MARK: - 跟读卡片

struct SyllableItem: Codable, Identifiable, Hashable {
    let text: String
    let word: String
    let audio: String

    var id: String { audio }

    init(text: String, word: String, audio: String) {
        self.text = text
        self.word = word
        self.audio = audio
    }
}

// MARK: - 题目

struct Question: Codable, Identifiable, Hashable {
    let id: String
    let prompt: String
    let display: String
    let displayMode: DisplayMode
    let promptAudio: String
    let options: [String]
    let correct: String
    let explanation: String
    let explanationAudio: String

    init(id: String,
         prompt: String,
         display: String,
         displayMode: DisplayMode,
         promptAudio: String,
         options: [String],
         correct: String,
         explanation: String,
         explanationAudio: String) {
        self.id = id
        self.prompt = prompt
        self.display = display
        self.displayMode = displayMode
        self.promptAudio = promptAudio
        self.options = options
        self.correct = correct
        self.explanation = explanation
        self.explanationAudio = explanationAudio
    }
}

// MARK: - 关卡

struct Level: Codable, Identifiable, Hashable {
    let id: String
    let index: Int
    let title: String
    let subtitle: String
    let symbol: String
    let palette: String
    let items: [SyllableItem]
    let introAudio: String
    let tip: String
    let questions: [Question]

    init(id: String,
         index: Int,
         title: String,
         subtitle: String,
         symbol: String,
         palette: String,
         items: [SyllableItem],
         introAudio: String,
         tip: String,
         questions: [Question]) {
        self.id = id
        self.index = index
        self.title = title
        self.subtitle = subtitle
        self.symbol = symbol
        self.palette = palette
        self.items = items
        self.introAudio = introAudio
        self.tip = tip
        self.questions = questions
    }
}
