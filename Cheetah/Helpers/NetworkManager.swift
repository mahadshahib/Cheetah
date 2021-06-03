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
    let session = URLSession(configuration: .default)
    
    func createTaskResume(remoteURL: URL? = nil) {
        if let remoteURL = remoteURL {
            // Write the current data to the temp file as it gets downloaded
            guard let appDelegate =
                    UIApplication.shared.delegate as? AppDelegate else {
                return
            }
            
            let managedContext =
                appDelegate.persistentContainer.viewContext
            
            //2
            let fetchRequest =
                NSFetchRequest<NSManagedObject>(entityName: "Download")
            
            //3
            do {
                let list = try managedContext.fetch(fetchRequest)
                if let object = list.filter({ $0.value(forKey: "remoteUrl") as! String == remoteURL.absoluteString }).first {
                    let dataPath = object.value(forKey: "resumeData") as! String
                    let count  = try FileManager.default.attributesOfItem(atPath: dataPath)[.size]
                    var request = URLRequest(url: remoteURL)
                    request.setValue("bytes=\(count)-", forHTTPHeaderField: "Range")
                    session.dataTask(with: request).resume()
                    
                    
                } else {
                    let request = URLRequest(url: remoteURL)
                    session.dataTask(with: request).resume()
                }
                
            } catch let error as NSError {
                print("Could not fetch. \(error), \(error.userInfo)")
            }
        }
        
    }
    
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        let url = dataTask.originalRequest?.url
        
        guard let appDelegate =
                UIApplication.shared.delegate as? AppDelegate else {
            return
        }
        
        let managedContext =
            appDelegate.persistentContainer.viewContext
        
        //2
        let fetchRequest =
            NSFetchRequest<NSManagedObject>(entityName: "Download")
        
        //3
        do {
            let list = try managedContext.fetch(fetchRequest)
            if let object = list.filter({ $0.value(forKey: "remoteUrl") as! String == url!.absoluteString }).first {
                
                if FileManager.default.fileExists(atPath: object.value(forKey: "resumeData") as! String) {
                    let err:NSError?
                    if let fileHandle = try? FileHandle(forUpdating: URL(string: object.value(forKey: "resumeData") as! String)! ) {
                        fileHandle.seekToEndOfFile()
                        fileHandle.write(data)
                        fileHandle.closeFile()
                    }
                    else {
                        print("Can't open fileHandle ")
                    }
                }
                
                
            }
        } catch {
            
        }
        
        
        
        
        
        
    }
    
    
    
    
}

