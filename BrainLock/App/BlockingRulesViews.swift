import SwiftUI

struct BlockingRulesScreenContent: View {
    let model: BlockingRulesScreenModel
    var activeRuleEnabled: Binding<Bool>?
    var onInfoTap: (() -> Void)?
    var onTapActiveRule: () -> Void = {}
    var onTapPreset: (BlockingRulePreset) -> Void = { _ in }
    var onTapRule: (BlockingRuleSummary) -> Void = { _ in }
    var onAddRule: () -> Void = {}

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                header

                if let activeRule = model.activeRule {
                    BlockingRuleActiveCard(
                        rule: activeRule,
                        isEnabled: resolvedActiveRuleBinding(fallback: activeRule.isEnabled),
                        onTap: onTapActiveRule
                    )
                }

                if !model.presets.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        BlockingSectionHeader(
                            title: model.presetsSectionTitle,
                            subtitle: model.presetsSectionSubtitle
                        )

                        ForEach(model.presets) { preset in
                            BlockingPresetRow(preset: preset) {
                                onTapPreset(preset)
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        BlockingSectionHeader(
                            title: model.rulesSectionTitle,
                            subtitle: model.rulesSectionSubtitle
                        )

                        Spacer(minLength: 8)

                        if !model.addRuleButtonTitle.isEmpty {
                            Button(action: onAddRule) {
                                Label(model.addRuleButtonTitle, systemImage: "plus")
                                    .font(.system(size: 13, weight: .bold, design: .rounded))
                                    .foregroundStyle(.black)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 10)
                                    .background(
                                        Capsule(style: .continuous)
                                            .fill(BlockingRulesPalette.surface)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    if model.rules.isEmpty, let emptyState = model.emptyState {
                        BlockingEmptyStateCard(emptyState: emptyState, onTap: onAddRule)
                    } else {
                        ForEach(model.rules) { rule in
                            BlockingRuleRow(rule: rule) {
                                onTapRule(rule)
                            }
                        }
                    }
                }

                if let footnote = model.footnote {
                    Text(footnote)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(BlockingRulesPalette.secondaryText)
                        .padding(.top, 2)
                }
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 24)
            .frame(maxWidth: 460)
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .background(BlockingRulesPalette.page.ignoresSafeArea())
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(model.title)
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .foregroundStyle(.black)

                    if let subtitle = model.subtitle {
                        Text(subtitle)
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundStyle(BlockingRulesPalette.secondaryText)
                    }
                }

                Spacer(minLength: 12)

                if let onInfoTap {
                    Button(action: onInfoTap) {
                        Image(systemName: "info.circle.fill")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(BlockingRulesPalette.secondaryText)
                            .frame(width: 36, height: 36)
                            .background(
                                Circle()
                                    .fill(BlockingRulesPalette.surface)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func resolvedActiveRuleBinding(fallback: Bool) -> Binding<Bool> {
        activeRuleEnabled ?? .constant(fallback)
    }
}

struct BlockingRuleActiveCard: View {
    let rule: BlockingRuleHighlight
    @Binding var isEnabled: Bool
    var onTap: () -> Void = {}

    var body: some View {
        BlockingCard {
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top, spacing: 14) {
                    HStack(spacing: 8) {
                        Image(systemName: rule.icon)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(rule.accent)

                        Text(rule.eyebrow)
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundStyle(BlockingRulesPalette.secondaryText)
                    }

                    Spacer(minLength: 8)

                    BlockingStatusBadgeView(badge: rule.status)

                    Toggle("", isOn: $isEnabled)
                        .labelsHidden()
                        .tint(rule.accent)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(rule.title)
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundStyle(.black)

                    Text(rule.subtitle)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(BlockingRulesPalette.secondaryText)
                }

                if !rule.highlightFacts.isEmpty {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                        ForEach(rule.highlightFacts) { fact in
                            BlockingFactTile(fact: fact, accent: rule.accent)
                        }
                    }
                }

                if !rule.detailFacts.isEmpty {
                    FlowLayout(horizontalSpacing: 10, verticalSpacing: 10) {
                        ForEach(rule.detailFacts) { fact in
                            BlockingFactChip(fact: fact)
                        }
                    }
                }

                Button(action: onTap) {
                    HStack {
                        Text(rule.primaryActionTitle)
                            .font(.system(size: 15, weight: .bold, design: .rounded))

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .bold))
                    }
                    .foregroundStyle(.black)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(rule.accent.opacity(0.14))
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct BlockingPresetRow: View {
    let preset: BlockingRulePreset
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            BlockingCard {
                HStack(spacing: 14) {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(preset.accent.opacity(0.15))
                        .frame(width: 54, height: 54)
                        .overlay {
                            Image(systemName: preset.icon)
                                .font(.system(size: 20, weight: .bold))
                                .foregroundStyle(preset.accent)
                        }

                    VStack(alignment: .leading, spacing: 5) {
                        HStack(spacing: 8) {
                            Text(preset.title)
                                .font(.system(size: 17, weight: .bold, design: .rounded))
                                .foregroundStyle(.black)

                            if let badgeText = preset.badgeText {
                                Text(badgeText.uppercased())
                                    .font(.system(size: 10, weight: .black, design: .rounded))
                                    .foregroundStyle(preset.accent)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 5)
                                    .background(
                                        Capsule(style: .continuous)
                                            .fill(preset.accent.opacity(0.12))
                                    )
                            }
                        }

                        Text(preset.subtitle)
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(.black.opacity(0.8))

                        Text(preset.detail)
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(BlockingRulesPalette.secondaryText)
                    }

                    Spacer(minLength: 8)

                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(BlockingRulesPalette.tertiaryText)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

struct BlockingRuleRow: View {
    let rule: BlockingRuleSummary
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            BlockingCard {
                HStack(spacing: 14) {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(rule.accent.opacity(0.15))
                        .frame(width: 54, height: 54)
                        .overlay {
                            Image(systemName: rule.icon)
                                .font(.system(size: 20, weight: .bold))
                                .foregroundStyle(rule.accent)
                        }

                    VStack(alignment: .leading, spacing: 7) {
                        HStack(alignment: .firstTextBaseline, spacing: 10) {
                            Text(rule.title)
                                .font(.system(size: 17, weight: .bold, design: .rounded))
                                .foregroundStyle(.black)
                                .lineLimit(1)

                            Spacer(minLength: 8)

                            BlockingStatusBadgeView(badge: rule.status)
                        }

                        Text(rule.subtitle)
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundStyle(BlockingRulesPalette.secondaryText)

                        HStack(spacing: 10) {
                            BlockingInlineMeta(icon: "clock", text: rule.scheduleSummary)
                            BlockingInlineMeta(icon: "shield", text: rule.targetsSummary)
                        }
                    }

                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(BlockingRulesPalette.tertiaryText)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

typealias BlockingActiveRuleCard = BlockingRuleActiveCard
typealias BlockingQuickPresetRow = BlockingPresetRow
typealias BlockingSavedRuleRow = BlockingRuleRow

struct BlockingRuleEditorSheet: View {
    let configuration: BlockingRuleEditorConfiguration
    @Binding var draft: BlockingRuleDraft
    var onClose: () -> Void
    var onSave: () -> Void
    var onSecondaryAction: (() -> Void)?
    var onDelete: (() -> Void)?
    var onSelectApps: () -> Void = {}
    var onSelectCategories: () -> Void = {}
    var onSelectWebsites: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(configuration.title)
                        .font(.system(size: 26, weight: .black, design: .rounded))
                        .foregroundStyle(.black)

                    if let subtitle = configuration.subtitle {
                        Text(subtitle)
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundStyle(BlockingRulesPalette.secondaryText)
                    }
                }

                Spacer(minLength: 12)

                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.black.opacity(0.7))
                        .frame(width: 34, height: 34)
                        .background(
                            Circle()
                                .fill(BlockingRulesPalette.surface)
                        )
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 22)
            .padding(.top, 18)
            .padding(.bottom, 16)

            Divider()
                .overlay(BlockingRulesPalette.divider)

            ScrollView(showsIndicators: false) {
                BlockingRuleEditorForm(
                    draft: $draft,
                    onSelectApps: onSelectApps,
                    onSelectCategories: onSelectCategories,
                    onSelectWebsites: onSelectWebsites
                )
                .padding(.horizontal, 22)
                .padding(.vertical, 20)
            }

            Divider()
                .overlay(BlockingRulesPalette.divider)

            VStack(spacing: 12) {
                Button(action: onSave) {
                    Text(configuration.primaryActionTitle)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(BlockingRulesPalette.primaryAction)
                        )
                }
                .buttonStyle(.plain)

                if let secondaryActionTitle = configuration.secondaryActionTitle,
                   let onSecondaryAction {
                    Button(action: onSecondaryAction) {
                        Text(secondaryActionTitle)
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(BlockingRulesPalette.surface)
                            )
                    }
                    .buttonStyle(.plain)
                }

                if let destructiveActionTitle = configuration.destructiveActionTitle,
                   let onDelete {
                    Button(role: .destructive, action: onDelete) {
                        Text(destructiveActionTitle)
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(BlockingRulesPalette.destructive)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 16)
            .padding(.bottom, 22)
            .background(BlockingRulesPalette.page)
        }
        .background(BlockingRulesPalette.page.ignoresSafeArea())
    }
}

struct BlockingRuleEditorForm: View {
    @Binding var draft: BlockingRuleDraft
    var onSelectApps: () -> Void = {}
    var onSelectCategories: () -> Void = {}
    var onSelectWebsites: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            BlockingRuleBasicsSection(title: $draft.title, notes: $draft.notes)

            BlockingRuleTargetsSection(
                scope: $draft.scope,
                selectedAppsSummary: draft.selectedAppsSummary,
                selectedCategoriesSummary: draft.selectedCategoriesSummary,
                selectedWebsitesSummary: draft.selectedWebsitesSummary,
                shieldMessage: $draft.shieldMessage,
                onSelectApps: onSelectApps,
                onSelectCategories: onSelectCategories,
                onSelectWebsites: onSelectWebsites
            )

            BlockingRuleScheduleSection(
                mode: $draft.schedule.mode,
                weekdays: $draft.schedule.weekdays,
                startHour: dateComponentBinding(date: $draft.schedule.startTime, component: .hour),
                startMinute: dateComponentBinding(date: $draft.schedule.startTime, component: .minute),
                endHour: dateComponentBinding(date: $draft.schedule.endTime, component: .hour),
                endMinute: dateComponentBinding(date: $draft.schedule.endTime, component: .minute),
                accent: Color(blockingRulesHex: draft.tintHex)
            )

            BlockingRuleOptionsSection(
                isEnabled: $draft.isEnabled,
                allowTemporaryUnlocks: $draft.allowTemporaryUnlocks,
                sendStartReminder: $draft.sendStartReminder,
                tint: Color(blockingRulesHex: draft.tintHex)
            )
        }
    }

    private func dateComponentBinding(date: Binding<Date>, component: Calendar.Component) -> Binding<Int> {
        Binding<Int>(
            get: {
                Calendar.current.component(component, from: date.wrappedValue)
            },
            set: { newValue in
                let current = date.wrappedValue
                let otherComponent: Calendar.Component = component == .hour ? .minute : .hour
                let otherValue = Calendar.current.component(otherComponent, from: current)
                let hour = component == .hour ? newValue : otherValue
                let minute = component == .minute ? newValue : otherValue
                date.wrappedValue = BlockingRuleScheduleFormatter.date(hour: hour, minute: minute)
            }
        )
    }
}

struct BlockingRuleBasicsSection: View {
    @Binding var title: String
    @Binding var notes: String

    var body: some View {
        BlockingFormSection(title: "Rule details", subtitle: "Keep naming and notes light so the list stays easy to scan.") {
            VStack(spacing: 12) {
                BlockingTextFieldCard(title: "Name") {
                    TextField("Sleep Shield", text: $title)
                        .textInputAutocapitalization(.words)
                }

                BlockingTextFieldCard(title: "Notes") {
                    TextField("Optional note", text: $notes, axis: .vertical)
                        .lineLimit(3, reservesSpace: true)
                }
            }
        }
    }
}

struct BlockingRuleTargetsSection: View {
    @Binding var scope: BlockingRuleScope
    let selectedAppsSummary: String
    let selectedCategoriesSummary: String
    let selectedWebsitesSummary: String
    @Binding var shieldMessage: String
    var onSelectApps: () -> Void = {}
    var onSelectCategories: () -> Void = {}
    var onSelectWebsites: () -> Void = {}

    var body: some View {
        BlockingFormSection(title: "What to block", subtitle: "Selection rows are designed to launch pickers or custom selectors from a sheet or tab.") {
            VStack(spacing: 12) {
                BlockingCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Scope")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundStyle(BlockingRulesPalette.secondaryText)

                        FlowLayout(horizontalSpacing: 8, verticalSpacing: 8) {
                            ForEach(BlockingRuleScope.allCases) { candidate in
                                BlockingScopeChip(
                                    title: candidate.title,
                                    symbolName: candidate.symbolName,
                                    isSelected: scope == candidate
                                ) {
                                    scope = candidate
                                }
                            }
                        }
                    }
                }

                BlockingSelectionRow(
                    title: "Apps",
                    summary: selectedAppsSummary,
                    icon: "app.fill",
                    accent: Color(red: 0.25, green: 0.49, blue: 0.93),
                    actionTitle: "Choose",
                    action: onSelectApps
                )

                BlockingSelectionRow(
                    title: "Categories",
                    summary: selectedCategoriesSummary,
                    icon: "square.grid.2x2.fill",
                    accent: Color(red: 0.40, green: 0.74, blue: 0.47),
                    actionTitle: "Choose",
                    action: onSelectCategories
                )

                BlockingSelectionRow(
                    title: "Websites",
                    summary: selectedWebsitesSummary,
                    icon: "globe",
                    accent: Color(red: 0.96, green: 0.69, blue: 0.24),
                    actionTitle: "Choose",
                    action: onSelectWebsites
                )

                BlockingTextFieldCard(title: "Shield message") {
                    TextField("Shown when the rule blocks an app or website.", text: $shieldMessage, axis: .vertical)
                        .lineLimit(2, reservesSpace: true)
                }
            }
        }
    }
}

