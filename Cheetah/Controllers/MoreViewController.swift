//
//  MoreViewController.swift
//  Cheetah
//

import UIKit
import StoreKit

enum Sort: String {
    case date, size, name
}

struct Settings: Codable {
    var backgroundDownloads: Bool = true
    var SortBy: String = Sort.date.rawValue
    var queueDownloads: Bool = false
}

class MoreViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    private var checkedIndexPaths: [IndexPath] = []

    private var settings: Settings? {
        didSet {
            saveData()
            rebuildChecks()
            tableView.reloadData()
            _ = isAlreadyLaunchedOnce()
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        fetchData()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        fetchData()
    }

    private func fetchData() {
        guard let data = KeyChain.load(key: "settings"),
              let decoded = try? JSONDecoder().decode(Settings.self, from: data) else { return }
        settings = decoded
    }

    private func saveData() {
        guard let encoded = try? JSONEncoder().encode(settings) else { return }
        let _ = KeyChain.save(key: "settings", data: encoded)
    }

    private func rebuildChecks() {
        checkedIndexPaths.removeAll()
        if settings?.backgroundDownloads == true { checkedIndexPaths.append(IndexPath(row: 0, section: 1)) }
        if settings?.queueDownloads == true       { checkedIndexPaths.append(IndexPath(row: 1, section: 1)) }
        switch settings?.SortBy {
        case Sort.name.rawValue: checkedIndexPaths.append(IndexPath(row: 0, section: 0))
        case Sort.size.rawValue: checkedIndexPaths.append(IndexPath(row: 1, section: 0))
        default:                 checkedIndexPaths.append(IndexPath(row: 2, section: 0))
        }
    }
}

// MARK: - TableView

extension MoreViewController: UITableViewDelegate, UITableViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int { 4 }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0: return 3
        case 1: return 2
        case 2: return 1
        case 3: return 3
        default: return 0
        }
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch section {
        case 0: return "Sort Files By"
        case 1: return "Downloads"
        case 2: return "Subscription"
        case 3: return "About"
        default: return nil
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "moreCell", for: indexPath)
        cell.textLabel?.textColor = .label
        cell.accessoryType = checkedIndexPaths.contains(indexPath) ? .checkmark : .none

        switch indexPath.section {
        case 0:
            cell.textLabel?.text = ["Sort by Name", "Sort by Size", "Sort by Date"][indexPath.row]
        case 1:
            cell.textLabel?.text = ["Background Downloads", "Queue Downloads"][indexPath.row]
        case 2:
            let purchased = IAPManager.shared.isPurchased
            cell.textLabel?.text = purchased ? "Cheetah Pro – Active ✓" : "Get Cheetah Pro"
            cell.textLabel?.textColor = purchased ? .systemGreen : .label
        case 3:
            switch indexPath.row {
            case 0: cell.textLabel?.text = "Rate Cheetah on App Store"
            case 1: cell.textLabel?.text = "Privacy Policy"
            case 2: cell.textLabel?.text = "Add Extract URLs Shortcut to Safari"
            default: break
            }
        default: break
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        switch indexPath.section {
        case 0:
            settings?.SortBy = [Sort.name.rawValue, Sort.size.rawValue, Sort.date.rawValue][indexPath.row]
        case 1:
            switch indexPath.row {
            case 0: settings?.backgroundDownloads.toggle()
            case 1: settings?.queueDownloads.toggle()
            default: break
            }
        case 2:
            if !IAPManager.shared.isPurchased {
                let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "license")
                present(vc, animated: true)
            }
        case 3:
            switch indexPath.row {
            case 0:
                if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                    SKStoreReviewController.requestReview(in: scene)
                }
            case 1:
                openUrl("https://example.com/privacy", "https://example.com/privacy")
            case 2:
                openUrl("https://www.icloud.com/shortcuts/eccebc1ac64a40e8942129edf1263b40",
                        "https://www.icloud.com/shortcuts/eccebc1ac64a40e8942129edf1263b40")
            default: break
            }
        default: break
        }
        tableView.deselectRow(at: indexPath, animated: true)
    }
}

// MARK: - URL helper

extension UIViewController {
    func openUrl(_ primary: String, _ fallback: String) {
        if let url = URL(string: primary), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else if let url = URL(string: fallback) {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Onboarding guard

extension MoreViewController {
    func isAlreadyLaunchedOnce() -> Bool {
        if UserDefaults.standard.string(forKey: "isMoreAlreadyLaunchedOnce") != nil { return true }
        UserDefaults.standard.set(true, forKey: "isMoreAlreadyLaunchedOnce")
        return false
    }
}
