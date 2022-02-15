//
//  ViewController.swift
//  Cheetah
//
//  Created by Mamad Shahib on 5/10/1397 AP.
//  Copyright © 1397 AP Mamad Shahib. All rights reserved.
//

import UIKit
import ProgressHUD
import SCLAlertView
import UserNotifications
import SystemConfiguration
import FittedSheets
import MobileCoreServices


class ViewController : UIViewController , UITableViewDelegate , UITableViewDataSource , DownloadCellDelegate , UITableViewDropDelegate ,UITableViewDragDelegate {
   
    
    // MARK: - Variables
   
    let defualts = UserDefaults.standard
    let center = UNUserNotificationCenter.current()
    let options: UNAuthorizationOptions = [.alert, .sound]
    let filemanager = FileManager.default

    // MARK: - Session and Setting
    let session = appDelegate.session
    var settings = Settings()

    // Outlets
    @IBOutlet weak var downloadTableView: UITableView!
    @IBOutlet weak var addButton: UIButton!
    
    
    // MARK: - Life Cycle
    override func viewDidAppear(_ animated: Bool) {
        downloadTableView.reloadData()
        downloadTableView.layoutIfNeeded()
       _ = isAppAlreadyLaunchedOnce()
       fetchSetting()
       
    }

    
    @objc func loadList(notification: NSNotification){
        //load data here
        if let link = defualts.string(forKey: "link") {
            addLink(txt: link)
        }
            
        else {
            return
        }
        
    }
    @objc func youtubeList(notification: NSNotification){
        //load data here
        
        if let dict = notification.userInfo as NSDictionary? {
            if let id = dict["link"] as? String{
                if id != "" {
                    addLink(txt: id)
                }
            }
        }
        
    }
    
