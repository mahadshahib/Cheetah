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
    
    override func awakeFromNib() {
        super.awakeFromNib()
     
       // contentView.backgroundColor = UIColor(patternImage: #imageLiteral(resourceName: "Rectangle 3-1"))
       contentView.layer.cornerRadius = 20
      contentView.layer.masksToBounds = false
        
    }
    

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
