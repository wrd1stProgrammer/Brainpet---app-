import UIKit
import UserNotifications

enum BrainLockSupabaseSyncReason: String {
    case auth
    case appActive
    case settings
    case rules
    case analytics
    case detox
}

@MainActor
final class SupabaseSyncStore: ObservableObject {
    static let shared = SupabaseSyncStore()

    @Published private(set) var lastSyncAt: Date?
    @Published private(set) var lastErrorMessage: String?
    @Published private(set) var isSyncing = false

    private let defaults = BrainLockSharedValues.defaults
    private var syncTask: Task<Void, Never>?

    private static let deviceIDKey = "supabase_sync_device_id"
    private static let syncedAnalyticsEventIDsKey = "supabase_sync_synced_analytics_event_ids"
    private static let syncedBrainScoreEventIDsKey = "supabase_sync_synced_brain_score_event_ids"
    private init() {
    }

    func scheduleSync(reason: BrainLockSupabaseSyncReason) {
        syncTask?.cancel()
        syncTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 550_000_000)
            guard !Task.isCancelled else { return }
            await self?.sync(reason: reason)
        }
    }

    func sync(reason: BrainLockSupabaseSyncReason) async {
        guard !isSyncing else { return }
        guard let authSession = AuthStore.shared.session,
              let userID = authSession.user.id else {
            return
        }

        isSyncing = true
        defer { isSyncing = false }

        do {
            let configuration = try SupabaseConfiguration.load()
            let client = SupabasePostgRESTClient(
                configuration: configuration,
                accessToken: authSession.accessToken
            )
            let deviceID = stableDeviceID()

            try await upsertProfile(client: client, userID: userID, email: authSession.user.email)
            try await upsertSettings(client: client, userID: userID)
            try await upsertDevice(client: client, userID: userID, deviceID: deviceID)
            try await upsertBlockingRules(client: client, userID: userID)
            try await upsertDetoxSessions(client: client, userID: userID, deviceID: deviceID)
            try await upsertTemporaryUnlockGrants(client: client, userID: userID, deviceID: deviceID)
            try await insertUnsyncedBrainScoreEvents(client: client, userID: userID, deviceID: deviceID)
            try await upsertDailyMetrics(client: client, userID: userID, deviceID: deviceID)
            try await insertUnsyncedAnalyticsEvents(client: client, userID: userID, deviceID: deviceID)

            lastSyncAt = .now
            lastErrorMessage = nil
        } catch {
            lastErrorMessage = error.localizedDescription
        }
    }

    func submitAccountDeletionRequest(reason: String) async throws {
        let trimmedReason = reason
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)

        guard !trimmedReason.isEmpty else {
            throw SupabaseAuthError.api("Please enter a reason before submitting.")
        }

        guard let authSession = AuthStore.shared.session,
              let userID = authSession.user.id else {
            throw SupabaseAuthError.api("You need to be signed in to request account deletion.")
        }

        do {
            let configuration = try SupabaseConfiguration.load()
            let client = SupabasePostgRESTClient(
                configuration: configuration,
                accessToken: authSession.accessToken
            )
            let payload = SupabaseAccountDeletionRequestPayload(
                userID: userID,
                email: authSession.user.email,
                reason: String(trimmedReason.prefix(1_000)),
                localeIdentifier: Locale.current.identifier,
                timezone: TimeZone.current.identifier,
                createdAt: Date()
            )

            try await client.insert(
                table: "account_deletion_requests",
                payload: [payload]
            )
            lastErrorMessage = nil
        } catch {
            lastErrorMessage = error.localizedDescription
            throw error
        }
    }

    private func upsertProfile(client: SupabasePostgRESTClient, userID: UUID, email: String?) async throws {
        let profile = SupabaseProfilePayload(
            id: userID,
            email: email,
            displayName: storedBrainPetName(),
            discoverySource: storedDiscoverySource(),
            paywallAnnualVariant: storedPaywallAnnualVariant(),
            timezone: TimeZone.current.identifier,
            lastSeenAt: Date()
        )

        try await client.upsert(
            table: "profiles",
            onConflict: "id",
            payload: [profile]
        )
    }

    private func storedBrainPetName() -> String? {
        let rawValue = defaults.string(forKey: BrainLockSharedValues.onboardingPetNameKey)
            ?? UserDefaults.standard.string(forKey: BrainLockSharedValues.onboardingPetNameKey)
        let trimmedValue = rawValue?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmedValue.isEmpty ? nil : String(trimmedValue.prefix(40))
    }

    private func storedDiscoverySource() -> String? {
        let rawValue = defaults.string(forKey: BrainLockSharedValues.onboardingDiscoverySourceKey)
            ?? UserDefaults.standard.string(forKey: BrainLockSharedValues.onboardingDiscoverySourceKey)
        let trimmedValue = rawValue?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmedValue.isEmpty ? nil : String(trimmedValue.prefix(60))
    }

    private func storedPaywallAnnualVariant() -> String? {
        let rawValue = defaults.string(forKey: BrainLockSharedValues.paywallAnnualVariantKey)
            ?? UserDefaults.standard.string(forKey: BrainLockSharedValues.paywallAnnualVariantKey)
        let trimmedValue = rawValue?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmedValue.isEmpty ? nil : String(trimmedValue.prefix(40))
    }

    private func upsertSettings(client: SupabasePostgRESTClient, userID: UUID) async throws {
        let detoxStore = DetoxModeStore.shared
        let localizer = AppLocalizer.shared
        let settings = SupabaseUserSettingsPayload(
            userID: userID,
            appLanguage: localizer.selectedLanguage.rawValue,
            detectedLanguage: localizer.resolvedLanguage.rawValue,
            defaultDetoxDurationMinutes: detoxStore.selectedDurationMinutes,
            defaultDetoxScope: detoxStore.selectedBlockScope.rawValue,
            defaultLegendaryMode: detoxStore.isLegendaryMode
        )

        try await client.upsert(
            table: "user_settings",
            onConflict: "user_id",
            payload: [settings]
        )
    }

    private func upsertDevice(client: SupabasePostgRESTClient, userID: UUID, deviceID: UUID) async throws {
        let blocker = ScreenTimeBlocker.shared
        let appVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        let buildNumber = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String
        let device = SupabaseDevicePayload(
            id: deviceID,
            userID: userID,
            deviceName: UIDevice.current.name,
            appVersion: appVersion,
            buildNumber: buildNumber,
            localeIdentifier: Locale.current.identifier,
            timezone: TimeZone.current.identifier,
            screenTimeAuthorizationStatus: String(describing: blocker.authorizationStatus),
            notificationsAuthorizationStatus: await fetchNotificationsAuthorizationStatus(),
            lastSeenAt: Date()
        )

        try await client.upsert(
            table: "devices",
            onConflict: "id",
            payload: [device]
        )
    }

    private func upsertBlockingRules(client: SupabasePostgRESTClient, userID: UUID) async throws {
        let payload = BlockingRulesStore.shared.rules.enumerated().map { index, rule in
            SupabaseBlockingRulePayload(
                id: rule.id,
                userID: userID,
                title: rule.title,
                subtitle: rule.subtitle,
                symbolName: rule.symbolName,
                tintHex: rule.tintHex,
                startHour: rule.startHour,
                startMinute: rule.startMinute,
                endHour: rule.endHour,
                endMinute: rule.endMinute,
                weekdays: rule.weekdays,
                scope: rule.scope.rawValue,
                isEnabled: rule.isEnabled,
                origin: "custom",
                templateKey: nil,
                sortOrder: index
            )
        }

        guard !payload.isEmpty else { return }

        try await client.upsert(
            table: "blocking_rules",
            onConflict: "id",
            payload: payload
        )
    }

    private func upsertDetoxSessions(client: SupabasePostgRESTClient, userID: UUID, deviceID: UUID) async throws {
        var payloadByID: [UUID: SupabaseDetoxSessionPayload] = [:]

        if let activeSession = DetoxModeStore.shared.activeSession {
            payloadByID[activeSession.id] = SupabaseDetoxSessionPayload(
                id: activeSession.id,
                userID: userID,
                deviceID: deviceID,
                activityNameRawValue: activeSession.activityNameRawValue,
                startedAt: activeSession.startedAt,
                endedAt: nil,
                targetDurationMinutes: activeSession.durationMinutes,
                actualDurationMinutes: nil,
                isLegendaryMode: activeSession.isLegendaryMode,
                blockScope: activeSession.blockScope.rawValue,
                status: "active",
                healthScoreBefore: nil,
                healthScoreAfter: nil,
                rewardPoints: 0,
                cancelReason: nil,
                metadata: targetCountMetadata(
                    applications: activeSession.applicationTokens.count,
                    categories: activeSession.categoryTokens.count,
                    webDomains: activeSession.webDomainTokens.count
                )
            )
        }

        for event in BrainLockAnalyticsStore.shared.events where event.type == .detoxCompleted && event.detoxMinutes > 0 {
            let sessionID = event.detoxSessionID ?? event.id
            let scoreBefore = event.healthScoreBefore
            let scoreAfter = event.resultingHealthScore
            let rewardPoints = max((scoreAfter ?? 0) - (scoreBefore ?? scoreAfter ?? 0), 0)

            payloadByID[sessionID] = SupabaseDetoxSessionPayload(
                id: sessionID,
                userID: userID,
                deviceID: deviceID,
                activityNameRawValue: "brainlock.detox.\(sessionID.uuidString.lowercased())",
                startedAt: event.occurredAt.addingTimeInterval(TimeInterval(-event.detoxMinutes * 60)),
                endedAt: event.occurredAt,
                targetDurationMinutes: event.detoxMinutes,
                actualDurationMinutes: event.detoxMinutes,
                isLegendaryMode: event.detoxIsLegendaryMode ?? false,
                blockScope: event.detoxBlockScopeRawValue ?? DetoxBlockScope.selectedApps.rawValue,
                status: "completed",
                healthScoreBefore: scoreBefore,
                healthScoreAfter: scoreAfter,
                rewardPoints: rewardPoints,
                cancelReason: nil,
                metadata: ["source": "local_analytics"]
            )
        }

        let payload = Array(payloadByID.values)
        guard !payload.isEmpty else { return }

        try await client.upsert(
            table: "detox_sessions",
            onConflict: "id",
            payload: payload
        )
    }

    private func upsertTemporaryUnlockGrants(client: SupabasePostgRESTClient, userID: UUID, deviceID: UUID) async throws {
        let payload = BrainLockAnalyticsStore.shared.events.compactMap { event -> SupabaseTemporaryUnlockGrantPayload? in
            guard event.type == .grantedUnlock, event.grantedMinutes > 0 else { return nil }
            let penalty = BrainScorePolicy.temporaryUnlockPenalty(for: event.grantedMinutes)
            let scoreAfter = event.resultingHealthScore ?? BrainSessionStore.shared.healthScore
            let scoreBefore = event.healthScoreBefore ?? min(scoreAfter + penalty, 100)
            let penaltyPoints = max(scoreBefore - scoreAfter, 0)
            var metadata = targetCountMetadata(
                applications: event.applicationTokens.count,
                categories: event.categoryTokens.count,
                webDomains: event.webDomainTokens.count
            )
            if let unlockReason = event.unlockReasonRawValue {
                metadata["unlock_reason"] = unlockReason
            }
            if let unlockReasonNote = event.unlockReasonNote {
                metadata["unlock_reason_note"] = unlockReasonNote
            }

            return SupabaseTemporaryUnlockGrantPayload(
                id: event.id,
                userID: userID,
                deviceID: deviceID,
                sourceAppName: nil,
                sourceBundleIdentifier: nil,
                status: "granted",
                requestedAt: event.occurredAt,
                grantedMinutes: event.grantedMinutes,
                expiresAt: event.occurredAt.addingTimeInterval(TimeInterval(event.grantedMinutes * 60)),
                consumedAt: nil,
                healthScoreBefore: scoreBefore,
                healthScoreAfter: scoreAfter,
                penaltyPoints: penaltyPoints,
                metadata: metadata
            )
        }

        guard !payload.isEmpty else { return }

        try await client.upsert(
            table: "temporary_unlock_grants",
            onConflict: "id",
            payload: payload
        )
    }

    private func insertUnsyncedBrainScoreEvents(client: SupabasePostgRESTClient, userID: UUID, deviceID: UUID) async throws {
        let syncedIDs = Set(defaults.stringArray(forKey: Self.syncedBrainScoreEventIDsKey) ?? [])
        let payload = BrainLockAnalyticsStore.shared.events.compactMap { event -> SupabaseBrainScoreEventPayload? in
            guard !syncedIDs.contains(event.id.uuidString) else { return nil }

            switch event.type {
            case .grantedUnlock:
                guard event.grantedMinutes > 0 else { return nil }
                let penalty = BrainScorePolicy.temporaryUnlockPenalty(for: event.grantedMinutes)
                let scoreAfter = event.resultingHealthScore ?? BrainSessionStore.shared.healthScore
                let scoreBefore = event.healthScoreBefore ?? min(scoreAfter + penalty, 100)
                var metadata = ["granted_minutes": "\(event.grantedMinutes)"]
                if let unlockReason = event.unlockReasonRawValue {
                    metadata["unlock_reason"] = unlockReason
                }
                if let unlockReasonNote = event.unlockReasonNote {
                    metadata["unlock_reason_note"] = unlockReasonNote
                }

                return SupabaseBrainScoreEventPayload(
                    id: event.id,
                    userID: userID,
                    deviceID: deviceID,
                    detoxSessionID: nil,
                    temporaryUnlockGrantID: event.id,
                    eventType: "temporary_unlock_penalty",
                    delta: scoreAfter - scoreBefore,
                    scoreBefore: scoreBefore,
                    scoreAfter: scoreAfter,
                    reason: "temporary_unlock_granted",
                    metadata: metadata,
                    occurredAt: event.occurredAt
                )
            case .detoxCompleted:
                guard event.detoxMinutes > 0 else { return nil }
                let scoreAfter = event.resultingHealthScore ?? BrainSessionStore.shared.healthScore
                let estimatedReward = BrainScorePolicy.detoxReward(
                    elapsedMinutes: event.detoxMinutes,
                    isLegendaryMode: event.detoxIsLegendaryMode ?? false,
                    completedPlannedDuration: !(event.detoxIsLegendaryMode ?? false),
                    blockScopeRawValue: event.detoxBlockScopeRawValue
                )
                let scoreBefore = event.healthScoreBefore ?? max(scoreAfter - estimatedReward, 0)
                let sessionID = event.detoxSessionID ?? event.id

                return SupabaseBrainScoreEventPayload(
                    id: event.id,
                    userID: userID,
                    deviceID: deviceID,
                    detoxSessionID: sessionID,
                    temporaryUnlockGrantID: nil,
                    eventType: "detox_reward",
                    delta: scoreAfter - scoreBefore,
                    scoreBefore: scoreBefore,
                    scoreAfter: scoreAfter,
                    reason: "detox_completed",
                    metadata: ["detox_minutes": "\(event.detoxMinutes)"],
                    occurredAt: event.occurredAt
                )
            case .dailyRecovery:
                guard
                    let scoreBefore = event.healthScoreBefore,
                    let scoreAfter = event.resultingHealthScore,
                    scoreAfter > scoreBefore
                else {
                    return nil
                }

                return SupabaseBrainScoreEventPayload(
                    id: event.id,
                    userID: userID,
                    deviceID: deviceID,
                    detoxSessionID: nil,
                    temporaryUnlockGrantID: nil,
                    eventType: "daily_recovery",
                    delta: scoreAfter - scoreBefore,
                    scoreBefore: scoreBefore,
                    scoreAfter: scoreAfter,
                    reason: "daily_recovery",
                    metadata: [:],
                    occurredAt: event.occurredAt
                )
            case .blockedAttempt:
                return nil
            }
        }

        guard !payload.isEmpty else { return }

        try await client.insert(
            table: "brain_score_events",
            payload: payload
        )

        let updatedSyncedIDs = Array(syncedIDs.union(payload.map { $0.id.uuidString })).suffix(2_000)
        defaults.set(Array(updatedSyncedIDs), forKey: Self.syncedBrainScoreEventIDsKey)
    }

    private func upsertDailyMetrics(client: SupabasePostgRESTClient, userID: UUID, deviceID: UUID) async throws {
        let analyticsStore = BrainLockAnalyticsStore.shared
        let calendar = Calendar.current
        let eventsByDay = Dictionary(grouping: analyticsStore.events) { event in
            calendar.startOfDay(for: event.occurredAt)
        }

        let payload = eventsByDay.map { dayStart, events in
            let blockedAttempts = events.filter { $0.type == .blockedAttempt }.count
            let grantedUnlocks = events.filter { $0.type == .grantedUnlock }
            let detoxEvents = events.filter { $0.type == .detoxCompleted }
            let grantedMinutes = grantedUnlocks.reduce(0) { $0 + $1.grantedMinutes }
            let detoxMinutes = detoxEvents.reduce(0) { $0 + $1.detoxMinutes }

            return SupabaseDailyDeviceMetricsPayload(
                userID: userID,
                deviceID: deviceID,
                metricDate: Self.dateOnlyString(for: dayStart),
                endOfDayHealthScore: BrainSessionStore.shared.healthScore,
                screenTimeMinutes: grantedMinutes,
                pickupsCount: blockedAttempts,
                unlockRequestsCount: blockedAttempts,
                unlockGrantedMinutes: grantedMinutes,
                detoxSessionsCount: detoxEvents.count,
                successfulDetoxMinutes: detoxMinutes,
                topOffenderName: nil,
                topOffenderMinutes: 0
            )
        }

        guard !payload.isEmpty else { return }

        try await client.upsert(
            table: "daily_device_metrics",
            onConflict: "user_id,device_id,metric_date",
            payload: payload
        )
    }

    private func insertUnsyncedAnalyticsEvents(client: SupabasePostgRESTClient, userID: UUID, deviceID: UUID) async throws {
        let syncedIDs = Set(defaults.stringArray(forKey: Self.syncedAnalyticsEventIDsKey) ?? [])
        let unsyncedEvents = BrainLockAnalyticsStore.shared.events.filter { !syncedIDs.contains($0.id.uuidString) }
        guard !unsyncedEvents.isEmpty else { return }

        let payload = unsyncedEvents.map { event in
            var properties = [
                "local_type": event.type.rawValue,
                "granted_minutes": "\(event.grantedMinutes)",
                "detox_minutes": "\(event.detoxMinutes)",
                "application_target_count": "\(event.applicationTokens.count)",
                "category_target_count": "\(event.categoryTokens.count)",
                "web_domain_target_count": "\(event.webDomainTokens.count)",
                "resulting_health_score": event.resultingHealthScore.map(String.init) ?? ""
            ]
            if let unlockReason = event.unlockReasonRawValue {
                properties["unlock_reason"] = unlockReason
            }
            if let unlockReasonNote = event.unlockReasonNote {
                properties["unlock_reason_note"] = unlockReasonNote
            }

            return SupabaseAppEventPayload(
                id: event.id,
                userID: userID,
                deviceID: deviceID,
                eventType: event.supabaseEventType,
                entityType: "local_analytics_event",
                entityID: event.id,
                properties: properties,
                occurredAt: event.occurredAt
            )
        }

        try await client.insert(
            table: "app_events",
            payload: payload
        )

        let updatedSyncedIDs = Array(syncedIDs.union(unsyncedEvents.map { $0.id.uuidString })).suffix(2_000)
        defaults.set(Array(updatedSyncedIDs), forKey: Self.syncedAnalyticsEventIDsKey)
    }

    func stableDeviceID() -> UUID {
        if let storedValue = defaults.string(forKey: Self.deviceIDKey),
           let storedID = UUID(uuidString: storedValue) {
            return storedID
        }

        let newID = UUID()
        defaults.set(newID.uuidString, forKey: Self.deviceIDKey)
        return newID
    }

    private static func dateOnlyString(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }

    private func targetCountMetadata(
        applications: Int,
        categories: Int,
        webDomains: Int
    ) -> [String: String] {
        [
            "application_target_count": "\(applications)",
            "category_target_count": "\(categories)",
            "web_domain_target_count": "\(webDomains)"
        ]
    }

    private func fetchNotificationsAuthorizationStatus() async -> String {
        await withCheckedContinuation { continuation in
            UNUserNotificationCenter.current().getNotificationSettings { settings in
                continuation.resume(returning: String(describing: settings.authorizationStatus))
            }
        }
    }
}

