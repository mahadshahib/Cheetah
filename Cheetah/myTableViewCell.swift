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
    
    override func awakeFromNib() {
        super.awakeFromNib()
        mainView.layer.cornerRadius = 10
        mainStack.layer.cornerRadius = 10
        mainView.layer.shadowColor = ColorCompatibility.label.cgColor
        mainView.layer.shadowOpacity = 1
        mainView.layer.shadowOffset = .zero
        mainView.layer.shadowRadius = 5
        mainView.layer.shadowPath = UIBezierPath(rect: mainView.bounds).cgPath
        mainView.layer.shouldRasterize = true
        mainView.layer.rasterizationScale = UIScreen.main.scale
      
        
    }
    

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
 
}
