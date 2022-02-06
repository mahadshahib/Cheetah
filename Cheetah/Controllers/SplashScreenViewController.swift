//
//  SplashScreenViewController.swift
//  Cheetah
//
//  Created by Mamad Shahib on 11/17/1400 AP.
//  Copyright © 1400 AP Mamad Shahib. All rights reserved.
//

import UIKit
import Lottie

class SplashScreenViewController: UIViewController {
    
    
    @IBOutlet weak var animatedView: AnimationView!
    
    
    // MARK: - Varibles
    var pageController : UIPageViewController!
    var currentIndex = 0
    var controllers = [UIViewController]()
    override func viewDidLoad() {
        super.viewDidLoad()
        // MARK: - animate CheetahLogo
        animatedView.loopMode = .loop
        animatedView.play(completion: nil)
        // Do any additional setup after loading the view.
        setupOnboardingPageViewController()
    }
    
    func setupOnboardingPageViewController() {
        pageController = UIPageViewController(transitionStyle: .pageCurl, navigationOrientation: .horizontal, options: nil)
              pageController.dataSource = self
              pageController.delegate = self

              addChild(pageController)
              view.addSubview(pageController.view)
        
        let views = ["pageController": pageController.view] as [String: AnyObject]
         view.addConstraints(NSLayoutConstraint.constraints(withVisualFormat: "H:|[pageController]|", options: [], metrics: nil, views: views))
         view.addConstraints(NSLayoutConstraint.constraints(withVisualFormat: "V:|[pageController]|", options: [], metrics: nil, views: views))
         let data = Onboarding()
         for i in 0 ... 3 {
          let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "onboarding") as! OnBoardingViewController
             vc.animationName = data.data[i].animationName
             vc.titleText = data.data[i].title
             vc.backgroundColor = data.data[i].colorHex.toUIColor()
             controllers.append(vc)
         }

         pageController.setViewControllers([controllers[0]], direction: .forward, animated: false)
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
extension SplashScreenViewController : UIPageViewControllerDelegate , UIPageViewControllerDataSource {
    
    func pageViewController(_ pageViewController: UIPageViewController, viewControllerBefore viewController: UIViewController) -> UIViewController? {
            if let index = controllers.firstIndex(of: viewController) {
                if index > 0 {
                    return controllers[index - 1]
                } else {
                    return nil
                }
            }

            return nil
        }

        func pageViewController(_ pageViewController: UIPageViewController, viewControllerAfter viewController: UIViewController) -> UIViewController? {
            if let index = controllers.firstIndex(of: viewController) {
                if index < controllers.count - 1 {
                    return controllers[index + 1]
                } else {
                    return nil
                }
            }

            return nil
        }

        func randomCGFloat() -> CGFloat {
            return CGFloat(arc4random()) / CGFloat(UInt32.max)
        }

        func randomColor() -> UIColor {
            return UIColor(red: randomCGFloat(), green: randomCGFloat(), blue: randomCGFloat(), alpha: 1)
        }
    
}
