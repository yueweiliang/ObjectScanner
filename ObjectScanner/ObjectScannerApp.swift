import SwiftUI

@main
struct ObjectScannerApp: App {
    @State private var storage = ScanStorage()
    @AppStorage(AppLanguage.preferenceKey) private var language: AppLanguage = .system
    @Environment(\.locale) private var systemLocale

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(storage)
                .environment(\.locale, language == .system ? systemLocale : Locale(identifier: language.rawValue))
                .preferredColorScheme(.dark)
        }
    }
}
