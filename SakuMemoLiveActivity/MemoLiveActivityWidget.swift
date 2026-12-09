import ActivityKit
import SharedModel
import SwiftUI
import WidgetKit

@main
struct MemoLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: MemoActivityAttributes.self) { context in
            VStack(alignment: .leading, spacing: 8) {
                Label("サクメモ", systemImage: "pin.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                MemoActivityContent(state: context.state, lineLimit: 4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .widgetURL(context.attributes.detailURL)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.bottom) {
                    MemoActivityContent(state: context.state, lineLimit: 2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 4)
                }
            } compactLeading: {
                Image(systemName: "pin.fill")
                    .accessibilityLabel("サクメモ")
            } compactTrailing: {
                Text(context.state.text)
                    .font(.caption)
                    .lineLimit(1)
                    .frame(maxWidth: 64)
            } minimal: {
                Image(systemName: "pin.fill")
                    .accessibilityLabel("サクメモ")
            }
            .widgetURL(context.attributes.detailURL)
        }
    }
}

private struct MemoActivityContent: View {
    let state: MemoActivityAttributes.ContentState
    let lineLimit: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(state.text)
                .font(.headline)
                .lineLimit(lineLimit)

            if let dueDate = state.dueDate {
                Label {
                    Text(dueDate, format: .dateTime.month().day().hour().minute())
                } icon: {
                    Image(systemName: "calendar")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
    }
}
