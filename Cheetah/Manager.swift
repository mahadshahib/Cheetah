    //
    //  Manager.swift
    //  Cheetah
    //
    //  Created by Mamad Shahib on 6/30/1399 AP.
    //  Copyright © 1399 AP Mamad Shahib. All rights reserved.
    //

    import Foundation
    import SCLAlertView
    protocol ManagerDelegate {
        func progressDelegate(progres: Double , size: String )
        func speedDelegate(speed : String , time : String )
        func stateDidChange(state : State)
    }


    class BackgroundDownloader: NSObject , URLSessionDataDelegate , URLSessionDelegate {
        
        private var downloadSession: URLSession!
        
        // MARK: - Singleton
        static let shared = BackgroundDownloader()
        var delegate : ManagerDelegate?
        var downloadTask : URLSessionDataTask?
        var resumeData : Data?
        var downloadURL : URL?
        var state : State = .paused
        var expectedContentLength = 0
        var now = Date()
        var buffer:NSMutableData = NSMutableData()
        var timer = Timer()
        // MARK: - Init
        
        private override init() {
            super.init()
            
            let configuration = URLSessionConfiguration.default
            downloadSession = URLSession(configuration: configuration, delegate: self, delegateQueue: nil)
        }
        
        // Omitted methods
        // Omitted properties and methods
        
        func download(remoteURL: URL? = nil) {
            calculteSpeed()
            
            if let remoteURL = remoteURL {
                downloadURL = remoteURL
                downloadTask = downloadSession.dataTask(with: remoteURL)
                downloadTask?.resume()
                
            } else {
                resume()
            }
            
        }
        
        func resume() {
            
            downloadTask?.resume()
        }
        
        func suspend() {
            downloadTask?.suspend()
            
        }
        func cancel() {
            downloadTask?.cancel()
            
        }
        
        
        
        
        
        func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
            DispatchQueue.main.async { [self] in
                timer.invalidate()
                if let error = error {
                    print("download failed:", error.localizedDescription)
                } else
                {
                    print("finished download:")
                    do {
                        //download complete, rename the .downloading file to the correct file name
                        let documentsURL = try FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false)
                        if task.response?.suggestedFilename != "videoplayback" {
                            let savedURL = documentsURL.appendingPathComponent((task.response?.suggestedFilename!)!)
                            
                            try FileManager.default.moveItem(at: savedURL.appendingPathExtension("downloading") , to: savedURL)
                            // remove the empty file file.download
                        } else {
                            if let ext = UserDefaults.standard.string(forKey: task.originalRequest?.url?.absoluteString ?? "") {
                                let savedURL = documentsURL.appendingPathComponent((task.response?.suggestedFilename!)!)
                                try FileManager.default.moveItem(at: savedURL.appendingPathExtension("downloading") , to: savedURL.appendingPathExtension(ext))
                                UserDefaults.standard.set(nil, forKey: task.originalRequest?.url?.absoluteString ?? "")
                            }
                        }
                    }
                    catch {
                        print(error.localizedDescription)
                    }
                }
            }
            
        }
        
        
        
        
        func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse, completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
            expectedContentLength = Int(response.expectedContentLength)
            
            completionHandler(.allow)
            
        }
        func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
            
            buffer.append(data)
            let remainSize = buffer.length
            let readableRemainingSize = "\(Units(bytes: Int64(remainSize)).getReadableUnit())/\(Units(bytes: Int64(expectedContentLength)).getReadableUnit())"
            let progress = Double(buffer.length) / Double(expectedContentLength)
            let percentage = Double(round(100*progress)/100)
            
            self.delegate?.progressDelegate(progres: percentage, size: readableRemainingSize)
            
            do {
                // save the data to the temp download file
                let documentsURL = try FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false)
                let savedURL = documentsURL.appendingPathComponent((dataTask.response?.suggestedFilename!)!)
                
                
                // Write the current data to the temp file as it gets downloaded
                if FileManager.default.fileExists(atPath: savedURL.appendingPathExtension("downloading").path) {
                    let err:NSError?
                    if let fileHandle = try? FileHandle(forUpdating: savedURL.appendingPathExtension("downloading")) {
                        fileHandle.seekToEndOfFile()
                        fileHandle.write(data)
                        fileHandle.closeFile()
                    }
                    else {
                        print("Can't open fileHandle ")
                    }
                }
                else {
                    FileManager.default.createFile(atPath: savedURL.appendingPathExtension("downloading").path, contents: data, attributes: nil)
                    print("created")
                }
                
                
            }
            catch {
                print(error.localizedDescription)
            }
        }
        
        func calculteSpeed() {
            var preDownloadedBytes = 0
            timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true, block: { [self] (timer) in
                                            if let _ = downloadTask {
                                                
                                                let pre = preDownloadedBytes
                                                let now = buffer.length
                                                let speed = now - pre
                                                preDownloadedBytes = now
                                                let remainSize = expectedContentLength - buffer.length
                                                if speed != 0 {
                                                let remaingTime = remainSize / speed
                                                let hours = Int(remaingTime) / 3600
                                                let minutes = Int(remaingTime) / 60 % 60
                                                let seconds = Int(remaingTime) % 60
                                                
                                                let remaingTimeString = String(format:"%02i:%02i:%02i", hours, minutes, seconds)
                                                let speedString = Units(bytes: Int64(speed)).getReadableUnit()
                                                self.delegate?.speedDelegate(speed: speedString, time: remaingTimeString)
                                                }
                                                
                                            }})
            
        }
        
        
    }

    enum State {
        case downloading
        case done
        case paused
        case normal
        case canceled
        case waiting
    }


