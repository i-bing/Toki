import Foundation
import SwiftUI

public struct TokiWidgetSnapshotData: Sendable {
    public let now: Date
    public let language: ResolvedLanguage
    public let firstWeekday: Int
    public let showLunar: Bool
    public let use24Hour: Bool
    public let todayInfo: DayAlmanacInfo
    public let monthTitle: String
    public let weekdaySymbols: [String]
    public let monthWeeks: [[DayAlmanacInfo]]
    public let dotColorsByDay: [Date: [RGBColor]]
    public let upcomingItems: [AgendaItem]

    @MainActor
    public static func from(store: AppStore) -> TokiWidgetSnapshotData {
        let referenceNow = store.currentMinute
        let cal = Calendar.current
        let todayStart = cal.startOfDay(for: referenceNow)
        let lang = store.settings.resolvedLanguage
        let firstWeekday = store.settings.firstWeekday
        let showLunar = store.settings.showLunar
        let showHolidays = store.settings.showHolidaysAndSolarTerms
        let holidayRegion = store.settings.resolvedHolidayRegion

        let todayAlmanac = store.todayAlmanac

        let currentMonthAnchor = cal.date(
            from: cal.dateComponents([.year, .month], from: todayStart)
        ) ?? todayStart

        let cells: [DayAlmanacInfo]
        if cal.isDate(store.displayedMonth, equalTo: currentMonthAnchor, toGranularity: .month) && store.monthCells.count == 42 {
            cells = store.monthCells
        } else {
            let raw = store.almanac.monthGrid(
                for: currentMonthAnchor,
                firstWeekday: firstWeekday,
                showLunar: showLunar,
                showHolidaysAndTerms: showHolidays,
                language: lang,
                holidayRegion: holidayRegion
            )
            if showHolidays && !store.externalHolidaysByDay.isEmpty {
                cells = raw.map { cell in
                    cell.applyingExternalHoliday(
                        store.externalHolidaysByDay[cell.date],
                        showHolidays: showHolidays
                    )
                }
            } else {
                cells = raw
            }
        }

        let weeks = cells.count == 42
            ? stride(from: 0, to: 42, by: 7).map { Array(cells[$0..<($0 + 7)]) }
            : []

        let upcoming = AgendaItem.upcomingWidgetItems(
            from: store.windowItems,
            referenceNow: referenceNow,
            calendar: cal,
            limit: 5
        )

        return TokiWidgetSnapshotData(
            now: referenceNow,
            language: lang,
            firstWeekday: firstWeekday,
            showLunar: showLunar,
            use24Hour: store.settings.menuBarUse24Hour,
            todayInfo: todayAlmanac,
            monthTitle: L10n.formatMonthHeader(currentMonthAnchor, language: lang),
            weekdaySymbols: WeekdaySymbolStyle.shortChinese.symbols(firstWeekday: firstWeekday, language: lang),
            monthWeeks: weeks,
            dotColorsByDay: store.eventDotColorsByDay,
            upcomingItems: upcoming
        )
    }

    public static func buildStandalone(
        at now: Date = Date(),
        language: ResolvedLanguage = ResolvedLanguage.fromSystem(),
        firstWeekday: Int = 1,
        showLunar: Bool = true,
        showHolidays: Bool = true,
        holidayRegion: HolidayRegion = HolidayRegion.system.resolved,
        showEventDots: Bool = true,
        use24Hour: Bool = true,
        items: [AgendaItem] = []
    ) -> TokiWidgetSnapshotData {
        let cal = Calendar.current
        let todayStart = cal.startOfDay(for: now)
        let engine = AlmanacEngine.shared
        let extHolidays = DayAlmanacInfo.extractExternalHolidays(
            from: items,
            activeRegion: holidayRegion,
            calendar: cal
        )

        let todayInfo = engine.dayInfo(
            for: todayStart,
            isCurrentMonth: true,
            showLunar: showLunar,
            showHolidaysAndTerms: showHolidays,
            language: language,
            holidayRegion: holidayRegion
        ).applyingExternalHoliday(
            extHolidays[todayStart],
            showHolidays: showHolidays
        )

        let monthAnchor = cal.date(from: cal.dateComponents([.year, .month], from: todayStart)) ?? todayStart
        let rawCells = engine.monthGrid(
            for: monthAnchor,
            firstWeekday: firstWeekday,
            showLunar: showLunar,
            showHolidaysAndTerms: showHolidays,
            language: language,
            holidayRegion: holidayRegion
        )
        let cells = rawCells.map { cell in
            cell.applyingExternalHoliday(
                extHolidays[cell.date],
                showHolidays: showHolidays
            )
        }
        let weeks = cells.count == 42
            ? stride(from: 0, to: 42, by: 7).map { Array(cells[$0..<($0 + 7)]) }
            : []

        let dots = AgendaItem.extractEventDotColors(
            from: items,
            showEventDots: showEventDots,
            calendar: cal
        )
        let upcoming = AgendaItem.upcomingWidgetItems(
            from: items,
            referenceNow: now,
            calendar: cal,
            limit: 5
        )

        return TokiWidgetSnapshotData(
            now: now,
            language: language,
            firstWeekday: firstWeekday,
            showLunar: showLunar,
            use24Hour: use24Hour,
            todayInfo: todayInfo,
            monthTitle: L10n.formatMonthHeader(monthAnchor, language: language),
            weekdaySymbols: WeekdaySymbolStyle.shortChinese.symbols(firstWeekday: firstWeekday, language: language),
            monthWeeks: weeks,
            dotColorsByDay: dots,
            upcomingItems: upcoming
        )
    }
}

