
//
//  ViewController.swift
//  Cheetah
//
//  Created by Mamad Shahib on 5/10/1397 AP.
//  Copyright © 1397 AP Mamad Shahib. All rights reserved.
//

import UIKit
import Alamofire
import FileBrowser
import MKRingProgressView
import ProgressHUD
import SCLAlertView
import SwipeCellKit
import Cachable
import UserNotifications









class vViewController : UIViewController , UITableViewDelegate , UITableViewDataSource , SwipeTableViewCellDelegate , URLSessionDelegate , URLSessionTaskDelegate , URLSessionDownloadDelegate  {
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        print("download finished")
    }
    
    // Variables
    let configuration = URLSessionConfiguration.background(withIdentifier: "com.mahadshahib.cheetah.background")
    lazy var downloadsession: URLSession = {
        let configuration = URLSessionConfiguration.default
        return URLSession(configuration: configuration, delegate: self, delegateQueue: nil)
    }()
    
    
    
    
    
    
    var sessionManager =  Alamofire.SessionManager()
    private let manager = NetworkReachabilityManager(host: "www.google.com")
    let cacher : Cacher = Cacher(destination: .temporary)
    let defualts = UserDefaults.standard
    var downloadRequest: Request?
    var Timeer : Timer?
    let center = UNUserNotificationCenter.current()
    let options: UNAuthorizationOptions = [.alert, .sound]
    var prevDownloadedBytes: Int = 0
    var totalDownloadedBytes: Int = 0
    var remainingSize: Int = 0
    var itemSize : Double = 0.0
    let index = IndexPath(row: 0, section: 0)
    let settingVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "setting")
    
    let progressCircle = RingProgressView(frame: CGRect(x: 0, y: 0, width: 130, height: 130))
    var Data = [NSString]()
    var progressData = [Double]()
    var savedData = [NSString]()
    
    fileprivate var cellColor1 = UIColor(patternImage: #imageLiteral(resourceName: "Rectangle 3-1"))
    fileprivate var deleteColor = UIColor(red: 39/255 , green: 37/255, blue: 56/255, alpha: 1)
    var state = false
    var nextState = false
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
        if defualts.bool(forKey: "licenseState") != true {
            present(UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "license"), animated: true, completion: nil)
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        secondView.addSubview(progressCircle)
        
        if defualts.bool(forKey: "state") != nil {
            state = !defualts.bool(forKey: "state")
            ChangeTheme()
        }
        
        
        if let s =  defualts.array(forKey: "data") {
            Data = s as! [NSString]
        }
        else {
            print("first time")
        }
        self.downloadTableView.reloadSections([0], with: UITableViewRowAnimation.fade)
        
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
        progressCircle.ringWidth = 11
        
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
    
    
    // TableView Stubs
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
        case "zip" :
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
                do {
                    let Url = FileManager.default.temporaryDirectory.appendingPathComponent("\(self.Data[indexPath.row].lastPathComponent)")
                    print(Url)
                    try self.filemanager.removeItem(at: Url)
                }
                catch let error as NSError {
                    print("Ooops! Something went wrong: \(error)")
                }
                self.Data.remove(at: indexPath.row)
                self.SaveData()
                self.startButton.isHidden = true
                
                self.pauseButton.isHidden = true
                self.progressCircle.progress = 0
                self.progressLabel.text = "0%"
                self.stateLabel.text = "No Active Downloads"
                
                self.downloadTableView.reloadSections([0], with: UITableViewRowAnimation.fade)
            }
            else if self.Data.count > 1  && indexPath.row == 0 {
                self.Data.remove(at: indexPath.row)
                self.SaveData()
                self.startButton.isHidden = false
                
                self.pauseButton.isHidden = true
                self.progressCircle.progress = 0
                self.progressLabel.text = "0%"
                self.downloadTableView.reloadSections([0], with: UITableViewRowAnimation.fade)
                
            }
            else {
                self.Data.remove(at: indexPath.row)
                self.SaveData()
                self.downloadTableView.reloadSections([0], with: UITableViewRowAnimation.fade)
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
    
    
    
    //Below Button Actions
    func ChangeTheme()  {
        
        if state == false {
            
            topRectangle.image = #imageLiteral(resourceName: "r2")
            sButton.setImage(#imageLiteral(resourceName: "settings"), for: .normal)
            fButton.setImage(#imageLiteral(resourceName: "files"), for: .normal)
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
            fButton.setImage(#imageLiteral(resourceName: "files2"), for: .normal)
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
            if self.canOpenURL(string: txt.text!) == true && self.Data.isEmpty {
                self.startButton.isHidden = false
                self.pauseButton.isHidden = true
                
                self.Data.append(txt.text! as NSString)
                
                self.SaveData()
                self.downloadTableView.reloadSections([0], with: UITableViewRowAnimation.fade)
                
                ProgressHUD.showSuccess()
                
            }
            else if  self.canOpenURL(string: txt.text!) == true && self.Data.isEmpty != true {
                self.Data.append(txt.text! as NSString)
                self.SaveData()
                self.downloadTableView.reloadSections([0], with: UITableViewRowAnimation.fade)
                
                ProgressHUD.showSuccess()
                
            }
                
                
            else {
                
                ProgressHUD.showError("Invalid Link")
                
            }
            
        }
        
        alert.showEdit("add Download", subTitle: "Copy and paste link and press Add Link", closeButtonTitle: "Dismiss", colorStyle: 0x282539)
        
        
    }
    
    @IBAction func changeThemeButton(_ sender: Any) {
        ChangeTheme()
        
    }
    
    
    @IBAction func settingButton(_ sender: Any) {
        self.present(settingVC, animated: true, completion: nil)
        
        
    }
    
    @IBAction func filesButton(_ sender: Any) {
        let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileBrowser = FileBrowser()
        fileBrowser.excludesFilepaths = [documentsURL.appendingPathComponent("firestore")]
        present(fileBrowser, animated: true, completion: nil)
        
    }
    
    // 2 Functional Buttons Start and Pause
    
    @IBAction func tapStartButton(_ sender: Any) {
        if isNetworkReachable() == true {
            BeingDownload()
        }
        else {
            SCLAlertView().showError("Connection Error", subTitle: "No Internet Connection Avaliable")
        }
        
    }
    
    @IBAction func tapPauseButton(_ sender: Any) {
        pauseButton.isHidden = true
        startButton.isHidden = false
        self.downloadRequest?.cancel()
        
    }
    
    
    internal func BeingDownload() {
        self.calculateDownloadSpeed()
        nextState = defualts.bool(forKey: "nextstate") ?? false
        startButton.isHidden = true
        pauseButton.isHidden = false
        
        
        if let file : CachableData = cacher.load(fileName: Data[0].lastPathComponent as String) {
            print(file.urll)
            StartDownloadwith(resumeData: file.Resume)
        }
        else {
            downloadsession.downloadTask(with: URL(string: Data[0] as String)!)
            
        }
    }
    
    //TODD Main Functions
    //ResumeData
    func StartDownloadwith (resumeData: Data) {
        let fileUrl = self.getSaveFileUrl(fileName: Data[0] as String)
        let destination: DownloadRequest.DownloadFileDestination = { _, _ in
            return (fileUrl, [.removePreviousFile, .createIntermediateDirectories])
        }
        
        
        let sessionManager = Alamofire.SessionManager(configuration: configuration)
        
        downloadRequest = sessionManager.download(resumingWith: resumeData , to: destination)
            
            
            
            .downloadProgress { (progress) in
                
                let size = Double(progress.totalUnitCount / 100000)/10
                
                self.totalDownloadedBytes = Int(progress.completedUnitCount/1000)
                self.remainingSize = (Int(progress.totalUnitCount) - Int(progress.completedUnitCount)) / 1000
                self.progressCircle.progress = progress.fractionCompleted
                
                let percentage  = String(format: "%.1f", progress.fractionCompleted * 100)
                self.progressLabel.text = percentage + "%"
                let cell = self.downloadTableView.cellForRow(at: self.index) as! myTableViewCell
                
                self.itemSize = size
                
                if size >= 1000 && self.totalDownloadedBytes/1000 < 1000 {
                    cell.sizeLabel.text = "\(self.totalDownloadedBytes) MB / \(Int64(size)/1000) GB"
                }
                if size >= 1000 && self.totalDownloadedBytes/1000 > 1000 {
                    cell.sizeLabel.text = "\(self.totalDownloadedBytes/1000) GB / \(Int64(size)/1000) GB"
                }
                else  {
                    cell.sizeLabel.text = "\(Double(self.totalDownloadedBytes/100)/10) MB / \(size) MB"
                }
                
                
                
                
                
                cell.progressLabel.isHidden = false
                cell.progressLabel.text = percentage + "%"
                
                
            }
            
            
            
            .response { defaultDownloadResponse in
                
                self.Timeer?.invalidate()
                
                if  (defaultDownloadResponse.error != nil) || defaultDownloadResponse.resumeData != nil  {
                    self.startButton.isHidden = false
                    self.pauseButton.isHidden = true
                    print("someThing went wrong \(String(describing: defaultDownloadResponse.error))")
                    print(defaultDownloadResponse.resumeData as Any)
                    if let resumeDataa = defaultDownloadResponse.resumeData {
                        let Resume = CachableData(urll: self.Data[0].lastPathComponent as String, Resume: resumeDataa)
                        self.cacher.persist(item: Resume) { url, error in
                            if let error = error {
                                print("Text failed to persist: \(error)")
                            } else {
                                print("Text persisted in \(url?.absoluteString ?? "fuck")")
                                return
                            }
                        }
                        
                    }
                }
                else {
                    if self.Data.count >= 2 {
                        self.Data.removeFirst()
                        self.startButton.isHidden = false
                        self.pauseButton.isHidden = true
                        
                    }
                    else if self.Data.isEmpty == true {
                        return
                    }
                    else {
                        self.sendNotif(state: true)
                        self.Data.removeLast()
                        self.startButton.isHidden = true
                        self.pauseButton.isHidden = true
                        
                    }
                    if !self.Data.isEmpty && self.nextState == true  {
                        self.BeingDownload()
                    }
                    
                    self.progressCircle.progress = 0
                    self.progressLabel.text = "0%"
                    self.stateLabel.text = "Downloaded"
                    self.downloadTableView.reloadSections([0], with: UITableViewRowAnimation.fade)
                    self.SaveData()
                    
                }
        }
        
    }
    
    
    // Fresh Download
    func StartDownload () {
        
 
        downloadsession.downloadTask(with: URL(string: Data[0] as String)!)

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
                        content.sound = UNNotificationSound.default()
                        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 3, repeats: false)
                        let req = UNNotificationRequest(identifier: "n1", content: content, trigger: trigger)
                        UNUserNotificationCenter.current().add(req, withCompletionHandler: nil)
                    case false :
                        let content = UNMutableNotificationContent()
                        content.title = "Downloads Failed"
                        content.body = "Cheetah Failed due to Connection lost"
                        content.sound = UNNotificationSound.default()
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
        print(Data)
        print(savedData)
    }
    
    func calculateDownloadSpeed(){
        let cell = downloadTableView.cellForRow(at: index) as! myTableViewCell
        
        Timeer = Timer.scheduledTimer(withTimeInterval: 1 , repeats: true, block: { (Timer) in
            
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
        self.downloadTableView.reloadSections([0], with: UITableViewRowAnimation.fade)
    }
    func ChangeColorToDefualt()  {
        cellColor1 = UIColor(patternImage: #imageLiteral(resourceName: "Rectangle 3-1"))
        deleteColor = UIColor(red: 39/255 , green: 37/255, blue: 56/255, alpha: 1)
        self.downloadTableView.reloadSections([0], with: UITableViewRowAnimation.fade)
    }
    func isNetworkReachable() -> Bool {
        return manager?.isReachable ?? false
    }
    
    
    
}

/*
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
 */








struct CachableData: Cachable, Codable {
    let urll: String
    let Resume: Data
    
    var fileName: String {
        return "\(urll)"
    }
    
    init(urll: String, Resume: Data) {
        self.urll = urll
        self.Resume = Resume
    }
}

