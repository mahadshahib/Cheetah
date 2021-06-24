//
//  IntentHandler.swift
//  SiriExtension
//
//  Created by Mamad Shahib on 4/2/1400 AP.
//  Copyright © 1400 AP Mamad Shahib. All rights reserved.
//

import Intents

class IntentHandler: INExtension {

    override func handler(for intent: INIntent) -> Any {
       return UrlsHandler()
    }
}
