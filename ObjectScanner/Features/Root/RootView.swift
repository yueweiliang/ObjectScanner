import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            Tab("Tara", systemImage: "cube.transparent") {
                NavigationStack { ScanSetupView() }
            }
            Tab("Kütüphane", systemImage: "square.stack.3d.up") {
                NavigationStack { LibraryView() }
            }
            Tab("Ayarlar", systemImage: "gearshape") {
                NavigationStack { LanguageSettingsView() }
            }
        }
    }
}

private struct LanguageSettingsView: View {
    @AppStorage(AppLanguage.preferenceKey) private var language: AppLanguage = .system

    var body: some View {
        Form {
            Section {
                Picker("Dil", selection: $language) {
                    Text("Sistem dili").tag(AppLanguage.system)
                    Text(verbatim: "简体中文").tag(AppLanguage.simplifiedChinese)
                    Text(verbatim: "English").tag(AppLanguage.english)
                    Text(verbatim: "Türkçe").tag(AppLanguage.turkish)
                }
                .pickerStyle(.inline)
            } header: {
                Text("Dil seçimi")
            } footer: {
                Text("Dil değişikliği uygulama arayüzüne uygulanır.")
            }
        }
        .navigationTitle("Ayarlar")
    }
}

#Preview {
    RootView()
        .environment(ScanStorage())
        .preferredColorScheme(.dark)
}