struct BlockingRuleScheduleSection: View {
    @Binding var mode: BlockingRuleScheduleMode
    @Binding var weekdays: Set<BlockingRuleWeekday>
    @Binding var startHour: Int
    @Binding var startMinute: Int
    @Binding var endHour: Int
    @Binding var endMinute: Int
    var accent: Color = BlockingRulesPalette.primaryAction

    var body: some View {
        BlockingFormSection(title: "Schedule", subtitle: mode.subtitle) {
            BlockingCard {
                VStack(alignment: .leading, spacing: 16) {
                    Picker("Mode", selection: $mode) {
                        ForEach(BlockingRuleScheduleMode.allCases) { candidate in
                            Text(candidate.title).tag(candidate)
                        }
                    }
                    .pickerStyle(.segmented)

                    if mode == .timeWindow {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Days")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundStyle(BlockingRulesPalette.secondaryText)

                            BlockingWeekdayChips(selection: $weekdays, accent: accent)

                            HStack(spacing: 12) {
                                BlockingTimePickerCard(
                                    title: "Starts",
                                    selection: timeBinding(hour: $startHour, minute: $startMinute)
                                )
                                BlockingTimePickerCard(
                                    title: "Ends",
                                    selection: timeBinding(hour: $endHour, minute: $endMinute)
                                )
                            }
                        }
                    } else if mode == .alwaysOn {
                        BlockingInfoBanner(
                            text: "This rule begins as soon as it is enabled and stays active until you turn it off.",
                            tone: .neutral
                        )
                    } else {
                        BlockingInfoBanner(
                            text: "This rule appears in the list and can be launched on demand from a button or toggle.",
                            tone: .scheduled
                        )
                    }
                }
            }
        }
    }

    private func timeBinding(hour: Binding<Int>, minute: Binding<Int>) -> Binding<Date> {
        Binding<Date>(
            get: {
                BlockingRuleScheduleFormatter.date(hour: hour.wrappedValue, minute: minute.wrappedValue)
            },
            set: { newValue in
                hour.wrappedValue = Calendar.current.component(.hour, from: newValue)
                minute.wrappedValue = Calendar.current.component(.minute, from: newValue)
            }
        )
    }
}