public struct TokiDesktopWidgetView: View {
    public let data: TokiWidgetSnapshotData
    public let size: TokiWidgetSize
    public let includeCardChrome: Bool
    public let settings: AppSettings?
    public let onOpenMainPanel: (() -> Void)?
    public let onJoinMeeting: ((DetectedMeeting) -> Void)?

    @Environment(\.colorScheme) private var colorScheme

    public init(
        data: TokiWidgetSnapshotData,
        size: TokiWidgetSize,
        includeCardChrome: Bool = true,
        settings: AppSettings? = nil,
        onOpenMainPanel: (() -> Void)? = nil,
        onJoinMeeting: ((DetectedMeeting) -> Void)? = nil
    ) {
        self.data = data
        self.size = size
        self.includeCardChrome = includeCardChrome
        self.settings = settings
        self.onOpenMainPanel = onOpenMainPanel
        self.onJoinMeeting = onJoinMeeting
    }

    private var s: L10nStrings {
        L10n.strings(for: data.language)
    }

    public var body: some View {
        let core = widgetBody
            .frame(width: size.pointSize.width, height: size.pointSize.height)
            .environment(\.locale, data.language.locale)

        if includeCardChrome {
            core
                .background {
                    if let settings, settings.windowTranslucent && settings.popoverMaterial != .opaque {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(settings.popoverMaterial.swiftUIMaterial)
                    } else {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(Color(nsColor: .windowBackgroundColor))
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(
                            colorScheme == .dark ? Color.white.opacity(0.15) : Color.black.opacity(0.09),
                            lineWidth: 0.8
                        )
                )
        } else {
            core
        }
    }

    @ViewBuilder
    private var widgetBody: some View {
        switch size {
        case .small:
            smallLayout
        case .medium:
            mediumLayout
        case .large:
            largeLayout
        }
    }

    // MARK: - Small Widget (170x170)

    private var smallLayout: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center) {
                Text(weekdayHeaderString)
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundStyle(RGBColor.coralAccent.swiftUIColor)
                    .textCase(.uppercase)
                Spacer()
                if let badge = data.todayInfo.statutoryBadge {
                    statutoryPill(badge)
                }
            }

            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("\(data.todayInfo.dayNumber)")
                    .font(.system(size: 38, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.primary)

                VStack(alignment: .leading, spacing: 1) {
                    if !data.todayInfo.subtitle.isEmpty && data.todayInfo.subtitleKind == .festival {
                        Text(data.todayInfo.subtitle)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(RGBColor.coralAccent.swiftUIColor)
                            .lineLimit(1)
                    } else if data.showLunar && data.language.isChineseFamily {
                        Text(data.todayInfo.lunarFullText)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            }

            Spacer(minLength: 2)

            if let next = data.upcomingItems.first {
                compactEventRow(next)
            } else {
                Text(L10n.formatEmptyAgenda(days: 1, language: data.language))
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(14)
        .contentShape(Rectangle())
        .onTapGesture {
            onOpenMainPanel?()
        }
    }

    // MARK: - Medium Widget (356x170)

    private var mediumLayout: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(weekdayHeaderString)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(RGBColor.coralAccent.swiftUIColor)
                        .textCase(.uppercase)
                    Spacer()
                    if let badge = data.todayInfo.statutoryBadge {
                        statutoryPill(badge)
                    }
                }

                Text("\(data.todayInfo.dayNumber)")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.primary)

                if data.showLunar && data.language.isChineseFamily {
                    Text("\(data.todayInfo.ganZhiZodiacYear) · \(data.todayInfo.lunarFullText)")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                } else {
                    Text(data.monthTitle)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                let mediumHolidayOrTerm = data.todayInfo.festivalName
                    ?? (data.todayInfo.subtitleKind == .solarTerm ? data.todayInfo.subtitle : nil)
                if let fest = mediumHolidayOrTerm {
                    Text(fest)
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundStyle(RGBColor.coralAccent.swiftUIColor)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)
            }
            .frame(width: 122, alignment: .leading)

            Divider().opacity(0.45)

