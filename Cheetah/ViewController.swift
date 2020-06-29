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
import Alamofire
import Kanna
import FittedSheets
import SwiftyJSON
import Parse
import FileExplorer
import AVFoundation
class ViewController : UIViewController , UITableViewDelegate , UITableViewDataSource , SwipeTableViewCellDelegate , BWWalkthroughViewControllerDelegate , URLSessionTaskDelegate , URLSessionDelegate , URLSessionDownloadDelegate  {
    
    
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        let documentsUrl = FileManager.default.urls(for: .documentDirectory,in: .userDomainMask)
        let finalPath = documentsUrl.first?.appendingPathComponent("1.jpg")
        do {
            try FileManager.default.moveItem(at: location, to: finalPath!)
        } catch  {
            print("blob")
        }
    }
    
    
    
    
    
    
    // URLSesssion Delegates
    
    lazy var downloadsSession: URLSession = {
        let configuration = URLSessionConfiguration.default
        configuration.isDiscretionary = true
        configuration.sessionSendsLaunchEvents = true
        return URLSession(configuration: configuration, delegate: self, delegateQueue: nil)
    }()
    var task = URLSessionDownloadTask()
    ////////////////////////////////////////////////////////////////////////////////////////////
    var a : Data?
    var onPause = false
    var intagramUrl : String = "http://www.cheetateam.ir/instagram/instagram.php?url="
    let fileManager = FileManager.default
    let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    var taskName = ""
    var AFTask: DownloadRequest?
    var audioPlayer : AVAudioPlayer?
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
    var Data = [NSString]()
    
    var savedData = [NSString]()
    
    
    fileprivate var cellColor1 = UIColor(patternImage: #imageLiteral(resourceName: "Rectangle 3-1"))
    fileprivate var deleteColor = UIColor(red: 39/255 , green: 37/255, blue: 56/255, alpha: 1)
    var state = false
    var nextState = false
    var resumeFeature = false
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
    
    @objc func saveResumeData(notification: NSNotification){
        print("shir")
        if resumeFeature == true {
            AFTask?.cancel()
        }
    }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        a = UserDefaults.standard.data(forKey: "resumeData") ?? nil
        NotificationCenter.default.addObserver(self, selector: #selector(loadList), name: NSNotification.Name(rawValue: "load"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(saveResumeData(notification:)), name: NSNotification.Name(rawValue: "resumeData"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(youtubeList), name: NSNotification.Name(rawValue: "youtube"), object: nil)
        NotificationCenter.default.addObserver(self,selector: #selector(self.mlinkCame),name: NSNotification.Name(rawValue: "reload"),object: nil)
        NotificationCenter.default.addObserver(self,selector: #selector(self.rjAddLink(notification:)),name: NSNotification.Name(rawValue: "rjWebReload"),object: nil)
        
        
        secondView.addSubview(progressCircle)
        //
        
        if isAppAlreadyLaunchedOnce() == false {
            print("first time")
            defualts.set(true, forKey: "firstTime")
            
        }
        
        
        
        
        if defualts.bool(forKey: "state") != nil {
            state = !defualts.bool(forKey: "state")
            
            ChangeTheme()
        }
        
        
        if let s =  defualts.array(forKey: "data") {
            Data = s as! [NSString]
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
        
        //TableView Delegate and DataSource and CustomCell
        
        downloadTableView.delegate = self
        downloadTableView.dataSource = self
        downloadTableView.rowHeight = 75
        downloadTableView.register(UINib(nibName: "myTableViewCell", bundle: nil), forCellReuseIdentifier: "cell")
        
        // Do any additional setup after loading the view, typically from a nib.
        
        
        
        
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
                    self.AFTask?.cancel()
                    self.onPause = false
                }
                
                self.a = nil
                self.fileManager.clearTmpDirectory()
                UserDefaults.standard.set(nil, forKey: "resumeData")
                print(self.a)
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
                    self.AFTask?.cancel()
                }
                self.a = nil
                UserDefaults.standard.set(nil, forKey: "resumeData")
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
        
        
        UIPasteboard.general.string = Data[indexPath.row] as String
        SCLAlertView().showSuccess("Link Copied", subTitle: Data[indexPath.row].lastPathComponent)
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    //Below Button Actions
    func ChangeTheme()  {
        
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
            /*
             if self.canOpenURL(string: txt.text!) == true && self.Data.isEmpty {
             self.startButton.isHidden = false
             self.pauseButton.isHidden = true
             
             self.Data.append(txt.text! as NSString)
             
             self.SaveData()
             self.downloadTableView.reloadSections([0], with: UITableView.RowAnimation.fade)
             
             ProgressHUD.showSuccess()
             
             }
             else if  self.canOpenURL(string: txt.text!) == true && self.Data.isEmpty != true {
             self.Data.append(txt.text! as NSString)
             self.SaveData()
             self.downloadTableView.reloadSections([0], with: UITableView.RowAnimation.fade)
             
             ProgressHUD.showSuccess()
             
             }
             
             
             else {
             
             ProgressHUD.showError("Invalid Link")
             
             }
             */
        }
        
        alert.showEdit("Add Download", subTitle: "Copy and paste link and press Add Link", closeButtonTitle: "Dismiss", colorStyle: 0x282539)
        
        
    }
    
    
    
    
    
    @IBAction func changeThemeButton(_ sender: Any) {
        task = downloadsSession.downloadTask(with: URL(string: "http://67.223.107.133:8080/swift/v1/849721b5d220a33eef818ef856032d98b8c35cf0/8756054b45d5c12bca9bc7524f74982ced8ee2d8706f80ba5315344855493b13.jpg")!)
        task.resume()
        
        // ChangeTheme()
        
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
                var text = txt.text?.lowercased()
                if text!.contains("https://") || text!.contains("http://")  {
                    print("yes")
                }
                else {
                    text = "https://\(text!)"
                    print(text)
                }
                
                let url = try! text!.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)?.asURL()
                
                vc.browserLink = url
                self.present(vc, animated: true, completion: nil)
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
    
    
    
    // 2 Functional Buttons Start and Pause
    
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
        resumeFeature = defualts.bool(forKey: "resumeFeature")
        Timeer?.invalidate()
        pauseButton.isHidden = true
        startButton.isHidden = false
        
        self.stateLabel.text = "Download Paused"
        if resumeFeature == true {
            AFTask?.cancel()
        } else {
            print("here")
            AFTask?.suspend()
            onPause = true
        }
        
        
        
        
    }
    // Main Function
    
    internal func BeingDownload() {
        
        
        nextState = defualts.bool(forKey: "nextstate")
        startButton.isHidden = true
        pauseButton.isHidden = false
        let destination = DownloadRequest.suggestedDownloadDestination(for: .documentDirectory)
        
        //////////////////////////////////////////////////////////////////////ن/////////        /////////////
        self.stateLabel.text = "Waiting..."
        self.calculateDownloadSpeed()
        
        startButton.isHidden = true
        if a == nil && onPause == false {
            
            AFTask?.cancel()
          
            AFTask = Alamofire.download(Data[0] as String, to: destination)
            
            downloadState = true
            pauseButton.isHidden = false
            
        }
        else if onPause == true {
        
            AFTask?.resume()
            onPause = false
        }
        else {
            
            AFTask?.cancel()
            AFTask = Alamofire.download(resumingWith: a! , to: destination)
            downloadState = true
            pauseButton.isHidden = false
        }
        ////////////////////////////////////////////////////////////////////////////////////////////
        
        AFTask?.downloadProgress(closure: { (progress) in
            
            DispatchQueue.main.async {
                let cell = self.downloadTableView.cellForRow(at: self.index) as! myTableViewCell
                cell.nameLabel.text = self.AFTask?.response?.suggestedFilename
                print(progress.fractionCompleted)
                if progress.totalUnitCount > 0 {
                    self.progressLabel.text = String(Double(Int(progress.fractionCompleted*1000))/10) + "%"
                    self.progressCircle.progress = Double(progress.fractionCompleted)
                    
                    cell.progressLabel.isHidden = false
                    cell.progressLabel.text = String(Double(Int(progress.fractionCompleted*1000))/10) + "%"
                    
                    let size = Double(progress.totalUnitCount/100000)/10
                    let totalDownloaded = Double(progress.completedUnitCount/100000)/10
                    
                    self.totalDownloadedBytes = Int(progress.completedUnitCount/1000)
                    self.remainingSize = (Int(progress.totalUnitCount) - Int(progress.completedUnitCount)) / 1000
                    
                    
                    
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
            
            
        })
        AFTask?.responseData(completionHandler: { (DefaultDownloadResponse) in
            
            print(DefaultDownloadResponse.destinationURL)
            self.downloadState = false
            self.Timeer?.invalidate()
            if DefaultDownloadResponse.resumeData != nil {
                print("hiitt")
                UserDefaults.standard.set(DefaultDownloadResponse.resumeData, forKey: "resumeData")
                let resumeData = DefaultDownloadResponse.resumeData
                self.a = resumeData
                
            }
            else {
                self.a = nil
                UserDefaults.standard.set(nil, forKey: "resumeData")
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
            }
            
            
        })
        
        
        
        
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
        savedData = Data
        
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
            let filePath = Bundle.main.path(forResource: "20", ofType: "mp3")
            
            let url = URL(fileURLWithPath: filePath!)
            
            playUsingAVPlayer(url: url)
            defualts.set(true, forKey: "isAppAlreadyLaunchedOnce")
            defualts.set(true, forKey: "backState")
            return false
        }
    }
    
    func playUsingAVPlayer(url: URL) {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.numberOfLoops = -1
            audioPlayer?.play()
            
            
        } catch {
            print(error)
        }
    }
    func addLink(txt : String) {
        ProgressHUD.show()
        if  self.Data.isEmpty {
            self.startButton.isHidden = false
            self.pauseButton.isHidden = true
            
            self.Data.append(txt as NSString)
            
            self.SaveData()
            self.downloadTableView.reloadSections([0], with: UITableView.RowAnimation.fade)
            ProgressHUD.dismiss()
            ProgressHUD.showSuccess()
            
        }
        else if  self.Data.isEmpty != true {
            self.Data.append(txt as NSString)
            self.SaveData()
            self.downloadTableView.reloadSections([0], with: UITableView.RowAnimation.fade)
            
            ProgressHUD.showSuccess()
            
        }
        
        
    }
    
    
    //TODO radiojavan functions
    func scrapeRJ(url : String) -> Void {
        Alamofire.request(url).responseString { response in
            let b = response.response?.url!
            if b != nil {
                let completeUrl = "https://www.mynext.pro//cgi-bin/RJ_3_ss.py?url=\(b!)"
                print(completeUrl)
                Alamofire.request(completeUrl).responseString { response in
                    print("\(response.result.isSuccess)")
                    if response.result.isSuccess == true {
                        if let html = response.result.value {
                            
                            self.parseHTML(html: html)
                        }
                    }
                    else {
                        SCLAlertView().showError("ناموفق", subTitle: "لینک را به صورت صحیح وارد کنید")
                        ProgressHUD.dismiss()
                        self.view.isUserInteractionEnabled = true
                    }
                }
            }
            else {
                SCLAlertView().showError("ناموفق", subTitle: "لینک را به صورت صحیح وارد کنید")
                ProgressHUD.dismiss()
                self.view.isUserInteractionEnabled = true
            }
        }
    }
    
    
    func parseHTML(html: String) -> Void {
        var rjArray : Array = [String]()
        if let doc = try? HTML(html: html, encoding: .utf8) {
            for link in doc.xpath("/html/body/table[2]") {
                let input = link.text
                let detector = try! NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
                let matches = detector.matches(in: input!, options: [], range: NSRange(location: 0, length: input!.utf16.count))
                
                for match in matches {
                    guard let range = Range(match.range, in: input!) else { continue }
                    let url = input![range]
                    rjArray.append(String(url))
                    
                    
                    
                }
                print(rjArray)
                defualts.set(rjArray, forKey: "rjArray")
                ProgressHUD.dismiss()
                self.view.isUserInteractionEnabled = true
                
                let controller = SheetViewController(controller: UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "extract"), sizes: [.halfScreen, .fullScreen, .fixed(250)])
                
                self.present(controller, animated: false, completion: nil)
                
            }
            
            
        }
    }
    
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
            print(post.videoUrl)
            print(post.imageUrl)
            if post.isVideo == true {
                self.addLink(txt: post.videoUrl!.absoluteString)
            } else {
                self.addLink(txt: post.imageUrl.absoluteString)
            }
        }
        self.view.isUserInteractionEnabled = true
    }
    
    
    
    
    
    func getYoutubeLink (url : String) {
        
        ProgressHUD.show()
        self.view.isUserInteractionEnabled = false
        let link = "https://cheetateam.herokuapp.com/json?url=\(url)"
        
        Alamofire.request(link).responseJSON { (jsonData) in
            
            let jsonArray = JSON(jsonData.result.value ?? [])
            ProgressHUD.dismiss()
            self.view.isUserInteractionEnabled = true
            let youtubeVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "youtube") as! TableViewController
            youtubeVC.jsonArray = jsonArray["formats"]
            let controller = SheetViewController( controller: youtubeVC , sizes: [.halfScreen, .fullScreen, .fixed(250)])
            self.present(controller, animated: true , completion: nil)
            
            
            
        }
        
    }
    
    
    
    
    
    
    
    func addYoutubeLink() {
        let alert = SCLAlertView()
        
        let txt = alert.addTextField("URL")
        if UIPasteboard.general.string != nil {
            txt.insertText(UIPasteboard.general.string!)
        }
        
        alert.addButton("Add Youtube Link") {
            self.getYoutubeLink(url: txt.text!)
            
        }
        
        alert.showEdit("Add Youtube Link", subTitle: "Copy and paste link and press Add Link", closeButtonTitle: "Dismiss", colorStyle: 0xcc181e)
        
    }
    
    
    
    
    
    
    override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        developerMode = true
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




