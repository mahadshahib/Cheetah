//
//  URLsHandlee.swift
//  SiriExtension
//
//  Created by Mamad Shahib on 4/2/1400 AP.
//  Copyright © 1400 AP Mamad Shahib. All rights reserved.
//
import Intents

class UrlsHandler: NSObject , SendLinksToCheetahIntentHandling {
    func handle(intent: SendLinksToCheetahIntent, completion: @escaping (SendLinksToCheetahIntentResponse) -> Void) {
        let activity = NSUserActivity(activityType: "cheetah")
        activity.userInfo = ["urls":intent.parameter]
        completion(SendLinksToCheetahIntentResponse.init(code: .continueInApp, userActivity: activity))
    }



}
