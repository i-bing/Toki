import Foundation
import SwiftUI
import TokiKit
import WidgetKit

struct TokiWidgetEntry: TimelineEntry {
    let date: Date
    let snapshot: TokiWidgetSnapshotData
}

struct TokiTimelineProvider: TimelineProvider {
    private static let sharedEventService = EventKitService()

    func placeholder(in context: Context) -> TokiWidgetEntry {
        TokiWidgetEntry(
            date: Date(),
            snapshot: TokiWidgetSnapshotData.buildStandalone()
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (TokiWidgetEntry) -> Void) {
        completion(loadEntrySync(at: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TokiWidgetEntry>) -> Void) {
        let now = Date()
        let entry = loadEntrySync(at: now)
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 15, to: now)
            ?? now.addingTimeInterval(900)
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }

    private func loadEntrySync(at now: Date) -> TokiWidgetEntry {
        let prefs = WidgetPreferencesSnapshot.load()

        let cal = Calendar.current
        let todayStart = cal.startOfDay(for: now)
        let monthStart = cal.date(from: cal.dateComponents([.year, .month], from: todayStart)) ?? todayStart
        let gridWindowStart = cal.date(byAdding: .day, value: -7, to: monthStart) ?? monthStart
        let gridWindowEnd = cal.date(byAdding: .day, value: 42, to: monthStart) ?? todayStart.addingTimeInterval(35 * 86_400)
        let fetchStart = min(gridWindowStart, todayStart)
        let fetchEnd = max(gridWindowEnd, todayStart.addingTimeInterval(7 * 86_400))

        let items = Self.sharedEventService.fetchEventsSync(
            from: fetchStart,
            to: fetchEnd,
            hiddenCalendarIDs: prefs.hiddenCalendarIDs,
            language: prefs.language
        )

        let snapshot = TokiWidgetSnapshotData.buildStandalone(
            at: now,
            language: prefs.language,
            firstWeekday: prefs.firstWeekday,
            showLunar: prefs.showLunar,
            showHolidays: prefs.showHolidaysAndSolarTerms,
            holidayRegion: prefs.holidayRegion,
            showEventDots: prefs.showEventDots,
            use24Hour: prefs.use24Hour,
            items: items
        )
        return TokiWidgetEntry(date: now, snapshot: snapshot)
    }
}

struct TokiWidgetEntryView: View {
    let entry: TokiWidgetEntry
    @Environment(\.widgetFamily) private var family

    private var mappedSize: TokiWidgetSize {
        switch family {
        case .systemSmall: return .small
        case .systemMedium: return .medium
        default: return .large
        }
    }

    var body: some View {
        TokiDesktopWidgetView(
            data: entry.snapshot,
            size: mappedSize,
            includeCardChrome: false
        )
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct TokiSystemWidget: Widget {
    let kind: String = "com.yun.toki.widget"

    private var localizedDescription: String {
        let prefs = WidgetPreferencesSnapshot.load()
        return L10n.strings(for: prefs.language).widgetDescription
    }

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TokiTimelineProvider()) { entry in
            TokiWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Toki")
        .description(localizedDescription)
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}

@main
struct TokiWidgetBundle: WidgetBundle {
    var body: some Widget {
        TokiSystemWidget()
    }
}