struct BlockingRuleOptionsSection: View {
    @Binding var isEnabled: Bool
    @Binding var allowTemporaryUnlocks: Bool
    @Binding var sendStartReminder: Bool
    var tint: Color = BlockingRulesPalette.primaryAction

    var body: some View {
        BlockingFormSection(title: "Options", subtitle: "Use these toggles to control how strict the rule feels day to day.") {
            VStack(spacing: 12) {
                BlockingToggleRow(
                    title: "Rule enabled",
                    subtitle: "When off, the rule stays saved but inactive.",
                    isOn: $isEnabled,
                    tint: tint
                )

                BlockingToggleRow(
                    title: "Allow temporary unlocks",
                    subtitle: "Useful when the blocker can grant timed exceptions.",
                    isOn: $allowTemporaryUnlocks,
                    tint: Color(red: 0.40, green: 0.74, blue: 0.47)
                )

                BlockingToggleRow(
                    title: "Send start reminder",
                    subtitle: "Triggers a gentle warning before the schedule begins.",
                    isOn: $sendStartReminder,
                    tint: Color(red: 0.96, green: 0.69, blue: 0.24)
                )
            }
        }
    }
}

struct BlockingWeekdayChips: View {
    @EnvironmentObject private var localizer: AppLocalizer
    @Binding var selection: Set<BlockingRuleWeekday>
    var accent: Color = BlockingRulesPalette.primaryAction

