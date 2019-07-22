//
//  Download.swift
//  Cheetah
//
//  Created by Mamad Shahib on 5/15/1397 AP.
//  Copyright © 1397 AP Mamad Shahib. All rights reserved.
//

import Foundation
import Alamofire
class Download : URL {
     private var resumeData: Data?
     let request: DownloadRequest
    
    func startDownload(url:String) -> Void {
        
        let fileUrl = self.getSaveFileUrl(fileName: url)
        let destination: DownloadRequest.DownloadFileDestination = { _, _ in
            return (fileUrl, [.removePreviousFile, .createIntermediateDirectories])
        }
        
        Alamofire.download(url, to:destination)
            .downloadProgress { (progress) in
                
                
           
                
            }
            .responseData { (data) in
                self.Data.remove(at: 0)
                
                self.downloadTableView.reloadData()
                self.startButton.isHidden = false
                self.pauseButton.isHidden = true
                self.resumeButton.isHidden = true
                
                
        }
    }
    
    func getSaveFileUrl(fileName: String) -> URL {
        let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let nameUrl = URL(string: fileName)
        let fileURL = documentsURL.appendingPathComponent((nameUrl?.lastPathComponent)!)
        NSLog(fileURL.absoluteString)
        return fileURL;
    }
    
}
