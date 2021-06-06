//
//  ExpandableButton.swift
//  Cheetah
//
//  Created by Mamad Shahib on 3/16/1400 AP.
//  Copyright © 1400 AP Mamad Shahib. All rights reserved.
//

import UIKit

class ExpandableButton: UIView {
    
    lazy var stack : UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        return stack
    }()
    lazy var mainButton : UIButton = {
        let button = UIButton()
        button.setTitle("a", for: .normal)
        return button
    }()
    override class func awakeFromNib() {
        super.awakeFromNib()
        
        
    }
}
