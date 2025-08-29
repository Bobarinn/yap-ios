import WidgetKit
import SwiftUI
import ActivityKit

struct SessionLiveActivity: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: SessionAttributes.self) { context in
      // Lock Screen / Expanded on StandBy
      HStack {
        VStack(alignment: .leading) {
          Text(context.attributes.roomName).font(.headline)
          Text("\(context.state.status) • \(context.state.scenario)")
            .font(.subheadline).foregroundStyle(.secondary)
        }
        Spacer()
        Text(timeString(context.state.elapsedSeconds)).monospacedDigit()
      }
      .padding()
    } dynamicIsland: { context in
      DynamicIsland {
        // Expanded
        DynamicIslandExpandedRegion(.leading) {
          Label(context.state.status, systemImage: "waveform")
        }
        DynamicIslandExpandedRegion(.trailing) {
          Text(timeString(context.state.elapsedSeconds)).monospacedDigit()
        }
        DynamicIslandExpandedRegion(.bottom) {
          Text(context.state.scenario)
            .font(.footnote)
        }
      } compactLeading: {
        Image(systemName: "waveform")
      } compactTrailing: {
        Text(shortTime(context.state.elapsedSeconds))
          .font(.caption2).monospacedDigit()
      } minimal: {
        Image(systemName: "waveform")
      }
    }
  }
}

private func timeString(_ s: Int) -> String {
  let m = s / 60, r = s % 60
  return String(format: "%d:%02d", m, r)
}

private func shortTime(_ s: Int) -> String {
  let m = s / 60
  return "\(m)m"
}

@main
struct XophieWidgetExtensionBundle: WidgetBundle {
  var body: some Widget {
    SessionLiveActivity()
  }
}
