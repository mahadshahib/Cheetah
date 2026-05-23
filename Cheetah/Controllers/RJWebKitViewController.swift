//
//  RJWebKitViewController.swift
//  Cheetah
//
//  RadioJavan browser removed for App Store compliance.
//

import UIKit
import WebKit

class RJWebKitViewController: UIViewController {
    var link: URL?
    var rj = false
    var browserLink: URL?
    @IBOutlet var webkit: WKWebView!
    override func viewDidLoad() {
        super.viewDidLoad()
    }
}
