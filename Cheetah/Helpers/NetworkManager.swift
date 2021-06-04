//
//  NetworkManager.swift
//  Cheetah
//
//  Created by Mamad Shahib on 3/12/1400 AP.
//  Copyright © 1400 AP Mamad Shahib. All rights reserved.
//

import UIKit
import CoreData

class DownloadManager : NSObject , URLSessionDataDelegate , URLSessionDelegate  {
    
    static let shared = DownloadManager()
    private var session: URLSession!
    let core = CoreDataStack()
    private override init() {
               super.init()
               
               let configuration = URLSessionConfiguration.default
        let queue = OperationQueue()
        queue.maxConcurrentOperationCount = 10
        session = URLSession(configuration: configuration, delegate: self, delegateQueue: queue)
           }
    
    func createTaskResume(remoteURL: URL? = nil) {
        if let remoteURL = remoteURL {
  
            
            let managedContext = core.managedContext
            
            //2
            let fetchRequest =
                NSFetchRequest<NSManagedObject>(entityName: "DL")
            
            //3
            do {
                
                
                
                
                let list = try managedContext.fetch(fetchRequest)
                if let object = list.filter({ $0.value(forKey: "remoteUrl") as! String == remoteURL.absoluteString }).first {
                    let dataPath = object.value(forKey: "resumeData") as! String
                    let count  = try FileManager.default.attributesOfItem(atPath: FileManager.default.DocumentDir().appendingPathComponent(dataPath).path)[.size]
                    print(count as! Int)
                    var request = URLRequest(url: remoteURL)
                    if count as! Int == 0 {
                        session.dataTask(with: request).resume()
                    } else {
                        request.setValue("bytes=\(count ?? 0)-", forHTTPHeaderField: "Range")
                        session.dataTask(with: request).resume()
                    }
                
                    
                }
                    
                
                
                
                
                
                
                
            } catch let error as NSError {
                print("Could not fetch. \(error), \(error.userInfo)")
            }
        }
        
    }
    
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
       
        let url = dataTask.originalRequest?.url
        let resumeDataUrl  = FileManager.default.DocumentDir().appendingPathComponent(url!.lastPathComponent).appendingPathExtension("cheetah")
            if FileManager.default.fileExists(atPath: resumeDataUrl.path) {
                let _:NSError?
                if let fileHandle =  FileHandle(forUpdatingAtPath: resumeDataUrl.path ) {
                        fileHandle.seekToEndOfFile()
                        fileHandle.write(data)
                        fileHandle.closeFile()
                    }
                    else {
                        print("Can't open fileHandle ")
                    }
            }
    }
    
    
    
    
    
}

