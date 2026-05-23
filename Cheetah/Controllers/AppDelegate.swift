//
//  AppDelegate.swift
//  Cheetah
//

import UIKit
import AVFoundation

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

    let defaults = UserDefaults.standard
    var window: UIWindow?

    var session: SessionManager = {
        var configuration = SessionConfiguration()
        configuration.allowsCellularAccess = true
        let path = Cache.defaultDiskCachePathClosure("Cheetah")
        let cache = Cache("CheetahCache", downloadPath: path)
        let manager = SessionManager(
            "CheetahBackgroundSession",
            configuration: configuration,
            cache: cache,
            operationQueue: DispatchQueue(label: "com.cheetah.backgroundSession")
        )
        return manager
    }()

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        configureAudioSession()
        return true
    }

    private func configureAudioSession() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: .mixWithOthers)
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    func applicationWillTerminate(_ application: UIApplication) {
        session.totalSuspend()
    }

    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        let link = url.absoluteString.replacingOccurrences(of: "cheetah://", with: "")
        defaults.set(link, forKey: "mLink")
        NotificationCenter.default.post(name: Notification.Name("reload"), object: nil)
        return true
    }

    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
        guard IAPManager.shared.isPurchased,
              let userInfo = userActivity.userInfo as? [String: [URL]] else { return true }
        let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "addLinkFromSiri") as! AddLinksFromSiriViewController
        let urls = userInfo["urls"]?.filter { !["", "html", "js"].contains($0.pathExtension) }
        vc.urls = urls
        window?.rootViewController?.present(vc, animated: true)
        return true
    }
}

func createDownloadDir() {
    try? FileManager.default.createDirectory(
        at: FileManager.default.DownloadDir(),
        withIntermediateDirectories: true,
        attributes: nil
    )
}
