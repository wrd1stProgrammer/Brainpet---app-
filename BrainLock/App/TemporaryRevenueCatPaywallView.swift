import RevenueCat
import SwiftUI
import UIKit

private var isBrainPetPaywallIPadCompatibilityLayout: Bool {
    UIDevice.current.userInterfaceIdiom == .pad
}

struct TemporaryRevenueCatPaywallView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.openURL) private var openURL
    @EnvironmentObject private var authStore: AuthStore
    @EnvironmentObject private var subscriptionStore: RevenueCatSubscriptionStore
    @ObservedObject private var localizer = AppLocalizer.shared
    @AppStorage(BrainLockSharedValues.paywallAnnualVariantKey) private var annualVariantRaw = ""
    @State private var selectedPlan = BrainPetPaywallPlan.annual
    @State private var isCloseButtonVisible = false
    @State private var isDownsellSheetPresented = false
    @State private var isDownsellOfferPresented = false
    @State private var shouldContinueAfterEntitlementChange = false
    @State private var entitlementWasActiveWhenActionStarted = false
    @State private var isCloseButtonSuppressed = false

    let onContinue: () -> Void

    private let backgroundColor = Color.white
    private let selectedColor = Color.black
    private let monthlyProductID = "brainpet_pro_monthly"
    private let standardAnnualProductID = "brainpet_pro_yearly"
    private let trialAnnualProductID = "brainpet_pro_yearly_trial"
    private let downsellAnnualProductID = "brainpet_pro_yearly_downsell"

    private var contentMaxWidth: CGFloat {
        isBrainPetPaywallIPadCompatibilityLayout ? 430 : .infinity
    }

    private var heroHeight: CGFloat {
        isBrainPetPaywallIPadCompatibilityLayout ? 238 : 276
    }

    private var scrollBottomPadding: CGFloat {
        isBrainPetPaywallIPadCompatibilityLayout ? 194 : 214
    }

    private var copy: BrainPetPaywallCopy {
        BrainPetPaywallCopy(language: localizer.resolvedLanguage)
    }

    private var annualVariant: BrainPetPaywallVariant {
        annualVariantRaw == BrainPetPaywallVariant.trial.rawValue ? .trial : .standard
    }

    private var annualProductID: String {
        annualVariant == .trial ? trialAnnualProductID : standardAnnualProductID
    }

    private var annualPackage: Package? {
        let packages = subscriptionStore.packageByProductID

        if let preferredPackage = packages[annualProductID] {
            return preferredPackage
        }

        return annualVariant == .trial
            ? packages[standardAnnualProductID]
            : packages[trialAnnualProductID]
    }

    private var monthlyPackage: Package? {
        subscriptionStore.packageByProductID[monthlyProductID]
    }

    private var isSelectedAnnualTrialPackage: Bool {
        selectedPlan == .annual && annualPackage?.storeProduct.productIdentifier == trialAnnualProductID
    }

    private var selectedPackage: Package? {
        switch selectedPlan {
        case .annual:
            return annualPackage
        case .monthly:
            return monthlyPackage
        }
    }

    private var standardAnnualPackage: Package? {
        subscriptionStore.packageByProductID[standardAnnualProductID]
    }

    private var downsellPackage: Package? {
        subscriptionStore.packageByProductID[downsellAnnualProductID]
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            backgroundColor
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    hero
                        .overlay(alignment: .topTrailing) {
                            if isCloseButtonVisible {
                                paywallCloseButton
                                    .padding(.top, 14)
                                    .padding(.trailing, 18)
                                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
                            }
                        }

                    title
                        .padding(.top, 2)

                    planSection
                        .padding(.top, 0)

                    reviewSection
                        .padding(.top, 8)

                    legalActions
                        .padding(.top, 4)
                }
                .padding(.bottom, scrollBottomPadding)
                .frame(maxWidth: contentMaxWidth)
                .frame(maxWidth: .infinity)
            }

            fixedBottomBar

            if isDownsellSheetPresented, let downsellPackage {
                BrainPetDownsellTeaserOverlay(
                    package: downsellPackage,
                    originalPackage: standardAnnualPackage,
                    isPurchasing: subscriptionStore.isPurchasing,
                    onClose: {
                        withAnimation(.easeOut(duration: 0.18)) {
                            isDownsellSheetPresented = false
                        }
                    },
                    onRedeem: {
                        withAnimation(.easeOut(duration: 0.18)) {
                            isDownsellSheetPresented = false
                        }
                        Task { @MainActor in
                            try? await Task.sleep(for: .milliseconds(180))
                            guard !Task.isCancelled else { return }
                            isDownsellOfferPresented = true
                        }
                    }
                )
                .transition(.opacity)
                .zIndex(20)
            }
        }
        .task {
            assignAnnualVariantIfNeeded()
            subscriptionStore.loadPaywallData(appUserID: authStore.session?.user.id?.uuidString)
            await revealCloseButtonAfterDelay()
        }
        .onChange(of: subscriptionStore.hasProAccess) { _, hasAccess in
            if hasAccess {
                continueIfEntitlementConfirmed()
            }
        }
        .onChange(of: subscriptionStore.isPurchasing) { wasPurchasing, isPurchasing in
            if wasPurchasing, !isPurchasing {
                continueIfEntitlementConfirmed()
            }
        }
        .onChange(of: subscriptionStore.isRestoring) { wasRestoring, isRestoring in
            if wasRestoring, !isRestoring {
                continueIfEntitlementConfirmed()
            }
        }
        .onChange(of: subscriptionStore.packages.map { $0.storeProduct.productIdentifier }.joined(separator: "|")) { _, _ in
            selectAvailablePlanIfNeeded()
        }
        .fullScreenCover(isPresented: $isDownsellOfferPresented) {
            if let downsellPackage {
                BrainPetDownsellOfferView(
                    package: downsellPackage,
                    originalPackage: standardAnnualPackage,
                    isPurchasing: subscriptionStore.isPurchasing,
                    onClose: {
                        isDownsellOfferPresented = false
                    },
                    onFullPrice: {
                        isDownsellOfferPresented = false
                    },
                    onClaim: {
                        beginEntitlementAction()
                        subscriptionStore.purchase(downsellPackage)
                    }
                )
            }
        }
    }

    private var hero: some View {
        PaywallHeroImage(imageName: "paywall")
            .frame(height: heroHeight)
            .clipped()
            .accessibilityHidden(true)
    }

    private var paywallCloseButton: some View {
        Button(action: handleCloseButtonTap) {
            Image(systemName: "xmark")
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundStyle(.black.opacity(0.50))
                .frame(width: 30, height: 30)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(copy.closeTitle)
    }

    private var title: some View {
        VStack(spacing: 4) {
            Text(copy.chooseTitle)
                .font(.system(size: 42, weight: .black, design: .rounded))
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)
                .lineLimit(1)
                .minimumScaleFactor(0.72)

            Text("BrainPet Plan")
                .font(.system(size: 43, weight: .black, design: .rounded))
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .padding(.horizontal, 24)
    }

    private var planSection: some View {
        VStack(spacing: 12) {
            BrainPetPlanCard(
                title: copy.annualTitle,
                priceText: billingPriceText(for: annualPackage),
                billingPeriodTitle: copy.yearPeriod,
                footnote: annualPackage?.storeProduct.productIdentifier == trialAnnualProductID ? copy.annualTrialBillingNote : copy.annualBillingNote,
                badge: annualPackage?.storeProduct.productIdentifier == trialAnnualProductID ? copy.freeTrialBadge : copy.bestValueBadge,
                package: annualPackage,
                isSelected: selectedPlan == .annual,
                selectedColor: selectedColor
            ) {
                selectedPlan = .annual
            }

            BrainPetPlanCard(
                title: copy.monthlyTitle,
                priceText: billingPriceText(for: monthlyPackage),
                billingPeriodTitle: copy.monthPeriod,
                footnote: monthlyPackage == nil ? nil : copy.monthlyBillingNote,
                badge: nil,
                package: monthlyPackage,
                isSelected: selectedPlan == .monthly,
                selectedColor: selectedColor
            ) {
                selectedPlan = .monthly
            }
        }
        .padding(.horizontal, 24)
    }

    private var reviewSection: some View {
        VStack(spacing: 23) {
            ForEach(copy.reviews) { review in
                BrainPetPaywallReviewView(review: review)
            }
        }
        .padding(.horizontal, 32)
    }

    private var legalActions: some View {
        HStack(spacing: 10) {
            Button(copy.privacyTitle) {
                openURL(brainLockPrivacyPolicyURL)
            }

            Text("•")

            Button(copy.termsTitle) {
                openURL(brainLockTermsOfServiceURL)
            }

            Text("•")

            Button(subscriptionStore.isRestoring ? copy.restoringTitle : copy.restoreTitle) {
                beginEntitlementAction()
                subscriptionStore.restorePurchases()
            }
            .disabled(subscriptionStore.isRestoring)
        }
        .font(.system(size: 12, weight: .bold, design: .rounded))
        .foregroundStyle(.black.opacity(0.52))
        .buttonStyle(.plain)
        .padding(.horizontal, 20)
    }

    private var fixedBottomBar: some View {
        VStack(spacing: 0) {
            VStack(spacing: 9) {
                VStack(spacing: 3) {
                    HStack(spacing: 7) {
                        Image(systemName: isSelectedAnnualTrialPackage ? "gift.fill" : "checkmark.circle.fill")
                            .font(.system(size: 15, weight: .black))
                            .foregroundStyle(.black)

                        Text(bottomPrimaryMessage)
                            .font(.system(size: 18, weight: .black, design: .rounded))
                            .foregroundStyle(.black)
                            .lineLimit(1)
                            .minimumScaleFactor(0.72)
                    }
                }

                if selectedPackage == nil {
                    Text(subscriptionStore.isLoadingOfferings ? copy.loadingProductsTitle : copy.productsUnavailableTitle)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(.black.opacity(0.46))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 12)
                }

                Button(action: handlePrimaryButtonTap) {
                    HStack(spacing: 10) {
                        if subscriptionStore.isPurchasing || subscriptionStore.isLoadingOfferings {
                            ProgressView()
                                .tint(.white)
                        }

                        Text(primaryButtonTitle)
                            .font(.system(size: 21, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        Capsule(style: .continuous)
                            .fill(subscriptionStore.isLoadingOfferings ? Color.black.opacity(0.34) : Color.black)
                    )
                }
                .buttonStyle(.plain)
                .disabled(subscriptionStore.isPurchasing || subscriptionStore.isLoadingOfferings)
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .frame(maxWidth: contentMaxWidth)
        }
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                colors: [
                    backgroundColor.opacity(0.0),
                    backgroundColor.opacity(0.94),
                    backgroundColor
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea(edges: .bottom)
        )
    }

    private var primaryButtonTitle: String {
        if subscriptionStore.isPurchasing {
            return copy.purchasingTitle
        }

        if subscriptionStore.isLoadingOfferings {
            return copy.loadingPricesButtonTitle
        }

        if selectedPackage == nil {
            return copy.retryTitle
        }

        return isSelectedAnnualTrialPackage ? copy.startTrialTitle : copy.continueTitle
    }

    private var bottomPrimaryMessage: String {
        guard selectedPackage != nil else {
            return subscriptionStore.isLoadingOfferings ? copy.loadingPricesButtonTitle : copy.priceUnavailableTitle
        }

        return isSelectedAnnualTrialPackage ? copy.noPaymentTodayTitle : copy.cancelAnytimeTitle
    }

    private func handlePrimaryButtonTap() {
        guard let package = selectedPackage else {
            subscriptionStore.loadPaywallData(appUserID: authStore.session?.user.id?.uuidString)
            return
        }

        isCloseButtonSuppressed = true
        isCloseButtonVisible = false
        beginEntitlementAction()
        subscriptionStore.purchase(package)
    }

    private func handleCloseButtonTap() {
        guard downsellPackage != nil else {
            subscriptionStore.loadPaywallData(appUserID: authStore.session?.user.id?.uuidString)
            return
        }

        isDownsellSheetPresented = true
    }

    private func assignAnnualVariantIfNeeded() {
        guard annualVariantRaw.isEmpty else { return }

        // Use the stable device ID to ensure a consistent 50/50 split across users
        let deviceID = SupabaseSyncStore.shared.stableDeviceID().uuidString

        // Take the last character of the UUID. Even hex chars = trial, odd = standard.
        // This provides a deterministic 50/50 distribution.
        let lastChar = deviceID.last?.lowercased() ?? "0"
        let isEven = "02468ace".contains(lastChar)

        annualVariantRaw = isEven
            ? BrainPetPaywallVariant.trial.rawValue
            : BrainPetPaywallVariant.standard.rawValue
    }

    private func beginEntitlementAction() {
        entitlementWasActiveWhenActionStarted = subscriptionStore.hasProAccess
        shouldContinueAfterEntitlementChange = true
    }

    private func resetEntitlementContinuation() {
        shouldContinueAfterEntitlementChange = false
        entitlementWasActiveWhenActionStarted = false
    }

    private func continueIfEntitlementConfirmed() {
        guard shouldContinueAfterEntitlementChange else { return }

        guard subscriptionStore.hasProAccess else {
            if !subscriptionStore.isPurchasing, !subscriptionStore.isRestoring {
                resetEntitlementContinuation()
            }
            return
        }

        guard !entitlementWasActiveWhenActionStarted else {
            resetEntitlementContinuation()
            return
        }

        resetEntitlementContinuation()
        onContinue()
    }

    private func selectAvailablePlanIfNeeded() {
        guard selectedPackage == nil else { return }

        if annualPackage != nil {
            selectedPlan = .annual
        } else if monthlyPackage != nil {
            selectedPlan = .monthly
        }
    }

    private func billingPriceText(for package: Package?) -> String {
        if let product = package?.storeProduct {
            return product.localizedPriceString
        }

        return subscriptionStore.isLoadingOfferings ? copy.loadingPriceTitle : copy.priceUnavailableTitle
    }

    private func revealCloseButtonAfterDelay() async {
        guard !isCloseButtonVisible, !isCloseButtonSuppressed else { return }
        try? await Task.sleep(for: .seconds(7))
        guard !Task.isCancelled, !isCloseButtonSuppressed else { return }

        withAnimation(.easeOut(duration: 0.25)) {
            isCloseButtonVisible = true
        }
    }
}

private enum BrainPetPaywallPlan {
    case annual
    case monthly
}

private enum BrainPetPaywallVariant: String {
    case standard
    case trial
}

private struct PaywallHeroImage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShifted = false

    let imageName: String

    var body: some View {
        GeometryReader { proxy in
            if let image = UIImage(named: imageName) ?? Bundle.main.pngImage(named: imageName) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: proxy.size.width + 148, height: proxy.size.height)
                    .offset(x: reduceMotion ? -74 : (isShifted ? -148 : 0))
                    .animation(
                        reduceMotion ? nil : .easeInOut(duration: 12.0).repeatForever(autoreverses: true),
                        value: isShifted
                    )
                    .onAppear {
                        guard !reduceMotion else { return }
                        isShifted = true
                    }
            } else {
                Rectangle()
                    .fill(Color.black.opacity(0.05))
            }
        }
    }

}

