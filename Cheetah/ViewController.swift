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
import ALProgressRing



class ViewController : UIViewController , UITableViewDelegate , UITableViewDataSource , SwipeTableViewCellDelegate , BWWalkthroughViewControllerDelegate , ManagerDelegate {
    func progressDelegate(progres: Double, size: String) {
        DispatchQueue.main.async { [self] in
            if let cell = downloadTableView.cellForRow(at: IndexPath(row: 0, section: 0)) as? myTableViewCell {
                cell.progressLabel.text = "%\(Int(progres*100))"
                cell.sizeLabel.text = size
                cell.progressLabel.isHidden = false
                self.progressLabel.text = "%\(Int(progres*100))"
                progressRing.setProgress(Float(progres), animated: true)
               
            }
        }
    }
    
    func speedDelegate(speed: String, time: String , name : String) {
        DispatchQueue.main.async { [self] in
            if let _ = downloadTableView.cellForRow(at: IndexPath(row: 0, section: 0)) {
                let cell = downloadTableView.cellForRow(at: IndexPath(row: 0, section: 0)) as! myTableViewCell
                cell.remainLabel.isHidden = false
                cell.remainLabel.text = time
                if cell.nameLabel.text != name {
                    cell.nameLabel.text = name
                    let nsName = name as NSString
                    switch nsName.pathExtension  {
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
                    }
                   
                
               
                self.stateLabel.text = "Downloading with \(speed)"
                
            }
        }
    }
    
   
    
    func stateDidChange(state: State) {
        downloadState = state
    }
    
    // MARK: - Variables
    let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first

    let downloader = BackgroundDownloader.shared

    let defualts = UserDefaults.standard
    let center = UNUserNotificationCenter.current()
    let options: UNAuthorizationOptions = [.alert, .sound]
    private lazy var progressRing = ALProgressRing()
    var Data = [URL]()
    var savedData = [String]()
    var downloadState : State? {
        
        didSet {
         
            switch downloadState {
            case  .downloading :
                DispatchQueue.main.async {
                    self.startButton.isHidden = true
                    self.pauseButton.isHidden = false
                    
                }
            case .waiting :
                DispatchQueue.main.async {
                    self.startButton.isHidden = true
                    self.pauseButton.isHidden = true
                    self.stateLabel.text = "Cheetah is Waiting"
                    self.progressRing.setProgress(0.0, animated: true)
                }
            case .done :
                DispatchQueue.main.async {
                    self.stateLabel.text = "Cheetah is done"
                    self.progressRing.setProgress(0.0, animated: true)
                    self.progressLabel.text = "0"
                    self.Data.removeFirst()
                    if self.Data.isEmpty {
                        self.startButton.isHidden = true
                        self.pauseButton.isHidden = true
                    } else {
                        self.startButton.isHidden = false
                        self.pauseButton.isHidden = true
                    }
                    self.downloadTableView.reloadData()
                    if self.nextState && !self.Data.isEmpty {
                        if self.isNetworkReachable() == true {
                            self.BeingDownload()
                            
                        }
                        else {
                            SCLAlertView().showError("Connection Error", subTitle: "No Internet Connection Avaliable")
                        }
                    }
                }
            case .normal :
                DispatchQueue.main.async {
                self.stateLabel.text = "Cheetah is Resting"
                self.progressRing.setProgress(0.0, animated: true)
              
                    if self.Data.isEmpty {
                        self.startButton.isHidden = true
                        self.pauseButton.isHidden = true
                    } else {
                        self.startButton.isHidden = false
                        self.pauseButton.isHidden = true
                    }}
            case .paused :
                
                DispatchQueue.main.async {
                    self.stateLabel.text = "Download Paused"
                    self.startButton.isHidden = false
                    self.pauseButton.isHidden = true
                }
            case .canceled :
                
                DispatchQueue.main.async {
                    self.stateLabel.text = "Download Canceled"
                    self.progressRing.setProgress(0.0, animated: true)
                    if self.Data.isEmpty {
                        self.startButton.isHidden = true
                        self.pauseButton.isHidden = true
                    } else {
                        self.startButton.isHidden = false
                        self.pauseButton.isHidden = true
                    } }
                
           default: break
            }
        
          
        }
    }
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
    
    @IBOutlet weak var topView: CurveView!
    @IBOutlet weak var tabBarStack: UIStackView!
    
    // MARK: - Life Cycle
    override func viewDidAppear(_ animated: Bool) {
        downloadTableView.reloadData()
        downloadTableView.layoutIfNeeded()
        tabBarStack.addBackground()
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
     
        topView.heightAnchor.constraint(equalTo: self.view.heightAnchor, multiplier: 0.20).isActive = true
        configureRing()
        
        NotificationCenter.default.addObserver(self, selector: #selector(youtubeList), name: NSNotification.Name(rawValue: "youtube"), object: nil)
        NotificationCenter.default.addObserver(self,selector: #selector(self.mlinkCame),name: NSNotification.Name(rawValue: "reload"),object: nil)
        NotificationCenter.default.addObserver(self,selector: #selector(self.rjAddLink(notification:)),name: NSNotification.Name(rawValue: "rjWebReload"),object: nil)
        
        downloadState = .normal
        downloader.delegate = self
    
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
        
  
        //TableView Delegate and DataSource and CustomCell
        
        downloadTableView.delegate = self
        downloadTableView.dataSource = self
        downloadTableView.rowHeight = UITableView.automaticDimension
        downloadTableView.register(UINib(nibName: "myTableViewCell", bundle: nil), forCellReuseIdentifier: "cell")
        downloadTableView.topAnchor.constraint(equalTo: topView.bottomAnchor , constant: 40 ).isActive = true
   
     
   // MARK: - reOrder TableViewSelector
        let longpress = UILongPressGestureRecognizer(target: self, action: #selector(self.longPressGestureRecognized(_:)))
        downloadTableView.addGestureRecognizer(longpress)
        
    }
    
    @objc func longPressGestureRecognized(_ gestureRecognizer: UIGestureRecognizer) {
        downloader.cancel()
    
        let longPress = gestureRecognizer as! UILongPressGestureRecognizer
        let state = longPress.state
        let locationInView = longPress.location(in: downloadTableView)
        let indexPath = downloadTableView.indexPathForRow(at: locationInView)
        struct My {
        static var cellSnapshot : UIView? = nil
        static var cellIsAnimating : Bool = false
        static var cellNeedToShow : Bool = false
        }
        struct Path {
        static var initialIndexPath : IndexPath? = nil
        }
        switch state {
        case UIGestureRecognizer.State.began:
        if indexPath != nil {
        Path.initialIndexPath = indexPath
            let cell = downloadTableView.cellForRow(at: indexPath!) as! myTableViewCell
            My.cellSnapshot  = snapshotOfCell(cell)
            var center = cell.center
            My.cellSnapshot!.center = center
        My.cellSnapshot!.alpha = 0.0
            downloadTableView.addSubview(My.cellSnapshot!)
        UIView.animate(withDuration: 0.25, animations: { () -> Void in
            center.y = locationInView.y
        My.cellIsAnimating = true
            My.cellSnapshot!.center = center
        My.cellSnapshot!.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
        My.cellSnapshot!.alpha = 0.98
            cell.alpha = 0.0
        }, completion: { (finished) -> Void in
        if finished {
        My.cellIsAnimating = false
        if My.cellNeedToShow {
        My.cellNeedToShow = false
        UIView.animate(withDuration: 0.25, animations: { () -> Void in
            cell.alpha = 1
        })
        } else {
            cell.isHidden = true
        }
        }
        })
        }
        case UIGestureRecognizer.State.changed:
        if My.cellSnapshot != nil {
        var center = My.cellSnapshot!.center
        center.y = locationInView.y
        My.cellSnapshot!.center = center
        if ((indexPath != nil) && (indexPath != Path.initialIndexPath)) {
        Data.insert(Data.remove(at: Path.initialIndexPath!.row), at: indexPath!.row)
            downloadTableView.moveRow(at: Path.initialIndexPath!, to: indexPath!)
        Path.initialIndexPath = indexPath
        }
        }
        default:
        if Path.initialIndexPath != nil {
        let cell = downloadTableView.cellForRow(at: Path.initialIndexPath!) as! myTableViewCell
        if My.cellIsAnimating {
        My.cellNeedToShow = true
        } else {
            cell.isHidden = false
            cell.alpha = 0.0
        }
        UIView.animate(withDuration: 0.25, animations: { () -> Void in
            My.cellSnapshot!.center = (cell.center)
        My.cellSnapshot!.transform = CGAffineTransform.identity
        My.cellSnapshot!.alpha = 0.0
            cell.alpha = 1.0
        }, completion: { (finished) -> Void in
        if finished {
        Path.initialIndexPath = nil
        My.cellSnapshot!.removeFromSuperview()
        My.cellSnapshot = nil
               }
            })
          }
        }
    }
    func snapshotOfCell(_ inputView: UIView) -> UIView {
    UIGraphicsBeginImageContextWithOptions(inputView.bounds.size, false, 0.0)
    inputView.layer.render(in: UIGraphicsGetCurrentContext()!)
    let image = UIGraphicsGetImageFromCurrentImageContext()! as UIImage
    UIGraphicsEndImageContext()
    let cellSnapshot : UIView = UIImageView(image: image)
    cellSnapshot.layer.masksToBounds = false
    cellSnapshot.layer.cornerRadius = 0.0
    cellSnapshot.layer.shadowOffset = CGSize(width: -5.0, height: 0.0)
    cellSnapshot.layer.shadowRadius = 5.0
    cellSnapshot.layer.shadowOpacity = 0.4
    return cellSnapshot
    }
    
   // MARK: - ring config
    func configureRing() {
        secondView.addSubview(progressRing)
        progressRing.frame.size = CGSize(width: secondView.frame.width, height: secondView.frame.height)
        progressRing.pin(to: progressRing.superview!)
        progressRing.timingFunction = .linear
        progressRing.startColor = ColorCompatibility.systemIndigo
        progressRing.endColor = ColorCompatibility.systemIndigo
    }
    
    
    
    
    // MARK: -  TableView Stubs
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return Data.count
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell =  downloadTableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as! myTableViewCell
        cell.backgroundColor = downloadTableView.backgroundColor
        
        cell.nameLabel.text = Data[indexPath.row].lastPathComponent
        cell.progressLabel.text = "0%"
        cell.sizeLabel.text = "0 MB"
        
        switch Data[indexPath.row].pathExtension  {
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
        
        let deleteAction = SwipeAction(style: .destructive, title: "Delete") { action, indexPath in
            
            // handle action by updating model with deletion
            let documentsURL = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false)
            let savedURL = documentsURL.appendingPathComponent(self.Data[indexPath.row].lastPathComponent)
            if FileManager.default.fileExists(atPath: savedURL.appendingPathExtension("downloading").path) {
                do {
                   
                    try FileManager.default.removeItem(atPath: savedURL.appendingPathExtension("downloading").path)
                } catch  {
                    print(error.localizedDescription)
                }
            }
            
            
            if indexPath.row == 0 {
                self.downloader.cancel()
                self.Data.remove(at: indexPath.row)
                self.SaveData(with: self.Data)
   
                self.progressLabel.text = "0%"
                self.stateLabel.text = "No Active Downloads"
                self.progressRing.setProgress(0.0, animated: true)
                
            }
            else {
                self.Data.remove(at: indexPath.row)
                self.SaveData(with: self.Data)
                self.downloadState = .normal
              
            }
            self.downloadTableView.reloadData()
            
        }
        
        // customize the action appearance
        
        deleteAction.backgroundColor = self.view.backgroundColor
        deleteAction.textColor = ColorCompatibility.label
        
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
        if Data.count >= indexPath.row {
        UIPasteboard.general.string = Data[indexPath.row].absoluteString
        SCLAlertView().showSuccess("Link Copied", subTitle: Data[indexPath.row].lastPathComponent)
        tableView.deselectRow(at: indexPath, animated: true)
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
    
    @IBAction func tapStartButton(_ sender: Any) {
        
        
        if isNetworkReachable() == true {
            print("1")
            if downloadState != State.paused {
                BeingDownload()
            } else {
                downloader.resume()
            }
        }
        else {
            SCLAlertView().showError("Connection Error", subTitle: "No Internet Connection Avaliable")
        }
        
    }
    
    @IBAction func tapPauseButton(_ sender: Any) {
        
        self.stateLabel.text = "Download Paused"
        self.downloadState = .paused
        downloader.suspend()
    }
    // Main Function
    
    func BeingDownload() {
        
        nextState = defualts.bool(forKey: "nextstate")
        
        ////////////////////////////////////////////////////////////////////////////////////////////
        self.stateLabel.text = "Waiting..."
        
        startButton.isHidden = true
        
        if let url = Data.first {
          
            if self.downloadState == .paused {
                downloader.download() } else {
                downloader.download(remoteURL: url)
            }
        } else { SCLAlertView().showError("Error", subTitle:  "please use a valid download url") }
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
    

    func SaveData(with url : [URL]) {
       let urls = url.compactMap { $0.absoluteString }
        defualts.set(urls , forKey: ("data"))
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
            if  self.Data.isEmpty {
                self.startButton.isHidden = false
                self.pauseButton.isHidden = true
                
                self.Data.append(URL(string: txt)!)
                
                self.SaveData(with: self.Data)
                self.downloadTableView.reloadSections([0], with: UITableView.RowAnimation.fade)
                ProgressHUD.dismiss()
                ProgressHUD.showSuccess()
                
            }
            else if  self.Data.isEmpty != true {
                self.Data.append(URL(string: txt)!)
                self.SaveData(with: self.Data)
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
extension ViewController : UIPopoverPresentationControllerDelegate {
    func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle {
            return .none
        }
        
        override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
            // All popover segues should be popovers even on iPhone.
            if let popoverController = segue.destination.popoverPresentationController, let button = sender as? UIButton {
                popoverController.delegate = self
                popoverController.sourceRect = button.bounds
            }
            
        }
}
