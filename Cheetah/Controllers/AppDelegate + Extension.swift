//
//  AppDelegate + Extension.swift
//  TierCellTest
//
//  Created by Mamad Shahib on 11/12/1400 AP.
//

import UIKit
import Tiercel


let appDelegate = UIApplication.shared.delegate as! AppDelegate

extension AppDelegate {
   
    
    func application(_ application: UIApplication, handleEventsForBackgroundURLSession identifier: String, completionHandler: @escaping () -> Void) {
            if session.identifier == identifier {
                session.completionHandler = completionHandler
            }
        
    }
}
