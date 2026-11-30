import SwiftUI

@main
struct WaterChickApp: App {
    init() {
        Notifier.shared.setup()
        Store.shared.onAdd = { Notifier.shared.reschedule() }
    }

    var body: some Scene {
        WindowGroup { ContentView().environmentObject(Store.shared) }
    }
}
