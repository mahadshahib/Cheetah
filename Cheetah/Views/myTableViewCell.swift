//
//  myTableViewself.swift
//  Cheetah
//
//  Created by Mamad Shahib on 5/10/1397 AP.
//  Copyright © 1397 AP Mamad Shahib. All rights reserved.
//

import UIKit
import Tiercel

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
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var progressBarLabel: UILabel!
    var delegate : DownloadCellDelegate!
    var indexPath : IndexPath?
    override func awakeFromNib() {
        super.awakeFromNib()
        actionButton.setTitle("", for: .normal)
        self.mainView.layer.cornerRadius = 8
     
    }
    
   
    @IBAction func didTapActionButton(_ sender: Any) {
        self.delegate.didTapActionButton(indexPath!)
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    func updateUI(for task : DownloadTask) {
        self.titleLabel.text = task.response?.suggestedFilename ?? task.fileName
        let fileExtension = (self.titleLabel.text as! NSString).pathExtension
        let progress = task.progress.fractionCompleted
        self.progressBar.progress = Float(progress)
        self.progressBarLabel.text = "\(Int(self.progressBar.progress*100))%"
     
        if let image = UIImage(named: fileExtension) {
            self.logoImageView.image = image
        } else {
            self.logoImageView.image = UIImage(named: "unknown")
        }
        switch task.status {
        case .running , .waiting :
            self.actionButton.tintColor = ColorCompatibility.gradMid
            self.actionButton.changeImageTo(.pause)
            self.progressBar.progressTintColor = ColorCompatibility.gradMid
            self.titleLabel.text = task.response?.suggestedFilename ?? task.fileName
            self.progressBar.progressTintColor = ColorCompatibility.gradMid
            self.sizeProgressLabel.text = "\(task.progress.completedUnitCount.tr.convertBytesToString())/\(task.progress.totalUnitCount.tr.convertBytesToString())"
            self.speedAndStateLabel.text = "\(task.status.rawValue) - \(task.speedString)"
            self.timeRemainingLabel.text = task.timeRemainingString + " Seconds Remaining"
        case .succeeded :
            self.actionButton.changeImageTo(.check)
            self.actionButton.tintColor = .green
            self.progressBar.progressTintColor = .green
            self.speedAndStateLabel.text = "\(task.status.rawValue)"
            self.timeRemainingLabel.text = "Download Completed"
            self.sizeProgressLabel.text = "\(task.progress.totalUnitCount.tr.convertBytesToString())"
          
        default :
            self.actionButton.changeImageTo(.play)
            self.actionButton.tintColor = ColorCompatibility.gradMid
            self.progressBar.progressTintColor = .darkGray
            self.speedAndStateLabel.text = "\(task.status.rawValue) - \(task.error?.localizedDescription ?? "Something wrong!")"
            self.timeRemainingLabel.text = "00:00:00 Remaining"
            self.sizeProgressLabel.text = "\(task.progress.completedUnitCount.tr.convertBytesToString())/\(task.progress.totalUnitCount.tr.convertBytesToString())"
            

        }
        
        
    }

}
enum ActionButtonType : String {
    case play = "play.fill"
    case pause = "pause.fill"
    case check = "checkmark.seal.fill"
    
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
