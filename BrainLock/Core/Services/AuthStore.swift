import Combine
import CryptoKit
import Foundation
import Security

struct BrainLockAuthUser: Codable, Equatable {
    let id: UUID?
    let email: String?
}

struct BrainLockAuthSession: Codable, Equatable {
    let accessToken: String
    let refreshToken: String
    let tokenType: String
    let expiresAt: Date
    let user: BrainLockAuthUser

    var isExpired: Bool {
        expiresAt <= Date().addingTimeInterval(60)
    }
}

enum SupabaseConfigurationError: LocalizedError {
    case missingHost
    case invalidHost(String)
    case invalidURL(String)
    case missingAnonKey

    var errorDescription: String? {
        switch self {
        case .missingHost:
            return "Supabase host is missing. Add BRAINLOCK_SUPABASE_HOST to Config/Secrets.xcconfig."
        case .invalidHost(let value):
            return "Supabase host is invalid: \(value)"
        case .invalidURL(let value):
            return "Supabase URL is invalid: \(value). In Secrets.xcconfig, store only the host without https://."
        case .missingAnonKey:
            return "Supabase anon key is missing. Add it to Config/Secrets.xcconfig."
        }
    }
}

enum SupabaseAuthError: LocalizedError {
    case invalidEmail
    case weakPassword
    case emailConfirmationRequired
    case missingSession
    case responseDecodingFailed
    case api(String)

    var errorDescription: String? {
        switch self {
        case .invalidEmail:
            return "Enter a valid email address."
        case .weakPassword:
            return "Password must be at least 6 characters."
        case .emailConfirmationRequired:
            return "Sign-up succeeded, but no session was returned. Check your email or disable email confirmation in Supabase Auth for instant testing."
        case .missingSession:
            return "No session was returned by Supabase."
        case .responseDecodingFailed:
            return "Could not decode the Supabase response."
        case .api(let message):
            return message
        }
    }
}

private enum AuthRestoreError: LocalizedError {
    case timedOut

    var errorDescription: String? {
        switch self {
        case .timedOut:
            return "Session restore timed out. Sign in again."
        }
    }
}

struct SupabaseConfiguration {
    let projectURL: URL
    let anonKey: String

    static func load(from bundle: Bundle = .main) throws -> SupabaseConfiguration {
        let rawHost = bundle.object(forInfoDictionaryKey: "BrainLockSupabaseHost") as? String
        let rawURL = bundle.object(forInfoDictionaryKey: "BrainLockSupabaseURL") as? String
        let rawAnonKey = bundle.object(forInfoDictionaryKey: "BrainLockSupabaseAnonKey") as? String

        let cleanedHost = rawHost?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let cleanedURL = rawURL?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let cleanedAnonKey = rawAnonKey?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        let projectURL: URL

        if !cleanedHost.isEmpty {
            guard cleanedHost.contains("."),
                  !cleanedHost.contains("://"),
                  var components = URLComponents(string: "https://placeholder") else {
                throw SupabaseConfigurationError.invalidHost(cleanedHost)
            }

            components.host = cleanedHost
            components.path = ""

            guard let resolvedURL = components.url else {
                throw SupabaseConfigurationError.invalidHost(cleanedHost)
            }

            projectURL = resolvedURL
        } else if !cleanedURL.isEmpty {
            guard let resolvedURL = URL(string: cleanedURL),
                  resolvedURL.host != nil else {
                throw SupabaseConfigurationError.invalidURL(cleanedURL)
            }

            projectURL = resolvedURL
        } else {
            throw SupabaseConfigurationError.missingHost
        }

        guard !cleanedAnonKey.isEmpty else {
            throw SupabaseConfigurationError.missingAnonKey
        }

        return SupabaseConfiguration(projectURL: projectURL, anonKey: cleanedAnonKey)
    }
}

private struct SupabaseAuthResponse: Decodable {
    let accessToken: String?
    let refreshToken: String?
    let expiresIn: Int?
    let expiresAt: Double?
    let tokenType: String?
    let user: BrainLockAuthUser?

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case expiresIn = "expires_in"
        case expiresAt = "expires_at"
        case tokenType = "token_type"
        case user
    }
}

private struct SupabaseErrorEnvelope: Decodable {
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
        errorDescription ?? msg ?? message ?? error ?? "Supabase request failed."
    }
}

