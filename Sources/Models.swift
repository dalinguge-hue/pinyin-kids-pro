import Foundation

// MARK: - 学科与册次

enum Subject: String, Codable, CaseIterable {
    case chinese
    case math

    var title: String {
        switch self {
        case .chinese: return "语文"
        case .math: return "数学"
        }
    }

    var iconName: String {
        switch self {
        case .chinese: return "text.book.closed.fill"
        case .math: return "plus.forwardslash.minus"
        }
    }
}

enum GradeBook: String, Codable, CaseIterable {
    case upper = "1a"
    case lower = "1b"

    var title: String {
        switch self {
        case .upper: return "一年级上册"
        case .lower: return "一年级下册"
        }
    }

    var shortTitle: String {
        switch self {
        case .upper: return "上册"
        case .lower: return "下册"
        }
    }
}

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
    let subject: Subject
    let book: GradeBook
    let unit: String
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
         subject: Subject,
         book: GradeBook,
         unit: String,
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
        self.subject = subject
        self.book = book
        self.unit = unit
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
