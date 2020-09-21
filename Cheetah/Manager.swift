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
}


class BackgroundDownloader: NSObject {
    
    private var downloadSession: URLSession!

    // MARK: - Singleton
    static let shared = BackgroundDownloader()
    var delegate : ManagerDelegate?
    var downloadTask : URLSessionDownloadTask?
    var documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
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

    func download(remoteURL: URL, filePathURL: URL) {
        delegate?.stateDidChange(state: .waiting)
        documentsURL = remoteURL
        downloadTask = downloadSession.downloadTask(with: remoteURL)
        downloadTask?.resume()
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
        if let resumeData = resumeData {
            downloadTask = downloadSession.downloadTask(withResumeData: resumeData)
            downloadTask?.resume()
        } else {
            if let downloadURL = downloadURL {
            downloadTask = downloadSession.downloadTask(with: downloadURL)
            downloadTask?.resume()
            }}
    }
    
    func suspend() {
        downloadTask?.suspend()
        delegate?.stateDidChange(state: .paused)
    }
    
    
}
// MARK: - URLSessionDelegate
extension BackgroundDownloader: URLSessionDelegate {
    
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        print("xxxxxxxxxxxxxxxxxx")
        
        if let error = error {
            let err = error as NSError
            if let resume = err.userInfo[NSURLSessionDownloadTaskResumeData] as? Data {
                if err.code == -999 {
                    print("canceled")
                    delegate?.stateDidChange(state: .normal)
                } else {
                    if state == .paused {
                        downloadURL = task.originalRequest?.url
                        resumeData = resume
                        delegate?.stateDidChange(state: .paused)
                    } else {
                        downloadTask = downloadSession.downloadTask(withResumeData: resume)
                        task.resume()
                        delegate?.stateDidChange(state: .waiting)
                    }
                }
            }
            
        }
        
    }
}

// MARK: - URLSessionDownloadDelegate
extension BackgroundDownloader: URLSessionDownloadDelegate {

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        delegate?.stateDidChange(state: .done)
        do {
            try FileManager.default.moveItem(at: location, to: documentsURL!.appendingPathComponent(downloadTask.response?.suggestedFilename ?? ""))

           
        } catch {
            print("error1")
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
}