private struct BrainPetDownsellTeaserOverlay: View {
    let package: Package
    let originalPackage: Package?
    let isPurchasing: Bool
    let onClose: () -> Void
    let onRedeem: () -> Void

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .bottom) {
                Color.black.opacity(0.30)
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture(perform: onClose)

                BrainPetDownsellTeaserCard(
                    package: package,
                    originalPackage: originalPackage,
                    isPurchasing: isPurchasing,
                    safeAreaBottom: proxy.safeAreaInsets.bottom,
                    onRedeem: onRedeem
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            .ignoresSafeArea(edges: .bottom)
        }
    }
}

private struct BrainPetDownsellTeaserCard: View {
    let package: Package
    let originalPackage: Package?
    let isPurchasing: Bool
    let safeAreaBottom: CGFloat
    let onRedeem: () -> Void

    private var priceText: BrainPetDownsellPriceText {
        .make(downsellPackage: package, originalPackage: originalPackage)
    }

    var body: some View {
        VStack(spacing: 9) {
            DownsellDiscountRibbon(text: priceText.discountLabel)
                .frame(width: 318, height: 78)
                .rotationEffect(.degrees(-3.4))
                .shadow(color: .black.opacity(0.16), radius: 8, y: 5)
                .padding(.top, -38)
                .padding(.bottom, -4)

            DownsellBundlePNGImage(name: "beforeafter")
                .frame(width: 84, height: 84)
                .accessibilityHidden(true)

            Text("Limited time offer")
                .font(.system(size: 42, weight: .black, design: .rounded))
                .foregroundStyle(Color.brainPetDownsellPurple)
                .lineLimit(1)
                .minimumScaleFactor(0.60)
                .padding(.top, 2)

            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(priceText.originalMonthly)
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .strikethrough(true, color: .black)
                    .lineLimit(1)
                    .minimumScaleFactor(0.70)

                Text("\(priceText.discountedMonthly)/mo")
                    .font(.system(size: 39, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 2)

            HStack(alignment: .firstTextBaseline, spacing: 5) {
                Text("Billed as")

                Text(priceText.originalAnnual)
                    .strikethrough(true, color: .black.opacity(0.56))

                Text("\(priceText.discountedAnnual)/year")
            }
            .font(.system(size: 20, weight: .medium, design: .rounded))
            .foregroundStyle(.black.opacity(0.56))
            .lineLimit(1)
            .minimumScaleFactor(0.62)
            .padding(.top, 8)

            Button(action: onRedeem) {
                Text(isPurchasing ? "Processing..." : "Redeem Offer")
                    .font(.system(size: 25, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 19)
                    .background(
                        Capsule(style: .continuous)
                            .fill(Color.brainPetDownsellPurple)
                    )
            }
            .buttonStyle(.plain)
            .disabled(isPurchasing)
            .padding(.top, 20)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, safeAreaBottom + 26)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.brainPetDownsellCream)
                .ignoresSafeArea(edges: .bottom)
        )
        .accessibilityElement(children: .contain)
    }
}

