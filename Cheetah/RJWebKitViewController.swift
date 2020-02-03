//
//  RJWebKitViewController.swift
//  Cheetah
//
//  Created by Mamad Shahib on 8/12/1398 AP.
//  Copyright © 1398 AP Mamad Shahib. All rights reserved.
//

import UIKit
import WebKit

class RJWebKitViewController: UIViewController , WKUIDelegate , WKNavigationDelegate {
    var link : URL?
    @IBOutlet  var webkit: WKWebView!
    func setWebView() {
           let webConfiguration = WKWebViewConfiguration()
           webkit = WKWebView(frame: .zero, configuration: webConfiguration)
           webkit.uiDelegate = self
           webkit.navigationDelegate = self
           view = webkit

           let myURL = URL(string: "https://www.cheetateam.ir/rjdownloader/#/")//your audio url
           let myRequest = URLRequest(url: myURL!)
           webkit.load(myRequest)
       }
    
    func webView(_ webView: WKWebView, decidePolicyFor navigationResponse: WKNavigationResponse, decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
        
      switch navigationResponse.response.mimeType  {
         case "audio/mpeg" , "audio/ogg" , "audio/x-m4a" , "video/mp4":
                    NotificationCenter.default.post(name: Notification.Name("rjWebReload"),
                        object: nil,
                        userInfo:["0": webView.url as Any])
                  webView.stopLoading()
        dismiss(animated: true, completion: nil)
      default :
        print("nothing")

        }
        
        decisionHandler(.allow)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setWebView()

        // Do any additional setup after loading the view.
    }
    

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