private actor SupabasePostgRESTClient {
    private let configuration: SupabaseConfiguration
    private let accessToken: String
    private let session: URLSession

    init(configuration: SupabaseConfiguration, accessToken: String, session: URLSession = .shared) {
        self.configuration = configuration
        self.accessToken = accessToken
        self.session = session
    }

    func upsert<Payload: Encodable>(table: String, onConflict: String, payload: Payload) async throws {
        let request = try makeRequest(
            table: table,
            method: "POST",
            queryItems: [URLQueryItem(name: "on_conflict", value: onConflict)],
            payload: payload,
            prefer: "resolution=merge-duplicates,return=minimal"
        )
        try await perform(request)
    }

    func insert<Payload: Encodable>(table: String, payload: Payload) async throws {
        let request = try makeRequest(
            table: table,
            method: "POST",
            payload: payload,
            prefer: "return=minimal"
        )
        try await perform(request)
    }

    private func makeRequest<Payload: Encodable>(
        table: String,
        method: String,
        queryItems: [URLQueryItem] = [],
        payload: Payload,
        prefer: String
    ) throws -> URLRequest {
        guard var components = URLComponents(url: configuration.projectURL, resolvingAgainstBaseURL: false) else {
            throw SupabaseConfigurationError.invalidURL(configuration.projectURL.absoluteString)
        }

        components.path = "/rest/v1/\(table)"
        components.queryItems = queryItems.isEmpty ? nil : queryItems

        guard let url = components.url else {
            throw SupabaseConfigurationError.invalidURL(configuration.projectURL.absoluteString)
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue(configuration.anonKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(prefer, forHTTPHeaderField: "Prefer")

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        request.httpBody = try encoder.encode(payload)
        return request
    }

    private func perform(_ request: URLRequest) async throws {
        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw SupabaseAuthError.api("No HTTP response was returned.")
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            if let envelope = try? JSONDecoder().decode(SupabaseSyncErrorEnvelope.self, from: data) {
                throw SupabaseAuthError.api(envelope.readableMessage)
            }

            if let raw = String(data: data, encoding: .utf8), !raw.isEmpty {
                throw SupabaseAuthError.api(raw)
            }

            throw SupabaseAuthError.api("Supabase sync failed with status \(httpResponse.statusCode).")
        }
    }
}

private struct SupabaseSyncErrorEnvelope: Decodable {
    let error: String?
    let message: String?
    let msg: String?
    let errorDescription: String?

    enum CodingKeys: String, CodingKey {
        case error
        case message
        case msg
        case errorDescription = "error_description"
    }

    var readableMessage: String {
        errorDescription ?? msg ?? message ?? error ?? "Supabase sync request failed."
    }
}

private struct SupabaseProfilePayload: Encodable {
    let id: UUID
    let email: String?
    let displayName: String?
    let discoverySource: String?
    let paywallAnnualVariant: String?
    let timezone: String
    let lastSeenAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case email
        case displayName = "display_name"
        case discoverySource = "discovery_source"
        case paywallAnnualVariant = "paywall_annual_variant"
        case timezone
        case lastSeenAt = "last_seen_at"
    }
}