    var body: some View {
        FlowLayout(horizontalSpacing: 8, verticalSpacing: 8) {
            ForEach(BlockingRuleWeekday.allCases) { weekday in
                let calendarWeekday = calendarWeekday(for: weekday)
                BlockingWeekdayPill(
                    title: localizer.veryShortWeekdaySymbol(calendarWeekday: calendarWeekday),
                    accessibilityTitle: localizer.fullWeekdaySymbol(calendarWeekday: calendarWeekday),
                    isSelected: selection.contains(weekday),
                    selectedFill: accent
                ) {
                    toggle(weekday: weekday)
                }
            }
        }
    }

    private func toggle(weekday: BlockingRuleWeekday) {
        if selection.contains(weekday) {
            selection.remove(weekday)
        } else {
            selection.insert(weekday)
        }
    }

    private func calendarWeekday(for weekday: BlockingRuleWeekday) -> Int {
        switch weekday {
        case .sunday:
            return 1
        case .monday:
            return 2
        case .tuesday:
            return 3
        case .wednesday:
            return 4
        case .thursday:
            return 5
        case .friday:
            return 6
        case .saturday:
            return 7
        }
    }
}

private enum BlockingRulesPalette {
    static let page = Color(red: 0.986, green: 0.963, blue: 0.902)
    static let surface = Color.white.opacity(0.72)
    static let elevated = Color.white.opacity(0.9)
    static let divider = Color.black.opacity(0.08)
    static let secondaryText = Color.black.opacity(0.52)
    static let tertiaryText = Color.black.opacity(0.28)
    static let primaryAction = Color(red: 0.97, green: 0.81, blue: 0.35)
    static let destructive = Color(red: 0.72, green: 0.20, blue: 0.20)
}