private struct SignUpMetadata: Encodable {
    let displayName: String?
    let discoverySource: String?
    let timezone: String

    enum CodingKeys: String, CodingKey {
        case displayName = "display_name"
        case discoverySource = "discovery_source"
        case timezone
    }
}

private struct SignUpRequest: Encodable {
    let email: String
    let password: String
    let data: SignUpMetadata?
}

private struct SignInRequest: Encodable {
    let email: String
    let password: String
}

private struct AppleIDTokenRequest: Encodable {
    let provider = "apple"
    let idToken: String
    let nonce: String

    enum CodingKeys: String, CodingKey {
        case provider
        case idToken = "id_token"
        case nonce
    }
}

private struct PasswordResetRequest: Encodable {
    let email: String
}

private struct RefreshRequest: Encodable {
    let refreshToken: String

    enum CodingKeys: String, CodingKey {
        case refreshToken = "refresh_token"
    }
}

private enum KeychainStore {
    static func save(_ data: Data, service: String, account: String) throws {
        try delete(service: service, account: account)

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: data
        ]

        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw SupabaseAuthError.api("Could not save auth session securely.")
        }
    }

    static func load(service: String, account: String) throws -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)

        if status == errSecItemNotFound {
            return nil
        }

        guard status == errSecSuccess, let data = item as? Data else {
            throw SupabaseAuthError.api("Could not load auth session from secure storage.")
        }

        return data
    }

    static func delete(service: String, account: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]

        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw SupabaseAuthError.api("Could not clear auth session from secure storage.")
        }
    }
}