private struct BrainPetDownsellOfferView: View {
    let package: Package
    let originalPackage: Package?
    let isPurchasing: Bool
    let onClose: () -> Void
    let onFullPrice: () -> Void
    let onClaim: () -> Void

    private var priceText: BrainPetDownsellPriceText {
        .make(downsellPackage: package, originalPackage: originalPackage)
    }

    var body: some View {
        GeometryReader { proxy in
            let isCompact = proxy.size.height < 790
            let horizontalPadding: CGFloat = 16

            ZStack(alignment: .topTrailing) {
                Color.brainPetDownsellPurple
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: isCompact ? 15 : 21) {
                        Text("ONE TIME OFFER")
                            .font(.system(size: 34, weight: .medium, design: .rounded))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.72)
                            .padding(.top, isCompact ? 54 : 88)

                        downsellHeroCard
                            .padding(.top, isCompact ? 8 : 18)

                        HStack(alignment: .firstTextBaseline, spacing: 10) {
                            Text(priceText.originalAnnual)
                                .font(.system(size: 23, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                                .strikethrough(true, color: .white)
                                .lineLimit(1)
                                .minimumScaleFactor(0.65)

                            Text("\(priceText.discountedAnnual)/year")
                                .font(.system(size: 36, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                                .minimumScaleFactor(0.52)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, isCompact ? 12 : 20)

                        Text("\(priceText.discountedMonthly)/mo equivalent")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.70))
                            .lineLimit(1)
                            .minimumScaleFactor(0.70)

                        warningLine
                            .padding(.top, isCompact ? 8 : 18)

                        BrainPetDownsellPlanCard(priceText: priceText)
                            .padding(.top, isCompact ? 2 : 8)

                        Button(action: onClaim) {
                            HStack(spacing: 10) {
                                if isPurchasing {
                                    ProgressView()
                                        .tint(.black)
                                }

                                Text(isPurchasing ? "Processing..." : "Claim your one time offer")
                                    .font(.system(size: 23, weight: .black, design: .rounded))
                                    .foregroundStyle(.black)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.70)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 21)
                            .background(Capsule(style: .continuous).fill(Color.white))
                        }
                        .buttonStyle(.plain)
                        .disabled(isPurchasing)
                        .padding(.top, isCompact ? 2 : 14)

                        Button(action: onFullPrice) {
                            Text("I'd rather pay full price")
                                .font(.system(size: 23, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                                .minimumScaleFactor(0.70)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 20)
                                .overlay(
                                    Capsule(style: .continuous)
                                        .stroke(Color.white, lineWidth: 2.8)
                                )
                        }
                        .buttonStyle(.plain)

                        Text("Billed yearly as \(priceText.discountedAnnual)")
                            .font(.system(size: 20, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.68))
                            .lineLimit(1)
                            .minimumScaleFactor(0.62)
                            .padding(.top, 2)
                            .padding(.bottom, proxy.safeAreaInsets.bottom + 16)
                    }
                    .padding(.horizontal, horizontalPadding)
                }

                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 25, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(width: 48, height: 48)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Close")
                .padding(.top, max(proxy.safeAreaInsets.top + 2, 8))
                .padding(.trailing, 18)
            }
        }
    }

    private var downsellHeroCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.white)
                .frame(width: 280, height: 160)

            VStack(spacing: 6) {
                Text(priceText.discountHeadline)
                    .font(.system(size: 58, weight: .black, design: .rounded))
                    .foregroundStyle(.black.opacity(0.92))
                    .lineLimit(1)
                    .minimumScaleFactor(0.45)

                Text("FOREVER")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundStyle(.black.opacity(0.92))
                    .lineLimit(1)
                    .minimumScaleFactor(0.70)
            }
            .padding(.horizontal, 14)
            .frame(width: 280, height: 160)

            sparkle(x: -176, y: -28, size: 33)
            sparkle(x: -158, y: 42, size: 30)
            sparkle(x: 172, y: -35, size: 35)
            sparkle(x: 155, y: 39, size: 38)
            sparkle(x: 188, y: 76, size: 22)
            sparkle(x: -184, y: 72, size: 21)
        }
        .frame(height: 184)
    }

    private var warningLine: some View {
        HStack(spacing: 11) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 25, weight: .semibold))
                .foregroundStyle(.white)

            Text("This offer won't be there once you close it")
                .font(.system(size: 22, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.54)
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }

    private func sparkle(x: CGFloat, y: CGFloat, size: CGFloat) -> some View {
        Text("✦")
            .font(.system(size: size, weight: .black, design: .rounded))
            .foregroundStyle(Color(red: 1.00, green: 0.93, blue: 0.05))
            .offset(x: x, y: y)
            .accessibilityHidden(true)
    }
}

