import Foundation
import Combine

struct WrongEntry: Identifiable {
    let id: String
    let levelTitle: String
    let prompt: String
    let display: String
    let displayMode: DisplayMode
    let correctAnswer: String
    let explanation: String
}

/// 学习进度模型：所有数据只保存在本机 UserDefaults，不联网、不登录。
final class AppModel: ObservableObject {
    struct Saved: Codable {
        var stars: [String: Int] = [:]
        var wrong: [String: Int] = [:]
        var days: [String] = []
    }

    @Published private(set) var saved: Saved
    @Published var narrationOn: Bool {
        didSet { defaults.set(narrationOn, forKey: Keys.narration) }
    }
    @Published var soundOn: Bool {
        didSet { defaults.set(soundOn, forKey: Keys.sound) }
    }
    /// 当前选中的学科（语文 / 数学）
    @Published var subject: Subject {
        didSet { defaults.set(subject.rawValue, forKey: Keys.subject) }
    }
    /// 当前选中的册次（上册 / 下册）
    @Published var book: GradeBook {
        didSet { defaults.set(book.rawValue, forKey: Keys.book) }
    }

    let levels: [Level]
    private let defaults = UserDefaults.standard

    private enum Keys {
        static let progress = "pk_progress_v2"
        static let narration = "pk_narration_on"
        static let sound = "pk_sound_on"
        static let subject = "pk_subject_v3"
        static let book = "pk_book_v3"
    }

    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = TimeZone.current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    init(levels: [Level] = Curriculum.levels) {
        self.levels = levels
        if let data = UserDefaults.standard.data(forKey: Keys.progress),
           let decoded = try? JSONDecoder().decode(Saved.self, from: data) {
            saved = decoded
        } else {
            saved = Saved()
        }
        narrationOn = (UserDefaults.standard.object(forKey: Keys.narration) as? Bool) ?? true
        soundOn = (UserDefaults.standard.object(forKey: Keys.sound) as? Bool) ?? true
        subject = Subject(rawValue: UserDefaults.standard.string(forKey: Keys.subject) ?? "") ?? .chinese
        book = GradeBook(rawValue: UserDefaults.standard.string(forKey: Keys.book) ?? "") ?? .upper
    }

    // MARK: - 查询

    /// 当前「学科 + 册次」下的关卡
    var activeLevels: [Level] {
        levels.filter { $0.subject == subject && $0.book == book }
    }

    var activeTotalStars: Int {
        activeLevels.reduce(0) { $0 + stars(for: $1.id) }
    }

    var activeMaxStars: Int {
        activeLevels.count * 3
    }

    var activeMastered: Int {
        activeLevels.filter { stars(for: $0.id) >= 3 }.count
    }

    var activeAllMastered: Bool {
        !activeLevels.isEmpty && activeLevels.allSatisfy { stars(for: $0.id) >= 3 }
    }

    func stars(for levelID: String) -> Int {
        saved.stars[levelID] ?? 0
    }

    var totalStars: Int {
        saved.stars.values.reduce(0, +)
    }

    var maxStars: Int {
        levels.count * 3
    }

    var masteredLevels: Int {
        levels.filter { stars(for: $0.id) >= 3 }.count
    }

    var allMastered: Bool {
        levels.allSatisfy { stars(for: $0.id) >= 3 }
    }

    var recommended: Level {
        let pool = activeLevels.isEmpty ? levels : activeLevels
        return pool.first(where: { stars(for: $0.id) < 3 }) ?? pool[0]
    }

    var todayKey: String {
        Self.dayFormatter.string(from: Date())
    }

    var practicedToday: Bool {
        saved.days.contains(todayKey)
    }

    var streak: Int {
        let days = Set(saved.days)
        let calendar = Calendar.current
        var cursor = Date()
        if !days.contains(Self.dayFormatter.string(from: cursor)) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: cursor) else { return 0 }
            cursor = yesterday
        }
        var count = 0
        while days.contains(Self.dayFormatter.string(from: cursor)) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = previous
        }
        return count
    }

    var wrongEntries: [WrongEntry] {
        var result: [WrongEntry] = []
        for level in levels {
            for question in level.questions where saved.wrong[question.id] != nil {
                result.append(
                    WrongEntry(
                        id: question.id,
                        levelTitle: "\(level.subject.title)\(level.book.shortTitle) · \(level.title)",
                        prompt: question.prompt,
                        display: question.display,
                        displayMode: question.displayMode,
                        correctAnswer: question.correct,
                        explanation: question.explanation
                    )
                )
            }
        }
        return result
    }

    // MARK: - 更新

    func complete(level: Level, results: [String: Bool]) {
        let total = level.questions.count
        let correct = results.values.filter { $0 }.count
        let earned: Int
        if correct == total {
            earned = 3
        } else if correct >= total - 1 {
            earned = 2
        } else {
            earned = 1
        }

        saved.stars[level.id] = max(saved.stars[level.id] ?? 0, earned)

        for question in level.questions {
            guard let isCorrect = results[question.id] else { continue }
            if isCorrect {
                saved.wrong.removeValue(forKey: question.id)
            } else {
                saved.wrong[question.id] = (saved.wrong[question.id] ?? 0) + 1
            }
        }

        if !saved.days.contains(todayKey) {
            saved.days.append(todayKey)
        }
        persist()
    }

    func resetAll() {
        saved = Saved()
        persist()
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(saved) {
            defaults.set(data, forKey: Keys.progress)
        }
    }
}