private actor SupabaseAuthClient {
    private let configuration: SupabaseConfiguration
    private let session: URLSession

    init(configuration: SupabaseConfiguration, session: URLSession = .brainLockAuthSession) {
        self.configuration = configuration
        self.session = session
    }

    func signUp(email: String, password: String, metadata: SignUpMetadata?) async throws -> BrainLockAuthSession {
        let request = try makeRequest(
            path: "/auth/v1/signup",
            method: "POST",
            body: SignUpRequest(email: email, password: password, data: metadata)
        )

        let response: SupabaseAuthResponse = try await perform(request, decode: SupabaseAuthResponse.self)
        return try makeSession(from: response)
    }

    func signIn(email: String, password: String) async throws -> BrainLockAuthSession {
        let request = try makeRequest(
            path: "/auth/v1/token",
            method: "POST",
            queryItems: [URLQueryItem(name: "grant_type", value: "password")],
            body: SignInRequest(email: email, password: password)
        )

        let response: SupabaseAuthResponse = try await perform(request, decode: SupabaseAuthResponse.self)
        return try makeSession(from: response)
    }

    func signInWithApple(identityToken: String, nonce: String) async throws -> BrainLockAuthSession {
        let request = try makeRequest(
            path: "/auth/v1/token",
            method: "POST",
            queryItems: [URLQueryItem(name: "grant_type", value: "id_token")],
            body: AppleIDTokenRequest(idToken: identityToken, nonce: nonce)
        )

        let response: SupabaseAuthResponse = try await perform(request, decode: SupabaseAuthResponse.self)
        return try makeSession(from: response)
    }

    func requestPasswordReset(email: String) async throws {
        let request = try makeRequest(
            path: "/auth/v1/recover",
            method: "POST",
            body: PasswordResetRequest(email: email)
        )

        _ = try await performStatusOnly(request)
    }

    func refreshSession(refreshToken: String) async throws -> BrainLockAuthSession {
        let request = try makeRequest(
            path: "/auth/v1/token",
            method: "POST",
            queryItems: [URLQueryItem(name: "grant_type", value: "refresh_token")],
            body: RefreshRequest(refreshToken: refreshToken)
        )

        let response: SupabaseAuthResponse = try await perform(request, decode: SupabaseAuthResponse.self)
        return try makeSession(from: response)
    }

    func signOut(accessToken: String) async throws {
        let request = try makeRequest(
            path: "/auth/v1/logout",
            method: "POST",
            bearerToken: accessToken
        )

        _ = try await performStatusOnly(request)
    }

    private func makeRequest(
        path: String,
        method: String,
        queryItems: [URLQueryItem] = [],
        bearerToken: String? = nil
    ) throws -> URLRequest {
        try makeRequest(
            path: path,
            method: method,
            queryItems: queryItems,
            body: Optional<Data>.none,
            bearerToken: bearerToken
        )
    }

    private func makeRequest<Body: Encodable>(
        path: String,
        method: String,
        queryItems: [URLQueryItem] = [],
        body: Body? = nil,
        bearerToken: String? = nil
    ) throws -> URLRequest {
        guard var components = URLComponents(url: configuration.projectURL, resolvingAgainstBaseURL: false) else {
            throw SupabaseConfigurationError.invalidURL(configuration.projectURL.absoluteString)
        }

        components.path = path
        components.queryItems = queryItems.isEmpty ? nil : queryItems

        guard let url = components.url else {
            throw SupabaseConfigurationError.invalidURL(configuration.projectURL.absoluteString)
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue(configuration.anonKey, forHTTPHeaderField: "apikey")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        if let bearerToken {
            request.setValue("Bearer \(bearerToken)", forHTTPHeaderField: "Authorization")
        }

        if let body {
            request.httpBody = try JSONEncoder().encode(body)
        }

        request.timeoutInterval = 12
        return request
    }

    private func perform<Response: Decodable>(_ request: URLRequest, decode type: Response.Type) async throws -> Response {
        let (data, response) = try await session.data(for: request)
        try validate(response: response, data: data)

        do {
            return try JSONDecoder().decode(Response.self, from: data)
        } catch {
            throw SupabaseAuthError.responseDecodingFailed
        }
    }

    private func performStatusOnly(_ request: URLRequest) async throws -> Int {
        let (data, response) = try await session.data(for: request)
        try validate(response: response, data: data)
        return (response as? HTTPURLResponse)?.statusCode ?? 200
    }

    private func validate(response: URLResponse, data: Data) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw SupabaseAuthError.api("No HTTP response was returned.")
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            if let envelope = try? JSONDecoder().decode(SupabaseErrorEnvelope.self, from: data) {
                throw SupabaseAuthError.api(envelope.readableMessage)
            }

            if let raw = String(data: data, encoding: .utf8), !raw.isEmpty {
                throw SupabaseAuthError.api(raw)
            }

            throw SupabaseAuthError.api("Supabase request failed with status \(httpResponse.statusCode).")
        }
    }

    private func makeSession(from response: SupabaseAuthResponse) throws -> BrainLockAuthSession {
        guard let accessToken = response.accessToken,
              let refreshToken = response.refreshToken,
              let user = response.user else {
            if response.user != nil {
                throw SupabaseAuthError.emailConfirmationRequired
            }

            throw SupabaseAuthError.missingSession
        }

        let expiresAt: Date

        if let absolute = response.expiresAt {
            expiresAt = Date(timeIntervalSince1970: absolute)
        } else if let expiresIn = response.expiresIn {
            expiresAt = Date().addingTimeInterval(TimeInterval(expiresIn))
        } else {
            expiresAt = Date().addingTimeInterval(3600)
        }

        return BrainLockAuthSession(
            accessToken: accessToken,
            refreshToken: refreshToken,
            tokenType: response.tokenType ?? "bearer",
            expiresAt: expiresAt,
            user: user
        )
    }
}

private extension URLSession {
    static var brainLockAuthSession: URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 12
        configuration.timeoutIntervalForResource = 18
        configuration.waitsForConnectivity = false
        return URLSession(configuration: configuration)
    }
}

enum AppleSignInNonce {
    static func randomString(length: Int = 32) -> String {
        precondition(length > 0)

        let characters = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        var result = ""
        var remainingLength = length

        while remainingLength > 0 {
            var random: UInt8 = 0
            let status = SecRandomCopyBytes(kSecRandomDefault, 1, &random)

            guard status == errSecSuccess else {
                return UUID().uuidString
                    .replacingOccurrences(of: "-", with: "")
                    .prefix(length)
                    .description
            }

            if Int(random) < characters.count {
                result.append(characters[Int(random)])
                remainingLength -= 1
            }
        }

        return result
    }

    static func sha256(_ input: String) -> String {
        let inputData = Data(input.utf8)
        let hashedData = SHA256.hash(data: inputData)
        return hashedData.map { String(format: "%02x", $0) }.joined()
    }
}

@MainActor
final class AuthStore: ObservableObject {
    static let shared = AuthStore()

