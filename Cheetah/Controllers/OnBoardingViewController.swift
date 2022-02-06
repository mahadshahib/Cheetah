//
//  OnBoardingViewController.swift
//  Cheetah
//
//  Created by Mamad Shahib on 11/17/1400 AP.
//  Copyright © 1400 AP Mamad Shahib. All rights reserved.
//

import UIKit
import Lottie
class OnBoardingViewController: UIViewController {

    @IBOutlet weak var animatedView: AnimationView!
    @IBOutlet weak var actionButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
     var titleText: String?
    var animationName:  String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let animation = Animation.named(animationName!)
        animatedView.animation = animation
        animatedView.loopMode = .loop
        animatedView.play(completion: nil)
        titleLabel.text =  titleText
        // Do any additional setup after loading the view.
    }

}
