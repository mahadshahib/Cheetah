//
//  OnBoardingViewController.swift
//  Cheetah
//
//  Created by Mamad Shahib on 11/17/1400 AP.
//  Copyright © 1400 AP Mamad Shahib. All rights reserved.
//

import UIKit
import Lottie

protocol OnBoardingDelegate {
    func didRequestPageChange()
}
class OnBoardingViewController: UIViewController {

    @IBOutlet weak var animatedView: AnimationView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet  weak var dismissButton: UIButton!
     var titleText: String?
    var animationName:  String?
    var backgroundColor: UIColor?
    var textColor:  UIColor?
    var delegate : OnBoardingDelegate!
    override func viewDidLoad() {
        super.viewDidLoad()
        let animation = Animation.named(animationName!)
        animatedView.animation = animation
        animatedView.loopMode = .loop
        animatedView.backgroundBehavior = .pauseAndRestore
        self.view.backgroundColor = backgroundColor
        titleLabel.text =  titleText
        titleLabel.textColor = textColor
        dismissButton.layer.cornerRadius = 8
        titleLabel.text =  titleText
        titleLabel.textColor = textColor
        // Do any additional setup after loading the view.
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        print("here")
        if self.animatedView.isAnimationPlaying == false {
             self.animatedView.play()
          }
    }
    
    @IBAction func dismissButtonTapped(_ sender: Any) {
        if animationName == "download" {
            self.dismiss(animated: true, completion: nil)
            
        } else {
            self.delegate.didRequestPageChange()
        }
    }
    
}