    @Published private(set) var session: BrainLockAuthSession?
    @Published private(set) var isRestoringSession = false
    @Published private(set) var isSubmitting = false
    @Published private(set) var configurationError: String?
    @Published private(set) var authMessage: String?

    private let keychainService = "com.brainlock.app.auth"
    private let keychainAccount = "supabase.session"
    private var client: SupabaseAuthClient?
    private var activeRestoreID: UUID?
    private var hasStartedInitialRestore = false

    private init() {
        LaunchDiagnostics.mark("AuthStore.init")
    }

    var isAuthenticated: Bool {
        session != nil
    }

    var currentUserEmail: String? {
        session?.user.email
    }

    func clearMessage() {
        authMessage = nil
    }

    func clearPersistedSessionForFreshInstall() {
        session = nil
        authMessage = nil
        clearStoredSessionSilently()
    }

    func startSessionRestoreIfNeeded() async {
        guard !hasStartedInitialRestore else { return }
        hasStartedInitialRestore = true
        await restoreSession(showLoading: false)
    }

    func restoreSession(showLoading: Bool = true) async {
        LaunchDiagnostics.mark("AuthStore.restore.start")
        let restoreID = UUID()
        activeRestoreID = restoreID
        isRestoringSession = showLoading
        authMessage = nil

        let timeoutTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 8_000_000_000)
            self?.failRestoreIfStillPending(restoreID)
        }

        defer {
            timeoutTask.cancel()

            if activeRestoreID == restoreID {
                isRestoringSession = false
                activeRestoreID = nil
            }

            LaunchDiagnostics.mark("AuthStore.restore.end restoring=\(isRestoringSession) authenticated=\(session != nil)")
        }

        do {
            let client = try configuredClient()
            LaunchDiagnostics.mark("AuthStore.restore.configuredClient")
            configurationError = nil

            guard let storedSession = try loadStoredSession() else {
                guard isCurrentRestore(restoreID) else { return }
                LaunchDiagnostics.mark("AuthStore.restore.noStoredSession")
                session = nil
                return
            }

            if storedSession.isExpired {
                LaunchDiagnostics.mark("AuthStore.restore.refreshExpiredSession")
                let refreshedSession = try await client.refreshSession(refreshToken: storedSession.refreshToken)
                guard isCurrentRestore(restoreID) else { return }
                try persist(session: refreshedSession)
                session = refreshedSession
                SupabaseSyncStore.shared.scheduleSync(reason: .auth)
                LaunchDiagnostics.mark("AuthStore.restore.refreshed")
                return
            }

            guard isCurrentRestore(restoreID) else { return }
            session = storedSession
            SupabaseSyncStore.shared.scheduleSync(reason: .auth)
            LaunchDiagnostics.mark("AuthStore.restore.loadedStoredSession")
        } catch let error as SupabaseConfigurationError {
            guard isCurrentRestore(restoreID) else { return }
            configurationError = error.localizedDescription
            session = nil
            LaunchDiagnostics.mark("AuthStore.restore.configurationError \(error.localizedDescription)")
        } catch {
            guard isCurrentRestore(restoreID) else { return }
            session = nil
            authMessage = "Saved session expired. Sign in again."
            clearStoredSessionSilently()
            LaunchDiagnostics.mark("AuthStore.restore.error \(error.localizedDescription)")
        }
    }

    private func failRestoreIfStillPending(_ restoreID: UUID) {
        guard activeRestoreID == restoreID else { return }
        session = nil
        isRestoringSession = false
        activeRestoreID = nil
        authMessage = AuthRestoreError.timedOut.localizedDescription
        clearStoredSessionSilently()
        LaunchDiagnostics.mark("AuthStore.restore.timeout")
    }

    private func isCurrentRestore(_ restoreID: UUID) -> Bool {
        activeRestoreID == restoreID
    }

    func signIn(email: String, password: String) async -> Bool {
        clearMessage()

        do {
            let normalizedEmail = try validatedEmail(email)
            let validatedPassword = try validatedPassword(password)
            let client = try configuredClient()

            configurationError = nil
            isSubmitting = true
            defer { isSubmitting = false }

            let signedInSession = try await client.signIn(email: normalizedEmail, password: validatedPassword)
            try persist(session: signedInSession)
            session = signedInSession
            SupabaseSyncStore.shared.scheduleSync(reason: .auth)
            return true
        } catch {
            authMessage = error.localizedDescription
            return false
        }
    }

    func signUp(email: String, password: String) async -> Bool {
        clearMessage()

        do {
            let normalizedEmail = try validatedEmail(email)
            let validatedPassword = try validatedPassword(password)
            let client = try configuredClient()
            let metadata = signUpMetadata()

            configurationError = nil
            isSubmitting = true
            defer { isSubmitting = false }

            let signedUpSession = try await client.signUp(
                email: normalizedEmail,
                password: validatedPassword,
                metadata: metadata
            )
            try persist(session: signedUpSession)
            session = signedUpSession
            SupabaseSyncStore.shared.scheduleSync(reason: .auth)
            return true
        } catch {
            authMessage = error.localizedDescription
            return false
        }
    }

    func signInWithApple(identityToken: String, nonce: String) async -> Bool {
        clearMessage()

        do {
            let client = try configuredClient()

            configurationError = nil
            isSubmitting = true
            defer { isSubmitting = false }

            let signedInSession = try await client.signInWithApple(
                identityToken: identityToken,
                nonce: nonce
            )
            try persist(session: signedInSession)
            session = signedInSession
            SupabaseSyncStore.shared.scheduleSync(reason: .auth)
            return true
        } catch {
            authMessage = error.localizedDescription
            return false
        }
    }

    func requestPasswordReset(email: String) async -> Bool {
        clearMessage()

        do {
            let normalizedEmail = try validatedEmail(email)
            let client = try configuredClient()

            configurationError = nil
            isSubmitting = true
            defer { isSubmitting = false }

            try await client.requestPasswordReset(email: normalizedEmail)
            authMessage = nil
            return true
        } catch {
            authMessage = error.localizedDescription
            return false
        }
    }

    func signOut() async {
        isSubmitting = true
        defer { isSubmitting = false }

        let currentAccessToken = session?.accessToken
        session = nil
        authMessage = nil
        clearStoredSessionSilently()

        do {
            let client = try configuredClient()

            if let currentAccessToken {
                try await client.signOut(accessToken: currentAccessToken)
            }
        } catch {
        }
    }

    private func configuredClient() throws -> SupabaseAuthClient {
        if let client {
            return client
        }

        let configuration = try SupabaseConfiguration.load()
        let client = SupabaseAuthClient(configuration: configuration)
        self.client = client
        return client
    }

    private func validatedEmail(_ email: String) throws -> String {
        let normalized = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard normalized.contains("@"), normalized.contains(".") else {
            throw SupabaseAuthError.invalidEmail
        }

        return normalized
    }

    private func validatedPassword(_ password: String) throws -> String {
        let normalized = password.trimmingCharacters(in: .whitespacesAndNewlines)

        guard normalized.count >= 6 else {
            throw SupabaseAuthError.weakPassword
        }

        return normalized
    }

    private func signUpMetadata() -> SignUpMetadata {
        let defaults = BrainLockSharedValues.defaults
        let petName = normalizedMetadataValue(
            defaults.string(forKey: BrainLockSharedValues.onboardingPetNameKey)
                ?? UserDefaults.standard.string(forKey: BrainLockSharedValues.onboardingPetNameKey),
            maxLength: 40
        )
        let discoverySource = normalizedMetadataValue(
            defaults.string(forKey: BrainLockSharedValues.onboardingDiscoverySourceKey)
                ?? UserDefaults.standard.string(forKey: BrainLockSharedValues.onboardingDiscoverySourceKey),
            maxLength: 60
        )

        return SignUpMetadata(
            displayName: petName,
            discoverySource: discoverySource,
            timezone: TimeZone.current.identifier
        )
    }

    private func normalizedMetadataValue(_ value: String?, maxLength: Int) -> String? {
        let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? nil : String(trimmed.prefix(maxLength))
    }

    private func persist(session: BrainLockAuthSession) throws {
        let encoder = JSONEncoder()
        let data = try encoder.encode(session)
        try KeychainStore.save(data, service: keychainService, account: keychainAccount)
    }

    private func loadStoredSession() throws -> BrainLockAuthSession? {
        guard let data = try KeychainStore.load(service: keychainService, account: keychainAccount) else {
            return nil
        }

        return try JSONDecoder().decode(BrainLockAuthSession.self, from: data)
    }

    private func clearStoredSessionSilently() {
        try? KeychainStore.delete(service: keychainService, account: keychainAccount)
    }
}
