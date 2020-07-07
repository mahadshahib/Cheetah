//
//  YoutubeJSONB.swift
//  Cheetah
//
//  Created by Mamad Shahib on 4/16/1399 AP.
//  Copyright © 1399 AP Mamad Shahib. All rights reserved.
//
import Foundation

struct Results: Decodable {
    let formats: [YouTubeModel]
}

struct YouTubeModel: Decodable {
 
    let format_note: String
    let format: String
    let filesize: Int64
    let url: String
}

