//
//  NetworkManager.swift
//  Cheetah
//
//  Created by Mamad Shahib on 4/17/1399 AP.
//  Copyright © 1399 AP Mamad Shahib. All rights reserved.
//

import Foundation

class NetworkManager {
    let url : URL
    var task: URLSessionDownloadTask?
    let session = URLSession(configuration: .default)
    var resData: Data?
    init(url:URL) {
        self.url = url
    }
    
    
    
    func start() {
       task = session.downloadTask(with: url)
        task!.resume()
        print(task?.countOfBytesExpectedToReceive)
    }
    func pause() {
        task!.cancel { (data) in
            if let safeData = data {
            self.resData = safeData
        }
        }
     }
    func cancel() {
        task!.cancel()
     }
 
}