private struct SupabaseAccountDeletionRequestPayload: Encodable {
    let userID: UUID
    let email: String?
    let reason: String
    let localeIdentifier: String
    let timezone: String
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case userID = "user_id"
        case email
        case reason
        case localeIdentifier = "locale_identifier"
        case timezone
        case createdAt = "created_at"
    }
}

private struct SupabaseUserSettingsPayload: Encodable {
    let userID: UUID
    let appLanguage: String
    let detectedLanguage: String
    let defaultDetoxDurationMinutes: Int
    let defaultDetoxScope: String
    let defaultLegendaryMode: Bool

    enum CodingKeys: String, CodingKey {
        case userID = "user_id"
        case appLanguage = "app_language"
        case detectedLanguage = "detected_language"
        case defaultDetoxDurationMinutes = "default_detox_duration_minutes"
        case defaultDetoxScope = "default_detox_scope"
        case defaultLegendaryMode = "default_legendary_mode"
    }
}

private struct SupabaseDevicePayload: Encodable {
    let id: UUID
    let userID: UUID
    let deviceName: String
    let appVersion: String?
    let buildNumber: String?
    let localeIdentifier: String
    let timezone: String
    let screenTimeAuthorizationStatus: String
    let notificationsAuthorizationStatus: String
    let lastSeenAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "user_id"
        case deviceName = "device_name"
        case appVersion = "app_version"
        case buildNumber = "build_number"
        case localeIdentifier = "locale_identifier"
        case timezone
        case screenTimeAuthorizationStatus = "screen_time_authorization_status"
        case notificationsAuthorizationStatus = "notifications_authorization_status"
        case lastSeenAt = "last_seen_at"
    }
}

