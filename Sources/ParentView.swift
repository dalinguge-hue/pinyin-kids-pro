import Foundation
import SwiftUI

// MARK: - 家长看板

struct ParentView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var audio: AudioEngine
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var hSize
    @State private var showResetAlert = false

    private var isRegular: Bool { hSize == .regular }

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    statsGrid
                    todayBanner
                    settingsCard
                    wrongSection
                    resetButton
                    privacyNote
                }
                .padding(.horizontal, isRegular ? 36 : 20)
                .padding(.top, isRegular ? 32 : 22)
                .padding(.bottom, 40)
                .frame(maxWidth: 800, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
        }
        .alert("清空全部学习记录？", isPresented: $showResetAlert) {
            Button("取消", role: .cancel) { }
            Button("清空", role: .destructive) {
                model.resetAll()
                Haptics.notify(.warning)
            }
        } message: {
            Text("星星、连续天数和错题本都会清空，且无法恢复。")
        }
    }

    // MARK: 顶部

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text("家长看板")
                    .font(.rounded(isRegular ? 30 : 25, .heavy))
                    .foregroundColor(Theme.ink)
                Text("只记录进度，不排名、不比较")
                    .font(.rounded(14, .medium))
                    .foregroundColor(Theme.inkSoft)
            }
            Spacer(minLength: 8)
            CircleIconButton(systemName: "xmark", action: {
                Haptics.impact(.light)
                dismiss()
            })
            .accessibilityLabel("关闭")
        }
    }

    // MARK: 数据卡片

    private var statsGrid: some View {
        let columns = [
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12)
        ]
        return LazyVGrid(columns: columns, spacing: 12) {
            StatCard(
                icon: "flame.fill",
                tint: Color(hex: 0xF07A2E),
                value: "\(model.streak)",
                unit: "天",
                title: "连续练习"
            )
            StatCard(
                icon: "star.fill",
                tint: Theme.star,
                value: "\(model.totalStars)",
                unit: "/ \(model.maxStars)",
                title: "获得星星"
            )
            StatCard(
                icon: "checkmark.seal.fill",
                tint: Theme.success,
                value: "\(model.masteredLevels)",
                unit: "/ \(model.levels.count)",
                title: "满星关卡"
            )
        }
    }

    private var todayBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: model.practicedToday ? "checkmark.circle.fill" : "clock.fill")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(model.practicedToday ? Theme.success : Theme.primary)
            Text(model.practicedToday
                 ? "今天已经练过啦。每天一关，5 分钟就够了。"
                 : "今天还没练。做一关只要 5 分钟，语文、数学各选一关就更好啦。")
                .font(.rounded(14, .semibold))
                .foregroundColor(Theme.ink)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.white.opacity(0.78)))
    }

    // MARK: 设置

    private var settingsCard: some View {
        VStack(spacing: 0) {
            settingRow(
                icon: "speaker.wave.2.fill",
                tint: Theme.primary,
                title: "语音讲解",
                subtitle: "读题、讲解和跟读发音",
                isOn: Binding(
                    get: { model.narrationOn },
                    set: { newValue in
                        model.narrationOn = newValue
                        if !newValue {
                            audio.stopVoice()
                        }
                    }
                )
            )
            Divider()
                .background(Theme.divider)
                .padding(.leading, 46)
            settingRow(
                icon: "music.note",
                tint: Theme.accent,
                title: "音效与提示音",
                subtitle: "答对、答错和得星的提示音",
                isOn: Binding(
                    get: { model.soundOn },
                    set: { newValue in
                        model.soundOn = newValue
                        if !newValue {
                            audio.stopEffects()
                        }
                    }
                )
            )
        }
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white)
                .shadow(color: Theme.shadow, radius: 12, x: 0, y: 6)
        )
    }

    private func settingRow(icon: String, tint: Color, title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(tint)
                .frame(width: 34, height: 34)
                .background(Circle().fill(tint.opacity(0.12)))
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.rounded(16, .bold))
                    .foregroundColor(Theme.ink)
                Text(subtitle)
                    .font(.rounded(12.5, .medium))
                    .foregroundColor(Theme.inkSoft)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            Spacer(minLength: 8)
            Toggle("", isOn: isOn)
                .labelsHidden()
                .toggleStyle(SwitchToggleStyle(tint: Theme.primary))
        }
        .padding(.vertical, 12)
    }

    // MARK: 错题本

    private var wrongSection: some View {
        let entries = model.wrongEntries
        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("还需要巩固")
                    .font(.rounded(19, .bold))
                    .foregroundColor(Theme.ink)
                Spacer()
                Text("\(entries.count) 题")
                    .font(.rounded(13, .semibold))
                    .foregroundColor(Theme.inkSoft)
            }

            if entries.isEmpty {
                HStack(spacing: 10) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Theme.success)
                    Text("错题本空空的。做错的题，答对一次就会从这里消失。")
                        .font(.rounded(14, .medium))
                        .foregroundColor(Theme.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Theme.successSoft.opacity(0.75)))
            } else {
                ForEach(entries) { entry in
                    WrongRow(entry: entry)
                }
            }
        }
    }

    // MARK: 清空与隐私说明

    private var resetButton: some View {
        Button(action: {
            Haptics.impact(.light)
            showResetAlert = true
        }) {
            HStack(spacing: 7) {
                Image(systemName: "trash.fill")
                    .font(.system(size: 13, weight: .bold))
                Text("清空学习记录")
                    .font(.rounded(14, .bold))
            }
            .foregroundColor(Theme.danger)
            .padding(.horizontal, 16)
            .frame(height: 44)
            .background(Capsule().fill(Theme.dangerSoft))
        }
        .buttonStyle(PressableStyle(scale: 0.96))
    }

    private var privacyNote: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "lock.fill")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(Theme.inkFaint)
                .padding(.top, 2)
            Text("所有进度只保存在这台 iPad 上，不上传、不联网、不需要登录。")
                .font(.rounded(12.5, .medium))
                .foregroundColor(Theme.inkFaint)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - 数据小卡片

struct StatCard: View {
    let icon: String
    let tint: Color
    let value: String
    let unit: String
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(tint)
                Text(title)
                    .font(.rounded(12.5, .semibold))
                    .foregroundColor(Theme.inkSoft)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value)
                    .font(.rounded(27, .heavy))
                    .foregroundColor(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(unit)
                    .font(.rounded(12, .semibold))
                    .foregroundColor(Theme.inkFaint)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white)
                .shadow(color: Theme.shadow, radius: 10, x: 0, y: 5)
        )
    }
}

// MARK: - 错题条目

struct WrongRow: View {
    let entry: WrongEntry

    var body: some View {
        let title: String
        if entry.displayMode == .equation {
            title = entry.display.replacingOccurrences(of: "？", with: entry.correctAnswer)
        } else {
            title = entry.prompt
        }

        return VStack(alignment: .leading, spacing: 7) {
            Text(entry.levelTitle)
                .font(.rounded(12, .bold))
                .foregroundColor(Theme.primaryDeep)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Capsule().fill(Color(hex: 0xFFF0E2)))
            Text(title)
                .font(.rounded(16, .bold))
                .foregroundColor(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 6) {
                Text("正确答案")
                    .font(.rounded(12.5, .semibold))
                    .foregroundColor(Theme.inkSoft)
                Text(entry.correctAnswer)
                    .font(.rounded(15, .heavy))
                    .foregroundColor(Theme.success)
            }
            Text(entry.explanation)
                .font(.rounded(13.5, .medium))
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
}
