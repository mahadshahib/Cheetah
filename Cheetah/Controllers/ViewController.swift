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
import SwipeCellKit
import UserNotifications
import SystemConfiguration
import FittedSheets
import FileExplorer
import MobileCoreServices
import CoreData


class ViewController : UIViewController , UITableViewDelegate , UITableViewDataSource , SwipeTableViewCellDelegate , BWWalkthroughViewControllerDelegate {
   
    
    // MARK: - Variables
    let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
    let defualts = UserDefaults.standard
    let center = UNUserNotificationCenter.current()
    let options: UNAuthorizationOptions = [.alert, .sound]
    let filemanager = FileManager.default
    var downloadList: [NSManagedObject] = []
    let core = CoreDataStack.shared
    var timer : Timer!
    
    // Outlets
    @IBOutlet weak var stateLabel: UILabel!
    @IBOutlet weak var downloadTableView: UITableView!
    @IBOutlet weak var topView: CurveView!
    @IBOutlet weak var addButton: UIButton!
    
    
    // MARK: - Life Cycle
    override func viewDidAppear(_ animated: Bool) {
        downloadTableView.reloadData()
        downloadTableView.layoutIfNeeded()
        isAppAlreadyLaunchedOnce()
    }
    //TODO RJlist tableview reload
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

    
 
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        coreDataNotificationSetup()
        fetchData()
        
    
       

        
    }
    func setupUI() {
        // MARK: - Change AdDButton Hight
        addButton.heightAnchor.constraint(equalToConstant: view.frame.size.width/6).isActive = true
        
        NotificationCenter.default.addObserver(self, selector: #selector(youtubeList), name: NSNotification.Name(rawValue: "youtube"), object: nil)
        NotificationCenter.default.addObserver(self,selector: #selector(self.mlinkCame),name: NSNotification.Name(rawValue: "reload"),object: nil)
        NotificationCenter.default.addObserver(self,selector: #selector(self.rjAddLink(notification:)),name: NSNotification.Name(rawValue: "rjWebReload"),object: nil)
        

  
        //TableView Delegate and DataSource and CustomCell
        
        downloadTableView.delegate = self
        downloadTableView.dataSource = self
        downloadTableView.rowHeight = UITableView.automaticDimension
        downloadTableView.register(UINib(nibName: "myTableViewCell", bundle: nil), forCellReuseIdentifier: "cell")
        downloadTableView.topAnchor.constraint(equalTo: topView.bottomAnchor , constant: 40 ).isActive = true
   
        
    }
    
    @IBAction func addButtonTapped(_ sender: Any) {
         let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "addLink") as! AddLinkViewController
        vc.modalPresentationStyle = .overCurrentContext
        vc.modalTransitionStyle = .coverVertical
        vc.delegate = self
        present(vc, animated: true, completion: nil)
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
                
            
                self.downloadTableView.reloadData()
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
        fetchData()
    }
    

    // MARK: -  TableView Stubs
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return downloadList.count
          
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let download = downloadList[indexPath.row]
        let cell =  downloadTableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as! myTableViewCell
        cell.delegate = self
        cell.backgroundColor = downloadTableView.backgroundColor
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
        cell.mainView.addProgress(Float(progress/100))
            }
        } else {
            UIView.animate(withDuration:0.3) {
                cell.mainView.removeGradient()
            }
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
        
        cell.delegate = self
        return cell
    }
    
    func tableView(_ tableView: UITableView, editActionsForRowAt indexPath: IndexPath, for orientation: SwipeActionsOrientation) -> [SwipeAction]? {
        guard orientation == .right else { return nil }
        
        let deleteAction = SwipeAction(style: .destructive, title: "Delete") { [self] action, indexPath in
            
            if let url = URL(string: downloadList[indexPath.row].value(forKey: "remoteUrl") as! String) {
                DownloadManager.shared.handleDelete(remoteURL: url)
            }
            
        }
        let copyAction = SwipeAction(style: .default, title: "Copy") { [self] action, indexPath in
            
            if let url = URL(string: downloadList[indexPath.row].value(forKey: "remoteUrl") as! String) {
                UIPasteboard.general.string = url.absoluteString
            }
            
        }
        
        // customize the action appearance
        
        deleteAction.backgroundColor = self.view.backgroundColor
        deleteAction.textColor = ColorCompatibility.label
        copyAction.backgroundColor = self.view.backgroundColor
        copyAction.textColor = ColorCompatibility.label
        
        deleteAction.image = UIImage(named: "Delete")
        copyAction.image = UIImage(named: "Copy")
        
        return [deleteAction , copyAction]
    }
    func tableView(_ tableView: UITableView, editActionsOptionsForRowAt indexPath: IndexPath, for orientation: SwipeActionsOrientation) -> SwipeOptions {
        var options = SwipeOptions()
        options.expansionStyle = .none
        options.transitionStyle = .border
        return options
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if let url = URL(string: downloadList[indexPath.row].value(forKey: "remoteUrl") as! String) {
            DownloadManager.shared.handleDownload(remoteURL: url)
            tableView.deselectRow(at: indexPath, animated: true)
            let cell = downloadTableView.cellForRow(at: indexPath) as! myTableViewCell
            cell.mainView.addGradient()
            
        }
      
    
    }

    
    func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool {
        return true
    }

    
    @IBAction func addButton(_ sender: Any) {
        
        let alert = SCLAlertView()
        
        let txt = alert.addTextField("URL")
        if self.canOpenURL(string: UIPasteboard.general.string) == true {
            txt.insertText(UIPasteboard.general.string!)
        }
        alert.addButton("Add Link") {
            self.addLink(txt: txt.text ?? "")
            
        }
        
        alert.showEdit("Add Download", subTitle: "Copy and paste link and press Add Link", closeButtonTitle: "Dismiss", colorStyle: 0x282539)
        
        
    }
    
    
  
    
    @IBAction func filesButton(_ sender: Any) {
        let fileExplorer = FileExplorerViewController()
        DispatchQueue.main.async {
            self.present(fileExplorer, animated: true, completion: nil)
        }
        
        
        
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
    func showWalkThrough(){
        // Get view controllers and build the walkthrough
        let stb = UIStoryboard(name: "Main", bundle: nil)
        let walkthrough = stb.instantiateViewController(withIdentifier: "master") as! BWWalkthroughViewController
        let page_one = stb.instantiateViewController(withIdentifier: "1") as UIViewController
        let page_two = stb.instantiateViewController(withIdentifier: "2") as UIViewController
        let page_three = stb.instantiateViewController(withIdentifier: "3") as UIViewController
        let page_four = stb.instantiateViewController(withIdentifier: "4") as UIViewController
        
        // Attach the pages to the master
        walkthrough.delegate = self
        walkthrough.add(viewController:page_one)
        walkthrough.add(viewController:page_two)
        walkthrough.add(viewController:page_three)
        walkthrough.add(viewController:page_four)
        walkthrough.modalPresentationStyle = .fullScreen
        self.present(walkthrough, animated: true, completion: nil)
    }
    
    func isAppAlreadyLaunchedOnce()->Bool{
        if let _ = defualts.string(forKey: "isAppAlreadyLaunchedOnce"){
            print("App already launched")
            if let receivedData = KeyChain.load(key: "paid") {
                let result = receivedData.to(type: Bool.self)
                print("result: ", result)
                if result == false {
                    let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "license")
                    if #available(iOS 13.0, *) {
                        vc.isModalInPresentation = true
                        
                    }
                    present(vc, animated: true, completion: nil)
                }
                
            }

            return true
        }else{
            defualts.set(true, forKey: "isAppAlreadyLaunchedOnce")
            print("App launched first time")
            let status = KeyChain.save(key: "paid", data: Foundation.Data(from: false))
            print("saved \(status)")
            defualts.set(true, forKey: "backState")
            showWalkThrough()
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
        if let link = URL(string: "https://cheeta.herokuapp.com/json?url=\(url)") {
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
                    ProgressHUD.dismiss()
                    self.view.isUserInteractionEnabled = true
                    DispatchQueue.main.async {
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

extension FileManager {
    func clearTmpDirectory() {
        do {
            let tmpDirURL = FileManager.default.temporaryDirectory
            let tmpDirectory = try contentsOfDirectory(atPath: tmpDirURL.path)
            try tmpDirectory.forEach { file in
                let fileUrl = tmpDirURL.appendingPathComponent(file)
                try removeItem(atPath: fileUrl.path)
            }
        } catch {
            //catch the error somehow
        }
    }
}

extension UIStackView {
    func addBackground() {
        
          let gradient = CAGradientLayer()
        gradient.frame = self.layer.bounds
          gradient.colors = [ColorCompatibility.gradEnd.cgColor, ColorCompatibility.gradStart.cgColor]
          gradient.endPoint = CGPoint(x: 0.5, y: 1)
          gradient.startPoint = CGPoint(x: 0.5, y: 0)
          gradient.cornerRadius = 20
          self.layer.cornerRadius = 20
        gradient.shadowColor = UIColor.black.cgColor
          gradient.shadowOpacity = 0.8
          gradient.shadowOffset = .zero
          gradient.shadowRadius = 5
          gradient.shadowPath = UIBezierPath(roundedRect: self.bounds, cornerRadius: 20).cgPath
          gradient.shouldRasterize = true
          gradient.rasterizationScale = UIScreen.main.scale
          self.layer.insertSublayer(gradient, at: 0)
       
    }
}

extension UIView {
    
    func pin(to superView: UIView){
        translatesAutoresizingMaskIntoConstraints = false
        topAnchor.constraint(equalTo: superView.topAnchor).isActive = true
        leadingAnchor.constraint(equalTo: superView.leadingAnchor).isActive = true
        bottomAnchor.constraint(equalTo: superView.bottomAnchor).isActive = true
        trailingAnchor.constraint(equalTo: superView.trailingAnchor).isActive = true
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