private struct SupabaseBlockingRulePayload: Encodable {
    let id: UUID
    let userID: UUID
    let title: String
    let subtitle: String
    let symbolName: String
    let tintHex: String
    let startHour: Int
    let startMinute: Int
    let endHour: Int
    let endMinute: Int
    let weekdays: [Int]
    let scope: String
    let isEnabled: Bool
    let origin: String
    let templateKey: String?
    let sortOrder: Int

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "user_id"
        case title
        case subtitle
        case symbolName = "symbol_name"
        case tintHex = "tint_hex"
        case startHour = "start_hour"
        case startMinute = "start_minute"
        case endHour = "end_hour"
        case endMinute = "end_minute"
        case weekdays
        case scope
        case isEnabled = "is_enabled"
        case origin
        case templateKey = "template_key"
        case sortOrder = "sort_order"
    }
}

private struct SupabaseDailyDeviceMetricsPayload: Encodable {
    let userID: UUID
    let deviceID: UUID
    let metricDate: String
    let endOfDayHealthScore: Int
    let screenTimeMinutes: Int
    let pickupsCount: Int
    let unlockRequestsCount: Int
    let unlockGrantedMinutes: Int
    let detoxSessionsCount: Int
    let successfulDetoxMinutes: Int
    let topOffenderName: String?
    let topOffenderMinutes: Int

