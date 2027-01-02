import AppKit
import SwiftUI

public struct MonthGridView: View {
    @Bindable var store: AppStore
    @LocalState private var hoveredDate: Date? = nil

    public init(store: AppStore) {
        self.store = store
    }

    private var weekdayTitles: [String] {
        store.settings.weekdaySymbolStyle.symbols(
            firstWeekday: store.settings.firstWeekday,
            language: store.settings.resolvedLanguage
        )
    }

    public var body: some View {
        let dotColorsByDay = store.eventDotColorsByDay
        let weeks = store.monthWeeks
        let s = store.settings.strings

        VStack(spacing: 3) {
            HStack(spacing: 0) {
                if store.settings.showGridWeekNumbers {
                    Text(s.weekColumnHeader)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.tertiary)
                        .frame(width: 24)
                }

                ForEach(Array(weekdayTitles.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol)
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.vertical, 4)

            ForEach(Array(weeks.enumerated()), id: \.offset) { _, week in
                HStack(spacing: 0) {
                    if store.settings.showGridWeekNumbers, let firstDay = week.first {
                        Text("\(firstDay.isoWeekNumber)")
                            .font(.system(size: 9.5, weight: .medium, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.tertiary)
                            .frame(width: 24)
                    }

                    ForEach(week) { cell in
                        DayCellView(
                            cell: cell,
                            strings: s,
                            isToday: Calendar.current.isDateInToday(cell.date),
                            isSelected: Calendar.current.isDate(cell.date, inSameDayAs: store.selectedDate),
                            isHovered: hoveredDate == cell.date,
                            dotColors: dotColorsByDay[cell.date] ?? [],
                            onHoverChanged: { hovering in
                                if hovering {
                                    hoveredDate = cell.date
                                } else if hoveredDate == cell.date {
                                    hoveredDate = nil
                                }
                            },
                            onSelect: {
                                store.selectDate(cell.date)
                                if (NSApp.currentEvent?.clickCount ?? 1) >= 2 {
                                    store.openNewEventEditor(prefillFromQuickEntry: false)
                                }
                            },
                            onCreateNewEvent: {
                                store.selectDate(cell.date)
                                store.openNewEventEditor(prefillFromQuickEntry: false)
                            }
                        )
                    }
                }
            }
        }
    }
}

private struct DayCellView: View {
    let cell: DayAlmanacInfo
    let strings: L10nStrings
    let isToday: Bool
    let isSelected: Bool
    let isHovered: Bool
    let dotColors: [RGBColor]
    let onHoverChanged: (Bool) -> Void
    let onSelect: () -> Void
    let onCreateNewEvent: () -> Void

    var body: some View {
        Button(action: onSelect) {
            ZStack(alignment: .topTrailing) {
                VStack(spacing: 1) {
                    ZStack {
                        if isToday {
                            Circle()
                                .fill(RGBColor.coralAccent.swiftUIColor)
                                .frame(width: 36, height: 36)
                        } else if isSelected {
                            Circle()
                                .fill(RGBColor.coralAccent.swiftUIColor.opacity(0.22))
                                .frame(width: 36, height: 36)
                        } else if isHovered {
                            Circle()
                                .fill(Color.primary.opacity(0.07))
                                .frame(width: 36, height: 36)
                        }

                        VStack(spacing: 0.5) {
                            Text("\(cell.dayNumber)")
                                .font(.system(size: 14, weight: isToday || isSelected ? .semibold : .medium, design: .rounded))
                                .monospacedDigit()
                                .foregroundStyle(dayNumberForeground)

                            if !cell.subtitle.isEmpty {
                                Text(L10n.compactGridHolidayTitle(cell.subtitle))
                                    .font(.system(size: 9.2, weight: subtitleWeight))
                                    .foregroundStyle(subtitleForeground)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.66)
                            }
                        }
                        .frame(width: (isToday || isSelected) ? 35 : 45, height: 36)
                    }

                    HStack(spacing: 2.5) {
                        if dotColors.isEmpty {
                            Color.clear.frame(width: 4, height: 4)
                        } else {
                            ForEach(Array(dotColors.prefix(3).enumerated()), id: \.offset) { _, rgb in
                                Circle()
                                    .fill(rgb.swiftUIColor)
                                    .frame(width: 4, height: 4)
                            }
                        }
                    }
                    .frame(height: 5)
                    .opacity(cell.isCurrentMonth ? 0.92 : 0.35)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 1)

                if let badge = cell.statutoryBadge {
                    let badgeText = badge == .offDay ? strings.offDayBadge : strings.workDayBadge
                    let isCompact = badgeText.count <= 1
                    Text(badgeText)
                        .font(.system(size: isCompact ? 8 : 6.2, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .padding(.horizontal, isCompact ? 0 : 2.8)
                        .frame(minWidth: isCompact ? 13 : 16, minHeight: isCompact ? 13 : 11.5)
                        .background(
                            Capsule().fill(
                                badge == .offDay
                                    ? RGBColor.holidayGreen.swiftUIColor
                                    : RGBColor.workdayAmber.swiftUIColor
                            )
                        )
                        .offset(x: isCompact ? -2 : 1, y: isCompact ? 0 : -1.5)
                        .opacity(cell.isCurrentMonth ? 1.0 : 0.45)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover(perform: onHoverChanged)
        .contextMenu {
            Button(strings.createEventOnDayMenu) {
                onCreateNewEvent()
            }
        }
    }

    private var dayNumberForeground: Color {
        if isToday { return .white }
        if !cell.isCurrentMonth { return .secondary.opacity(0.45) }
        return .primary
    }

    private var subtitleWeight: Font.Weight {
        switch cell.subtitleKind {
        case .festival, .solarTerm, .lunarMonthStart:
            return .medium
        case .lunarDay:
            return .regular
        }
    }

    private var subtitleForeground: Color {
        if isToday { return .white.opacity(0.95) }
        if !cell.isCurrentMonth { return .secondary.opacity(0.4) }
        switch cell.subtitleKind {
        case .festival:
            return RGBColor.coralAccent.swiftUIColor
        case .solarTerm:
            return Color(red: 0.18, green: 0.62, blue: 0.44)
        case .lunarMonthStart:
            return .primary.opacity(0.78)
        case .lunarDay:
            return .secondary
        }
    }
}