    @objc func mlinkCame(notification: NSNotification){
        addLink(txt: defualts.string(forKey: "mLink")!)
    }
    @objc func rjAddLink(notification: NSNotification){
        let link = notification.userInfo?["0"] as! URL
        addLink(txt: link.absoluteString)
    }
    @objc func siriAddLinks(notification: NSNotification){
        let links = notification.userInfo?["urls"] as! [URL]
        for link in links {
        addLink(txt: link.absoluteString)
        }
    }

    
   
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
      //  session.totalSuspend()
        AuthorizeNotification()
        
    }
    func setupUI() {
        NotificationCenter.default.addObserver(self, selector: #selector(youtubeList), name: NSNotification.Name(rawValue: "youtube"), object: nil)
        NotificationCenter.default.addObserver(self,selector: #selector(self.mlinkCame),name: NSNotification.Name(rawValue: "reload"),object: nil)
        NotificationCenter.default.addObserver(self,selector: #selector(self.rjAddLink(notification:)),name: NSNotification.Name(rawValue: "rjWebReload"),object: nil)
        NotificationCenter.default.addObserver(self,selector: #selector(self.siriAddLinks(notification:)),name: NSNotification.Name(rawValue: "siriAddLink"),object: nil)
        //TableView Delegate and DataSource and CustomCell
        
        downloadTableView.delegate = self
        downloadTableView.dataSource = self
        downloadTableView.dragInteractionEnabled = true
        downloadTableView.dragDelegate = self
        downloadTableView.dropDelegate = self
        downloadTableView.register(UINib(nibName: "myTableViewCell", bundle: nil), forCellReuseIdentifier: "cell")
        let insets = UIEdgeInsets(top: 0, left: 0, bottom: 70, right: 0)
        self.downloadTableView.contentInset = insets
        
         // MARK: - Make AdDButton Circle
    
        addButton.layer.cornerRadius = 0.5 * addButton.bounds.size.width
        addButton.clipsToBounds = true
        addButton.setRadiusWithShadow()
        addButton.backgroundColor = ColorCompatibility.gradMid

    }
    func fetchSetting() {
        let data = KeyChain.load(key: "settings")
        let decoder = JSONDecoder()
        if let decoded = try? decoder.decode(Settings.self, from: data!) {
           settings = decoded
        }
    }
    
    @IBAction func addButtonTapped(_ sender: Any) {
        if let receivedData = KeyChain.load(key: "paid") {
          let purchaseState = receivedData.to(type: Bool.self)
            if purchaseState == true {
                let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "addLink") as! AddLinkViewController
               vc.delegate = self
               present(vc, animated: true, completion: nil)
            } else {
                SCLAlertView().showNotice("License", subTitle:  "کاربر عزیز شما اشتراک فعال چیتا ندارید برای خرید اشتراک به تب سوم و گزینه خرید اشتراک مراجعه کتید فایل های تست خودکار برای شما در لیست دانلود قرار داده شده اند.")
            }
        }
        
    }


    // MARK: -  TableView Stubs
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return session.tasks.count
          
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if session.tasks.count > 0 { tableView.backgroundColor = self.view.backgroundColor } else { tableView.backgroundColor = .clear }
        // MARK: - we hace a carsh here
        
         let task = session.tasks[indexPath.row]
         let cell =  downloadTableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as! myTableViewCell
       
        cell.updateUI(for: task)
        task.progress(onMainQueue: true) { (task) in
            cell.updateUI(for: task)
          
        }.success { [self] ( finalTask ) in
            do {
                let fileName = finalTask.response?.suggestedFilename ?? finalTask.fileName
                try self.filemanager.moveItem(atPath: finalTask.filePath , toPath: self.filemanager.DocumentDir().appendingPathComponent(fileName).path)
                sendNotif(state: true)
                if settings.queueDownloads == true {
                    if let task = session.tasks.first(where: {[Status.suspended , Status.willSuspend , Status.failed].contains($0.status)} ) {
                        session.start(task)
                        cell.updateUI(for: task)
                    }
                }
               
            } catch let err as NSError {
                if err.code == 516 {
                    let fileName = finalTask.response?.suggestedFilename ?? finalTask.fileName
                    let randomFileName = "\(arc4random())\(fileName)"
                    try? self.filemanager.moveItem(atPath: finalTask.filePath , toPath: self.filemanager.DocumentDir().appendingPathComponent(randomFileName).path)
                }
            }
            cell.updateUI(for: finalTask)
          
        }.failure { (task) in
            cell.updateUI(for: task)
        }
        
        cell.delegate = self
        cell.indexPath = indexPath
        return cell
    }
    
    func didTapActionButton(_ index: IndexPath) {
         let task = session.tasks[index.row]
        guard let cell = downloadTableView.cellForRow(at: index) as? myTableViewCell else {return}
        switch task.status {
        case .running :
            session.suspend(task)
            cell.actionButton.changeImageTo(.pause)
        case .suspended , .willSuspend , .willCancel , .failed :
            session.start(task)
            cell.actionButton.changeImageTo(.play)
        case .succeeded :
            self.tabBarController?.selectedIndex = 1
        default :
            print(task.status.rawValue)
        }
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 120
    }
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return true
    }

    func tableView(_ tableView: UITableView,
                   editingStyleForRowAt indexPath: IndexPath) -> UITableViewCell.EditingStyle {
        return .none
    }
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
     
          let delete = UIContextualAction(style: .normal, title: "Delete") { action, view, cl in
              self.session.remove(self.session.tasks[indexPath.row], completely: true, onMainQueue: true)
              self.downloadTableView.reloadData()
          }
          
          delete.backgroundColor = .systemRed
          return UISwipeActionsConfiguration(actions: [delete])
      }
      func tableView(_ tableView: UITableView, leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
          let copy = UIContextualAction(style: .normal, title: "Copy") { action, view, cl in
                  UIPasteboard.general.string =  self.session.tasks[indexPath.row].url .absoluteString
          }
          
          copy.backgroundColor = .systemYellow
          return UISwipeActionsConfiguration(actions: [copy])
      }

    
    func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    func tableView(_ tableView: UITableView, moveRowAt sourceIndexPath: IndexPath, to destinationIndexPath: IndexPath) {
        self.session.moveTask(at: sourceIndexPath.row, to: destinationIndexPath.row)
        self.downloadTableView.reloadData()
    }
    func tableView(_ tableView: UITableView, dropSessionDidUpdate session: UIDropSession, withDestinationIndexPath destinationIndexPath: IndexPath?) -> UITableViewDropProposal {

        if session.localDragSession != nil { // Drag originated from the same app.
            return UITableViewDropProposal(operation: .move, intent: .insertAtDestinationIndexPath)
        }

        return UITableViewDropProposal(operation: .cancel, intent: .unspecified)
    }

    func tableView(_ tableView: UITableView, performDropWith coordinator: UITableViewDropCoordinator) {
    }
    func tableView(_ tableView: UITableView, itemsForBeginning session: UIDragSession, at indexPath: IndexPath) -> [UIDragItem] {
            return [UIDragItem(itemProvider: NSItemProvider())]
        }

 // MARK: - End ofTableView Stubs
    
   // MARK: - Local Notifications
    func AuthorizeNotification() {
    UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
                    if let _ = error {
                       print("Notification authorization error")
                    }
                    print("Notification Authorization Done")
                    // Enable or disable features based on the authorization.
                }
    }
    func sendNotif(state : Bool) {
            center.getNotificationSettings { (settings) in
                if settings.authorizationStatus != .authorized {
                    return
                }
                else {
                    switch state {
                    case true :
                        let content = UNMutableNotificationContent()
                        content.title = "Download Finished"
                        content.body = "Cheetah successfully completed tasks"
                        content.sound = UNNotificationSound.default
                        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 3, repeats: false)
                        let req = UNNotificationRequest(identifier: "n1", content: content, trigger: trigger)
                        UNUserNotificationCenter.current().add(req, withCompletionHandler: nil)
                    case false :
                        let content = UNMutableNotificationContent()
                        content.title = "Downloads Failed"
                        content.body = "Cheetah Failed due to Connection lost"
                        content.sound = UNNotificationSound.default
                        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 3, repeats: false)
                        let req = UNNotificationRequest(identifier: "n2", content: content, trigger: trigger)
                        UNUserNotificationCenter.current().add(req, withCompletionHandler: nil)
                    }
                }
            }
       
    }
    
    
    
    // Utility functions
    func canOpenURL(string: String?) -> Bool {
        
        if let urlString = string {
            if let url = URL(string: urlString) {
                return UIApplication.shared.canOpenURL(url)
            }
        }
        return false
        
    }
    

    
    func isAppAlreadyLaunchedOnce()->Bool{
        if let _ = defualts.string(forKey: "isAppAlreadyLaunchedOnce"){
            print("App already launched")
            return true
        }else{
            defualts.set(true, forKey: "isAppAlreadyLaunchedOnce")
            print("App launched first time")
            _ = KeyChain.save(key: "paid", data: Foundation.Data(from: false))
            let settings = Settings()
            let encoder = JSONEncoder()
            if let encoded = try? encoder.encode(settings) {
    
                print(KeyChain.save(key: "settings", data: encoded))
            }
           
            self.addLink(txt: "http://dl3.uploadbigs.ir/dl.php?filename=dl6/series/Raised.by.Wolves/s1/Raised.by.Wolves.S01E01.480p.WEB.TakMovie.mkv&code=2e6af00b84549313f5b55aa537e6c9c7")
            session.totalSuspend()
            showInfo()
            return false
         
        }
    }
    
    
    func addLink(txt : String) {
        self.view.isUserInteractionEnabled = true
        ProgressHUD.dismiss()
        if verifyUrl(urlString: txt) == true {
            session.download(URL(string: txt)!)
            self.downloadTableView.reloadData()
        } else {
            SCLAlertView().showError("Error", subTitle:  "please use a valid download url")
        
            
        }
        
        self.view.isUserInteractionEnabled = true
    }
    func verifyUrl (urlString: String?) -> Bool {
        if let urlString = urlString {
            if URL(string: urlString) != nil {
                 return true
            }
        }
        return false
    }
    
    
    //TODO radiojavan functions
    
    func addRJLink() {
        let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "rjw") as! RJWebKitViewController
        vc.rj = true
        present(vc, animated: true, completion: nil)
        
    }
    
 
    
    
    private func checkLink(_ link: String) {
        guard let activeLink = InstaService.checkLink(link) else {
            SCLAlertView().showError("invalid Link", subTitle: "please check your url")
            return
        }
        
        InstaService.getMediaPost(with: activeLink) { post in
            guard let post = post else {
                SCLAlertView().showError("Connection Error", subTitle: "please check your connection")
                return
            }
            post.forEach { (url) in
                self.addLink(txt: url.absoluteString)
            }
        }
    }
    
    
    
    
    
    func getYoutubeLink (url : String) {
        
        self.view.isUserInteractionEnabled = false
        if let link = URL(string: "https://alltubedownload.net/json?url=\(url)") {
            ProgressHUD.show()
            
            
            var request = URLRequest(url: link ,timeoutInterval: Double.infinity)
           // request.addValue("PHPSESSID=gcicj08ebr5kumnbtmdhavu52bkfupej", forHTTPHeaderField: "Cookie")
            
            request.httpMethod = "GET"
            
            let task = URLSession.shared.dataTask(with: request) { data, response, error in
                guard let safedata = data else {
                    print(String(describing: error))
                    return
                }
                do {
                   
                    let JSON = try JSONDecoder().decode(YouTube.self, from: safedata)
                    DispatchQueue.main.async {
                        let youtubeVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "youtube") as! TableViewController
                        youtubeVC.dataModel = JSON
                        let controller = SheetViewController( controller: youtubeVC , sizes: [.halfScreen, .fullScreen, .fixed(250)])
                        ProgressHUD.dismiss()
                        self.view.isUserInteractionEnabled = true
                        self.present(controller, animated: true , completion: nil)
                    }
                    
                }
                    
                catch {
                    DispatchQueue.main.async {
                    ProgressHUD.dismiss()
                    self.view.isUserInteractionEnabled = true

                        SCLAlertView().showError("Error", subTitle:  "\(error.localizedDescription)")
                    }
                
                }
                
                
                
                
            }
            
            task.resume()
            
            
            
            
            
        }
        
    }
    
    func addYoutubeLink() {
        let alert = SCLAlertView()
        
        let txt = alert.addTextField("URL")
        if UIPasteboard.general.string != nil {
            txt.insertText(UIPasteboard.general.string!)
        }
        
        alert.addButton("Add Youtube Link") {
            
            if txt.text != "" {
                if self.verifyUrl(urlString: txt.text) {
                    ProgressHUD.show()
                    self.getYoutubeLink(url: txt.text!)
                } else {  SCLAlertView().showError("Error", subTitle:  "Enter a Valid Youtube URL") }
            } else {  SCLAlertView().showError("Error", subTitle:  "Enter a Valid Youtube URL") }
            
            
            
        }
        
        alert.showEdit("Add Youtube Link", subTitle: "Copy and paste link and press Add Link", closeButtonTitle: "Dismiss", colorStyle: 0xcc181e)
        
    }
    
    
    
    
    
}
extension String {
    func deleteHTMLTag(tag:String) -> String {
        return self.replacingOccurrences(of: "(?i)</?\(tag)\\b[^<]*>", with: "", options: .regularExpression, range: nil)
    }
    