    enum CodingKeys: String, CodingKey {
        case userID = "user_id"
        case deviceID = "device_id"
        case metricDate = "metric_date"
        case endOfDayHealthScore = "end_of_day_health_score"
        case screenTimeMinutes = "screen_time_minutes"
        case pickupsCount = "pickups_count"
        case unlockRequestsCount = "unlock_requests_count"
        case unlockGrantedMinutes = "unlock_granted_minutes"
        case detoxSessionsCount = "detox_sessions_count"
        case successfulDetoxMinutes = "successful_detox_minutes"
        case topOffenderName = "top_offender_name"
        case topOffenderMinutes = "top_offender_minutes"
    }
}

private struct SupabaseDetoxSessionPayload: Encodable {
    let id: UUID
    let userID: UUID
    let deviceID: UUID
    let activityNameRawValue: String
    let startedAt: Date
    let endedAt: Date?
    let targetDurationMinutes: Int?
    let actualDurationMinutes: Int?
    let isLegendaryMode: Bool
    let blockScope: String
    let status: String
    let healthScoreBefore: Int?
    let healthScoreAfter: Int?
    let rewardPoints: Int
    let cancelReason: String?
    let metadata: [String: String]

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "user_id"
        case deviceID = "device_id"
        case activityNameRawValue = "activity_name_raw_value"
        case startedAt = "started_at"
        case endedAt = "ended_at"
        case targetDurationMinutes = "target_duration_minutes"
        case actualDurationMinutes = "actual_duration_minutes"
        case isLegendaryMode = "is_legendary_mode"
        case blockScope = "block_scope"
        case status
        case healthScoreBefore = "health_score_before"
        case healthScoreAfter = "health_score_after"
        case rewardPoints = "reward_points"
        case cancelReason = "cancel_reason"
        case metadata
    }
}

