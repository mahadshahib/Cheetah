//
//  CellGradientView.swift
//  Cheetah
//
//  Created by Mamad Shahib on 3/16/1400 AP.
//  Copyright © 1400 AP Mamad Shahib. All rights reserved.
//

import UIKit



class CellGradientView: UIView {
   
        private var path: UIBezierPath = UIBezierPath()
        internal var gradientLayer = CAGradientLayer()
        let progressLayer : CAShapeLayer = CAShapeLayer()
        override func awakeFromNib() {
            super.awakeFromNib()
            self.backgroundColor = ColorCompatibility.systemGray2
            self.clipsToBounds = true
            
        }
    override func draw(_ rect: CGRect) {
       
     
    }
        
    func addGradient()  {
    
        // Configure the gradient here
        gradientLayer.startPoint = CGPoint(x: 0.0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1.0, y: 0.5)
        let colors = [
            UIColor(red: 0.20, green: 0.71, blue: 0.20, alpha: 1.00).cgColor,
            UIColor(red: 0.66, green: 0.98, blue: 0.24, alpha: 1.00).cgColor,
            UIColor(red: 0.20, green: 0.71, blue: 0.20, alpha: 1.00).cgColor
        ]
        gradientLayer.colors = colors
        
        let locations: [NSNumber] = [
          0.25,
          0.5,
          0.75
        ]
        gradientLayer.locations = locations
        gradientLayer.frame = CGRect(
          x: -bounds.size.width,
          y: bounds.origin.y,
          width: 3 * bounds.size.width,
          height: bounds.size.height)
        animateGradient()
        layer.insertSublayer(gradientLayer, at: 0)
      

    }
    func animateGradient() {
        let gradientAnimation = CABasicAnimation(keyPath: "locations")
        gradientAnimation.fromValue = [0.0, 0.0, 0.25]
        gradientAnimation.toValue = [0.75, 1.0, 1.0]
        gradientAnimation.duration = 1
        gradientAnimation.repeatCount = Float.infinity
        gradientLayer.add(gradientAnimation, forKey: nil)
    }
    func removeGradient() {
        gradientLayer.removeFromSuperlayer()
    }
    func addProgress(_ progress:Float)  {
        
        let bounds = CGRect(x: bounds.maxX*CGFloat(progress), y: bounds.minY, width: bounds.size.width, height: bounds.size.height)
        let path = UIBezierPath(rect: bounds)
        
        
        progressLayer.path = path.cgPath
        progressLayer.fillColor = ColorCompatibility.systemGray2.cgColor
        layer.insertSublayer(progressLayer, at: 1)

    }
    
    }


