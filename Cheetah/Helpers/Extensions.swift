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


extension Date {
    func string() -> String  {
        let formatter = DateFormatter()
        // initially set the format based on your datepicker date / server String
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"

        let myString = formatter.string(from: self) // string purpose I add here
        // convert your string to date
        let yourDate = formatter.date(from: myString)
        //then again set the date format whhich type of output you need
        formatter.dateFormat = "dd-MMM-yyyy"
        // again convert your date to string
        let myStringafd = formatter.string(from: yourDate!)

       return myStringafd
    }
}

extension Date {

    // MARK: - Dates comparison

    func isGreaterThanDate(dateToCompare: Date) -> Bool {

        return self.compare(dateToCompare) == ComparisonResult.orderedDescending
    }

    func isLessThanDate(dateToCompare: Date) -> Bool {

        return self.compare(dateToCompare) == ComparisonResult.orderedAscending
    }

    func equalToDate(dateToCompare: Date) -> Bool {

        return self.compare(dateToCompare) == ComparisonResult.orderedSame
    }
}
extension Bundle {
    var releaseVersionNumber: String? {
        return infoDictionary?["CFBundleShortVersionString"] as? String
    }
    var buildVersionNumber: String? {
        return infoDictionary?["CFBundleVersion"] as? String
    }
    var releaseVersionNumberPretty: String {
        return "v\(releaseVersionNumber ?? "1.0.0")"
    }
}
extension String {
    func toUIColor() -> UIColor {
        var cString:String = self.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()

        if (cString.hasPrefix("#")) {
            cString.remove(at: cString.startIndex)
        }

        if ((cString.count) != 6) {
            return UIColor.gray
        }

        var rgbValue:UInt64 = 0
        Scanner(string: cString).scanHexInt64(&rgbValue)

        return UIColor(
            red: CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0,
            green: CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0,
            blue: CGFloat(rgbValue & 0x0000FF) / 255.0,
            alpha: CGFloat(1.0)
        )
    }
}
