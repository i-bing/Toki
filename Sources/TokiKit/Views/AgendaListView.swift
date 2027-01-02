import AppKit
import SwiftUI

public struct AgendaListView: View {
    @Bindable var store: AppStore
    @LocalState private var hoveredItemID: String? = nil

    public static let stableSectionHeight: CGFloat = 200

    public init(store: AppStore) {
        self.store = store
    }

    private var lang: ResolvedLanguage {
        store.settings.resolvedLanguage
    }

    private var s: L10nStrings {
        store.settings.strings
    }

    public var body: some View {
        let sections = store.agendaSections

        Group {
            if sections.isEmpty {
                emptyStateView
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            } else {
                ScrollView(.vertical, showsIndicators: true) {
                    sectionsStack(sections)
                }
            }
        }
        .frame(height: Self.stableSectionHeight)
    }

    private func sectionsStack(_ sections: [AgendaDaySection]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(sections) { section in
                VStack(alignment: .leading, spacing: 6) {
                    daySectionHeader(section.dayInfo)
                    ForEach(section.items) { item in
                        AgendaRowCard(
                            item: item,
                            language: lang,
                            strings: s,
                            isOngoing: item.isOngoing(at: store.currentMinute),
                            isSelectedForDetail: store.activeDetailItem?.id == item.id,
                            isHovered: hoveredItemID == item.id,
                            onHoverChanged: { hovering in
                                if hovering {
                                    hoveredItemID = item.id
                                } else if hoveredItemID == item.id {
                                    hoveredItemID = nil
                                }
                            },
                            onTapCard: {
                                store.activeDetailItem = item
                                store.onShowItemDetailPopover?(item)
                            },
                            onToggleReminder: {
                                Task { await store.toggleReminder(item) }
                            },
                            onJoinMeeting: { meeting in
                                store.joinMeeting(meeting)
                            }
                        )
                    }
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func daySectionHeader(_ info: DayAlmanacInfo) -> some View {
        HStack(spacing: 6) {
            Text(
                L10n.formatAgendaSectionDate(
                    info.date,
                    isoWeek: info.isoWeekNumber,
                    showWeek: store.settings.showAgendaWeekNumber,
                    language: lang
                )
            )
            .font(.system(size: 11, weight: .medium))
            .foregroundStyle(.secondary)
            .lineLimit(1)

            if let badge = info.statutoryBadge {
                Text(badge == .offDay ? s.offDayBadge : s.workDayBadge)
                    .font(.system(size: 8.5, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 4.5)
                    .padding(.vertical, 1)
                    .background(
                        badge == .offDay ? RGBColor.holidayGreen.swiftUIColor : RGBColor.workdayAmber.swiftUIColor,
                        in: Capsule()
                    )
            }

            if let fest = info.festivalName, !fest.isEmpty {
                Text(fest)
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(RGBColor.coralAccent.swiftUIColor)
                    .lineLimit(1)
            }

            Spacer(minLength: 4)

            if store.settings.showLunar {
                Text("\(info.ganZhiZodiacYear) \(info.lunarFullText)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 2)
    }

    private var emptyStateView: some View {
        let info = store.selectedDayAlmanac
        return VStack(spacing: 6) {
            daySectionHeader(info)
            HStack(spacing: 8) {
                Image(systemName: "checkmark.circle")
                    .font(.system(size: 13))
                    .foregroundStyle(.tertiary)
                Text(L10n.formatEmptyAgenda(days: store.settings.agendaDaysCount, language: lang))
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.84)
                Spacer()
                Button {
                    store.isQuickEntryVisible = true
                } label: {
                    Text(s.create)
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(RGBColor.coralAccent.swiftUIColor)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 4)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }
}

@MainActor
private enum SharedTimeFormatters {
    static let hourMinute: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f
    }()

    static let yearMonthDay: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy/M/d"
        return f
    }()
}

private struct AgendaRowCard: View {
    let item: AgendaItem
    let language: ResolvedLanguage
    let strings: L10nStrings
    let isOngoing: Bool
    let isSelectedForDetail: Bool
    let isHovered: Bool
    let onHoverChanged: (Bool) -> Void
    let onTapCard: () -> Void
    let onToggleReminder: () -> Void
    let onJoinMeeting: (DetectedMeeting) -> Void

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let durText = item.localizedDurationText(in: language)
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(timeHeaderText)
                    .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(item.isCompletedReminder ? .tertiary : .primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                if !durText.isEmpty {
                    Text(durText)
                        .font(.system(size: 10.5))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .frame(width: 48, alignment: .leading)

            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(item.color.swiftUIColor)
                    .frame(width: 3.5)
                    .padding(.vertical, 5)

                if item.isReminder {
                    Button(action: onToggleReminder) {
                        Image(systemName: item.isCompletedReminder ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(item.color.swiftUIColor)
                            .frame(width: 20, height: 20)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 5) {
                        Text(item.title)
                            .font(.system(size: 12.5, weight: .semibold))
                            .strikethrough(item.isCompletedReminder)
                            .foregroundStyle(item.isCompletedReminder ? .secondary : .primary)
                            .lineLimit(1)

                        if item.isRecurring {
                            Image(systemName: "arrow.2.squarepath")
                                .font(.system(size: 9.5, weight: .semibold))
                                .foregroundStyle(.secondary)
                        }

                        if isOngoing {
                            Text(strings.ongoing)
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1)
                                .background(RGBColor.coralAccent.swiftUIColor, in: Capsule())
                        }
                    }

                    Text(subtitleLine)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 4)

                if let meeting = item.meeting {
                    Button {
                        onJoinMeeting(meeting)
                    } label: {
                        HStack(spacing: 3) {
                            Image(systemName: meeting.service.symbolName)
                                .font(.system(size: 9.5, weight: .semibold))
                            Text(strings.join)
                                .font(.system(size: 10.5, weight: .semibold))
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3.5)
                        .background(RGBColor.coralAccent.swiftUIColor, in: RoundedRectangle(cornerRadius: 5, style: .continuous))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help("\(strings.join) \(L10n.meetingServiceName(meeting.service, language: language))")
                }
            }
            .padding(.trailing, 9)
            .padding(.leading, 6)
            .padding(.vertical, 6)
            .frame(minHeight: 44)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(
                        item.color.swiftUIColor.opacity(
                            colorScheme == .dark
                                ? (isHovered || isSelectedForDetail ? 0.30 : 0.21)
                                : (isHovered || isSelectedForDetail ? 0.22 : 0.14)
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(
                        isSelectedForDetail ? item.color.swiftUIColor.opacity(0.65) : Color.clear,
                        lineWidth: 1
                    )
            )
        }
        .contentShape(Rectangle())
        .onTapGesture {
            onTapCard()
        }
        .onHover(perform: onHoverChanged)
    }

    private var timeHeaderText: String {
        if item.isAllDay { return strings.allDay }
        return SharedTimeFormatters.hourMinute.string(from: item.startDate)
    }

    private var subtitleLine: String {
        if let meeting = item.meeting {
            return L10n.meetingServiceName(meeting.service, language: language)
        }
        if let loc = item.location, !loc.isEmpty {
            return loc
        }
        return item.calendarTitle
    }
}

// MARK: - Secondary Side Floating Card for Event Details

public struct EventDetailPopoverView: View {
    @Bindable var store: AppStore
    let item: AgendaItem
    let onDismiss: () -> Void

    @LocalState private var isConfirmingDelete: Bool = false

    public init(store: AppStore, item: AgendaItem, onDismiss: @escaping () -> Void) {
        self.store = store
        self.item = item
        self.onDismiss = onDismiss
    }

    private var lang: ResolvedLanguage {
        store.settings.resolvedLanguage
    }

    private var s: L10nStrings {
        store.settings.strings
    }

    public var body: some View {
        FloatingCardSurface(settings: store.settings) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 8) {
                    Text(item.title)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer(minLength: 4)

                    Menu {
                        Button(s.edit) {
                            onDismiss()
                            store.openEditWindow(for: item)
                        }

                        Menu(s.quickAlertMenu) {
                            Button(s.alertNone) { Task { await store.setQuickAlert(for: item, minutesBefore: nil) } }
                            Button(s.alertAtTime) { Task { await store.setQuickAlert(for: item, minutesBefore: 0) } }
                            Button(s.alert5m) { Task { await store.setQuickAlert(for: item, minutesBefore: 5) } }
                            Button(s.alert15m) { Task { await store.setQuickAlert(for: item, minutesBefore: 15) } }
                            Button(s.alert30m) { Task { await store.setQuickAlert(for: item, minutesBefore: 30) } }
                            Button(s.alert1h) { Task { await store.setQuickAlert(for: item, minutesBefore: 60) } }
                        }

                        Button(s.copySummaryMenu) {
                            let summary = "\(item.title)\n\(formattedDateTimeInterval)"
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString(summary, forType: .string)
                        }

                        Divider()

                        Button(s.delete, role: .destructive) {
                            if item.isRecurring && !item.isReminder {
                                isConfirmingDelete = true
                            } else {
                                Task {
                                    await store.deleteAgendaItem(item, scope: .singleOccurrence)
                                    onDismiss()
                                }
                            }
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .frame(width: 24, height: 22)
                            .contentShape(Rectangle())
                    }
                    .menuStyle(.borderlessButton)
                    .menuIndicator(.hidden)
                    .fixedSize()

                    Button {
                        onDismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.tertiary)
                            .frame(width: 22, height: 22)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }

                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Image(systemName: "clock")
                            .font(.system(size: 11.5))
                            .foregroundStyle(.secondary)
                        Text(formattedDateTimeInterval)
                            .font(.system(size: 12))
                            .monospacedDigit()
                            .foregroundStyle(.secondary)

                        if item.isRecurring {
                            HStack(spacing: 2) {
                                Image(systemName: "arrow.2.squarepath")
                                    .font(.system(size: 10))
                                if item.recurrenceOption != .none && item.recurrenceOption != .customPreserved {
                                    Text(L10n.recurrenceLabel(item.recurrenceOption, language: lang))
                                        .font(.system(size: 11))
                                }
                            }
                            .foregroundStyle(.tertiary)
                        }
                    }

                    if let meeting = item.meeting {
                        HStack(spacing: 6) {
                            Image(systemName: meeting.service.symbolName)
                                .font(.system(size: 11.5))
                                .foregroundStyle(.secondary)
                            Text(L10n.meetingServiceName(meeting.service, language: lang))
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)

                            Spacer()

                            Button {
                                store.joinMeeting(meeting)
                            } label: {
                                Text(s.join)
                                    .font(.system(size: 11.5, weight: .bold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 3.5)
                                    .background(
                                        RGBColor.coralAccent.swiftUIColor,
                                        in: RoundedRectangle(cornerRadius: 5, style: .continuous)
                                    )
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    if let physicalLocation = MeetingLinkDetector.cleanPhysicalLocation(from: item.location) {
                        Button {
                            store.openLocationInMaps(physicalLocation)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "location")
                                    .font(.system(size: 11.5))
                                    .foregroundStyle(.secondary)
                                Text(physicalLocation)
                                    .font(.system(size: 12))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)

                                Spacer(minLength: 4)

                                HStack(spacing: 2) {
                                    Image(systemName: "map")
                                        .font(.system(size: 10, weight: .semibold))
                                    Text(s.openInMapsButton)
                                        .font(.system(size: 10.5, weight: .semibold))
                                }
                                .foregroundStyle(RGBColor.coralAccent.swiftUIColor)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2.5)
                                .background(
                                    RGBColor.coralAccent.swiftUIColor.opacity(0.13),
                                    in: Capsule()
                                )
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }

                    HStack(spacing: 6) {
                        Circle()
                            .fill(item.color.swiftUIColor)
                            .frame(width: 8, height: 8)
                        Text(item.calendarTitle)
                            .font(.system(size: 11.5))
                            .foregroundStyle(.secondary)

                        if let alertMins = item.alertMinutesBefore {
                            Text(L10n.formatAlertBadge(minutes: alertMins, language: lang))
                                .font(.system(size: 11))
                                .foregroundStyle(.tertiary)
                        }
                    }
                }

                if !item.attendees.isEmpty {
                    Divider().opacity(0.5)
                    VStack(alignment: .leading, spacing: 5) {
                        HStack(spacing: 5) {
                            Image(systemName: "person.2")
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                            Text("\(s.attendeesHeader) (\(item.attendees.count))")
                                .font(.system(size: 11.5, weight: .semibold))
                                .foregroundStyle(.secondary)
                            Spacer()
                        }

                        ScrollView(.vertical, showsIndicators: item.attendees.count > 4) {
                            VStack(alignment: .leading, spacing: 5) {
                                ForEach(item.attendees) { attendee in
                                    HStack(spacing: 6) {
                                        Image(systemName: attendee.status.symbolName)
                                            .font(.system(size: 11.5))
                                            .foregroundStyle(attendeeStatusColor(attendee.status))
                                            .help(L10n.attendeeStatusLabel(attendee.status, language: lang))

                                        Text(attendee.name)
                                            .font(.system(size: 12))
                                            .foregroundStyle(
                                                attendee.status == .declined ? .secondary : .primary
                                            )
                                            .strikethrough(attendee.status == .declined)
                                            .lineLimit(1)

                                        if attendee.isOrganizer {
                                            Text(s.organizerBadge)
                                                .font(.system(size: 9.5, weight: .semibold))
                                                .foregroundStyle(.secondary)
                                                .padding(.horizontal, 5)
                                                .padding(.vertical, 1)
                                                .background(Color.primary.opacity(0.07), in: Capsule())
                                        } else if attendee.isCurrentUser {
                                            Text(s.youBadge)
                                                .font(.system(size: 9.5, weight: .semibold))
                                                .foregroundStyle(RGBColor.coralAccent.swiftUIColor)
                                                .padding(.horizontal, 5)
                                                .padding(.vertical, 1)
                                                .background(RGBColor.coralAccent.swiftUIColor.opacity(0.13), in: Capsule())
                                        }

                                        Spacer(minLength: 2)

                                        Text(L10n.attendeeStatusLabel(attendee.status, language: lang))
                                            .font(.system(size: 10.5))
                                            .foregroundStyle(.tertiary)
                                            .lineLimit(1)
                                    }
                                }
                            }
                        }
                        .frame(maxHeight: 112)
                    }
                }

                if isConfirmingDelete {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(s.recurringDeletePrompt)
                            .font(.system(size: 11.5, weight: .medium))
                        HStack(spacing: 8) {
                            Button(s.deleteThisOnly) {
                                Task {
                                    await store.deleteAgendaItem(item, scope: .singleOccurrence)
                                    onDismiss()
                                }
                            }
                            .controlSize(.small)

                            Button(s.deleteAllFuture, role: .destructive) {
                                Task {
                                    await store.deleteAgendaItem(item, scope: .futureOccurrences)
                                    onDismiss()
                                }
                            }
                            .controlSize(.small)

                            Spacer()
                            Button(s.cancel) { isConfirmingDelete = false }
                                .controlSize(.small)
                        }
                    }
                    .padding(8)
                    .background(Color.red.opacity(0.1), in: RoundedRectangle(cornerRadius: 8))
                }

                if (item.notes?.isEmpty == false) || item.url != nil {
                    Divider().opacity(0.5)
                    ScrollView(.vertical, showsIndicators: true) {
                        VStack(alignment: .leading, spacing: 8) {
                            if let url = item.url {
                                Link(destination: url) {
                                    HStack(spacing: 4) {
                                        Image(systemName: "link")
                                        Text(url.absoluteString)
                                            .lineLimit(1)
                                    }
                                    .font(.system(size: 11.5))
                                }
                            }

                            if let notes = item.notes, !notes.isEmpty {
                                Text(notes)
                                    .font(.system(size: 12.5))
                                    .foregroundStyle(.primary.opacity(0.9))
                                    .textSelection(.enabled)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }
                    .frame(maxHeight: item.attendees.isEmpty ? 200 : 136)
                }
            }
            .padding(16)
            .frame(width: 300)
            .fixedSize(horizontal: true, vertical: true)
        }
        .environment(\.locale, lang.locale)
    }

    private var formattedDateTimeInterval: String {
        let dayPart = SharedTimeFormatters.yearMonthDay.string(from: item.startDate)
        if item.isAllDay {
            return "\(dayPart) · \(s.allDay)"
        }
        let st = SharedTimeFormatters.hourMinute.string(from: item.startDate)
        let et = SharedTimeFormatters.hourMinute.string(from: item.endDate)
        return "\(dayPart) \(st)-\(et)"
    }

    private func attendeeStatusColor(_ status: AttendeeResponseStatus) -> Color {
        switch status {
        case .accepted: return RGBColor.holidayGreen.swiftUIColor
        case .tentative: return RGBColor.workdayAmber.swiftUIColor
        case .declined: return RGBColor.coralAccent.swiftUIColor
        case .pending: return .secondary
        }
    }
}