private struct BlockingCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            content
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 26, style: .continuous),
            fallbackFill: BlockingRulesPalette.surface,
            fallbackMaterialOpacity: 0.62,
            strokeOpacity: 0.5,
            shadowOpacity: 0.05,
            shadowRadius: 14,
            shadowY: 6
        )
    }
}

private struct BlockingSectionHeader: View {
    let title: String
    let subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 20, weight: .black, design: .rounded))
                .foregroundStyle(.black)

            if let subtitle {
                Text(subtitle)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(BlockingRulesPalette.secondaryText)
            }
        }
    }
}

private struct BlockingStatusBadgeView: View {
    let badge: BlockingRuleStatusBadge

    var body: some View {
        Text(badge.text.uppercased())
            .font(.system(size: 10, weight: .black, design: .rounded))
            .foregroundStyle(badge.tone.foregroundColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule(style: .continuous)
                    .fill(badge.tone.backgroundColor)
            )
    }
}

private struct BlockingFactTile: View {
    let fact: BlockingRuleFact
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let icon = fact.icon {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(accent)
            }

            Text(fact.title)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(BlockingRulesPalette.secondaryText)

            Text(fact.value)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(.black)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(accent.opacity(0.1))
        )
    }
}

private struct BlockingFactChip: View {
    let fact: BlockingRuleFact

