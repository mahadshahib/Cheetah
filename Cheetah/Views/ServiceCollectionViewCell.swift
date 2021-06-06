//
//  ServiceCollectionViewCell.swift
//  Cheetah
//
//  Created by Mamad Shahib on 3/16/1400 AP.
//  Copyright © 1400 AP Mamad Shahib. All rights reserved.
//

import UIKit

class ServiceCollectionViewCell: UICollectionViewCell {
    
    @IBOutlet weak var iconView: UIImageView!
    @IBOutlet weak var mainVieww: UIView!
    override func awakeFromNib() {
      super.awakeFromNib()
        self.contentView.backgroundColor = .clear
        self.mainVieww.backgroundColor = ColorCompatibility.tertiarySystemGroupedBackground
        self.mainVieww.layer.cornerRadius = 10
    }
    
}
