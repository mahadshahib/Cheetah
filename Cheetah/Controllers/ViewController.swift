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
import FileExplorer
import MobileCoreServices
import CoreData


class ViewController : UIViewController , UITableViewDelegate , UITableViewDataSource {
   
    
    // MARK: - Variables
    let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
    let defualts = UserDefaults.standard
    let center = UNUserNotificationCenter.current()
    let options: UNAuthorizationOptions = [.alert, .sound]
    let filemanager = FileManager.default
    var downloadList: [NSManagedObject] = [] {
        didSet {
            DispatchQueue.main.async { [self] in
                
        
            if downloadList.isEmpty == true {
                downloadTableView.backgroundColor = .clear
            } else {
                if downloadTableView.backgroundColor != self.view.backgroundColor {
                downloadTableView.backgroundColor = self.view.backgroundColor
                }
            }
        }
        }
    }
    let core = CoreDataStack.shared

    // Outlets
    @IBOutlet weak var downloadTableView: UITableView!
    @IBOutlet weak var addButton: UIButton!
    
    
    // MARK: - Life Cycle
    override func viewDidAppear(_ animated: Bool) {
        downloadTableView.reloadData()
        downloadTableView.layoutIfNeeded()
        isAppAlreadyLaunchedOnce()
       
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
        coreDataNotificationSetup()
        self.fetchData()
    }
    func setupUI() {
        NotificationCenter.default.addObserver(self, selector: #selector(youtubeList), name: NSNotification.Name(rawValue: "youtube"), object: nil)
        NotificationCenter.default.addObserver(self,selector: #selector(self.mlinkCame),name: NSNotification.Name(rawValue: "reload"),object: nil)
        NotificationCenter.default.addObserver(self,selector: #selector(self.rjAddLink(notification:)),name: NSNotification.Name(rawValue: "rjWebReload"),object: nil)
        NotificationCenter.default.addObserver(self,selector: #selector(self.siriAddLinks(notification:)),name: NSNotification.Name(rawValue: "siriAddLink"),object: nil)
        //TableView Delegate and DataSource and CustomCell
        
        downloadTableView.delegate = self
        downloadTableView.dataSource = self
        downloadTableView.register(UINib(nibName: "myTableViewCell", bundle: nil), forCellReuseIdentifier: "cell")
        let insets = UIEdgeInsets(top: 0, left: 0, bottom: 70, right: 0)
        self.downloadTableView.contentInset = insets
        
// MARK: - Make AdDButton Circle
    
        addButton.layer.cornerRadius = 0.5 * addButton.bounds.size.width
        addButton.clipsToBounds = true
        addButton.setRadiusWithShadow()
        addButton.backgroundColor = ColorCompatibility.gradMid
        
        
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
    

// MARK: - CoreData
    func fetchData() {
     
        
        let managedContext =  core.objectContext
          
        
        //2
        let fetchRequest =
          NSFetchRequest<NSManagedObject>(entityName: "DL")
        
        //3
        do {
          downloadList = try managedContext.fetch(fetchRequest)
            DispatchQueue.main.async {
                
                UIView.transition(with: self.downloadTableView, duration: 0.1, options: .transitionCrossDissolve) {
                    self.downloadTableView.reloadData()
                } completion: { done in
                    print(done)
                }

                
            }
        } catch let error as NSError {
          print("Could not fetch. \(error), \(error.userInfo)")
        }
    }
    func saveData(url:String) {
       
        
        // 1
        let managedContext = core.objectContext
        
        // 2
        let entity =
          NSEntityDescription.entity(forEntityName: "DL",
                                     in: managedContext)!
        
        let sandboxDownload = NSManagedObject(entity: entity,
                                     insertInto: managedContext)
        
        // 3
        let remoteUrl = URL(string: url)!
        let mimeType = remoteUrl.pathExtension
        let resumeDataUrl = "\(remoteUrl.lastPathComponent).cheetah"
        FileManager.default.createFile(atPath: FileManager.default.DownloadDir().appendingPathComponent(resumeDataUrl).path, contents: nil, attributes: nil)
        sandboxDownload.setValue(remoteUrl.absoluteString, forKey: "remoteUrl")
        sandboxDownload.setValue(resumeDataUrl, forKey: "resumeData")
        sandboxDownload.setValue(mimeType, forKey: "mimeType")
        sandboxDownload.setValue(remoteUrl.lastPathComponent, forKey: "name")

        
        // 4
        do {
            try managedContext.save()
          downloadList.append(sandboxDownload)
            ProgressHUD.dismiss()
            fetchData()
        } catch let error as NSError {
          print("Could not save. \(error), \(error.userInfo)")
        }
    }
   
 
    // MARK: - core Data Notifications
    func coreDataNotificationSetup() {
       // timer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(timerUpdate), userInfo: nil, repeats: true)
        let managedObjectContext = core.objectContext
        let notificationCenter = NotificationCenter.default
        notificationCenter.addObserver(self, selector: #selector(managedObjectContextObjectsDidChange), name: NSNotification.Name.NSManagedObjectContextObjectsDidChange, object: managedObjectContext)
                 
    }
    
    @objc func managedObjectContextObjectsDidChange(notification: NSNotification) {
   
            guard let userInfo = notification.userInfo else { return }

            if let inserts = userInfo[NSInsertedObjectsKey] as? Set<NSManagedObject>, inserts.count > 0 {
                self.fetchData()
            }

            if let updates = userInfo[NSUpdatedObjectsKey] as? Set<NSManagedObject>, updates.count > 0 {
               
                for download in updates {
                    
                    if let index = downloadList.firstIndex(of: download) {
                        DispatchQueue.main.async {  [self] in
                        if let cell = downloadTableView.cellForRow(at: IndexPath(row: index, section: 0)) as? myTableViewCell {
                            cell.nameLabel.text = download.value(forKey: "name") as? String
                            let size = Units(bytes: download.value(forKey: "size") as! Int64).getReadableUnit()
                            let remainSize = Units(bytes: download.value(forKey: "resumeDataCount") as! Int64).getReadableUnit()
                            let speed = Units(bytes: download.value(forKey: "speed") as! Int64).getReadableUnit()
                            let progress = download.value(forKey: "progress") as! Double
                            let remainTime = download.value(forKey: "time") as! String
                            cell.sizeLabel.text = "\(remainSize) of \(size)"
                            cell.progressLabel.text = speed
                            cell.remainLabel.text = remainTime
                            if download.value(forKey: "isDownloading") as! Bool {
                                UIView.animate(withDuration:0.3) {
                                    cell.mainView.addGradient(progress: Float(progress/100))
                                }
                            } else {
                                UIView.animate(withDuration:0.3) {
                                    cell.mainView.addGradient()
                                }
                            }
                        }
                    }
                    }
                  
                }

            }

            if let deletes = userInfo[NSDeletedObjectsKey] as? Set<NSManagedObject>, deletes.count > 0 {
                self.fetchData()
            }
        
  
    }
    

    // MARK: -  TableView Stubs
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return downloadList.count
          
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let download = downloadList[indexPath.row]
        let cell =  downloadTableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as! myTableViewCell
        cell.selectionStyle = .gray
       
        cell.nameLabel.text = download.value(forKey: "name") as? String
        let size = Units(bytes: download.value(forKey: "size") as! Int64).getReadableUnit()
        let remainSize = Units(bytes: download.value(forKey: "resumeDataCount") as! Int64).getReadableUnit()
        let speed = Units(bytes: download.value(forKey: "speed") as! Int64).getReadableUnit()
        let progress = download.value(forKey: "progress") as! Double
        let remainTime = download.value(forKey: "time") as! String
        cell.sizeLabel.text = "\(remainSize) of \(size)"
        cell.progressLabel.text = speed
        cell.remainLabel.text = remainTime
        if download.value(forKey: "isDownloading") as! Bool {
                cell.mainView.addGradient(progress: Float(progress/100))
        } else {
                cell.mainView.addGradient()
        }
        
        
        switch download.value(forKey: "mimeType") as? String  {
        case "mp3" , "ogg" , "m4a" , "wav":
            cell.typeImage.image = #imageLiteral(resourceName: "sound")
        case "mp4" , "mkv" , "avi" , "flv" , "mov" , "3gp" :
            cell.typeImage.image = #imageLiteral(resourceName: "video")
        case "rar" , "7z" :
            cell.typeImage.image = #imageLiteral(resourceName: "rar")
        case "zip" :
            cell.typeImage.image = #imageLiteral(resourceName: "zip")
        case "jpg" , "jpeg" , "gif"  , "psd" , "tiff" , "hevc" :
            cell.typeImage.image = #imageLiteral(resourceName: "jpg")
        case "pdf" :
            cell.typeImage.image = #imageLiteral(resourceName: "pdf")
        case "doc" :
            cell.typeImage.image = #imageLiteral(resourceName: "doc")
        case "png" :
            cell.typeImage.image = #imageLiteral(resourceName: "png")
        default:
            cell.typeImage.image = #imageLiteral(resourceName: "file")
        }
        
       // cell.delegate = self
        return cell
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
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
            if let urlstring = self.downloadList[indexPath.row].value(forKey: "remoteUrl") as? String {
            if let url = URL(string: urlstring) {
                DownloadManager.shared.handleDelete(remoteURL: url)
            }
            }
        }
        
        delete.backgroundColor = .systemRed
        return UISwipeActionsConfiguration(actions: [delete])
    }
    func tableView(_ tableView: UITableView, leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let copy = UIContextualAction(style: .normal, title: "Copy") { action, view, cl in
            if let url = URL(string: self.downloadList[indexPath.row].value(forKey: "remoteUrl") as! String) {
                UIPasteboard.general.string = url.absoluteString
            }
        
        }
        
        copy.backgroundColor = .systemYellow
        return UISwipeActionsConfiguration(actions: [copy])
    }
    
    
  
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if let url = URL(string: downloadList[indexPath.row].value(forKey: "remoteUrl") as! String) {
            DownloadManager.shared.handleDownload(remoteURL: url)
 
        }

        tableView.deselectRow(at: indexPath, animated: true)
    
    }

    
    func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool {
        return true
    }


 
    @IBAction func extractButton(_ sender: Any) {
        //TODO RJ And Instagram Link Adder(
        let alert = SCLAlertView()
        alert.addButton("Browser") {
            self.dismiss(animated: true, completion: nil)
            let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "rjw") as! RJWebKitViewController
            let alert = SCLAlertView()
            let txt = alert.addTextField("enter website name")
            txt.autocapitalizationType = .none
            txt.autocorrectionType = .no
            txt.text = UIPasteboard.general.string
            
            alert.addButton("Go") {
                if var text = txt.text {
                    if text.contains("https://") || text.contains("http://")  {
                        print("yes")
                    }
                    else {
                        text = "https://\(text)"
                        
                    }
                    if let urlString = text.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) {
                        
                        vc.browserLink = URL(string: urlString)
                        self.present(vc, animated: true, completion: nil)
                    }
                    
                }
                
            }
            
            
            
            
            
            DispatchQueue.main.async {
                alert.showWait("Search", subTitle: "enter website url")
            }
        }
        alert.addButton("RadioJavan") {
            
            self.addRJLink()
        }
        alert.addButton("Instagram") {
            self.addInstaLink()
        }
        alert.addButton("Youtube") {
            self.addYoutubeLink()
        }
        
        alert.showInfo("Extract", subTitle: "Select your prefer Service")
        //////////////////////
        
    }
    
    // MARK: -  2 Functional Buttons Start and Pause
    

    
    //Local Notifications
    func sendNotif(state : Bool) {
        if defualts.bool(forKey: "notifState") == true {
            center.getNotificationSettings { (settings) in
                if settings.authorizationStatus != .authorized {
                    return
                }
                else {
                    switch state {
                    case true :
                        let content = UNMutableNotificationContent()
                        content.title = "Downloads Finished"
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
        else {
            return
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
    

  
    
    func isNetworkReachable() -> Bool {
        var zeroAddress = sockaddr_in()
        zeroAddress.sin_len = UInt8(MemoryLayout.size(ofValue: zeroAddress))
        zeroAddress.sin_family = sa_family_t(AF_INET)
        
        let defaultRouteReachability = withUnsafePointer(to: &zeroAddress) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {zeroSockAddress in
                SCNetworkReachabilityCreateWithAddress(nil, zeroSockAddress)
            }
        }
        
        var flags = SCNetworkReachabilityFlags()
        if !SCNetworkReachabilityGetFlags(defaultRouteReachability!, &flags) {
            return false
        }
        let isReachable = flags.contains(.reachable)
        let needsConnection = flags.contains(.connectionRequired)
        return (isReachable && !needsConnection)
    }
    
    func isAppAlreadyLaunchedOnce()->Bool{
        if let _ = defualts.string(forKey: "isAppAlreadyLaunchedOnce"){
            print("App already launched")
            return true
        }else{
            defualts.set(true, forKey: "isAppAlreadyLaunchedOnce")
            print("App launched first time")
            let status = KeyChain.save(key: "paid", data: Foundation.Data(from: false))
            let settings = Settings()
            let encoder = JSONEncoder()
            if let encoded = try? encoder.encode(settings) {
    
                print(KeyChain.save(key: "settings", data: encoded))
            }
           
            addLink(txt: "https://file-examples-com.github.io/uploads/2017/04/file_example_MP4_480_1_5MG.mp4")
            addLink(txt: "https://file-examples-com.github.io/uploads/2017/11/file_example_MP3_1MG.mp3")
            addLink(txt: "https://file-examples-com.github.io/uploads/2017/10/file-example_PDF_500_kB.pdf")
         showInfo()
            return false
         
        }
    }
    
    
    func addLink(txt : String) {
        if verifyUrl(urlString: txt) == true {
            ProgressHUD.show()
            saveData(url: txt)
        } else {
            SCLAlertView().showError("Error", subTitle:  "please use a valid download url")
            ProgressHUD.dismiss()
            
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
    
    func addInstaLink() {
        let alert = SCLAlertView()
        
        let txt = alert.addTextField("URL")
        if UIPasteboard.general.string != nil {
            txt.insertText(UIPasteboard.general.string!)
        }
        alert.addButton("Add Instagram Link") {
            ProgressHUD.show()
            self.view.isUserInteractionEnabled = false
            self.checkLink(txt.text!)
            
            
        }
        
        alert.showEdit("Add Instagram Link", subTitle: "Copy and paste link and press Add Link", closeButtonTitle: "Dismiss", colorStyle: 0xcd486b)
        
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
        self.view.isUserInteractionEnabled = true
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
            self.view.isUserInteractionEnabled = false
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
        let navlabel = LabelDescriptor(for: "دانلود های شما در لیست زیر نمایش داده میشوند با تپ کردن روی هر کدام میتوند دانلود را شروع متوقف کنید و با کشیدن انگشت به سمت چپ یا راست دانلود را حذف یا لینک را کپی کنید")
        navlabel.position = .bottom
        let nav = HoleViewDescriptor(view: navigationController!.navigationBar, type: .rect(cornerRadius: 8, margin: 5))
        nav.labelDescriptor = navlabel
        
        let addlabel = LabelDescriptor(for: "از طریق این دکمه میتونید لینک های دانلود را بعد از انتخاب سرویس مورد نظر (اینستاگرام و یوتیوب رادیوجوان و لینک عادی) به لیست اضافه کنید ")
        addlabel.position = .bottom
        let add = HoleViewDescriptor(view: addButton, type: .circle)
        add.labelDescriptor = addlabel
        
        
        let task = PassthroughTask(with: [nav])
        let task2 = PassthroughTask(with: [add])
        PassthroughManager.shared.display(tasks: [task,task2])
    }
}
