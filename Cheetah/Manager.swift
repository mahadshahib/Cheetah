//
//  Manager.swift
//  Cheetah
//
//  Created by Mamad Shahib on 6/30/1399 AP.
//  Copyright © 1399 AP Mamad Shahib. All rights reserved.
//

import Foundation

protocol ManagerDelegate {
    func didFinish(downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL)
    func progress(downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64, totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64)
    func didCompleteWithError(task: URLSessionTask , error : NSError , data : Data?)
    func stateDidChange(state : State)
    func sendData(data : Data)
}


class BackgroundDownloader: NSObject {
    
    private var downloadSession: URLSession!

    // MARK: - Singleton
    static let shared = BackgroundDownloader()
    var delegate : ManagerDelegate?
    var downloadTask : URLSessionDownloadTask?
    var resumeData : Data?
    var downloadURL : URL?
    var state : State = .normal
    // MARK: - Init

    private override init() {
        super.init()
        delegate?.stateDidChange(state: .normal)
        let configuration = URLSessionConfiguration.background(withIdentifier: "com.mahadshahib.cheeta.background")
        downloadSession = URLSession(configuration: configuration, delegate: self, delegateQueue: nil)
    }
    
    // Omitted methods
    // Omitted properties and methods

    func download(remoteURL: URL? = nil) {
         delegate?.stateDidChange(state: .waiting)
        
       if let remoteURL = remoteURL {
               downloadURL = remoteURL
               downloadTask = downloadSession.downloadTask(with: remoteURL)
               downloadTask?.resume()
       } else {
           resume()
        }

    }
//
//    func cancel() {
//        downloadTask?.cancel(byProducingResumeData: { (data) in
//            if let safeData = data {
//                self.resumeData = data
//            }
//        })
//    }
    func resume() {
        delegate?.stateDidChange(state: .waiting)
        downloadTask?.resume()
    }
    
    func suspend() {
        downloadSession.getAllTasks { (task) in
            task.forEach { (task) in
                task.suspend()
                self.delegate?.stateDidChange(state: .paused)
            }
        }
     
    }
    func cancel() {
        downloadTask?.cancel()
        resumeData = nil
        delegate?.stateDidChange(state: .canceled)
    }
    
    
    
}
// MARK: - URLSessionDelegate
extension BackgroundDownloader: URLSessionDelegate {
    
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        print("cccccccccccccc")
        if let error = error {
            print("cxxxxxxxxxxxxxxxxxx")
            let err = error as NSError

            delegate?.stateDidChange(state: .normal)
            if let resume = err.userInfo[NSURLSessionDownloadTaskResumeData] as? Data {
                print("eeeeeeeeeeeeeeee")
                        resumeData = resume
                        downloadTask = session.downloadTask(withResumeData: resume)
                        delegate?.stateDidChange(state: .waiting)
                        delegate?.didCompleteWithError(task: task, error: error as NSError, data: resume)
                
            }
            
        }
       
    }
}

// MARK: - URLSessionDownloadDelegate
extension BackgroundDownloader: URLSessionDownloadDelegate {

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        resumeData = nil
        delegate?.stateDidChange(state: .done)
      let fileName = downloadTask.response?.suggestedFilename
        let document = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
              if let name = fileName {
                      do {
                        print(document)
                        try FileManager.default.moveItem(at: location, to: document.appendingPathComponent(name))
                        }
                            
                        catch let error as NSError {
                          print(error.localizedDescription)
                            
                }

                  
              }
        delegate?.didFinish(downloadTask: downloadTask, didFinishDownloadingTo: location)
    }
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64, totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {
        delegate?.stateDidChange(state: .downloading)
        delegate?.progress(downloadTask: downloadTask, didWriteData: bytesWritten, totalBytesWritten: totalBytesWritten, totalBytesExpectedToWrite: totalBytesExpectedToWrite)
        print(totalBytesWritten)
        
    }
}

enum State {
    case downloading
    case waiting
    case done
    case normal
    case paused
    case canceled
}


