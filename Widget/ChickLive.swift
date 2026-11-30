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
                Text(ctx.state.mood.emoji).font(.system(size: 40))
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
                    Text(ctx.state.mood.emoji).font(.system(size: 40))
                }
                DynamicIslandExpandedRegion(.trailing) { AddButton() }
                DynamicIslandExpandedRegion(.bottom) {
                    ProgressView(value: p(ctx.state)) {
                        Text("\(ctx.state.total) / \(ctx.state.goal) ml")
                    }
                    .tint(.cyan)
                }
            } compactLeading: {
                Text(ctx.state.mood.emoji)
            } compactTrailing: {
                Text("%\(Int(p(ctx.state) * 100))").foregroundStyle(.cyan)
            } minimal: {
                Text(ctx.state.mood.emoji)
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