    func deleteHTMLTags(tags:[String]) -> String {
        var mutableString = self
        for tag in tags {
            mutableString = mutableString.deleteHTMLTag(tag: tag)
        }
        return mutableString
    }
    
    
    
    func fileName() -> String {
        return NSURL(fileURLWithPath: self).deletingPathExtension?.lastPathComponent ?? ""
    }
    
    func fileExtension() -> String {
        return NSURL(fileURLWithPath: self).pathExtension ?? ""
    }
    
}




extension ViewController : AddLinkDelegate {
    func didAddLink(for service: Service, url: String) {
        switch service {
        case .youtube:
            if url != "" {
                if self.verifyUrl(urlString: url) {
                    ProgressHUD.show()
                    self.getYoutubeLink(url: url)
                } else {  SCLAlertView().showError("Error", subTitle:  "Enter a Valid Youtube URL") }
            } else {  SCLAlertView().showError("Error", subTitle:  "Enter a Valid Youtube URL") }
            
        case .instagram:
            ProgressHUD.show()
           
            self.checkLink(url)
        case .radiojavan:
            self.addRJLink()
        default:
            self.addLink(txt: url)
        }
    }
    
    
}

extension ViewController {
    func showInfo()  {
          let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "onboardingHost") as! SplashScreenViewController
        vc.modalPresentationStyle = .fullScreen
        self.present(vc, animated: true, completion: nil)
        
    }
}
