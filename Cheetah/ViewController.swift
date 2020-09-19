//
//  ViewController.swift
//  Cheetah
//
//  Created by Mamad Shahib on 5/10/1397 AP.
//  Copyright © 1397 AP Mamad Shahib. All rights reserved.
//

import UIKit
import MKRingProgressView
import ProgressHUD
import SCLAlertView
import SwipeCellKit
import UserNotifications
import SystemConfiguration
import FittedSheets
import FileExplorer
import MobileCoreServices


class ViewController : UIViewController , URLSessionTaskDelegate , URLSessionDownloadDelegate , UITableViewDelegate , UITableViewDataSource , SwipeTableViewCellDelegate , BWWalkthroughViewControllerDelegate  {
    // URLSesssion Delegates
    ////////////////////////////////////////////////////////////////////////////////////////////
    
    
    var a : Data? = nil
    var onPause = false
    let fileManager = FileManager.default
    let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
    var taskName = ""
    var session: URLSession?
    var task: URLSessionDownloadTask?
    

    
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        
        self.downloadState = false
        self.Timeer?.invalidate()
        let fileName = downloadTask.response?.suggestedFilename
       
        if let name = fileName {
            if  let filePath = self.documentsURL?.appendingPathComponent(name) {
                do {
                        if let ext = UserDefaults.standard.string(forKey: downloadTask.originalRequest?.url?.absoluteString ?? "") {
                            try FileManager.default.moveItem(at: location, to: filePath.appendingPathExtension(ext))
                            UserDefaults.standard.set(nil, forKey: downloadTask.originalRequest?.url?.absoluteString ?? "")
                        }
                     else {
                    try FileManager.default.moveItem(at: location, to: filePath)
                    
                    }
                }
                    
                catch let error as NSError {
                    print(error.localizedDescription)
                    
                    
                }
                
            }
        }
        
        DispatchQueue.main.async {
            if self.Data.count >= 2 {
                self.Data.removeFirst()
                self.startButton.isHidden = false
                self.pauseButton.isHidden = true
                
            }
            else if self.Data.isEmpty == true {
                self.stateLabel.text = "No Active Downloads"
                return
            }
            else {
                self.sendNotif(state: true)
                self.Data.removeLast()
                self.startButton.isHidden = true
                self.pauseButton.isHidden = true
                self.stateLabel.text = "No Active Downloads"
                
            }
            if !self.Data.isEmpty && self.nextState == true  {
                self.BeingDownload()
            }
            
            self.progressCircle.progress = 0
            self.progressLabel.text = "0%"
            self.stateLabel.text = "Downloaded"
            self.downloadTableView.reloadSections([0], with: UITableView.RowAnimation.fade)
            self.SaveData()
            
            
            
        }
        
