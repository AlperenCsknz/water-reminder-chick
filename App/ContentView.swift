import SwiftUI

struct ContentView: View {
    @EnvironmentObject var s: Store
    @Environment(\.scenePhase) private var phase
    @State private var showSettings = false

    private var progress: Double { min(1, Double(s.today) / Double(max(s.goal, 1))) }

    var body: some View {
        NavigationStack {
            VStack(spacing: 28) {
                Spacer()
                ChickImage(mood: s.mood)
                    .frame(width: 192, height: 192)
                    .id(s.mood)
                    .transition(.scale.combined(with: .opacity))
                Text(message).font(.headline).foregroundStyle(.secondary)

                ProgressView(value: progress).tint(.cyan).padding(.horizontal, 40)
                Text("\(s.today) / \(s.goal) ml").font(.title2.monospacedDigit().bold())

                HStack {
                    ForEach([100, 200, 300, 500], id: \.self) { ml in
                        Button("+\(ml)") { withAnimation(.spring) { s.add(ml) } }
                            .buttonStyle(.borderedProminent).tint(.cyan)
                    }
                }
                Spacer()
            }
            .animation(.spring, value: s.mood)
            .toolbar {
                Button { showSettings = true } label: { Image(systemName: "gearshape") }
            }
            .sheet(isPresented: $showSettings, onDismiss: Notifier.shared.reschedule) { SettingsView() }
        }
        .onChange(of: phase, initial: true) {
            guard phase == .active else { return }
            s.refresh()
            Notifier.shared.reschedule()
            LiveChick.start()
        }
    }

    private var message: String {
        switch s.mood {
        case .idle: "Her şey yolunda"
        case .thirsty: "Susadım... su içelim mi?"
        case .happy: "Hedef tamam! 🎉"
        case .sleep: "Zzz..."
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject var s: Store

    var body: some View {
        NavigationStack {
            Form {
                Section("Su") {
                    Stepper("Günlük hedef: \(s.goal) ml", value: $s.goal, in: 500...5000, step: 250)
                    Stepper("Bardak: \(s.cup) ml", value: $s.cup, in: 50...1000, step: 50)
                }
                Section("Hatırlatma") {
                    Toggle("Açık", isOn: $s.enabled)
                    Stepper("Her \(s.interval) dk", value: $s.interval, in: 15...240, step: 15)
                    Stepper("Ertele: \(s.snooze) dk", value: $s.snooze, in: 5...60, step: 5)
                }
                Section("Sessiz saatler") {
                    Stepper("Başlangıç: \(s.quietStart):00", value: $s.quietStart, in: 0...23)
                    Stepper("Bitiş: \(s.quietEnd):00", value: $s.quietEnd, in: 0...23)
                }
                Section("Son 7 gün") {
                    ForEach(0..<7, id: \.self) { i in
                        let day = Calendar.current.date(byAdding: .day, value: -i, to: .now)!
                        LabeledContent(day.formatted(.dateTime.weekday(.wide).day()),
                                       value: "\(s.total(on: day)) ml")
                    }
                }
            }
            .navigationTitle("Ayarlar")
        }
    }
}