private struct BrainPetDownsellPlanCard: View {
    let priceText: BrainPetDownsellPriceText

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        Text("Yearly")
                            .font(.system(size: 29, weight: .black, design: .rounded))
                            .foregroundStyle(.white)

                        Text("Best value")
                            .font(.system(size: 11, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.white.opacity(0.18), in: Capsule(style: .continuous))
                    }

                    HStack(spacing: 8) {
                        Text(priceText.discountedAnnual)
                            .font(.system(size: 27, weight: .black, design: .rounded))

                        Text("/year")
                            .font(.system(size: 16, weight: .black, design: .rounded))
                            .foregroundStyle(.white.opacity(0.72))
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.62)

                    HStack(spacing: 6) {
                        Text(priceText.originalAnnual)
                            .strikethrough(true, color: .white.opacity(0.64))

                        Text("·")

                        Text("\(priceText.discountedMonthly)/mo equivalent")
                    }
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.62)
                }

                Spacer(minLength: 12)
            }
            .padding(.horizontal, 26)
            .padding(.vertical, 20)
            .background(Color.brainPetDownsellPurple)
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.white, lineWidth: 2.8)
        )
    }
}

private struct DownsellDiscountRibbon: View {
    let text: String

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(Color.brainPetDownsellPurple)
                .shadow(color: .black.opacity(0.16), radius: 6, y: 3)

            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .stroke(Color.black, lineWidth: 4)

