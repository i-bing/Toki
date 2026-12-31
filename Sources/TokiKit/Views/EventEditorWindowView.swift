import AppKit
import SwiftUI

public struct EventEditorWindowView: View {
    @Bindable var store: AppStore
    @LocalState private var draft: EventDraft
    @LocalState private var smartInput: String = ""
    @LocalState private var saveServiceError: EventKitServiceError? = nil
    @LocalState private var saveFallbackError: String? = nil
    let onClose: () -> Void

    public init(store: AppStore, initialDraft: EventDraft, onClose: @escaping () -> Void) {
        self.store = store
        self._draft = LocalState(initialValue: initialDraft)
        self.onClose = onClose
    }

    private var lang: ResolvedLanguage {
        store.settings.resolvedLanguage
    }

    private var s: L10nStrings {
        store.settings.strings
    }

    private var isEditingExisting: Bool {
        draft.editingEntityID != nil
    }

    private var writableCalendars: [CalendarSourceInfo] {
        store.calendarSources.filter {
            $0.isEditable && ($0.isReminderList == draft.isReminder)
        }
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if !isEditingExisting {
                Picker("", selection: $draft.isReminder) {
                    Text(s.eventSegment).tag(false)
                    Text(s.reminderSegment).tag(true)
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .onChange(of: draft.isReminder) { _, isRem in
                    let matching = store.calendarSources.filter {
                        $0.isEditable && ($0.isReminderList == isRem)
                    }
                    if draft.calendarID == nil || !matching.contains(where: { $0.id == draft.calendarID }) {
                        draft.calendarID = matching.first?.id
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                            .foregroundStyle(RGBColor.coralAccent.swiftUIColor)
                            .font(.system(size: 12))
                        TextField(s.smartFillPlaceholder, text: $smartInput)
                            .textFieldStyle(.plain)
                            .font(.system(size: 12))
                            .onChange(of: smartInput) { _, newValue in
                                applySmartParse(newValue)
                            }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(RGBColor.coralAccent.swiftUIColor.opacity(0.08))
                    )
                }
            }

            VStack(spacing: 0) {
                formRow(icon: "t.square") {
                    TextField(draft.isReminder ? s.reminderTitlePlaceholder : s.eventTitlePlaceholder, text: $draft.title)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13.5, weight: .medium))
                }

                Divider().padding(.leading, 34)

                formRow(icon: "location") {
                    TextField(s.locationOrLinkPlaceholder, text: $draft.location)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13))
                }

                Divider().padding(.leading, 34)

                HStack(spacing: 10) {
                    Toggle(s.allDay, isOn: $draft.isAllDay)
                        .toggleStyle(.checkbox)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                        .font(.system(size: 13))

                    Spacer()

                    if !writableCalendars.isEmpty {
                        Picker("", selection: Binding(
                            get: { draft.calendarID ?? writableCalendars.first?.id ?? "" },
                            set: { draft.calendarID = $0 }
                        )) {
                            ForEach(writableCalendars) { cal in
                                Text("● \(cal.title)")
                                    .tag(cal.id)
                            }
                        }
                        .labelsHidden()
                        .frame(maxWidth: 170)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)

                Divider().padding(.leading, 12)

                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        Image(systemName: "clock")
                            .foregroundStyle(RGBColor.coralAccent.swiftUIColor)
                            .frame(width: 18)
                        Text(draft.isReminder ? s.dueTimeLabel : s.startTimeLabel)
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                        Spacer()
                        DatePicker(
                            "",
                            selection: Binding(
                                get: { draft.startDate },
                                set: { newStart in
                                    let previousDuration = max(
                                        draft.endDate.timeIntervalSince(draft.startDate),
                                        Double(store.settings.defaultEventDurationMinutes * 60)
                                    )
                                    draft.startDate = newStart
                                    draft.endDate = newStart.addingTimeInterval(previousDuration)
                                    if let recEnd = draft.recurrenceEndDate, recEnd < newStart {
                                        draft.recurrenceEndDate = newStart
                                    }
                                }
                            ),
                            displayedComponents: draft.isAllDay ? [.date] : [.date, .hourAndMinute]
                        )
                        .labelsHidden()
                    }

                    if !draft.isReminder {
                        HStack(spacing: 8) {
                            Color.clear.frame(width: 18, height: 1)
                            Text(s.endTimeLabel)
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                            Spacer()
                            DatePicker(
                                "",
                                selection: $draft.endDate,
                                in: draft.startDate...,
                                displayedComponents: draft.isAllDay ? [.date] : [.date, .hourAndMinute]
                            )
                            .labelsHidden()
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)

                Divider().padding(.leading, 34)

                formRow(icon: "arrow.2.squarepath") {
                    Text(s.repeatLabel)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Picker("", selection: $draft.recurrenceOption) {
                        ForEach(EventRecurrenceRuleOption.selectableCases) { opt in
                            Text(L10n.recurrenceLabel(opt, language: lang)).tag(opt)
                        }
                        if draft.recurrenceOption == .customPreserved {
                            Text(L10n.recurrenceLabel(.customPreserved, language: lang))
                                .tag(EventRecurrenceRuleOption.customPreserved)
                        }
                    }
                    .labelsHidden()
                    .frame(maxWidth: 165)
                }

                if draft.recurrenceOption != .none && draft.recurrenceOption != .customPreserved {
                    Divider().padding(.leading, 34)

                    HStack(spacing: 8) {
                        Color.clear.frame(width: 18, height: 1)
                        Toggle(
                            s.endRepeatLabel,
                            isOn: Binding(
                                get: { draft.recurrenceEndDate != nil },
                                set: { enabled in
                                    if enabled {
                                        draft.recurrenceEndDate = Calendar.current.date(
                                            byAdding: .month,
                                            value: 1,
                                            to: draft.startDate
                                        ) ?? draft.startDate
                                    } else {
                                        draft.recurrenceEndDate = nil
                                    }
                                }
                            )
                        )
                        .toggleStyle(.checkbox)
                        .tint(RGBColor.coralAccent.swiftUIColor)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)

                        Spacer()

                        if draft.recurrenceEndDate != nil {
                            DatePicker(
                                "",
                                selection: Binding(
                                    get: { draft.recurrenceEndDate ?? draft.startDate },
                                    set: { draft.recurrenceEndDate = $0 }
                                ),
                                in: draft.startDate...,
                                displayedComponents: [.date]
                            )
                            .labelsHidden()
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                }

                Divider().padding(.leading, 34)

                formRow(icon: "bell") {
                    Picker("", selection: Binding(
                        get: { draft.alertMinutesBefore ?? -1 },
                        set: { draft.alertMinutesBefore = ($0 < 0 ? nil : $0) }
                    )) {
                        Text(s.alertNone).tag(-1)
                        Text(s.alertAtTime).tag(0)
                        Text(s.alert5m).tag(5)
                        Text(s.alert15m).tag(15)
                        Text(s.alert30m).tag(30)
                        Text(s.alert1h).tag(60)
                        Text(s.alert1d).tag(1440)
                    }
                    .labelsHidden()
                }

                Divider().padding(.leading, 34)

                formRow(icon: "link") {
                    TextField(s.urlPlaceholder, text: $draft.urlString)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12.5))
                }

                Divider().padding(.leading, 34)

                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "doc.text")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                        .frame(width: 18)
                        .padding(.top, 3)

                    TextEditor(text: $draft.notes)
                        .font(.system(size: 12.5))
                        .scrollContentBackground(.hidden)
                        .frame(height: 64)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color(nsColor: .controlBackgroundColor))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
                    )
            )

            if let err = saveServiceError?.message(in: store.settings.resolvedLanguage) ?? saveFallbackError {
                HStack(spacing: 8) {
                    Text(err)
                        .font(.system(size: 11.5))
                        .foregroundStyle(.red)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 4)
                    if let tccErr = saveServiceError, tccErr.isTCCPermissionError {
                        Button(s.openPrivacySettingsButton) {
                            store.openSystemPrivacySettings(forReminders: tccErr.isRemindersPermissionError)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                }
            }

            HStack {
                Text(s.eventKitSyncHint)
                    .font(.system(size: 11))
                    .foregroundStyle(.tertiary)
                Spacer()
            }

            Button {
                Task {
                    let ok = await store.saveEditorDraft(draft)
                    if ok {
                        saveServiceError = nil
                        saveFallbackError = nil
                        onClose()
                    } else {
                        saveServiceError = store.activeServiceError
                        saveFallbackError = store.statusBannerMessage
                    }
                }
            } label: {
                Text(isEditingExisting ? s.saveChanges : s.create)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        RGBColor.coralAccent.swiftUIColor,
                        in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                    )
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.return, modifiers: [.command])
        }
        .padding(18)
        .frame(width: 386)
        .environment(\.locale, store.settings.resolvedLanguage.locale)
        .onAppear {
            if draft.calendarID == nil || draft.calendarID?.isEmpty == true {
                draft.calendarID = writableCalendars.first?.id
            }
        }
    }

    private func formRow<Content: View>(icon: String, @ViewBuilder content: () -> Content) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .frame(width: 18)
            content()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }

    private func applySmartParse(_ raw: String) {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let result = QuickEntryParser.parse(
            input: trimmed,
            referenceDate: store.now,
            selectedDate: store.selectedDate,
            defaultDurationMinutes: store.settings.defaultEventDurationMinutes,
            availableCalendars: store.calendarSources.filter(\.isEditable),
            language: store.settings.resolvedLanguage
        )
        draft.title = result.cleanTitle
        draft.isReminder = result.isReminder
        draft.isAllDay = result.isAllDay
        draft.startDate = result.startDate
        draft.endDate = result.endDate
        draft.recurrenceOption = result.recurrenceOption
        if let recEnd = draft.recurrenceEndDate, recEnd < result.startDate {
            draft.recurrenceEndDate = result.startDate
        }
        if let matchedCal = result.matchedCalendar {
            draft.calendarID = matchedCal.id
        }
    }
}
