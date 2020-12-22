//
//  SettingViewController.swift
//  Cheetah
//
//  Created by Mamad Shahib on 5/23/1397 AP.
//  Copyright © 1397 AP Mamad Shahib. All rights reserved.
//

import UIKit
import VVBlurPresentation
import UserNotifications
import MessageUI
import AVFoundation
import SCLAlertView
import ProgressHUD
import Parse

enum Theme: Int {
  case device
  case light
  case dark
}
extension Theme {
  var userInterfaceStyle: UIUserInterfaceStyle {
    switch self {
      case .device:
        return .unspecified
      case .light:
        return .light
      case .dark:
        return .dark
    }
  }
}

extension UserDefaults {
  var theme: Theme {
    get {
      register(defaults: [#function: Theme.device.rawValue])
      return Theme(rawValue: integer(forKey: #function)) ?? .device
    }
    set {
      set(newValue.rawValue, forKey: #function)
    }
  }
}
class SettingViewController:  VVBlurViewController , MFMailComposeViewControllerDelegate , BWWalkthroughViewControllerDelegate  {

    
    
    
    
     let defualts = UserDefaults.standard
     var audioPlayer : AVAudioPlayer?
    @IBOutlet weak var backSwitch: UISwitch!
    @IBOutlet weak var notifSwitch: UISwitch!
    @IBOutlet weak var addSwitch: UISwitch!
    @IBOutlet weak var nextSwitch: UISwitch!
    var nextState : Bool = false
    var background : Bool = false
    var resumeFeature : Bool = false
    var notif : Bool = false
    let center = UNUserNotificationCenter.current()
    let options: UNAuthorizationOptions = [.alert, .sound];
    let me = PFQuery(className: "Cheetah")
    
    
    @IBOutlet weak var licenceButton: UIButton!
    
    @IBOutlet weak var themeControll: UISegmentedControl!
    @IBOutlet weak var themeStack: UIStackView!
    

    @IBOutlet weak var settingTableView: UITableView!
    @IBOutlet weak var cardView: UIView!
    override func viewDidLoad() {
        super.viewDidLoad()
        if #available(iOS 13.0, *) {
            let font = UIFont(name: Fonts.iRS, size: 15)
            themeControll.setTitleTextAttributes([NSAttributedString.Key.font: font!], for: .normal)
            themeControll.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: UIColor.white], for: .selected)
            themeControll.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: UIColor.gray], for: .normal)
            switch UserDefaults.standard.theme {
            case .dark:
                themeControll.selectedSegmentIndex = 1
            case .light:
                themeControll.selectedSegmentIndex = 0
            case .device:
                themeControll.selectedSegmentIndex = 2
          
            }
        } else {
            // Fallback on earlier versions
            themeStack.isHidden = true
            
        }
      
        
    
        licenceButton.layer.cornerRadius = 10
        cardView.layer.cornerRadius = 25
        cardView.layer.masksToBounds = false
        backSwitch.isOn = defualts.bool(forKey: "backState")
        notifSwitch.isOn = defualts.bool(forKey: "notifState")
        nextSwitch.isOn = defualts.bool(forKey: "nextstate")
        addSwitch.isOn = defualts.bool(forKey: "resumeFeature")
        // Do any additional setup after loading the view.
    
      
    }

    
    @available(iOS 13.0, *)
    @IBAction func themeChanged(_ sender: UISegmentedControl) {
        switch themeControll.selectedSegmentIndex {
        case 0:
            UserDefaults.standard.theme = .light
            UIApplication.shared.keyWindow!.overrideUserInterfaceStyle = .light
        case 1:
            UserDefaults.standard.theme = .dark
            UIApplication.shared.keyWindow!.overrideUserInterfaceStyle = .dark
        default:
            UserDefaults.standard.theme = .device
            UIApplication.shared.keyWindow!.overrideUserInterfaceStyle = .unspecified
        }
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destinationViewController.
        // Pass the selected object to the new view controller.
    }
    */
    @IBAction func dismiss(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    
    
    @IBAction func telegramButton(_ sender: Any) {
        let botURL = URL.init(string: "tg://resolve?domain=cheetateam")
        let botURLsafari = URL.init(string: "https://telegram.me/cheetateam")
        
        if UIApplication.shared.canOpenURL(botURL!) {
            UIApplication.shared.open(botURL!)
            
        } else {
            // Telegram is not installed.
            
            UIApplication.shared.open(botURLsafari!)
        }
    }
    
    @IBAction func emailButton(_ sender: Any) {
        if MFMailComposeViewController.canSendMail() {
            let mail = MFMailComposeViewController()
            mail.mailComposeDelegate = self
            mail.setToRecipients(["support@cheetateam.ir"])
            mail.setSubject("FeedBack")
            mail.setMessageBody("<b>explain your issue</b>", isHTML: true)
            present(mail, animated: true, completion: nil)
        } else {
            print("Cannot send mail")
            // give feedback to the user
        }
        
        func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
            switch result.rawValue {
            case MFMailComposeResult.cancelled.rawValue:
                print("Cancelled")
            case MFMailComposeResult.saved.rawValue:
                print("Saved")
            case MFMailComposeResult.sent.rawValue:
                print("Sent")
            case MFMailComposeResult.failed.rawValue:
                print("Error: \(String(describing: error?.localizedDescription))")
            default:
                break
            }
            controller.dismiss(animated: true, completion: nil)
        }
    }
    
    
    