    var body: some View {
        HStack(spacing: 8) {
            if let icon = fact.icon {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .bold))
            }

            Text(fact.title)
                .font(.system(size: 12, weight: .bold, design: .rounded))

            Text(fact.value)
                .font(.system(size: 12, weight: .medium, design: .rounded))
        }
        .foregroundStyle(.black.opacity(0.78))
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            Capsule(style: .continuous)
                .fill(Color.white.opacity(0.7))
        )
    }
}

private struct BlockingInlineMeta: View {
    let icon: String
    let text: String

    var body: some View {
        Label(text, systemImage: icon)
            .font(.system(size: 12, weight: .bold, design: .rounded))
            .foregroundStyle(BlockingRulesPalette.secondaryText)
            .lineLimit(1)
    }
}

private struct BlockingEmptyStateCard: View {
    let emptyState: BlockingRulesEmptyState
    var onTap: () -> Void

    var body: some View {
        BlockingCard {
            VStack(alignment: .leading, spacing: 10) {
                Text(emptyState.title)
                    .font(.system(size: 18, weight: .black, design: .rounded))
                    .foregroundStyle(.black)

                Text(emptyState.message)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(BlockingRulesPalette.secondaryText)

                if let actionTitle = emptyState.actionTitle {
                    Button(action: onTap) {
                        Text(actionTitle)
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundStyle(.black)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(
                                Capsule(style: .continuous)
                                    .fill(BlockingRulesPalette.primaryAction)
                            )
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)
                }
            }
        }
    }
}

private struct BlockingFormSection<Content: View>: View {
    let title: String
    let subtitle: String?
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .foregroundStyle(.black)

                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(BlockingRulesPalette.secondaryText)
                }
            }

            content
        }
    }
}

private struct BlockingTextFieldCard<Content: View>: View {
    let title: String
    @ViewBuilder var field: Content

    var body: some View {
        BlockingCard {
            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(BlockingRulesPalette.secondaryText)

                field
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(.black)
            }
        }
    }
}

