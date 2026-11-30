import AppIntents

/// Dynamic Island / kilit ekranındaki "+su" butonu. Uygulama sürecinde çalışır.
struct AddWaterIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Su ekle"

    func perform() async throws -> some IntentResult {
        #if !WIDGET
        await MainActor.run { Store.shared.add(Store.shared.cup) }
        #endif
        return .result()
    }
}