    @IBAction func backgroundSwitch(_ sender: Any) {
          SCLAlertView().showNotice("دانلود در پس زمینه", subTitle: "این گزینه با پخش فایل صوتی خالی مانع قطع شدن دانلود توسط سیستم میشود در زمان فعال کردن فایل صوتی دیگری پخش نکنید در غیر این صورت دانلود متوقف میشود")
        if ((sender as AnyObject).isOn == true){
            let filePath = Bundle.main.path(forResource: "20", ofType: "mp3")
            
            let url = URL(fileURLWithPath: filePath!)
            
            playUsingAVPlayer(url: url)
            background = true
        }
        else{
            background = false
        }
        defualts.set(background, forKey: "backState")
    }
    
    
    @IBAction func tapAddSwitch(_ sender: Any) {
        SCLAlertView().showNotice("قابلیت Resume", subTitle: "با فعال کردن این ویژگی قابلیت متوقف کردن دانلود ها به دانلود های شما اضافه می شود . در نظر داشته باشید با فعال کردن این گزینه امکان خرابی در فایل های دانلود شده وجود دارد حدامکان قبل از بستن اپلیکیشن اقدام به متوقف کردن دانلود و اندکی بعد اقدام به بستن اپلیکیشن کنید. پیشنهاد ما خاموش نگه داشتن این گزینه می باشد")
        if ((sender as AnyObject).isOn == true){
      
            resumeFeature = true
            
        }
        else{
            resumeFeature = false
        }
        defualts.set(resumeFeature, forKey: "resumeFeature")
        
    }
    
    
    @IBAction func startSwitch(_ sender: Any) {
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
        self.present(walkthrough, animated: true, completion: nil)
        
    }
  
    @IBAction func notifySwitch(_ sender: Any) {
        if ((sender as AnyObject).isOn == true){
            notif = true
        }
        else{
            notif = false
        }
        defualts.set(notif, forKey: "notifState")

        center.requestAuthorization(options: options) {
            (granted, error) in
            if !granted {
                print("Access Denied")
            }
        }
        
    }
    
    @IBAction func resetButton(_ sender: Any) {
        let alertView = SCLAlertView()
        
        alertView.addButton("Reset") {
            self.resetLicense()
        }
        alertView.showNotice("جداسازی لایسنس", subTitle: "با زدن دکمه ریست اپلیکشن روی دستگاه شما غیر فعال خواهد شد و میتونید اقدام به حذف یا استفاده از لایسنس روی دستگاه دیگری کنید")

    }
   
    @IBAction func tapNextSwitch(_ sender: Any) {
        if ((sender as AnyObject).isOn == true){
            nextState = true
        }
        else{
            nextState = false
        }
        print(nextState)
        defualts.set(nextState, forKey: "nextstate")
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

    @IBAction func bigDismiss(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    
    
    
    
    
    func resetLicense()  {
        ProgressHUD.show()
        self.view.isUserInteractionEnabled = false
      me.whereKey("Email", contains: defualts.string(forKey: "userEmail")!)
        me.findObjectsInBackground { (object, error) in
            ProgressHUD.dismiss()
               self.view.isUserInteractionEnabled = true
            if error == nil && object?.count != 0 {
                let status = KeyChain.save(key: "paid", data: Data(from: false))
                print("saved \(status)")
                let object = object![0] as PFObject
                object["state"] = "DeActive"
                object.saveInBackground()
                        self.defualts.set(false, forKey: "licenseState")
                let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "license")
                if #available(iOS 13.0, *) {
                             
                                vc.isModalInPresentation = true
                                  
                            }
                        self.present(vc, animated: true, completion: nil)

            }
            else {
                SCLAlertView().showError("ناموفق", subTitle: "ازاتصال به اینترنت اظمینان حاصل کنید")
            }
        }
        
        
        
    }


    func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {

        switch (result){
        case MFMailComposeResult.cancelled:
            print("Mail cancelled");
            break;
        case MFMailComposeResult.saved:
            print("Mail saved");
            break;
        case MFMailComposeResult.sent:
            print("Mail sent");
            break;
        case MFMailComposeResult.failed:
            print("Mail sent failure: %@", error?.localizedDescription as Any);
            break;
        }
        // Close the Mail Interface
        controller.dismiss(animated: true)
    }
    
    
    
    
    
    
    
    
    
    
}

// Helper function inserted by Swift 4.2 migrator.
fileprivate func convertFromAVAudioSessionCategory(_ input: AVAudioSession.Category) -> String {
	return input.rawValue
}
