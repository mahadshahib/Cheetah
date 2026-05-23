//
//  IAPManager.swift
//  Cheetah
//

import StoreKit

@MainActor
final class IAPManager: ObservableObject {

    static let shared = IAPManager()

    static let productID = "com.mamadshahib.Cheetah.unlimited"

    @Published private(set) var isPurchased: Bool = false
    @Published private(set) var product: Product?
    @Published private(set) var isLoading: Bool = false

    private var transactionListenerTask: Task<Void, Never>?

    private init() {
        transactionListenerTask = listenForTransactions()
        Task {
            await loadProduct()
            await refreshPurchaseStatus()
        }
    }

    deinit {
        transactionListenerTask?.cancel()
    }

    // MARK: - Public API

    func loadProduct() async {
        do {
            let products = try await Product.products(for: [Self.productID])
            self.product = products.first
        } catch {
            print("IAPManager: failed to load products – \(error)")
        }
    }

    func purchase() async throws -> Bool {
        guard let product else { return false }
        isLoading = true
        defer { isLoading = false }

        let result = try await product.purchase()
        switch result {
        case .success(let verification):
            guard case .verified(let transaction) = verification else { return false }
            await transaction.finish()
            isPurchased = true
            persistPurchase(true)
            return true
        case .userCancelled:
            return false
        case .pending:
            return false
        @unknown default:
            return false
        }
    }

    func restorePurchases() async throws {
        isLoading = true
        defer { isLoading = false }
        try await AppStore.sync()
        await refreshPurchaseStatus()
    }

    func refreshPurchaseStatus() async {
        var found = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result, transaction.productID == Self.productID {
                found = true
                break
            }
        }
        isPurchased = found
        persistPurchase(found)
    }

    // MARK: - Private

    private func listenForTransactions() -> Task<Void, Never> {
        Task(priority: .background) {
            for await result in Transaction.updates {
                guard case .verified(let transaction) = result else { continue }
                if transaction.productID == Self.productID {
                    await MainActor.run {
                        self.isPurchased = true
                        self.persistPurchase(true)
                    }
                }
                await transaction.finish()
            }
        }
    }

    private func persistPurchase(_ state: Bool) {
        let _ = KeyChain.save(key: "paid", data: Data(from: state))
    }
}
