import UIKit

class GradientTabBarController: UITabBarController {


    override func viewDidLoad() {
        super.viewDidLoad()

        self.tabBar.tintColor = ColorCompatibility.gradMid
    }
}
