//
//  GradientNavigationBar.swift
//  Cheetah
//
//  Created by Mamad Shahib on 3/21/1400 AP.
//  Copyright © 1400 AP Mamad Shahib. All rights reserved.
//

import UIKit
class GradientNavigationBar: UINavigationController {
    override func viewDidLoad() {
        super.viewDidLoad()

        self.navigationBar.tintColor = ColorCompatibility.gradMid
        self.navigationBar.titleTextAttributes = [.foregroundColor: ColorCompatibility.gradMid]
        self.navigationBar.largeTitleTextAttributes = [.foregroundColor: ColorCompatibility.gradMid]
    }
}