        a = nil
        
    }
    
    
    
    
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64, totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {
        DispatchQueue.main.async {
          
            
            let cell = self.downloadTableView.cellForRow(at: self.index) as! myTableViewCell
            cell.nameLabel.text = downloadTask.response?.suggestedFilename
            
            if totalBytesExpectedToWrite > 0 {
                let progress = Float(downloadTask.countOfBytesReceived) / Float(totalBytesExpectedToWrite)
                
                self.progressLabel.text = String(Double(Int(progress*1000))/10) + "%"
                self.progressCircle.progress = Double(progress)
                
                cell.progressLabel.isHidden = false
                cell.progressLabel.text = String(Double(Int(progress*1000))/10) + "%"
                
                let size = Double(totalBytesExpectedToWrite/100000)/10
                let totalDownloaded = Double(downloadTask.countOfBytesReceived/100000)/10
                
                self.totalDownloadedBytes = Int(downloadTask.countOfBytesReceived/1000)
                self.remainingSize = (Int(totalBytesExpectedToWrite) - Int(downloadTask.countOfBytesReceived)) / 1000
                
                
                
                if size >= 1000  {
                    if Double(self.totalDownloadedBytes/100)/10 < 1000 {
                        
                        cell.sizeLabel.text = "\(totalDownloaded) MB / \(Double(Int(size))/1000) GB"
                    }
                    else {
                        cell.sizeLabel.text = "\(Double(Int(totalDownloaded))/1000) GB / \(Double(Int(size))/1000) GB"
                    }
                    
                    
                }
                    
                    
                    
                else  {
                    cell.sizeLabel.text = "\(Double(self.totalDownloadedBytes/100)/10) MB / \(size) MB"
                }
                
            }
            
        }
        
    }
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
    
        
        Timeer?.invalidate()
        downloadState = false
      
        if error != nil {
            let err = error! as NSError
            print(err.localizedDescription)
        if let resumeData = err.userInfo[NSURLSessionDownloadTaskResumeData] as? Data {
            a = resumeData
        } else if err.code == -999 {
            print("cancelled")
        } else {
            DispatchQueue.main.async {
                SCLAlertView().showError("Error", subTitle:  "\(err.localizedDescription)")
                self.Data.removeFirst()
                self.SaveData()
                if !self.Data.isEmpty {
                self.startButton.isHidden = false
                }
                self.pauseButton.isHidden = true
                self.stateLabel.text = "No Active Downloads"
                

            }
          
        }
        
    }
    }
    //////////////////////////////////////////////////////////////////////////////////////////////
    
    //  Variables
    
    let defualts = UserDefaults.standard
    var downloadState = false
    var Timeer : Timer?
    let center = UNUserNotificationCenter.current()
    let options: UNAuthorizationOptions = [.alert, .sound]
    var prevDownloadedBytes: Int = 0
    var totalDownloadedBytes: Int = 0
    var remainingSize: Int = 0
    var developerMode = false
    
    let index = IndexPath(row: 0, section: 0)
    let settingVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "setting")
    
    let progressCircle = RingProgressView(frame: CGRect(x: 0, y: 0, width: 130, height: 130))
    let progressCircle2 = CircularProgressBar(frame: CGRect(x: 0, y: 0, width: 130, height: 130))
    var Data = [URL]()
    
    var savedData = [String]()
    
    
    fileprivate var cellColor1 = UIColor(patternImage: #imageLiteral(resourceName: "Rectangle 3-1"))
    fileprivate var deleteColor = UIColor(red: 39/255 , green: 37/255, blue: 56/255, alpha: 1)
    var state = false
    var nextState = false
    var firstTime : Bool?
    let filemanager = FileManager.default
    
    
    // Outlets
    @IBOutlet weak var stateLabel: UILabel!
    @IBOutlet weak var progressLabel: UILabel!
    @IBOutlet weak var pauseButton: UIButton!
    @IBOutlet weak var startButton: UIButton!
    @IBOutlet weak var secondView: UIView!
    @IBOutlet weak var downloadTableView: UITableView!
    @IBOutlet weak var topRectangle: UIImageView!
    @IBOutlet weak var sButton: UIButton!
    @IBOutlet weak var fButton: UIButton!
    @IBOutlet weak var aButton: UIButton!
    @IBOutlet weak var tButton: UIButton!
    
    // MARK: - Life Cycle
    override func viewDidAppear(_ animated: Bool) {
        
        
        if defualts.bool(forKey: "licenseState") != true && defualts.bool(forKey: "firstTime") != true {
            
            let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "license")
            if #available(iOS 13.0, *) {
                vc.isModalInPresentation = true
                
            }
            present(vc, animated: true, completion: nil)
        }
        else if defualts.bool(forKey: "firstTime") == true   {
            showWalkThrough()
            
        }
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
        
           let config = URLSessionConfiguration.background(withIdentifier: "cheetaBack")
           //  config.isDiscretionary = true
           config.sessionSendsLaunchEvents = true
           session = URLSession(configuration: config, delegate: self, delegateQueue: nil)
        
        
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(youtubeList), name: NSNotification.Name(rawValue: "youtube"), object: nil)
        NotificationCenter.default.addObserver(self,selector: #selector(self.mlinkCame),name: NSNotification.Name(rawValue: "reload"),object: nil)
        NotificationCenter.default.addObserver(self,selector: #selector(self.rjAddLink(notification:)),name: NSNotification.Name(rawValue: "rjWebReload"),object: nil)
        
        
    
        
        
        
        
        
        if isAppAlreadyLaunchedOnce() == false {
            print("first time")
            defualts.set(true, forKey: "firstTime")
            
        }
        if defualts.bool(forKey: "state") != nil {
            state = !defualts.bool(forKey: "state")
            
            ChangeTheme()
        }
        
        
        if let s =  defualts.array(forKey: "data") {
            Data = s.compactMap { URL(string: $0 as! String) }
            
        }
        self.downloadTableView.reloadSections([0], with: UITableView.RowAnimation.fade)
        
        if Data.isEmpty {
            startButton.isHidden = true
            pauseButton.isHidden = true
            
        }
        else {
            startButton.isHidden = false
            pauseButton.isHidden = true
            
        }
        
        
        // Progress Circle Customization
        
        progressCircle.startColor = UIColor(red: 40/255, green: 37/255, blue: 57/255, alpha: 1)
        progressCircle.endColor = UIColor(red: 206/255, green: 57/255, blue: 57/255, alpha: 1)
        progressCircle.backgroundRingColor = UIColor(red: 255/255, green: 255/255, blue: 255/255, alpha: 0.25)
        progressCircle.gradientImageScale = 0.5
        progressCircle.ringWidth = 6
        secondView.addSubview(progressCircle)
        //TableView Delegate and DataSource and CustomCell
        
        downloadTableView.delegate = self
        downloadTableView.dataSource = self
        downloadTableView.rowHeight = 75
        downloadTableView.register(UINib(nibName: "myTableViewCell", bundle: nil), forCellReuseIdentifier: "cell")
        // MARK: -
        
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    
    // MARK: -  TableView Stubs
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return Data.count
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell =  downloadTableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as! myTableViewCell
        cell.backgroundColor = downloadTableView.backgroundColor
        cell.contentView.backgroundColor = cellColor1
        
        cell.nameLabel.text = Data[indexPath.row].lastPathComponent
        cell.progressLabel.text = "0%"
        cell.sizeLabel.text = "0 MB"
        
        switch Data[indexPath.row].pathExtension  {
        case "mp3" , "ogg" , "m4a" , "wav":
            cell.typeImage.image = #imageLiteral(resourceName: "Icon MP3")
        case "mp4" , "mkv" , "avi" , "flv" , "mov" , "3gp" :
            cell.typeImage.image = #imageLiteral(resourceName: "Icon MP4")
        case "zip" , "rar" , "7z" :
            cell.typeImage.image = #imageLiteral(resourceName: "Icon ZIP")
        case "jpg" , "jpeg" , "gif" , "png" , "psd" , "tiff" , "hevc" :
            cell.typeImage.image = #imageLiteral(resourceName: "Icon JPG")
        case "pdf" :
            cell.typeImage.image = #imageLiteral(resourceName: "Icon PDF")
        case "txt" :
            cell.typeImage.image = #imageLiteral(resourceName: "Icon TXT")
        default:
            cell.typeImage.image = #imageLiteral(resourceName: "Icon CSS")
        }
        
        cell.delegate = self
        return cell
    }
    
    func tableView(_ tableView: UITableView, editActionsForRowAt indexPath: IndexPath, for orientation: SwipeActionsOrientation) -> [SwipeAction]? {
        guard orientation == .right else { return nil }
        
        let deleteAction = SwipeAction(style: .destructive, title: "Delete") { action, indexPath in
            
            // handle action by updating model with deletion
            
      
            if self.Data.count <= 1 && indexPath.row == 0 {
                if self.downloadState == true {
                    self.task?.cancel()
                }
                self.fileManager.clearTmpDirectory()
                self.a = nil
                self.Timeer?.invalidate()
                self.Data.remove(at: indexPath.row)
                self.SaveData()
                self.startButton.isHidden = true
                
                self.pauseButton.isHidden = true
                self.progressCircle.progress = 0
                self.progressLabel.text = "0%"
                self.stateLabel.text = "No Active Downloads"
                
                self.downloadTableView.reloadSections([0], with: UITableView.RowAnimation.fade)
            }
            else if self.Data.count > 1  && indexPath.row == 0 {
                if self.downloadState == true {
                    self.task?.cancel()
                }
                self.a = nil
                self.fileManager.clearTmpDirectory()
                self.Timeer?.invalidate()
                self.Data.remove(at: indexPath.row)
                self.SaveData()
                self.startButton.isHidden = false
                self.pauseButton.isHidden = true
                self.progressCircle.progress = 0
                self.progressLabel.text = "0%"
                self.stateLabel.text = "No Active Downloads"
                self.downloadTableView.reloadSections([0], with: UITableView.RowAnimation.fade)
                
            }
            else {
                self.Data.remove(at: indexPath.row)
                self.SaveData()
                self.downloadTableView.reloadSections([0], with: UITableView.RowAnimation.fade)
            }
            
            
        }
        
        // customize the action appearance
        
        deleteAction.backgroundColor = deleteColor
        
        deleteAction.image = UIImage(named: "47-512")
        
        return [deleteAction]
    }
    func tableView(_ tableView: UITableView, editActionsOptionsForRowAt indexPath: IndexPath, for orientation: SwipeActionsOrientation) -> SwipeOptions {
        var options = SwipeOptions()
        options.expansionStyle = .none
        options.transitionStyle = .border
        return options
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        
        UIPasteboard.general.string = Data[indexPath.row].absoluteString
        SCLAlertView().showSuccess("Link Copied", subTitle: Data[indexPath.row].lastPathComponent)
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    
    //Below Button Actions
    func ChangeTheme()  {
        fileManager.clearTmpDirectory()
        
        
        if state == false {
            
            topRectangle.image = #imageLiteral(resourceName: "r2")
            sButton.setImage(#imageLiteral(resourceName: "settings"), for: .normal)
            fButton.setImage(#imageLiteral(resourceName: "newFilesBlue"), for: .normal)
            aButton.setImage(#imageLiteral(resourceName: "a"), for: .normal)
            tButton.setImage(#imageLiteral(resourceName: "theme1"), for: .normal)
            
            view.backgroundColor = UIColor(red: 70/255, green: 88/255, blue: 109/255, alpha: 1)
            downloadTableView.backgroundColor = UIColor(red: 70/255, green: 88/255, blue: 109/255, alpha: 1)
            ChangeColor()
            state = true
            
            
        }
        else {
            topRectangle.image = #imageLiteral(resourceName: "Rectangle 2")
            sButton.setImage(#imageLiteral(resourceName: "settings2"), for: .normal)
            fButton.setImage(#imageLiteral(resourceName: "NewFilesRed"), for: .normal)
            aButton.setImage(#imageLiteral(resourceName: "add"), for: .normal)
            tButton.setImage(#imageLiteral(resourceName: "theme2"), for: .normal)
            
            view.backgroundColor = UIColor(red: 40/255, green: 37/255, blue: 57/255, alpha: 1)
            downloadTableView.backgroundColor = UIColor(red: 40/255, green: 37/255, blue: 57/255, alpha: 1)
            ChangeColorToDefualt()
            state = false
        }
        defualts.set(state, forKey: "state")
        
    }
    @IBAction func addButton(_ sender: Any) {
        
        let alert = SCLAlertView()
        
        let txt = alert.addTextField("URL")
        if self.canOpenURL(string: UIPasteboard.general.string) == true {
            txt.insertText(UIPasteboard.general.string!)
        }
        alert.addButton("Add Link") {
            self.addLink(txt: txt.text!)
            
        }
        
        alert.showEdit("Add Download", subTitle: "Copy and paste link and press Add Link", closeButtonTitle: "Dismiss", colorStyle: 0x282539)
        
        
    }
    
    @IBAction func changeThemeButton(_ sender: Any) {
       ChangeTheme()
    }
    
    
    @IBAction func settingButton(_ sender: Any) {
        self.present(settingVC, animated: true, completion: nil)
        
    }
    
    @IBAction func filesButton(_ sender: Any) {
        
        // let filemanager = FileBrowser()
        // self.present(filemanager, animated: true, completion: nil)
        
        let fileExplorer = FileExplorerViewController()
        self.present(fileExplorer, animated: true, completion: nil)
        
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
                if var text = txt.text?.lowercased() {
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
    
    @IBAction func tapStartButton(_ sender: Any) {
    
        
        if isNetworkReachable() == true {
            print("1")
            BeingDownload()
        }
        else {
            SCLAlertView().showError("Connection Error", subTitle: "No Internet Connection Avaliable")
        }
        
    }
    
    @IBAction func tapPauseButton(_ sender: Any) {
        print("hello world")
        
        Timeer?.invalidate()
        pauseButton.isHidden = true
        startButton.isHidden = false
        self.stateLabel.text = "Download Paused"
        task?.suspend()
        onPause = true
        
        
    }
    // Main Function
    
    func BeingDownload() {
        
        
        nextState = defualts.bool(forKey: "nextstate")
        startButton.isHidden = true
        pauseButton.isHidden = false
        
        
        ////////////////////////////////////////////////////////////////////////////////////////////
        self.stateLabel.text = "Waiting..."
        self.calculateDownloadSpeed()
        
        startButton.isHidden = true
        if a == nil && onPause == false {
            task?.cancel()
            
            if let url = Data.first {
            task = session?.downloadTask(with: url)
            task?.resume()
            downloadState = true
            pauseButton.isHidden = false
            } else { SCLAlertView().showError("Error", subTitle:  "please use a valid download url") }
            
        }
        else if onPause == true {
            task?.resume()
            onPause = false
        }
        else {
            task?.cancel()
            task = session?.downloadTask(withResumeData: a!)
            task?.resume()
            downloadState = true
            pauseButton.isHidden = false
        }
        ////////////////////////////////////////////////////////////////////////////////////////////
        
        
    }
    
    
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
    
    
    
    
    func getSaveFileUrl(fileName: String) -> URL {
        let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let nameUrl = URL(string: fileName)
        let fileURL = documentsURL.appendingPathComponent((nameUrl?.lastPathComponent)!)
        NSLog(fileURL.absoluteString)
        return fileURL;
    }
    
    func SaveData() {
        savedData = Data.compactMap { $0.absoluteString }
        
        defualts.set(savedData , forKey: ("data"))
        self.downloadTableView.reloadSections([0], with: UITableView.RowAnimation.fade)
        print(Data)
        print(savedData)
    }
    
    func calculateDownloadSpeed(){
        let cell = downloadTableView.cellForRow(at: index) as! myTableViewCell
        
        Timeer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true, block: { (Timer) in
            
            let speed = self.totalDownloadedBytes - self.prevDownloadedBytes
            var remaingTime : Int = 0
            if speed != 0 {
                remaingTime = self.remainingSize / speed
                
                let hours = Int(remaingTime) / 3600
                let minutes = Int(remaingTime) / 60 % 60
                let seconds = Int(remaingTime) % 60
                cell.remainLabel.text = String(format:"%02i:%02i:%02i", hours, minutes, seconds)
                
            }
            else {
                
                return
            }
            
            if speed <= 999 {
                self.stateLabel.text =  "Downloading With \(speed) KB/s"
            }
            else {
                self.stateLabel.text =  "Downloading With \(Double(speed/10)/100) MB/s"
            }
            self.prevDownloadedBytes = self.totalDownloadedBytes
            cell.remainLabel.isHidden = false
            
            
            
            
        })
        
        
    }
    
    func ChangeColor()  {
        cellColor1 = UIColor(patternImage: #imageLiteral(resourceName: "r3"))
        deleteColor = UIColor(red: 70/255, green: 88/255, blue: 109/255, alpha: 1)
        self.downloadTableView.reloadSections([0], with: UITableView.RowAnimation.fade)
    }
    func ChangeColorToDefualt()  {
        cellColor1 = UIColor(patternImage: #imageLiteral(resourceName: "Rectangle 3-1"))
        deleteColor = UIColor(red: 39/255 , green: 37/255, blue: 56/255, alpha: 1)
        self.downloadTableView.reloadSections([0], with: UITableView.RowAnimation.fade)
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
            return true
        }else{
            defualts.set(true, forKey: "isAppAlreadyLaunchedOnce")
            print("App launched first time")
            let documentsPath1 = NSURL(fileURLWithPath: NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0])
            let logsPath = documentsPath1.appendingPathComponent("Downloads")
            do
            {
                try FileManager.default.createDirectory(atPath: logsPath!.path, withIntermediateDirectories: true, attributes: nil)
            }
            catch let error as NSError
            {
                NSLog("Unable to create directory \(error.debugDescription)")
            }
            return false
        }
    }
    
    
    func addLink(txt : String) {
        if verifyUrl(urlString: txt) == true {
        ProgressHUD.show()
        if  self.Data.isEmpty {
            self.startButton.isHidden = false
            self.pauseButton.isHidden = true
            
            self.Data.append(URL(string: txt)!)
            
            self.SaveData()
            self.downloadTableView.reloadSections([0], with: UITableView.RowAnimation.fade)
            ProgressHUD.dismiss()
            ProgressHUD.showSuccess()
            
        }
        else if  self.Data.isEmpty != true {
            self.Data.append(URL(string: txt)!)
            self.SaveData()
            self.downloadTableView.reloadSections([0], with: UITableView.RowAnimation.fade)
            
            ProgressHUD.showSuccess()
            
        }
        } else {
            SCLAlertView().showError("Error", subTitle:  "please use a valid download url")
               ProgressHUD.dismiss()
            
        }
        
        self.view.isUserInteractionEnabled = true
    }
     func verifyUrl (urlString: String?) -> Bool {
        if let urlString = urlString {
            if let url = URL(string: urlString) {
                
                if UIApplication.shared.canOpenURL(url as URL) {
                           let regex = "http[s]?://(([^/:.[:space:]]+(.[^/:.[:space:]]+)*)|([0-9](.[0-9]{3})))(:[0-9]+)?((/[^?#[:space:]]+)([^#[:space:]]+)?(#.+)?)?"
                           let test = NSPredicate(format:"SELF MATCHES %@", regex)
                    let result = test.evaluate(with: url.absoluteString.lowercased())
                    print(result)
                    return result
                }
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
            
            if post.isVideo == true {
                self.addLink(txt: post.videoUrl!.absoluteString)
            } else {
                self.addLink(txt: post.imageUrl.absoluteString)
            }
        }
        self.view.isUserInteractionEnabled = true
    }
    
    
    
    
    
    func getYoutubeLink (url : String) {

        self.view.isUserInteractionEnabled = false
        if let link = URL(string: "https://cheetateam.herokuapp.com/json?url=\(url)") {
            ProgressHUD.show()
            
            
            var request = URLRequest(url: link ,timeoutInterval: Double.infinity)
            request.addValue("PHPSESSID=gcicj08ebr5kumnbtmdhavu52bkfupej", forHTTPHeaderField: "Cookie")
            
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
                    SCLAlertView().showError("Error", subTitle:  "\(error.localizedDescription)")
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


extension ViewController: URLSessionDelegate {
  func urlSessionDidFinishEvents(forBackgroundURLSession session: URLSession) {
    DispatchQueue.main.async {
      if let appDelegate = UIApplication.shared.delegate as? AppDelegate,
        let completionHandler = appDelegate.backgroundSessionCompletionHandler {
        appDelegate.backgroundSessionCompletionHandler = nil
        
        completionHandler()
      }
    }
  }
}
