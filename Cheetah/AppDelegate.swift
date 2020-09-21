//
//  AppDelegate.swift
//  Cheetah
//
//  Created by Mamad Shahib on 5/10/1397 AP.
//  Copyright © 1397 AP Mamad Shahib. All rights reserved.
//

import UIKit
import SibcheStoreKit
import AVFoundation

import Parse

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate  {
let defualts = UserDefaults.standard
    var window: UIWindow?
    var audioPlayer : AVAudioPlayer?
 



    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        SibcheStoreKit.initWithApiKey("VEvNjAzpY1Qm3vQGElBPMrdnqaZ5OK", withScheme: "cheetah")
        
        let configuration = ParseClientConfiguration {
            $0.applicationId = "hUjFreJhFgNxhTxj0qlAyfn5poM3dyzPSUR82dLi"
            $0.clientKey = "EGrVobA4umi2uu3WrVYQ2IqWKh10xVQkUQFiQnYt"
            $0.server = "https://parseapi.back4app.com"
            
        }
        Parse.initialize(with: configuration)
        saveInstallationObject()
        
//        
//         if let url = URL(string: "https://cheetateam.herokuapp.com/json?url=https://youtu.be/Rn2QRYlwhJk") {
//                       
//                       URLSession.shared.dataTask(with: url) { data ,res, err in
//                           
//                           print("11111111111111111")
//                 }.resume()
//                    }
//     
//      
//        
   
        
        
        
        

        return true
    }
    func saveInstallationObject(){

        if let installation = PFInstallation.current(){
            installation.saveInBackground {
                (success: Bool, error: Error?) in
                if (success) {
                    print("You have successfully connected your app to Parse!")
                } else {
                    if let myError = error{
                        print(myError.localizedDescription)
                    }else{
                        print("Uknown error")
                    }
                }
            }
        }
    }

    func applicationWillResignActive(_ application: UIApplication) {
        // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
        // Use this method to pause ongoing tasks, disable timers, and invalidate graphics rendering callbacks. Games should use this method to pause the game.
    
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
        // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
            DispatchQueue.main.asyncAfter(deadline: .now()) {
                print("App is about to quit")

                if let documentsPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first {
                    debugPrint("Files will be saved to: \(documentsPath)")
                }
                exit(0)
            }
        
        
            let state = defualts.bool(forKey: "backState")
            print(state)
            if state == true {
         let filePath = Bundle.main.path(forResource: "20", ofType: "mp3")
        
                let url = URL(fileURLWithPath: filePath!)
                
                      playUsingAVPlayer(url: url)
            }
            
       
    }

    func applicationWillEnterForeground(_ application: UIApplication) {
        // Called as part of the transition from the background to the active state; here you can undo many of the changes made on entering the background.
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
        
    }

    func applicationWillTerminate(_ application: UIApplication) {
        // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.

            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "resumeData"), object: nil)
      
    }
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
          
        
        if url.lastPathComponent == "ok" {
        //    let link = url.absoluteString.replacingOccurrences(of: "/ok", with: "") as String
          //  let link2 = link.replacingOccurrences(of: "cheetah://", with: "") as String
           // self.defualts.set(link2, forKey: "userEmail")
             NotificationCenter.default.post(name: NSNotification.Name(rawValue: "load"), object: nil)
        }
        else {
        let link = url.absoluteString.replacingOccurrences(of: "cheetah://", with: "") as String
        print(link)
        defualts.set(link, forKey: "mLink")
        NotificationCenter.default.post(name: Notification.Name("reload"), object: nil)

            
    }
        SibcheStoreKit.open(url, options: options)
         return true
    }
    

//        func application(_ application: UIApplication, handleEventsForBackgroundURLSession identifier: String, completionHandler: @escaping () -> Void) {
//            BackgroundDownloader.shared.backgroundCompletionHandler = completionHandler
//        }
//
    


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


}


// Helper function inserted by Swift 4.2 migrator.
fileprivate func convertFromAVAudioSessionCategory(_ input: AVAudioSession.Category) -> String {
	return input.rawValue
}