            Text(text)
                .font(.system(size: 31, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.56)
                .padding(.horizontal, 14)
        }
    }
}

private struct DownsellBundlePNGImage: View {
    let name: String

    var body: some View {
        Group {
            if let image = UIImage(named: name) ?? Bundle.main.pngImage(named: name) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                Color.clear
            }
        }
    }
}

private struct BrainPetDownsellPriceText {
    let discountHeadline: String
    let discountLabel: String
    let originalMonthly: String
    let discountedMonthly: String
    let originalAnnual: String
    let discountedAnnual: String

    static func make(downsellPackage: Package, originalPackage: Package?) -> BrainPetDownsellPriceText {
        let discountedProduct = downsellPackage.storeProduct
        let originalProduct = originalPackage?.storeProduct ?? discountedProduct
        let discountedAnnualNumber = NSDecimalNumber(decimal: discountedProduct.price)
        let originalAnnualNumber = effectiveOriginalAnnualPrice(
            originalProduct: originalProduct,
            discountedAnnual: discountedAnnualNumber
        )
        let discountedMonthlyNumber = discountedAnnualNumber.dividing(by: NSDecimalNumber(value: 12))
        let originalMonthlyNumber = originalAnnualNumber.dividing(by: NSDecimalNumber(value: 12))

        return BrainPetDownsellPriceText(
            discountHeadline: discountHeadline(original: originalAnnualNumber, discounted: discountedAnnualNumber),
            discountLabel: discountLabel(original: originalAnnualNumber, discounted: discountedAnnualNumber),
            originalMonthly: formattedCurrency(originalMonthlyNumber, product: originalProduct),
            discountedMonthly: formattedCurrency(discountedMonthlyNumber, product: discountedProduct),
            originalAnnual: formattedCurrency(originalAnnualNumber, product: originalProduct),
            discountedAnnual: formattedCurrency(discountedAnnualNumber, product: discountedProduct)
        )
    }

