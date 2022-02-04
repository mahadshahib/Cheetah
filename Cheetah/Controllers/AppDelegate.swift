//
//  AppDelegate.swift
//  Cheetah
//
//  Created by Mamad Shahib on 5/10/1397 AP.
//  Copyright © 1397 AP Mamad Shahib. All rights reserved.
//

import UIKit
import AVFoundation
import CoreData
import SibcheStoreKit
import Parse
import Tiercel

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate  {
let defualts = UserDefaults.standard
    var window: UIWindow?
    var audioPlayer : AVAudioPlayer?
 
    var session: SessionManager = {
        var configuration = SessionConfiguration()
        configuration.allowsCellularAccess = true
        let path = Cache.defaultDiskCachePathClosure("Cheetah")
        let cache = Cache("CheetahCache", downloadPath: path)
        let manager = SessionManager("CheetahBackgroundSession", configuration: configuration, cache: cache, operationQueue: DispatchQueue(label: "com.cheetah.backgroundSession"))
      
        return manager
    }()
 
    
    
    // MARK: - AppLife Cycle
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let core =  CoreDataStack.shared
       //CoreData Cancell ALL
        SibcheStoreKit.initWithApiKey("VEvNjAzpY1Qm3vQGElBPMrdnqaZ5OK", withScheme: "cheetah")
        let request = NSBatchUpdateRequest(entityName: "DL")
        request.propertiesToUpdate = ["isDownloading":false , "time":"cancelled" , "speed":0]
        
        do {
            let result = try core.objectContext.execute(request)
        } catch {
            fatalError("Failed to execute request: \(error)")
        }
        //
        
        
        
        createDownloadDir()
        
        let configuration = ParseClientConfiguration {
            $0.applicationId = "hUjFreJhFgNxhTxj0qlAyfn5poM3dyzPSUR82dLi"
            $0.clientKey = "EGrVobA4umi2uu3WrVYQ2IqWKh10xVQkUQFiQnYt"
            $0.server = "https://parseapi.back4app.com"
            
        }
        Parse.initialize(with: configuration)
        saveInstallationObject()
        
        
        let _ = CookieManager()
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
      
            let data = KeyChain.load(key: "settings")
            let decoder = JSONDecoder()
            if let decoded = try? decoder.decode(Settings.self, from: data!) {
                if decoded.backgroundDownloads == true {
                    SoundPlayer.sharedInstance.playSound()
                }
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
        SibcheStoreKit.open(url, options: options)
        
        if url.lastPathComponent == "ok" {
             let status = KeyChain.save(key: "paid", data: Data(from: true))
             NotificationCenter.default.post(name: NSNotification.Name(rawValue: "load"), object: nil)
        }
        else {
        let link = url.absoluteString.replacingOccurrences(of: "cheetah://", with: "") as String
        print(link)
        defualts.set(link, forKey: "mLink")
        NotificationCenter.default.post(name: Notification.Name("reload"), object: nil)

            
    }
         return true
    }
    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
        if let receivedData = KeyChain.load(key: "paid") {
          let purchaseState = receivedData.to(type: Bool.self)
            if purchaseState == true {
        let userinfo = userActivity.userInfo as! [String:[URL]]
        let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "addLinkFromSiri") as!  AddLinksFromSiriViewController
        let urls = userinfo["urls"]?.filter {!["","html","js"].contains($0.pathExtension)}
        vc.urls = urls
        window?.rootViewController?.present(vc, animated: true, completion: nil)
                
            }}
    return true
    }
    
    

}
func createDownloadDir() {
    do {
        try FileManager.default.createDirectory(at: FileManager.default.DownloadDir(), withIntermediateDirectories: true, attributes: nil)
        print("succusfully created download directory")
    } catch  {
        print("creating downloadDirectry Failed")
    }
}


// Helper function inserted by Swift 4.2 migrator.
fileprivate func convertFromAVAudioSessionCategory(_ input: AVAudioSession.Category) -> String {
	return input.rawValue
}
