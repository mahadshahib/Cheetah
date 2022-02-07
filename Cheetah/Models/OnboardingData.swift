//
//  File.swift
//  Cheetah
//
//  Created by Mamad Shahib on 11/17/1400 AP.
//  Copyright © 1400 AP Mamad Shahib. All rights reserved.
//

import Foundation
import UIKit

struct Onboarding {
    var data = [OnboardingData]()
    init() {
        let data1  =  OnboardingData(title: "چیتا قوی ترین دانلود منیجر موبایل", animationName: "cheetah", colorHex: "#FEF4BF", textColor: UIColor(r: 25/255, g: 40/255, b: 47/255))
        let data2  =  OnboardingData(title: "سریع تر از همیشه", animationName: "rocket", colorHex: "#A68EF0", textColor: .white)
        let data3  =  OnboardingData(title: "سرویس های جذاب", animationName: "instagram", colorHex: "#F35A55", textColor: .white)
        let data4  =  OnboardingData(title: "دانلود در پس زمینه بسیار قدرتمند", animationName: "download", colorHex: "#F5F2E7", textColor: UIColor(r: 25/255, g: 40/255, b: 47/255))
        self.data = [data1,data2,data3,data4]
    }
    
}
struct OnboardingData {
    var title  : String
    var animationName : String
    var colorHex : String
    var textColor: UIColor
    
    init(title:String,animationName:String,colorHex:String,textColor:UIColor) {
        self.title = title
        self.animationName = animationName
        self.colorHex = colorHex
        self.textColor = textColor
       
    }
    
    
}

