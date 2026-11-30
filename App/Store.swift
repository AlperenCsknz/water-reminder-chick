import Foundation
import ActivityKit

/// Tüm veri: UserDefaults. Günlük toplam "day-yyyy-MM-dd" anahtarında.
@MainActor
final class Store: ObservableObject {
    static let shared = Store()
    private let d = UserDefaults.standard
    var onAdd: (() -> Void)?

    @Published var goal: Int { didSet { d.set(goal, forKey: "goal") } }
    @Published var cup: Int { didSet { d.set(cup, forKey: "cup") } }
    @Published var interval: Int { didSet { d.set(interval, forKey: "interval") } }
    @Published var snooze: Int { didSet { d.set(snooze, forKey: "snooze") } }
    @Published var quietStart: Int { didSet { d.set(quietStart, forKey: "quietStart") } }
    @Published var quietEnd: Int { didSet { d.set(quietEnd, forKey: "quietEnd") } }
    @Published var enabled: Bool { didSet { d.set(enabled, forKey: "enabled") } }
    @Published private(set) var today = 0
    @Published private(set) var lastDrink: Date?

    private init() {
        d.register(defaults: ["goal": 2000, "cup": 200, "interval": 60, "snooze": 10,
                              "quietStart": 23, "quietEnd": 8, "enabled": true])
        goal = d.integer(forKey: "goal")
        cup = d.integer(forKey: "cup")
        interval = d.integer(forKey: "interval")
        snooze = d.integer(forKey: "snooze")
        quietStart = d.integer(forKey: "quietStart")
        quietEnd = d.integer(forKey: "quietEnd")
        enabled = d.bool(forKey: "enabled")
        refresh()
    }

    static func key(_ date: Date = .now) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "day-%04d-%02d-%02d", c.year!, c.month!, c.day!)
    }

    func refresh() {
        today = d.integer(forKey: Self.key())
        lastDrink = d.object(forKey: "lastDrink") as? Date
    }

    func add(_ ml: Int) {
        refresh()
        today += ml
        lastDrink = .now
        d.set(today, forKey: Self.key())
        d.set(lastDrink, forKey: "lastDrink")
        onAdd?()
        Task { await LiveChick.update() }
    }

    func total(on date: Date) -> Int { d.integer(forKey: Self.key(date)) }

    func isQuiet(_ date: Date) -> Bool {
        let h = Calendar.current.component(.hour, from: date)
        if quietStart == quietEnd { return false }
        return quietStart < quietEnd ? (h >= quietStart && h < quietEnd)
                                     : (h >= quietStart || h < quietEnd)
    }

    var mood: Mood {
        if isQuiet(.now) { return .sleep }
        if today >= goal { return .happy }
        if let last = lastDrink, Date.now.timeIntervalSince(last) < Double(interval * 60) { return .idle }
        return .thirsty
    }

    var state: ChickAttributes.ContentState { .init(total: today, goal: goal, mood: mood) }
}

enum LiveChick {
    @MainActor static func start() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        if Activity<ChickAttributes>.activities.isEmpty {
            _ = try? Activity.request(attributes: ChickAttributes(),
                                      content: .init(state: Store.shared.state, staleDate: nil))
        } else {
            Task { await update() }
        }
    }

    static func update() async {
        let state = await Store.shared.state
        for a in Activity<ChickAttributes>.activities {
            await a.update(.init(state: state, staleDate: nil))
        }
    }
}
