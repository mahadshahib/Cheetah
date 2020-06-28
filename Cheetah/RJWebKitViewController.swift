//
//  RJWebKitViewController.swift
//  Cheetah
//
//  Created by Mamad Shahib on 8/12/1398 AP.
//  Copyright © 1398 AP Mamad Shahib. All rights reserved.
//

import UIKit
import WebKit
import SCLAlertView

class RJWebKitViewController: UIViewController , WKUIDelegate , WKNavigationDelegate {
    var link : URL?
    var rj = false
    
    var browserLink : URL?
    @IBOutlet  var webkit: WKWebView!
    func setWebView(url : URL) {
           let webConfiguration = WKWebViewConfiguration()
           webkit = WKWebView(frame: .zero, configuration: webConfiguration)
           webkit.uiDelegate = self
           webkit.navigationDelegate = self
           view = webkit

           let myURL = url
        let myRequest = URLRequest(url: myURL)
           webkit.load(myRequest)
       }
    
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
         guard let url = navigationAction.request.url, let scheme = url.scheme, scheme.contains("http") else {
                // This is not HTTP link - can be a local file or a mailto
                decisionHandler(.cancel)
                return
            }
         // This is a HTTP link
        if url.pathExtension != "" {
                          NotificationCenter.default.post(name: Notification.Name("rjWebReload"),
                              object: nil,
                              userInfo:["0": url as Any])
                        webView.stopLoading()
              dismiss(animated: true, completion: nil)
        }
         decisionHandler(.allow)
    }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        if rj == true {
            setWebView(url: URL(string: "https://www.cheetateam.ir/rjdownloader/#/")!)
        } else {
            setWebView(url: browserLink!)
     
        }
        // Do any additional setup after loading the view.
    }
    

}
