//
//  myTableViewCell.swift
//  Cheetah
//
//  Created by Mamad Shahib on 5/10/1397 AP.
//  Copyright © 1397 AP Mamad Shahib. All rights reserved.
//

import UIKit
import SwipeCellKit

class myTableViewCell: UITableViewCell {

    @IBOutlet weak var progressLabel: UILabel!
    @IBOutlet weak var sizeLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var remainLabel: UILabel!
    @IBOutlet weak var typeImage: UIImageView!
    
    @IBOutlet weak var stackViewBackgroundView: UIView!
    @IBOutlet weak var mainView: CellGradientView!
    @IBOutlet weak var mainStack: UIStackView!
  
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.mainView.layer.cornerRadius = 10
        self.mainStack.layer.cornerRadius = 10
        self.stackViewBackgroundView.layer.cornerRadius = 10
    }
    
    

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
  
}


