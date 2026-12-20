import Foundation
import SwiftUI

@main
struct PinyinKidsApp: App {
    @StateObject private var model = AppModel()
    @StateObject private var audio = AudioEngine()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(model)
                .environmentObject(audio)
                .preferredColorScheme(.light)
                .accentColor(Theme.primary)
        }
    }
}

enum Route: Hashable {
    case preview(String)
    case quiz(String)
}

struct RootView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var audio: AudioEngine
    @State private var routes: [Route] = []

    var body: some View {
        ZStack {
            AppBackground()
            content
        }
    }

    @ViewBuilder
    private var content: some View {
        if let top = routes.last {
            switch top {
            case .preview(let id):
                PreviewView(
                    levelID: id,
                    onBack: { pop() },
                    onStart: { startQuiz(id) }
                )
                .transition(pageTransition)
                .zIndex(1)
            case .quiz(let id):
                QuizView(
                    levelID: id,
                    onExit: { pop() }
                )
                .transition(pageTransition)
                .zIndex(2)
            }
        } else {
            HomeView(
                onPreview: { id in push(.preview(id)) },
                onStart: { id in push(.quiz(id)) }
            )
            .transition(pageTransition)
            .zIndex(0)
        }
    }

    private var pageTransition: AnyTransition {
        .asymmetric(
            insertion: .opacity.combined(with: .scale(scale: 0.985)),
            removal: .opacity
        )
    }

    private func push(_ route: Route) {
        audio.stopAll()
        withAnimation(.easeInOut(duration: 0.26)) {
            routes.append(route)
        }
    }

    /// 从「先看看」直接开始闯关时，用闯关页替换预览页，
    /// 这样退出闯关或成绩页点「回到首页」都会直接回到首页。
    private func startQuiz(_ id: String) {
        audio.stopAll()
        withAnimation(.easeInOut(duration: 0.26)) {
            if let last = routes.last, last == .preview(id) {
                routes[routes.count - 1] = .quiz(id)
            } else {
                routes.append(.quiz(id))
            }
        }
    }

    private func pop() {
        audio.stopAll()
        withAnimation(.easeInOut(duration: 0.26)) {
            if !routes.isEmpty {
                routes.removeLast()
            }
        }
    }
}
