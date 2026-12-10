import SwiftUI
#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

struct PasswordListView: View {
    @EnvironmentObject private var store: PasswordStore
    @Environment(\.scenePhase) private var scenePhase
    @State private var copiedPassword: String?
    @State private var clearClipboardTask: Task<Void, Never>?

    var body: some View {
        #if os(macOS)
        macPasswordView
        #else
        NavigationStack {
            Group {
                if !store.options.hasValidCharset {
                    noCharsetState
                } else if store.passwords.isEmpty {
                    emptyState
                } else {
                    passwordList
                        .blur(radius: scenePhase == .active ? 0 : 12)
                }
            }
            .navigationTitle("密码")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        regenerate()
                    } label: {
                        Label("刷新", systemImage: "arrow.clockwise")
                    }
                    .disabled(!store.options.hasValidCharset)
                }
            }
        }
        #endif
    }

    #if os(macOS)
    private var macPasswordView: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Image(systemName: "sparkles")
                    .font(.title2)
                    .foregroundStyle(.orange)
                Spacer()
                Button {
                    sharePasswords()
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.title2)
                        .foregroundStyle(.orange)
                }
                .buttonStyle(.plain)
                .help("复制全部密码")
                Button {
                    regenerate()
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.title2)
                        .foregroundStyle(.orange)
                }
                .buttonStyle(.plain)
                .help("重新生成")
                .padding(.leading, 18)
            }
            .padding(.top, 24)

            Text("密码")
                .font(.system(size: 30, weight: .bold))
                .padding(.top, 12)
                .padding(.bottom, 10)

            Rectangle()
                .fill(Color.green)
                .frame(height: 2)

            if !store.options.hasValidCharset {
                noCharsetState
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(store.passwords, id: \.self) { password in
                            Button {
                                copy(password)
                            } label: {
                                HStack {
                                    coloredPassword(password)
                                        .font(.system(size: 15, design: .monospaced))
                                        .lineLimit(1)
                                        .textSelection(.enabled)
                                    Spacer(minLength: 8)
                                    if copiedPassword == password {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(.green)
                                    }
                                }
                                .padding(.vertical, 14)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            Divider()
                        }
                    }
                    .padding(.top, 4)
                }
                .blur(radius: scenePhase == .active ? 0 : 12)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 28)
        .background(Color(nsColor: .windowBackgroundColor).opacity(0.92))
        .onAppear {
            if store.passwords.isEmpty { store.regenerate() }
        }
    }

    private func coloredPassword(_ password: String) -> some View {
        let pieces = password.map { character -> Text in
            let color: Color
            if character.isNumber {
                color = .blue
            } else if character.isUppercase {
                color = .primary
            } else if "!@#$%^&*()-_=+[]{};:,.<>?/\\|~`".contains(character) {
                color = .red
            } else {
                color = .secondary
            }
            return Text(String(character)).foregroundColor(color)
        }
        return pieces.reduce(Text("")) { $0 + $1 }
    }

    private func sharePasswords() {
        #if os(macOS)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(store.passwords.joined(separator: "\n"), forType: .string)
        #endif
    }
    #endif

    private var passwordList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(store.t("你的新密码", "Your passwords"))
                            .font(.system(size: 29, weight: .bold, design: .rounded)).tracking(-0.7)
                            .foregroundStyle(DandelionStyle.ink)
                        Text(store.t("点按任意一项即可复制", "Tap any password to copy"))
                            .font(.subheadline).foregroundStyle(DandelionStyle.muted)
                    }
                    Spacer()
                    Button(action: regenerate) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(DandelionStyle.ink)
                            .frame(width: 42, height: 42)
                            .background(.white, in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(store.t("重新生成", "Regenerate"))
                }
                DandelionCard {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Label(store.t("随机生成", "Generated"), systemImage: "sparkles")
                                .font(.subheadline.weight(.medium)).foregroundStyle(DandelionStyle.muted)
                            Spacer()
                            Text("\(store.passwords.count) \(store.t("个", "items"))")
                                .font(.caption.weight(.medium)).foregroundStyle(DandelionStyle.muted)
                        }
                        ForEach(Array(store.passwords.enumerated()), id: \.element) { index, password in
                            Button { withAnimation(.easeInOut(duration: 0.2)) { copy(password) } } label: {
                                HStack(spacing: 12) {
                                    Text(password).font(.system(size: 15, weight: .medium, design: .monospaced))
                                        .foregroundStyle(DandelionStyle.ink).lineLimit(1).minimumScaleFactor(0.65)
                                        .privacySensitive()
                                    Spacer(minLength: 0)
                                    if copiedPassword == password {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 13, weight: .bold)).foregroundStyle(DandelionStyle.blue)
                                            .transition(.opacity.combined(with: .scale))
                                    } else {
                                        Image(systemName: "doc.on.doc")
                                            .font(.system(size: 13, weight: .medium)).foregroundStyle(DandelionStyle.muted)
                                    }
                                }
                                .padding(.horizontal, 14).padding(.vertical, 15)
                                .background(DandelionStyle.inset, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(store.t("复制密码", "Copy password"))
                            .accessibilityHint(password)
                            .contextMenu { Button(store.t("复制", "Copy")) { copy(password) }; Button(store.t("重新生成", "Regenerate")) { regenerate() } }
                        }
                    }
                }
                HStack(spacing: 7) {
                    Image(systemName: "lock.shield.fill").foregroundStyle(DandelionStyle.success)
                    Text(store.t("密码仅保存在此设备上", "Your passwords stay on this device"))
                        .foregroundStyle(DandelionStyle.muted)
                }
                .font(.caption).frame(maxWidth: .infinity).padding(.top, 2)
            }
            .padding(.horizontal, 18).padding(.top, 12).padding(.bottom, 28)
        }
        .background(DandelionStyle.stage.ignoresSafeArea())
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "key.fill")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text("点击右上角刷新按钮生成密码")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear { store.regenerate() }
    }

    private var noCharsetState: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(.orange)
            Text("请至少选择一种字符类型")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func regenerate() {
        store.regenerate()
        copiedPassword = nil
    }

    private func copy(_ password: String) {
        clearClipboardTask?.cancel()

        #if os(iOS)
        UIPasteboard.general.string = password
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #elseif os(macOS)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(password, forType: .string)
        #endif

        copiedPassword = password
        clearClipboardTask = Task {
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            await MainActor.run {
                if copiedPassword == password { copiedPassword = nil }
            }
            var shouldAutoClear = false
            var delaySeconds = 0
            await MainActor.run {
                shouldAutoClear = store.options.autoClearClipboard
                delaySeconds = store.options.clipboardClearDelaySeconds
            }
            guard shouldAutoClear else { return }
            try? await Task.sleep(nanoseconds: UInt64(max(1, delaySeconds)) * 1_000_000_000)
            await MainActor.run { clearClipboardIfStillMatching(password) }
        }
    }

    private func clearClipboardIfStillMatching(_ password: String) {
        #if os(iOS)
        if UIPasteboard.general.string == password { UIPasteboard.general.items = [] }
        #elseif os(macOS)
        if NSPasteboard.general.string(forType: .string) == password { NSPasteboard.general.clearContents() }
        #endif
    }
}
