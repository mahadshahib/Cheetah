//
//  ServiceCollectionViewCell.swift
//  Cheetah
//
//  Created by Mamad Shahib on 3/16/1400 AP.
//  Copyright © 1400 AP Mamad Shahib. All rights reserved.
//

import UIKit

class ServiceCollectionViewCell: UICollectionViewCell {
    
    @IBOutlet weak var label: UILabel!
    @IBOutlet weak var iconView: UIImageView!
    @IBOutlet weak var mainVieww: UIView!
    override func awakeFromNib() {
      super.awakeFromNib()
        self.contentView.backgroundColor = .clear
        self.mainVieww.backgroundColor = ColorCompatibility.tertiarySystemGroupedBackground
        self.mainVieww.layer.cornerRadius = 10
    }
    override var isSelected: Bool{
      didSet{
        if self.isSelected
        {
            UIView.animate(withDuration:0.3) {
                
                
          self.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
                self.mainVieww.backgroundColor = ColorCompatibility.gradMid
            }
          
        }
        else
        {
            UIView.animate(withDuration:0.3) {
          self.transform = CGAffineTransform.identity
          self.mainVieww.backgroundColor = ColorCompatibility.tertiarySystemGroupedBackground
            }
         
        }
      }
    }
    
}