private struct BlockingSelectionRow: View {
    let title: String
    let summary: String
    let icon: String
    let accent: Color
    let actionTitle: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            BlockingCard {
                HStack(spacing: 14) {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(accent.opacity(0.14))
                        .frame(width: 46, height: 46)
                        .overlay {
                            Image(systemName: icon)
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(accent)
                        }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(.black)

                        Text(summary)
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(BlockingRulesPalette.secondaryText)
                            .lineLimit(2)
                    }

                    Spacer(minLength: 8)

                    Text(actionTitle)
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(accent)

                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(BlockingRulesPalette.tertiaryText)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

private struct BlockingTimePickerCard: View {
    let title: String
    @Binding var selection: Date

    var body: some View {
        BlockingCard {
            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(BlockingRulesPalette.secondaryText)

                DatePicker("", selection: $selection, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.compact)
                    .labelsHidden()
            }
        }
    }
}

private struct BlockingToggleRow: View {
    let title: String
    let subtitle: String
    @Binding var isOn: Bool
    let tint: Color

    var body: some View {
        BlockingCard {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(title)
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(.black)

                    Text(subtitle)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(BlockingRulesPalette.secondaryText)
                }

                Spacer(minLength: 12)

                Toggle("", isOn: $isOn)
                    .labelsHidden()
                    .tint(tint)
            }
        }
    }
}

private struct BlockingScopeChip: View {
    let title: String
    let symbolName: String
    let isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: symbolName)
                    .font(.system(size: 12, weight: .bold))

                Text(title)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
            }
            .foregroundStyle(isSelected ? .black : BlockingRulesPalette.secondaryText)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .brainLockGlassCapsule(
                tint: isSelected ? BlockingRulesPalette.primaryAction : .white,
                isInteractive: true,
                fallbackFill: isSelected ? BlockingRulesPalette.primaryAction : BlockingRulesPalette.surface,
                shadowOpacity: isSelected ? 0.03 : 0.02
            )
        }
        .buttonStyle(.plain)
    }
}

private struct BlockingWeekdayPill: View {
    let title: String
    let accessibilityTitle: String
    let isSelected: Bool
    let selectedFill: Color
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundStyle(isSelected ? .black : BlockingRulesPalette.secondaryText)
                .frame(width: 36, height: 36)
                .brainLockGlassSurface(
                    in: Circle(),
                    tint: isSelected ? selectedFill : .white,
                    isInteractive: true,
                    fallbackFill: isSelected ? selectedFill : BlockingRulesPalette.surface,
                    fallbackMaterialOpacity: 0.5,
                    strokeOpacity: isSelected ? 0.12 : 0.45,
                    shadowOpacity: isSelected ? 0.03 : 0.02,
                    shadowRadius: 7,
                    shadowY: 3
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityTitle)
    }
}

private struct BlockingInfoBanner: View {
    let text: String
    let tone: BlockingRuleStatusTone

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(tone.backgroundColor)
                .frame(width: 10, height: 10)

            Text(text)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(BlockingRulesPalette.secondaryText)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 16, style: .continuous),
            tint: tone.backgroundColor,
            fallbackFill: Color.white.opacity(0.6),
            fallbackMaterialOpacity: 0.5,
            strokeOpacity: 0.42,
            shadowOpacity: 0.03,
            shadowRadius: 9,
            shadowY: 4
        )
    }
}

private extension BlockingRuleStatusTone {
    var backgroundColor: Color {
        switch self {
        case .live:
            return Color(red: 0.52, green: 0.82, blue: 0.52).opacity(0.18)
        case .scheduled:
            return Color(red: 0.96, green: 0.69, blue: 0.24).opacity(0.18)
        case .paused:
            return Color.black.opacity(0.1)
        case .attention:
            return Color(red: 0.93, green: 0.49, blue: 0.46).opacity(0.16)
        case .neutral:
            return Color(red: 0.25, green: 0.49, blue: 0.93).opacity(0.12)
        }
    }

