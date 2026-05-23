//
//  PurchaseViewController.swift
//  Cheetah
//

import UIKit
import StoreKit
import ProgressHUD

class PurchaseViewController: UIViewController {

    @IBOutlet weak var purchaseButton: UIButton!
    @IBOutlet weak var restoreButton: UIButton!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var featuresTitleLabel: UILabel!
    @IBOutlet weak var featuresLabel: UILabel!

    private let iap = IAPManager.shared

    override func viewDidLoad() {
        super.viewDidLoad()
        styleButtons()
        Task { await loadProductInfo() }
    }

    private func styleButtons() {
        purchaseButton?.layer.cornerRadius = 12
        restoreButton?.layer.cornerRadius = 12
    }

    private func loadProductInfo() async {
        await iap.loadProduct()
        if let product = iap.product {
            priceLabel?.text = product.displayPrice
        } else {
            priceLabel?.text = ""
        }
    }

    @IBAction func purchaseTapped(_ sender: Any) {
        Task {
            ProgressHUD.show("Processing…")
            view.isUserInteractionEnabled = false
            do {
                let success = try await iap.purchase()
                ProgressHUD.dismiss()
                view.isUserInteractionEnabled = true
                if success { showSuccess() }
            } catch {
                ProgressHUD.dismiss()
                view.isUserInteractionEnabled = true
                showError(error.localizedDescription)
            }
        }
    }

    @IBAction func restoreTapped(_ sender: Any) {
        Task {
            ProgressHUD.show("Restoring…")
            view.isUserInteractionEnabled = false
            do {
                try await iap.restorePurchases()
                ProgressHUD.dismiss()
                view.isUserInteractionEnabled = true
                if iap.isPurchased {
                    showSuccess()
                } else {
                    showError("No previous purchase found for this Apple ID.")
                }
            } catch {
                ProgressHUD.dismiss()
                view.isUserInteractionEnabled = true
                showError(error.localizedDescription)
            }
        }
    }

    private func showSuccess() {
        let alert = UIAlertController(
            title: "Cheetah Pro Activated!",
            message: "Thank you for your purchase. All features are now unlocked.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Start Downloading", style: .default) { [weak self] _ in
            self?.dismiss(animated: true)
        })
        present(alert, animated: true)
    }

    private func showError(_ message: String) {
        let alert = UIAlertController(title: "Purchase Failed", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension UIViewController {
    func hideKeyboardWhenTappedAround() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(UIViewController.dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }

    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
}

extension UIButton {
    func makeRound() {
        contentEdgeInsets = UIEdgeInsets(top: 5, left: 5, bottom: 5, right: 5)
        layer.cornerRadius = 4.0
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = .zero
        layer.shadowOpacity = 1.0
        layer.shadowRadius = 3
        layer.masksToBounds = false
    }
}
