//
//  myTableViewCell.swift
//  Cheetah
//
//  Created by Mamad Shahib on 5/10/1397 AP.
//  Copyright © 1397 AP Mamad Shahib. All rights reserved.
//

import UIKit
import SwipeCellKit

class myTableViewCell: SwipeTableViewCell {

    @IBOutlet weak var progressLabel: UILabel!
    @IBOutlet weak var sizeLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var remainLabel: UILabel!
    @IBOutlet weak var typeImage: UIImageView!
    
    @IBOutlet weak var mainStack: UIStackView!
    @IBOutlet weak var mainView: UIView!
    let gradient = CAGradientLayer()
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.mainView.layer.cornerRadius = 10
        self.mainStack.layer.cornerRadius = 10
        
    }
    
    

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    override func layoutSublayers(of layer: CALayer) {
        super.layoutSublayers(of: self.layer)
        
         
          gradient.frame = mainView.bounds
          mainView.addGradient(with: gradient)
         
     
    }
 
}

extension UIView {
    func addGradient(with:CAGradientLayer) {
        with.frame = self.bounds
        with.frame.origin = .zero

        with.colors = [ColorCompatibility.gradEnd.cgColor, ColorCompatibility.gradStart.cgColor]
        with.endPoint = CGPoint(x: 0.5, y: 1)
        with.startPoint = CGPoint(x: 0.5, y: 0)
     
        with.cornerRadius = 10
     

        self.layer.insertSublayer(with, at: 0)
    
}
}