    private static func effectiveOriginalAnnualPrice(
        originalProduct: StoreProduct,
        discountedAnnual: NSDecimalNumber
    ) -> NSDecimalNumber {
        let originalAnnual = NSDecimalNumber(decimal: originalProduct.price)
        guard originalAnnual.compare(discountedAnnual) == .orderedDescending else {
            return discountedAnnual.multiplying(by: NSDecimalNumber(value: 2))
        }

        return originalAnnual
    }

    private static func discountLabel(original: NSDecimalNumber, discounted: NSDecimalNumber) -> String {
        "\(discountHeadline(original: original, discounted: discounted)) FOREVER"
    }

    private static func discountHeadline(original: NSDecimalNumber, discounted: NSDecimalNumber) -> String {
        guard original.doubleValue > 0 else {
            return "50% OFF"
        }

        let percent = ((1.0 - (discounted.doubleValue / original.doubleValue)) * 100.0).rounded()
        let boundedPercent = min(max(Int(percent), 1), 95)
        return "\(boundedPercent)% OFF"
    }

    private static func formattedCurrency(_ price: NSDecimalNumber, product: StoreProduct) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = product.priceFormatter?.locale ?? .current

        if let currencyCode = product.currencyCode ?? product.priceFormatter?.currencyCode {
            formatter.currencyCode = currencyCode
            formatter.maximumFractionDigits = currencyCode == "KRW" ? 0 : 2
            formatter.minimumFractionDigits = currencyCode == "KRW" ? 0 : 2
        } else {
            formatter.maximumFractionDigits = 2
            formatter.minimumFractionDigits = 2
        }

