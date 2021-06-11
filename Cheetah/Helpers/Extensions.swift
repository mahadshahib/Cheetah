//
//  Extensions.swift
//  Cheetah
//
//  Created by Mamad Shahib on 3/15/1400 AP.
//  Copyright © 1400 AP Mamad Shahib. All rights reserved.
//

import UIKit

extension FileManager {
    func DocumentDir() -> URL {
        return  FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!

    }
    func DownloadDir() -> URL {
        let library =   FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask).first!
        return library.appendingPathComponent("downloads")

    }
}
extension UIView {
    func setRadiusWithShadow(_ radius: CGFloat? = nil) {
        self.layer.cornerRadius = radius ?? self.frame.width / 2
        self.layer.shadowColor = UIColor.black.cgColor
        self.layer.shadowOffset = CGSize(width: 0, height: 0)
        self.layer.shadowRadius = radius ?? 4
        self.layer.shadowOpacity = 0.5
        self.layer.masksToBounds = false
    }

}
