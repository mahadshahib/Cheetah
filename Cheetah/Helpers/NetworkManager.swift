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
    let core = CoreDataStack.shared
    var settings  = Settings()
    private override init() {
        super.init()
        
        let configuration = URLSessionConfiguration.default
        let queue = OperationQueue()
        queue.maxConcurrentOperationCount = 10
            let data = KeyChain.load(key: "settings")
            let decoder = JSONDecoder()
            if let decoded = try? decoder.decode(Settings.self, from: data!) {
             settings = decoded
            }
        
        session = URLSession(configuration: configuration, delegate: self, delegateQueue: queue)
        
    }
    
    
    func handleDownload(remoteURL: URL) {
        session.getAllTasks { tasks in
            if let task = tasks.filter({ $0.originalRequest?.url == remoteURL }).first {
                task.cancel()
            } else {
                self.createTaskResume(remoteURL: remoteURL)
            }
        }
    }
    func handleDelete(remoteURL: URL) {
        session.getAllTasks { [self] tasks in
            if let task = tasks.filter({ $0.originalRequest?.url == remoteURL }).first {
                task.cancel()
            }
        }
        do {
            let managedContext = core.objectContext
            let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "DL")
            let list = try managedContext.fetch(fetchRequest)
            if let object = list.filter({ $0.value(forKey: "remoteUrl") as? String == remoteURL.absoluteString }).first {
         
                try FileManager.default.removeItem(at: FileManager.default.DownloadDir().appendingPathComponent(object.value(forKey: "resumeData") as! String))
            }
            
        } catch {
            let err = error as! NSError
            print(err.code)
        }
        
        do {
            let managedContext = core.objectContext
            let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "DL")
            let list = try managedContext.fetch(fetchRequest)
            if let object = list.filter({ $0.value(forKey: "remoteUrl") as? String == remoteURL.absoluteString }).first {
         
                managedContext.delete(object)
                try managedContext.save()
            }
            
        } catch {
            let err = error as! NSError
            print(err.code)
        }
        
        
    }
    
    
    func createTaskResume(remoteURL: URL? = nil) {
        if let remoteURL = remoteURL {
            
            
            let managedContext = core.objectContext
            
            //2
            let fetchRequest =
                NSFetchRequest<NSManagedObject>(entityName: "DL")
            //3
            do {
                let list = try managedContext.fetch(fetchRequest)
                if let object = list.filter({ $0.value(forKey: "remoteUrl") as! String == remoteURL.absoluteString }).first {
                    let dataPath = object.value(forKey: "resumeData") as! String
                    let count  = try FileManager.default.attributesOfItem(atPath: FileManager.default.DownloadDir().appendingPathComponent(dataPath).path)[.size]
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
    
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse, completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
        
        let managedContext = core.objectContext
        
        let fetchRequest =
            NSFetchRequest<NSManagedObject>(entityName: "DL")
        //3
        do {
            let list = try managedContext.fetch(fetchRequest)
            if let object = list.filter({ $0.value(forKey: "remoteUrl") as! String == dataTask.originalRequest?.url?.absoluteString }).first {
                let dataPath = object.value(forKey: "resumeData") as! String
                let count  = try FileManager.default.attributesOfItem(atPath: FileManager.default.DownloadDir().appendingPathComponent(dataPath).path)[.size]
                let size = count as! Int64 + response.expectedContentLength
                let name = response.suggestedFilename
                object.setValue(name, forKey: "name")
                object.setValue(size, forKey: "size")
                object.setValue(true, forKey: "isDownloading")
                object.setValue(count, forKey: "resumeDataCount")
                try managedContext.save()
                managedContext.refreshAllObjects()
                
            }
        } catch let error as NSError {
            print("Could not fetch. \(error), \(error.userInfo)")
        }
        
        
        DispatchQueue.global(qos: .background).async {
           let timer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(self.timerUpdate(timer:)), userInfo: dataTask.originalRequest?.url, repeats: true)
            let runLoop = RunLoop.current
            runLoop.add(timer, forMode: .default)
               runLoop.run()
            
        }
        completionHandler(.allow)
        
    }
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        
        do {
            let managedContext = core.objectContext
            let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "DL")
            let list = try managedContext.fetch(fetchRequest)
            if let object = list.filter({ $0.value(forKey: "remoteUrl") as? String == dataTask.originalRequest?.url?.absoluteString }).first {
                let dataPath = object.value(forKey: "resumeData") as! String
                
                let resumeDataUrl  = FileManager.default.DownloadDir().appendingPathComponent(dataPath)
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
        } catch {
            
        }
    }
    
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        let managedContext = core.objectContext
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "DL")
        let list = try! managedContext.fetch(fetchRequest)
        if let object = list.filter({ $0.value(forKey: "remoteUrl") as? String == task.originalRequest?.url?.absoluteString }).first {
            do {
                if let error = error as? NSError {
                    object.setValue(false, forKey: "isDownloading")
                    object.setValue(error.localizedDescription, forKey: "time")
                    object.setValue(0, forKey: "speed")
                    try managedContext.save()
                   
                } else {
                    let dataPath = object.value(forKey: "resumeData") as! String
                    
                    let resumeDataUrl  = FileManager.default.DownloadDir().appendingPathComponent(dataPath)
                    if FileManager.default.fileExists(atPath: resumeDataUrl.path) {
                        let finalPath = resumeDataUrl.deletingPathExtension().lastPathComponent
                        try FileManager.default.moveItem(at: resumeDataUrl, to: FileManager.default.DocumentDir().appendingPathComponent(task.response?.suggestedFilename ?? finalPath))
                        
                        managedContext.delete(object)
                        try managedContext.save()
                        if settings.queueDownloads == true {
                            let list2 = try! managedContext.fetch(fetchRequest)
                        if let object = list2.first {
                            if let url = object.value(forKey: "remoteUrl") as? String {
                                self.handleDownload(remoteURL: URL(string: url)!)
                            }
                        }
                        }
                    }
                }
             
            }
            catch {
                let error = error as! NSError
                print(error.code)
                switch error.code {
                case 516: //FileAlreadyExist
                    let dataPath = object.value(forKey: "resumeData") as! String
                    
                    let resumeDataUrl  = FileManager.default.DownloadDir().appendingPathComponent(dataPath)
                    if FileManager.default.fileExists(atPath: resumeDataUrl.path) {
                        do {
                            let finalPath = resumeDataUrl.deletingPathExtension().lastPathComponent
                            let name = "\(arc4random())\(task.response?.suggestedFilename ?? finalPath)"
                            try FileManager.default.moveItem(at: resumeDataUrl, to: FileManager.default.DocumentDir().appendingPathComponent(name))
                            
                            managedContext.delete(object)
                            try managedContext.save()
                        } catch {}
                    }
                    
                default:
                    print(error.localizedDescription)
                }
            }
            
        }
        
    }
    
    
    
    @objc func timerUpdate(timer:Timer) {
        DispatchQueue.global(qos: .background).async { [self] in
          
        if let url = timer.userInfo as? URL {
            let managedContext = core.objectContext
            
            let fetchRequest =
                NSFetchRequest<NSManagedObject>(entityName: "DL")
            //3
            do {
                let list = try managedContext.fetch(fetchRequest)
                if let object = list.filter({ $0.value(forKey: "remoteUrl") as! String == url.absoluteString }).first {
                    let dataPath = object.value(forKey: "resumeData") as! String
                    let isDownloading = object.value(forKey: "isDownloading") as! Bool
                    if isDownloading {
                        let size = object.value(forKey: "size") as! Int64
                        let count  = try FileManager.default.attributesOfItem(atPath: FileManager.default.DownloadDir().appendingPathComponent(dataPath).path)[.size] as! Int64
                        let resumeDataSize = object.value(forKey: "resumeDataCount") as! Int64
                        var speed = count - resumeDataSize
                        let progress = (Double(count)/Double(size))*100
                        if speed == 0 {
                            speed = 200
                        }
                        let remainSize = size - count
                        
                        let remaingTime = Double(remainSize) / Double(speed)
                        let hours = Int(remaingTime) / 3600
                        let minutes = Int(remaingTime) / 60 % 60
                        let seconds = Int(remaingTime) % 60
                        let remaingTimeString = String(format:"%02i:%02i:%02i", hours, minutes, seconds)
                   
                        object.setValue(speed, forKey: "speed")
                        object.setValue(count, forKey: "resumeDataCount")
                        object.setValue(progress, forKey: "progress")
                        object.setValue(remaingTimeString, forKey: "time")
                       
                        try managedContext.save()
                        
                    } else {
                        timer.invalidate()
                    }
                    
                    
                    
                    
                    
                    
                    try managedContext.save()
                    managedContext.refreshAllObjects()
                    
                    
                } else {
                    timer.invalidate()
                }
            } catch let error as NSError {
                print("Could not fetch. \(error), \(error.userInfo)")
            }
        }
    }
    }
    
    
    
    
}

