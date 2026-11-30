import WidgetKit
import SwiftUI
import ActivityKit

@main
struct ChickBundle: WidgetBundle {
    var body: some Widget { ChickLive() }
}

struct ChickLive: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ChickAttributes.self) { ctx in
            // Kilit ekranı
            HStack(spacing: 12) {
                ChickImage(mood: ctx.state.mood).frame(width: 48, height: 48)
                VStack(alignment: .leading) {
                    Text("\(ctx.state.total) / \(ctx.state.goal) ml").bold()
                    ProgressView(value: p(ctx.state)).tint(.cyan)
                }
                AddButton()
            }
            .padding()
        } dynamicIsland: { ctx in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    ChickImage(mood: ctx.state.mood).frame(width: 48, height: 48)
                }
                DynamicIslandExpandedRegion(.trailing) { AddButton() }
                DynamicIslandExpandedRegion(.bottom) {
                    ProgressView(value: p(ctx.state)) {
                        Text("\(ctx.state.total) / \(ctx.state.goal) ml")
                    }
                    .tint(.cyan)
                }
            } compactLeading: {
                ChickImage(mood: ctx.state.mood)
            } compactTrailing: {
                Text("%\(Int(p(ctx.state) * 100))").foregroundStyle(.cyan)
            } minimal: {
                ChickImage(mood: ctx.state.mood)
            }
        }
    }

    private func p(_ s: ChickAttributes.ContentState) -> Double {
        min(1, Double(s.total) / Double(max(s.goal, 1)))
    }
}

struct AddButton: View {
    var body: some View {
        Button(intent: AddWaterIntent()) {
            Image(systemName: "drop.fill")
        }
        .tint(.cyan)
    }
}