            VStack(alignment: .leading, spacing: 6) {
                if data.upcomingItems.isEmpty {
                    Spacer()
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle")
                            .font(.system(size: 13))
                            .foregroundStyle(.tertiary)
                        Text(L10n.formatEmptyAgenda(days: 1, language: data.language))
                            .font(.system(size: 11.5))
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                    Spacer()
                } else {
                    ForEach(data.upcomingItems.prefix(3)) { item in
                        compactEventRow(item)
                    }
                    Spacer(minLength: 0)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(14)
        .contentShape(Rectangle())
        .onTapGesture {
            onOpenMainPanel?()
        }
    }

    // MARK: - Large Widget (356x372)

    private var largeLayout: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 6) {
                Text(data.monthTitle)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                if let badge = data.todayInfo.statutoryBadge {
                    statutoryPill(badge)
                }

                if let fest = data.todayInfo.festivalName, !fest.isEmpty {
                    Text(fest)
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundStyle(RGBColor.coralAccent.swiftUIColor)
                        .lineLimit(1)
                }

                Spacer(minLength: 2)

                if data.showLunar && data.language.isChineseFamily {
                    Text(data.todayInfo.lunarFullText)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            miniMonthGrid

            Divider().opacity(0.45)

            VStack(alignment: .leading, spacing: 5) {
                if data.upcomingItems.isEmpty {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle")
                            .font(.system(size: 12.5))
                            .foregroundStyle(.tertiary)
                        Text(L10n.formatEmptyAgenda(days: 2, language: data.language))
                            .font(.system(size: 11.5))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    .padding(.top, 6)
                } else {
                    ForEach(data.upcomingItems.prefix(3)) { item in
                        compactEventRow(item)
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .contentShape(Rectangle())
        .onTapGesture {
            onOpenMainPanel?()
        }
    }

    private var miniMonthGrid: some View {
        let cal = Calendar.current
        return VStack(spacing: 2) {
            HStack(spacing: 0) {
                ForEach(Array(data.weekdaySymbols.enumerated()), id: \.offset) { _, sym in
                    Text(sym)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.bottom, 2)

            ForEach(Array(data.monthWeeks.enumerated()), id: \.offset) { _, week in
                HStack(spacing: 0) {
                    ForEach(week) { cell in
                        let isToday = cal.isDate(cell.date, inSameDayAs: data.now)
                        let hasDots = !(data.dotColorsByDay[cell.date] ?? []).isEmpty
                        VStack(spacing: 0.5) {
                            ZStack {
                                if isToday {
                                    Circle()
                                        .fill(RGBColor.coralAccent.swiftUIColor)
                                        .frame(width: 24, height: 24)
                                }
                                Text("\(cell.dayNumber)")
                                    .font(.system(size: 11.5, weight: (isToday || cell.statutoryBadge == .offDay) ? .bold : .medium, design: .rounded))
                                    .monospacedDigit()
                                    .foregroundStyle(
                                        isToday
                                            ? .white
                                            : (!cell.isCurrentMonth
                                                ? .secondary.opacity(0.4)
                                                : (cell.statutoryBadge == .offDay
                                                    ? RGBColor.holidayGreen.swiftUIColor
                                                    : .primary))
                                    )
                            }
                            .frame(height: 24)

                            Circle()
                                .fill(hasDots ? RGBColor.coralAccent.swiftUIColor : Color.clear)
                                .frame(width: 3.5, height: 3.5)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }

    private func compactEventRow(_ item: AgendaItem) -> some View {
        HStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 1.5)
                .fill(item.color.swiftUIColor)
                .frame(width: 3, height: 26)

            VStack(alignment: .leading, spacing: 1) {
                Text(item.title)
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Text(itemTimeSubtitle(item))
                    .font(.system(size: 10))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 2)

            if let meeting = item.meeting, let onJoinMeeting {
                Button {
                    onJoinMeeting(meeting)
                } label: {
                    Image(systemName: meeting.service.symbolName)
                        .font(.system(size: 9.5, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 20, height: 20)
                        .background(RGBColor.coralAccent.swiftUIColor, in: Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(item.color.swiftUIColor.opacity(0.13), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
    }

    private func statutoryPill(_ badge: StatutoryBadge) -> some View {
        Text(badge == .offDay ? s.offDayBadge : s.workDayBadge)
            .font(.system(size: 9, weight: .bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 5)
            .padding(.vertical, 1.5)
            .background(
                badge == .offDay ? RGBColor.holidayGreen.swiftUIColor : RGBColor.workdayAmber.swiftUIColor,
                in: Capsule()
            )
    }

    private var weekdayHeaderString: String {
        L10n.formatClockWeekdayFull(data.now, locale: data.language.locale)
    }

    private func itemTimeSubtitle(_ item: AgendaItem) -> String {
        let isToday = Calendar.current.isDate(item.startDate, inSameDayAs: data.now)
        let dayPrefix = isToday ? nil : L10n.formatShortMonthDay(item.startDate, language: data.language)
        let timePart: String
        if item.isAllDay {
            timePart = s.allDay
        } else {
            timePart = L10n.formatClockTime(
                item.startDate,
                use24Hour: data.use24Hour,
                showAMPM: !data.use24Hour,
                showSeconds: false,
                locale: data.language.locale
            )
        }
        if let dayPrefix {
            return "\(dayPrefix) · \(timePart)"
        }
        return timePart
    }
}