        return formatter.string(from: price) ?? product.localizedPriceString
    }
}

private extension Color {
    static let brainPetDownsellPurple = Color(red: 0.61, green: 0.31, blue: 0.94)
    static let brainPetDownsellCream = Color(red: 1.00, green: 0.97, blue: 0.89)
}

private struct BrainPetPlanCard: View {
    let title: String
    let priceText: String
    let billingPeriodTitle: String
    let footnote: String?
    let badge: String?
    let package: Package?
    let isSelected: Bool
    let selectedColor: Color
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 0) {
                HStack(alignment: .top, spacing: 10) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Text(title)
                                .font(.system(size: 21, weight: .black, design: .rounded))
                                .foregroundStyle(isSelected ? .black : .black.opacity(0.55))
                                .lineLimit(2)
                                .minimumScaleFactor(0.82)
                                .fixedSize(horizontal: false, vertical: true)
                                .layoutPriority(1)

                            if let badge {
                                Text(badge)
                                    .font(.system(size: 11, weight: .black, design: .rounded))
                                    .foregroundStyle(selectedColor)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.72)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(selectedColor.opacity(0.10), in: Capsule(style: .continuous))
                            }
                        }

                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text(priceText)
                                .font(.system(size: 24, weight: .black, design: .rounded))
                                .foregroundStyle(isSelected ? .black : .black.opacity(0.60))
                                .lineLimit(1)
                                .minimumScaleFactor(0.62)

                            if package != nil {
                                Text(billingPeriodTitle)
                                    .font(.system(size: 13, weight: .black, design: .rounded))
                                    .foregroundStyle(.black.opacity(0.45))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.72)
                            }
                        }

                        if let footnote {
                            Text(footnote)
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundStyle(.black.opacity(0.42))
                                .lineLimit(1)
                                .minimumScaleFactor(0.72)
                        }
                    }
                    .layoutPriority(2)

                    Spacer(minLength: 4)

                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 28, weight: .black))
                        .foregroundStyle(isSelected ? selectedColor : .black.opacity(0.34))
                        .accessibilityHidden(true)
                        .padding(.top, 3)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 19)
            }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .stroke(isSelected ? selectedColor : Color.black.opacity(0.42), lineWidth: isSelected ? 3.2 : 2.4)
            )
        }
        .buttonStyle(.plain)
    }
}

private struct BrainPetPaywallReviewView: View {
    let review: BrainPetPaywallReview

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(alignment: .center) {
                HStack(spacing: 4) {
                    ForEach(0..<5, id: \.self) { _ in
                        Image(systemName: "star.fill")
                            .font(.system(size: 15, weight: .black))
                            .foregroundStyle(Color(red: 0.96, green: 0.70, blue: 0.18))
                    }
                }

                Spacer()

                Text(review.name)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(.black.opacity(0.34))
            }

            Text(review.text)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.black)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

private struct BrainPetPaywallReview: Identifiable {
    let id = UUID()
    let name: String
    let text: String
}

private struct BrainPetPaywallCopy {
    let language: AppLanguage

    private var isKorean: Bool {
        language == .korean
    }

