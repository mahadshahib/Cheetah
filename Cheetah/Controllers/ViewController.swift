//
//  ViewController.swift
//  Cheetah
//

import UIKit
import ProgressHUD
import SCLAlertView
import UserNotifications
import SystemConfiguration
import FittedSheets
import MobileCoreServices

class ViewController: UIViewController, UITableViewDelegate, UITableViewDataSource,
                      DownloadCellDelegate, UITableViewDropDelegate, UITableViewDragDelegate {

    // MARK: - Variables

    let defaults = UserDefaults.standard
    let center = UNUserNotificationCenter.current()
    let filemanager = FileManager.default

    let session = appDelegate.session
    var settings = Settings()

    @IBOutlet weak var downloadTableView: UITableView!
    @IBOutlet weak var addButton: UIButton!

    // MARK: - Life Cycle

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        downloadTableView.reloadData()
        downloadTableView.layoutIfNeeded()
        _ = isAppAlreadyLaunchedOnce()
        fetchSetting()
    }

    @objc func mlinkCame(notification: NSNotification) {
        if let link = defaults.string(forKey: "mLink") {
            addLink(txt: link)
        }
    }

    @objc func siriAddLinks(notification: NSNotification) {
        guard let links = notification.userInfo?["urls"] as? [URL] else { return }
        links.forEach { addLink(txt: $0.absoluteString) }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        requestNotificationPermission()
    }

    func setupUI() {
        NotificationCenter.default.addObserver(self, selector: #selector(mlinkCame), name: Notification.Name("reload"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(siriAddLinks), name: Notification.Name("siriAddLink"), object: nil)

        downloadTableView.delegate = self
        downloadTableView.dataSource = self
        downloadTableView.dragInteractionEnabled = true
        downloadTableView.dragDelegate = self
        downloadTableView.dropDelegate = self
        downloadTableView.register(UINib(nibName: "myTableViewCell", bundle: nil), forCellReuseIdentifier: "cell")
        downloadTableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 70, right: 0)

        addButton.layer.cornerRadius = 0.5 * addButton.bounds.size.width
        addButton.clipsToBounds = true
        addButton.setRadiusWithShadow()
        addButton.backgroundColor = ColorCompatibility.gradMid
    }

    func fetchSetting() {
        guard let data = KeyChain.load(key: "settings"),
              let decoded = try? JSONDecoder().decode(Settings.self, from: data) else { return }
        settings = decoded
    }

    @IBAction func addButtonTapped(_ sender: Any) {
        if IAPManager.shared.isPurchased {
            let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "addLink") as! AddLinkViewController
            vc.delegate = self
            present(vc, animated: true)
        } else {
            let alert = UIAlertController(
                title: "Cheetah Pro Required",
                message: "Unlock unlimited downloads, background transfers, and queue management.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "Get Pro", style: .default) { [weak self] _ in
                let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "license")
                self?.present(vc, animated: true)
            })
            alert.addAction(UIAlertAction(title: "Not Now", style: .cancel))
            present(alert, animated: true)
        }
    }

    // MARK: - TableView

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return session.tasks.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        tableView.backgroundColor = session.tasks.isEmpty ? .clear : self.view.backgroundColor

        let task = session.tasks[indexPath.row]
        let cell = downloadTableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as! myTableViewCell

        cell.updateUI(for: task)
        task.progress(onMainQueue: true) { task in
            cell.updateUI(for: task)
        }.success { [weak self] finalTask in
            guard let self else { return }
            do {
                let fileName = finalTask.response?.suggestedFilename ?? finalTask.fileName
                try self.filemanager.moveItem(
                    atPath: finalTask.filePath,
                    toPath: self.filemanager.DocumentDir().appendingPathComponent(fileName).path
                )
                self.sendNotification(success: true)
                if self.settings.queueDownloads {
                    if let next = self.session.tasks.first(where: { [Status.suspended, Status.willSuspend, Status.failed].contains($0.status) }) {
                        self.session.start(next)
                        cell.updateUI(for: next)
                    }
                }
            } catch let err as NSError where err.code == 516 {
                let fileName = finalTask.response?.suggestedFilename ?? finalTask.fileName
                let randomFileName = "\(arc4random())\(fileName)"
                try? self.filemanager.moveItem(
                    atPath: finalTask.filePath,
                    toPath: self.filemanager.DocumentDir().appendingPathComponent(randomFileName).path
                )
            } catch {}
            cell.updateUI(for: finalTask)
        }.failure { task in
            cell.updateUI(for: task)
        }

        cell.delegate = self
        cell.indexPath = indexPath
        return cell
    }

    func didTapActionButton(_ index: IndexPath) {
        let task = session.tasks[index.row]
        guard let cell = downloadTableView.cellForRow(at: index) as? myTableViewCell else { return }
        switch task.status {
        case .running:
            session.suspend(task)
            cell.actionButton.changeImageTo(.pause)
        case .suspended, .willSuspend, .willCancel, .failed:
            session.start(task)
            cell.actionButton.changeImageTo(.play)
        case .succeeded:
            tabBarController?.selectedIndex = 1
        default:
            break
        }
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat { 120 }
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool { true }
    func tableView(_ tableView: UITableView, editingStyleForRowAt indexPath: IndexPath) -> UITableViewCell.EditingStyle { .none }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let delete = UIContextualAction(style: .normal, title: "Delete") { [weak self] _, _, _ in
            guard let self else { return }
            self.session.remove(self.session.tasks[indexPath.row], completely: true, onMainQueue: true)
            self.downloadTableView.reloadData()
        }
        delete.backgroundColor = .systemRed
        return UISwipeActionsConfiguration(actions: [delete])
    }

    func tableView(_ tableView: UITableView, leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let copy = UIContextualAction(style: .normal, title: "Copy URL") { [weak self] _, _, _ in
            UIPasteboard.general.string = self?.session.tasks[indexPath.row].url.absoluteString
        }
        copy.backgroundColor = .systemYellow
        return UISwipeActionsConfiguration(actions: [copy])
    }

    func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool { true }

    func tableView(_ tableView: UITableView, moveRowAt sourceIndexPath: IndexPath, to destinationIndexPath: IndexPath) {
        session.moveTask(at: sourceIndexPath.row, to: destinationIndexPath.row)
        downloadTableView.reloadData()
    }

    func tableView(_ tableView: UITableView, dropSessionDidUpdate session: UIDropSession, withDestinationIndexPath destinationIndexPath: IndexPath?) -> UITableViewDropProposal {
        if session.localDragSession != nil {
            return UITableViewDropProposal(operation: .move, intent: .insertAtDestinationIndexPath)
        }
        return UITableViewDropProposal(operation: .cancel, intent: .unspecified)
    }

    func tableView(_ tableView: UITableView, performDropWith coordinator: UITableViewDropCoordinator) {}

    func tableView(_ tableView: UITableView, itemsForBeginning session: UIDragSession, at indexPath: IndexPath) -> [UIDragItem] {
        return [UIDragItem(itemProvider: NSItemProvider())]
    }

    // MARK: - Notifications

    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    func sendNotification(success: Bool) {
        center.getNotificationSettings { settings in
            guard settings.authorizationStatus == .authorized else { return }
            let content = UNMutableNotificationContent()
            content.title = success ? "Download Complete" : "Download Failed"
            content.body = success ? "Cheetah finished downloading your file." : "A download failed. Check your connection."
            content.sound = .default
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
            let id = success ? "cheetah.success" : "cheetah.failure"
            UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
        }
    }

    // MARK: - Utilities

    func addLink(txt: String) {
        view.isUserInteractionEnabled = true
        ProgressHUD.dismiss()
        guard verifyUrl(urlString: txt) else {
            SCLAlertView().showError("Invalid URL", subTitle: "Please use a valid download URL.")
            return
        }
        session.download(URL(string: txt)!)
        downloadTableView.reloadData()
    }

    func verifyUrl(urlString: String?) -> Bool {
        guard let str = urlString, URL(string: str) != nil else { return false }
        return true
    }

    func isAppAlreadyLaunchedOnce() -> Bool {
        if defaults.string(forKey: "isAppAlreadyLaunchedOnce") != nil { return true }
        defaults.set(true, forKey: "isAppAlreadyLaunchedOnce")
        let _ = KeyChain.save(key: "paid", data: Data(from: false))
        let encoder = JSONEncoder()
        if let encoded = try? encoder.encode(Settings()) {
            let _ = KeyChain.save(key: "settings", data: encoded)
        }
        showInfo()
        return false
    }
}

// MARK: - AddLinkDelegate

extension ViewController: AddLinkDelegate {
    func didAddLink(for service: Service, url: String) {
        addLink(txt: url)
    }
}

// MARK: - Onboarding

extension ViewController {
    func showInfo() {
        let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "onboardingHost") as! SplashScreenViewController
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true)
    }
}

// MARK: - String extensions

extension String {
    func deleteHTMLTag(tag: String) -> String {
        return replacingOccurrences(of: "(?i)</?\(tag)\\b[^<]*>", with: "", options: .regularExpression)
    }

    func deleteHTMLTags(tags: [String]) -> String {
        return tags.reduce(self) { $0.deleteHTMLTag(tag: $1) }
    }

    func fileName() -> String {
        return NSURL(fileURLWithPath: self).deletingPathExtension?.lastPathComponent ?? ""
    }

    func fileExtension() -> String {
        return NSURL(fileURLWithPath: self).pathExtension ?? ""
    }
}
