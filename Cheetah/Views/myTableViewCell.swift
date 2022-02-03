//
//  myTableViewCell.swift
//  Cheetah
//
//  Created by Mamad Shahib on 5/10/1397 AP.
//  Copyright © 1397 AP Mamad Shahib. All rights reserved.
//

import UIKit

protocol DownloadCellDelegate {
    func didTapActionButton(_ index:IndexPath)
}


class myTableViewCell: UITableViewCell {

    @IBOutlet weak var logoImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var sizeProgressLabel: UILabel!
    @IBOutlet weak var timeRemainingLabel: UILabel!
    @IBOutlet weak var speedAndStateLabel: UILabel!
    @IBOutlet weak var progressBar: UIProgressView!
    @IBOutlet weak var actionButton: UIButton!
    var delegate : DownloadCellDelegate!
    var indexPath : IndexPath?
    override func awakeFromNib() {
        super.awakeFromNib()
        actionButton.setTitle("", for: .normal)
     
    }
    
   
    @IBAction func didTapActionButton(_ sender: Any) {
        self.delegate.didTapActionButton(indexPath!)
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }

}
enum ActionButtonType : String {
    case play = "play.fill"
    case pause = "pause.fill"
}

extension UIButton {
  
    func changeImageTo(_ type : ActionButtonType) {
        if #available(iOS 13.0, *) {
            if self.image(for: .normal) != UIImage(systemName: type.rawValue) {
                DispatchQueue.main.async { [self] in
                    UIView.transition(with: self, duration: 0.5, options: .transitionCrossDissolve, animations: {
                        self.setImage(UIImage(systemName: type.rawValue), for: .normal)
                    }, completion: nil) }
            }
        } else {
            // Fallback on earlier versions
            if self.image(for: .normal) != UIImage(named: type.rawValue) {
                DispatchQueue.main.async { [self] in
                    UIView.transition(with: self, duration: 0.5, options: .transitionCrossDissolve, animations: {
                        self.setImage(UIImage(named: type.rawValue), for: .normal)
                    }, completion: nil) }
            }
        }
        
    }
}
