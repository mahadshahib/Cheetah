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
        let data1  =  OnboardingData(title: "چیتا قوترین و پرسرعت ترین دانلود منیجر موبایل با قابلیت های بسیار خاص و انحصاری", animationName: "cheetah", colorHex: "#FEF4BF")
        let data2  =  OnboardingData(title: "استفاده از نهایت سرعت اینترنت در دانلود", animationName: "rocket", colorHex: "#A68EF0")
        let data3  =  OnboardingData(title: "پشتیبانی از بسیاری از سرویس های بزرگ مانند اینستاگرام و یوتوب", animationName: "instagram", colorHex: "#F35A55")
        let data4  =  OnboardingData(title: "قابلیت انحصاری دانلود در پس زمینه بسیار قدرتمند", animationName: "download", colorHex: "#F5F2E7")
        self.data = [data1,data2,data3,data4]
    }
    
}
struct OnboardingData {
    var title  : String
    var animationName : String
    var colorHex : String
    
    init(title:String,animationName:String,colorHex:String) {
        self.title = title
        self.animationName = animationName
        self.colorHex = colorHex
       
    }
    
    
}