    var foregroundColor: Color {
        switch self {
        case .live:
            return Color(red: 0.21, green: 0.50, blue: 0.22)
        case .scheduled:
            return Color(red: 0.63, green: 0.41, blue: 0.02)
        case .paused:
            return Color.black.opacity(0.55)
        case .attention:
            return Color(red: 0.71, green: 0.23, blue: 0.21)
        case .neutral:
            return Color(red: 0.25, green: 0.49, blue: 0.93)
        }
    }
}

private struct FlowLayout<Content: View>: View {
    var horizontalSpacing: CGFloat
    var verticalSpacing: CGFloat
    @ViewBuilder var content: Content

    var body: some View {
        LayoutThatFits(in: .horizontal) {
            content
        }
    }

    @ViewBuilder
    private func LayoutThatFits(in axis: Axis, @ViewBuilder content: () -> Content) -> some View {
        AnyLayout(WrappingHStackLayout(horizontalSpacing: horizontalSpacing, verticalSpacing: verticalSpacing)) {
            content()
        }
    }
}

private struct WrappingHStackLayout: Layout {
    var horizontalSpacing: CGFloat
    var verticalSpacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = makeRows(proposal: proposal, subviews: subviews)
        let width = rows.map(\.width).max() ?? 0
        let height = rows.reduce(CGFloat.zero) { partialResult, row in
            partialResult + row.height
        } + max(CGFloat(rows.count - 1), 0) * verticalSpacing

        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = makeRows(proposal: proposal, subviews: subviews)
        var y = bounds.minY

        for row in rows {
            var x = bounds.minX

            for element in row.elements {
                let point = CGPoint(x: x, y: y)
                subviews[element.index].place(
                    at: point,
                    proposal: ProposedViewSize(width: element.size.width, height: element.size.height)
                )
                x += element.size.width + horizontalSpacing
            }

            y += row.height + verticalSpacing
        }
    }

    private func makeRows(proposal: ProposedViewSize, subviews: Subviews) -> [Row] {
        let maxWidth = proposal.width ?? .greatestFiniteMagnitude
        var rows: [Row] = []
        var current = Row()

        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            let nextWidth = current.elements.isEmpty ? size.width : current.width + horizontalSpacing + size.width

            if nextWidth > maxWidth, !current.elements.isEmpty {
                rows.append(current)
                current = Row()
            }

            current.elements.append(Row.Element(index: index, size: size))
            current.width = current.elements.count == 1 ? size.width : current.width + horizontalSpacing + size.width
            current.height = max(current.height, size.height)
        }

        if !current.elements.isEmpty {
            rows.append(current)
        }

        return rows
    }

    private struct Row {
        var elements: [Element] = []
        var width: CGFloat = 0
        var height: CGFloat = 0

        struct Element {
            let index: Int
            let size: CGSize
        }
    }
}

private struct BlockingRulesScreenPreviewHarness: View {
    @State private var activeRuleEnabled = true

    var body: some View {
        BlockingRulesScreenContent(
            model: .preview,
            activeRuleEnabled: $activeRuleEnabled,
            onInfoTap: {},
            onTapActiveRule: {},
            onTapPreset: { _ in },
            onTapRule: { _ in },
            onAddRule: {}
        )
    }
}

private struct BlockingRuleEditorSheetPreviewHarness: View {
    @State private var draft = BlockingRuleDraft.sleepShieldPreview

    var body: some View {
        BlockingRuleEditorSheet(
            configuration: .preview,
            draft: $draft,
            onClose: {},
            onSave: {},
            onSecondaryAction: {},
            onDelete: {},
            onSelectApps: {},
            onSelectCategories: {},
            onSelectWebsites: {}
        )
    }
}

struct BlockingRulesScreenContent_Previews: PreviewProvider {
    static var previews: some View {
        BlockingRulesScreenPreviewHarness()
    }
}

struct BlockingRuleEditorSheet_Previews: PreviewProvider {
    static var previews: some View {
        BlockingRuleEditorSheetPreviewHarness()
    }
}