    var chooseTitle: String {
        isKorean ? "Choose your" : "Choose your"
    }

    var annualTitle: String {
        isKorean ? "연간 플랜" : "Yearly Plan"
    }

    var monthlyTitle: String {
        isKorean ? "월간 플랜" : "Monthly Plan"
    }

    var bestValueBadge: String {
        isKorean ? "추천" : "Best value"
    }

    var freeTrialBadge: String {
        isKorean ? "3일 무료" : "3 DAYS FREE"
    }

    var yearPeriod: String {
        isKorean ? "연간" : "per year"
    }

    var monthPeriod: String {
        isKorean ? "월간" : "per month"
    }

    var annualBillingNote: String {
        isKorean ? "연 1회 결제" : "Billed yearly"
    }

    var annualTrialBillingNote: String {
        isKorean ? "3일 무료 후 연 1회 결제" : "3 days free, then billed yearly"
    }

    var monthlyBillingNote: String {
        isKorean ? "매월 결제" : "Billed monthly"
    }

    var noPaymentTodayTitle: String {
        isKorean ? "오늘 결제 없음" : "No payment today"
    }

    var cancelAnytimeTitle: String {
        isKorean ? "언제든 취소 가능" : "Cancel anytime"
    }

    var loadingPriceTitle: String {
        isKorean ? "가격 확인 중" : "Loading price"
    }

    var priceUnavailableTitle: String {
        isKorean ? "가격 확인 필요" : "Price unavailable"
    }

    var loadingProductsTitle: String {
        isKorean ? "구독 가격을 불러오는 중입니다." : "Loading subscription prices."
    }

    var productsUnavailableTitle: String {
        isKorean ? "구독 상품을 불러오지 못했어요. 다시 시도해주세요." : "Subscription products could not be loaded. Please try again."
    }

    var loadingPricesButtonTitle: String {
        isKorean ? "가격 확인 중" : "Loading prices"
    }

    var retryTitle: String {
        isKorean ? "다시 시도" : "Retry"
    }

    var continueTitle: String {
        isKorean ? "계속" : "Continue"
    }

    var startTrialTitle: String {
        isKorean ? "무료 체험 시작" : "Start free trial"
    }

    var purchasingTitle: String {
        isKorean ? "처리 중..." : "Processing..."
    }

    var termsTitle: String {
        isKorean ? "이용 약관" : "Terms"
    }

    var privacyTitle: String {
        isKorean ? "개인정보 처리방침" : "Privacy"
    }

    var restoreTitle: String {
        isKorean ? "구매 복원" : "Restore"
    }

    var restoringTitle: String {
        isKorean ? "복원 중..." : "Restoring..."
    }

    var closeTitle: String {
        isKorean ? "닫기" : "Close"
    }

    var reviews: [BrainPetPaywallReview] {
        if isKorean {
            return [
                BrainPetPaywallReview(
                    name: "Min**",
                    text: "인스타를 켜기 전에 한 번 멈추게 해줘서 생각보다 효과가 큽니다. 강제로 끊는 느낌보다 습관을 다시 잡는 느낌이라 계속 쓰고 있어요."
                ),
                BrainPetPaywallReview(
                    name: "Su**",
                    text: "밤마다 쇼츠 보다가 새벽 되는 일이 확 줄었어요. 브레인 상태가 나빠지는 게 은근히 신경 쓰여서 스스로 멈추게 됩니다."
                ),
                BrainPetPaywallReview(
                    name: "Jae**",
                    text: "앱 삭제 없이도 스크롤 시간을 줄일 수 있는 점이 좋습니다. 필요한 앱은 그대로 두고, 무의식적으로 여는 순간만 잡아줘요."
                )
            ]
        }

        return [
            BrainPetPaywallReview(
                name: "Min**",
                text: "The pause before opening Instagram works better than I expected. It feels less like punishment and more like rebuilding the habit."
            ),
            BrainPetPaywallReview(
                name: "Su**",
                text: "My late-night scrolling dropped fast. Seeing my brain pet get worse makes me stop before another endless session starts."
            ),
            BrainPetPaywallReview(
                name: "Jae**",
                text: "I like that I do not have to delete apps. BrainPet catches the automatic opens and gives me just enough friction to choose differently."
            )
        ]
    }
}

private extension Bundle {
    func pngImage(named name: String) -> UIImage? {
        guard let url = url(forResource: name, withExtension: "png") else { return nil }
        return UIImage(contentsOfFile: url.path)
    }
}
