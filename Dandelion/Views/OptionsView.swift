import SwiftUI
#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

struct OptionsView: View {
    @EnvironmentObject private var store: PasswordStore
    @State private var isAboutPresented = false

    var body: some View {
        #if os(macOS)
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image("DandelionIcon")
                    .resizable()
                    .frame(width: 22, height: 22)
                Text("Dandelion")
                    .font(.headline)
                Spacer()
                languageSwitcher
            }
            .padding(.top, 2)

            VStack(spacing: 0) {
                characterToggle(store.t("大写字母", "Uppercase"), isOn: $store.options.includeUppercase)
                Divider().padding(.leading, 16)
                characterToggle(store.t("小写字母", "Lowercase"), isOn: $store.options.includeLowercase)
                Divider().padding(.leading, 16)
                characterToggle(store.t("数字", "Numbers"), isOn: $store.options.includeNumbers)
                Divider().padding(.leading, 16)
                characterToggle(store.t("特殊字符", "Symbols"), isOn: $store.options.includeSymbols)
            }
            .background(Color.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 10) {
                Text(store.t("密码长度", "Password Length"))
                    .font(.headline)
                stepperRow(range: "4–64", value: $store.options.length, bounds: PasswordOptions.lengthRange)
            }

            VStack(alignment: .leading, spacing: 10) {
                Text(store.t("密码数量", "Password Count"))
                    .font(.headline)
                stepperRow(range: "1–50", value: $store.options.count, bounds: PasswordOptions.countRange)
            }

            Spacer(minLength: 4)

            Button {
                isAboutPresented = true
            } label: {
                Label(store.t("关于", "About"), systemImage: "info.circle")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(Color.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)
            .padding(.bottom, 12)
        }
        .padding(.horizontal, 18)
        .padding(.top, 18)
        .background(Color(nsColor: .windowBackgroundColor).opacity(0.92))
        .sheet(isPresented: $isAboutPresented) {
            aboutView
                .frame(width: 360, height: 220)
                .onExitCommand { isAboutPresented = false }
        }
        #else
        NavigationStack {
            Form {
                Section(store.t("预设", "Presets")) {
                    Picker(store.t("预设", "Presets"), selection: Binding(get: {
                        store.preset
                    }, set: { store.applyPreset($0) })) {
                        ForEach(PasswordPreset.allCases, id: \.self) { preset in
                            Text(preset.title(language: store.language)).tag(preset)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                Section(store.t("密码策略", "Password Policy")) {
                    Toggle(store.t("大写字母 (A-Z)", "Uppercase (A-Z)"), isOn: $store.options.includeUppercase)
                    Toggle(store.t("小写字母 (a-z)", "Lowercase (a-z)"), isOn: $store.options.includeLowercase)
                    Toggle(store.t("数字 (0-9)", "Numbers (0-9)"), isOn: $store.options.includeNumbers)
                    Toggle(store.t("特殊符号 (!@#...)", "Symbols (!@#...)"), isOn: $store.options.includeSymbols)
                    Toggle(store.t("排除易混淆字符 (O/0/I/l)", "Exclude ambiguous characters (O/0/I/l)"), isOn: $store.options.excludeAmbiguousCharacters)
                    Picker(store.t("符号集合", "Symbol Set"), selection: $store.options.symbolSet) {
                        Text(store.t("基础", "Basic")).tag(PasswordOptions.SymbolSet.basic)
                        Text(store.t("扩展", "Extended")).tag(PasswordOptions.SymbolSet.extended)
                    }
                    .disabled(!store.options.includeSymbols)
                }
                Section(store.t("密码长度", "Password Length")) {
                    Stepper(value: $store.options.length, in: PasswordOptions.lengthRange) {
                        LabeledContent(store.t("长度", "Length"), value: "\(store.options.length)")
                    }
                }
                Section(store.t("密码数量", "Password Count")) {
                    Stepper(value: $store.options.count, in: PasswordOptions.countRange) {
                        LabeledContent(store.t("数量", "Count"), value: "\(store.options.count)")
                    }
                }
                Section(store.t("剪贴板", "Clipboard")) {
                    Toggle(store.t("复制后自动清除", "Auto-clear after copy"), isOn: $store.options.autoClearClipboard)
                    Stepper(value: $store.options.clipboardClearDelaySeconds, in: 5...120, step: 5) {
                        LabeledContent(store.t("清除延迟", "Clear Delay"), value: store.t("\(store.options.clipboardClearDelaySeconds) 秒", "\(store.options.clipboardClearDelaySeconds)s"))
                    }
                    .disabled(!store.options.autoClearClipboard)
                }
                Section(store.t("语言", "Language")) {
                    Picker(store.t("语言", "Language"), selection: $store.language) {
                        Text("中文").tag(AppLanguage.zh)
                        Text("English").tag(AppLanguage.en)
                    }
                    .pickerStyle(.segmented)
                }
            }
            .formStyle(.grouped)
            .navigationTitle(store.t("选项", "Options"))
        }
        #endif
    }

    #if os(macOS)
    private var languageSwitcher: some View {
        Picker("", selection: $store.language) {
            Text("中").tag(AppLanguage.zh)
            Text("EN").tag(AppLanguage.en)
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .fixedSize()
    }
    #endif

    private var aboutView: some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: 14) {
                Image("DandelionIcon")
                    .resizable()
                    .frame(width: 48, height: 48)
                Text(store.t("关于软件", "About"))
                    .font(.title2.bold())
                Text(store.t("作者", "Author"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Link(destination: URL(string: "https://github.com/1punishedtree/dandelion")!) {
                    VStack(spacing: 6) {
                        Text(store.t("一颗被罚站的树", "A Punished Tree"))
                        Text("1punishedtree")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Label("GitHub", systemImage: "arrow.up.right.square")
                            .font(.callout)
                    }
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding()

            Button {
                isAboutPresented = false
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .padding(12)
            .keyboardShortcut(.cancelAction)
        }
    }

    #if os(macOS)
    private func characterToggle(_ title: String, isOn: Binding<Bool>) -> some View {
        HStack {
            Text(title)
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .tint(.green)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .contentShape(Rectangle())
    }

    private func stepperRow(range: String, value: Binding<Int>, bounds: ClosedRange<Int>) -> some View {
        HStack {
            Text(range)
                .foregroundStyle(.secondary)
            Spacer()
            Text("\(value.wrappedValue)")
                .foregroundStyle(.secondary)
                .monospacedDigit()
            Stepper("", value: value, in: bounds)
                .labelsHidden()
                .fixedSize()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 11))
    }
    #endif
}
