import SwiftUI
import WidgetKit

struct Entry: TimelineEntry {
  let date = Date()
  let p: Plan
}
struct Source: TimelineProvider {
  func placeholder(in context: Context) -> Entry { Entry(p: Plan()) }
  func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
    completion(Entry(p: context.isPreview ? Plan() : Plan.read() ?? Plan()))
  }
  func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
    let e = Entry(p: Plan.read() ?? Plan())
    completion(Timeline(entries: [e], policy: .after(Date().addingTimeInterval(3600))))
  }
}
struct Card: View {
  let p: Plan
  @Environment(\.widgetFamily) var size
  var body: some View {
    Face(p: p, compact: size == .systemSmall, large: size == .systemLarge)
      .privacySensitive()
      .containerBackground(for: .widget) { Face.background }
      .widgetURL(URL(string: "hyqfreedom://settings"))
  }
}
@main struct FreedomWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "FreedomPlan", provider: Source()) { Card(p: $0.p) }
      .configurationDisplayName(tr("FreedomGauge", "自由刻度")).description(
        tr(
          "Track cash runway, time to a career break and financial independence targets.",
          "查看现金可用月数、距离停工的时间和财务自由目标。")
      ).supportedFamilies([
        .systemSmall, .systemMedium, .systemLarge,
      ]).containerBackgroundRemovable(false)
  }
}
