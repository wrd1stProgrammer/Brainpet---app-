import Foundation
import RevenueCat

enum RevenueCatConfigurationError: LocalizedError {
    case missingAPIKey

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "RevenueCat API key is missing. Add REVENUECAT_API_KEY to Config/Secrets.xcconfig."
        }
    }
}

@MainActor
final class RevenueCatSubscriptionStore: ObservableObject {
    static let shared = RevenueCatSubscriptionStore()

    static let expectedProductIDs = [
        "brainpet_pro_monthly",
        "brainpet_pro_yearly",
        "brainpet_pro_yearly_trial",
        "brainpet_pro_yearly_downsell"
    ]

    @Published private(set) var isConfigured = false
    @Published private(set) var configuredAppUserID: String?
    @Published private(set) var packages: [Package] = []
    @Published private(set) var isLoadingOfferings = false
    @Published private(set) var isPurchasing = false
    @Published private(set) var isRestoring = false
    @Published private(set) var activeEntitlementID: String?
    @Published private(set) var customerInfo: CustomerInfo?
    @Published private(set) var hasInitialStatusBeenFetched = false
    @Published var errorMessage: String?

    private let acceptedEntitlementIDs = ["pro", "BrainPet Pro"]
    private let offeringIdentifiers = ["default", "downsell"]
    private var isRefreshingCustomerInfo = false

    private init() {
        configure()
    }

    var hasProAccess: Bool {
        activeEntitlementID != nil
    }

    var packageByProductID: [String: Package] {
        Dictionary(uniqueKeysWithValues: packages.map { ($0.storeProduct.productIdentifier, $0) })
    }

    var missingProductIDs: [String] {
        let loadedProductIDs = Set(packages.map(\.storeProduct.productIdentifier))
        return Self.expectedProductIDs.filter { !loadedProductIDs.contains($0) }
    }

    func configure(appUserID: String? = nil) {
        guard !isConfigured else {
            if configuredAppUserID != appUserID {
                identify(appUserID: appUserID)
            }

            return
        }

        do {
            let apiKey = try Self.loadAPIKey()

            #if DEBUG
            Purchases.logLevel = .debug
            #endif

            Purchases.configure(withAPIKey: apiKey, appUserID: appUserID)
            isConfigured = true
            configuredAppUserID = appUserID
            errorMessage = nil
            refreshCustomerInfo()
            loadOfferings()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func loadPaywallData(appUserID: String? = nil) {
        let wasConfigured = isConfigured
        configure(appUserID: appUserID)

        guard isConfigured, wasConfigured else { return }

        refreshCustomerInfo()
        loadOfferings()
    }

    func identify(appUserID: String?) {
        guard let appUserID, !appUserID.isEmpty else {
            logOut()
            return
        }

        guard isConfigured else {
            configure(appUserID: appUserID)
            return
        }

        guard configuredAppUserID != appUserID else { return }

        Purchases.shared.logIn(appUserID) { [weak self] customerInfo, _, error in
            Task { @MainActor in
                guard let self else { return }

                if let error {
                    self.errorMessage = error.localizedDescription
                    self.hasInitialStatusBeenFetched = true
                    return
                }

                self.configuredAppUserID = appUserID
                self.update(customerInfo: customerInfo)
                self.loadOfferings()
            }
        }
    }

    func logOut() {
        guard isConfigured, configuredAppUserID != nil else { return }

        Purchases.shared.logOut { [weak self] customerInfo, error in
            Task { @MainActor in
                guard let self else { return }

                if let error {
                    self.errorMessage = error.localizedDescription
                    self.hasInitialStatusBeenFetched = true
                    return
                }

                self.configuredAppUserID = nil
                self.update(customerInfo: customerInfo)
                self.loadOfferings()
            }
        }
    }

    func refreshCustomerInfo() {
        guard isConfigured else {
            configure()
            return
        }
        guard !isRefreshingCustomerInfo else { return }

        isRefreshingCustomerInfo = true
        Purchases.shared.getCustomerInfo { [weak self] customerInfo, error in
            Task { @MainActor in
                guard let self else { return }

                self.isRefreshingCustomerInfo = false

                if let error {
                    self.errorMessage = error.localizedDescription
                    self.hasInitialStatusBeenFetched = true
                    return
                }

                self.update(customerInfo: customerInfo)
            }
        }
    }

    func loadOfferings() {
        guard isConfigured else {
            configure()
            return
        }
        guard !isLoadingOfferings else { return }

        isLoadingOfferings = true

        Purchases.shared.getOfferings { [weak self] offerings, error in
            Task { @MainActor in
                guard let self else { return }

                self.isLoadingOfferings = false

                if let error {
                    self.errorMessage = error.localizedDescription
                    return
                }

                guard let offerings else {
                    self.packages = []
                    self.errorMessage = "RevenueCat returned no offerings."
                    return
                }

                let orderedPackages = self.orderedPackages(from: offerings)
                self.packages = orderedPackages

                if orderedPackages.isEmpty {
                    self.errorMessage = "RevenueCat returned no matching packages for expected products: \(Self.expectedProductIDs.joined(separator: ", "))"
                } else if !self.missingProductIDs.isEmpty {
                    self.errorMessage = "RevenueCat did not return products: \(self.missingProductIDs.joined(separator: ", "))"
                } else {
                    self.errorMessage = nil
                }
            }
        }
    }

    func purchase(_ package: Package) {
        guard isConfigured else {
            configure()
            return
        }

        isPurchasing = true

        Purchases.shared.purchase(package: package) { [weak self] _, customerInfo, error, userCancelled in
            Task { @MainActor in
                guard let self else { return }

                self.isPurchasing = false

                if userCancelled {
                    return
                }

                if let error {
                    self.errorMessage = error.localizedDescription
                    return
                }

                self.update(customerInfo: customerInfo)
            }
        }
    }

    func restorePurchases() {
        guard isConfigured else {
            configure()
            return
        }

        isRestoring = true

        Purchases.shared.restorePurchases { [weak self] customerInfo, error in
            Task { @MainActor in
                guard let self else { return }

                self.isRestoring = false

                if let error {
                    self.errorMessage = error.localizedDescription
                    return
                }

                self.update(customerInfo: customerInfo)
            }
        }
    }

    private func orderedPackages(from offerings: Offerings) -> [Package] {
        var packagesByProductID: [String: Package] = [:]
        var candidatePackages = offerings.current?.availablePackages ?? []

        for identifier in offeringIdentifiers {
            candidatePackages.append(contentsOf: offerings.offering(identifier: identifier)?.availablePackages ?? [])
        }

        for package in candidatePackages where Self.expectedProductIDs.contains(package.storeProduct.productIdentifier) {
            packagesByProductID[package.storeProduct.productIdentifier] = package
        }

        return Self.expectedProductIDs.compactMap { packagesByProductID[$0] }
    }

    private func update(customerInfo: CustomerInfo?) {
        self.customerInfo = customerInfo
        hasInitialStatusBeenFetched = true
        activeEntitlementID = acceptedEntitlementIDs.first { entitlementID in
            customerInfo?.entitlements.all[entitlementID]?.isActive == true
        }
    }

    private static func loadAPIKey(from bundle: Bundle = .main) throws -> String {
        let rawValue = bundle.object(forInfoDictionaryKey: "BrainLockRevenueCatAPIKey") as? String
        let apiKey = rawValue?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        guard !apiKey.isEmpty, !apiKey.contains("$(") else {
            throw RevenueCatConfigurationError.missingAPIKey
        }

        return apiKey
    }
}