private struct SupabaseTemporaryUnlockGrantPayload: Encodable {
    let id: UUID
    let userID: UUID
    let deviceID: UUID
    let sourceAppName: String?
    let sourceBundleIdentifier: String?
    let status: String
    let requestedAt: Date
    let grantedMinutes: Int
    let expiresAt: Date
    let consumedAt: Date?
    let healthScoreBefore: Int
    let healthScoreAfter: Int
    let penaltyPoints: Int
    let metadata: [String: String]

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "user_id"
        case deviceID = "device_id"
        case sourceAppName = "source_app_name"
        case sourceBundleIdentifier = "source_bundle_identifier"
        case status
        case requestedAt = "requested_at"
        case grantedMinutes = "granted_minutes"
        case expiresAt = "expires_at"
        case consumedAt = "consumed_at"
        case healthScoreBefore = "health_score_before"
        case healthScoreAfter = "health_score_after"
        case penaltyPoints = "penalty_points"
        case metadata
    }
}

private struct SupabaseBrainScoreEventPayload: Encodable {
    let id: UUID
    let userID: UUID
    let deviceID: UUID
    let detoxSessionID: UUID?
    let temporaryUnlockGrantID: UUID?
    let eventType: String
    let delta: Int
    let scoreBefore: Int
    let scoreAfter: Int
    let reason: String
    let metadata: [String: String]
    let occurredAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "user_id"
        case deviceID = "device_id"
        case detoxSessionID = "detox_session_id"
        case temporaryUnlockGrantID = "temporary_unlock_grant_id"
        case eventType = "event_type"
        case delta
        case scoreBefore = "score_before"
        case scoreAfter = "score_after"
        case reason
        case metadata
        case occurredAt = "occurred_at"
    }
}

private struct SupabaseAppEventPayload: Encodable {
    let id: UUID
    let userID: UUID
    let deviceID: UUID
    let eventType: String
    let entityType: String
    let entityID: UUID
    let properties: [String: String]
    let occurredAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "user_id"
        case deviceID = "device_id"
        case eventType = "event_type"
        case entityType = "entity_type"
        case entityID = "entity_id"
        case properties
        case occurredAt = "occurred_at"
    }
}

private extension BrainLockAnalyticsEvent {
    var supabaseEventType: String {
        switch type {
        case .blockedAttempt:
            return "unlock_requested"
        case .grantedUnlock:
            return "unlock_granted"
        case .detoxCompleted:
            return "detox_completed"
        case .dailyRecovery:
            return "daily_recovery"
        }
    }
}
