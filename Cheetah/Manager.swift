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
        func speedDelegate(speed : String , time : String , name : String )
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
        var state : State = .normal
        var expectedContentLength = 0
        var now = Date()
        var buffer = 0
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
            let configuration = URLSessionConfiguration.default
            downloadSession = URLSession(configuration: configuration, delegate: self, delegateQueue: nil)
            calculteSpeed()
            self.state = .waiting
            self.delegate?.stateDidChange(state: state)
            downloadURL = remoteURL
            if let remoteURL = remoteURL {
                let documentsURL = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false)
                let savedURL = documentsURL.appendingPathComponent(remoteURL.lastPathComponent)
                
                
                // Write the current data to the temp file as it gets downloaded
                if FileManager.default.fileExists(atPath: savedURL.appendingPathExtension("downloading").path) {
                    do {
                        let resumeData = try Data(contentsOf: savedURL.appendingPathExtension("downloading"))
                        let count = resumeData.count
                        var request = URLRequest(url: remoteURL)
                        request.setValue("bytes=\(count)-", forHTTPHeaderField: "Range")
                        buffer = 0
                        buffer += resumeData.count
                        downloadTask = downloadSession.dataTask(with: request)
                        downloadTask?.resume()
                    } catch  {
                        if let error = error as? NSError {
                            SCLAlertView().showError("Error \(error.code)", subTitle: error.localizedDescription)
                    }
                       
                    }
                } else {
                    downloadTask = downloadSession.dataTask(with: remoteURL)
                    downloadTask?.resume()
                    
                }
  
            } else {
                resume()
            }
            
        }
        
        func resume() {
            
            downloadTask?.resume()
            self.state = .waiting
            self.delegate?.stateDidChange(state: .waiting)
          
            calculteSpeed()
            
        }
        
        func suspend() {
            downloadTask?.suspend()
            self.state = .paused
            self.delegate?.stateDidChange(state: .paused)
            timer.invalidate()
            
        }
        func cancel() {
            downloadTask?.cancel()
            downloadSession.invalidateAndCancel()
            self.state = .normal
            self.delegate?.stateDidChange(state: .normal)
            timer.invalidate()
            
        }
        
        
        
        
        
        func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
         
            let documentsURL = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false)
            DispatchQueue.main.async { [self] in
                timer.invalidate()
           
                if let error = error {
                    print("download failed:", error.localizedDescription)
                } else
                {
                    print("finished download:")
                    do {
            
                        if task.response?.suggestedFilename != "videoplayback" {
                            let savedURL = documentsURL.appendingPathComponent(task.originalRequest?.url?.lastPathComponent ?? "")
                            var finalSavedURL = documentsURL.appendingPathComponent((task.response?.suggestedFilename!)!)
                            var count = 1
                            while FileManager.default.fileExists(atPath: finalSavedURL.path) {
                                finalSavedURL = documentsURL.appendingPathComponent("\(count)\(task.response?.suggestedFilename! ?? "")")
                                count = count + 1
                            }
                                
                            
                            
                            try FileManager.default.moveItem(at: savedURL.appendingPathExtension("downloading") , to: finalSavedURL)
                            self.state = .done
                            self.delegate?.stateDidChange(state: state)
                            buffer = 0
                            // remove the empty file file.download
                        } else {
                            if let ext = UserDefaults.standard.string(forKey: task.originalRequest?.url?.absoluteString ?? "") {
                                let savedURL = documentsURL.appendingPathComponent(task.originalRequest?.url?.lastPathComponent ?? "")
                                try FileManager.default.moveItem(at: savedURL.appendingPathExtension("downloading") , to: savedURL.appendingPathExtension(ext))
                                UserDefaults.standard.set(nil, forKey: task.originalRequest?.url?.absoluteString ?? "")
                                self.state = .done
                                self.delegate?.stateDidChange(state: state)
                                buffer = 0
                            }
                            
                        }
                    }
                    catch {
                        if let error = error as? NSError {
                            let savedURL = documentsURL.appendingPathComponent(task.originalRequest?.url?.lastPathComponent ?? "")
                                                                               
                            SCLAlertView().showError("Error \(error.code)", subTitle: error.localizedDescription)
                            try! FileManager.default.removeItem(at: savedURL.appendingPathExtension("downloading"))
                        
                    }
                    }
                }
            }
            
        }
        
        
        
        
        func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse, completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
           
            expectedContentLength = Int(response.expectedContentLength) + buffer
      
            completionHandler(.allow)
            
        }
        func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
            self.state = .downloading
            self.delegate?.stateDidChange(state: state)
           
            buffer += data.count
            let remainSize = buffer
            let readableRemainingSize = "\(Units(bytes: Int64(remainSize)).getReadableUnit())/\(Units(bytes: Int64(expectedContentLength)).getReadableUnit())"
            let progress = Double(buffer) / Double(expectedContentLength)
            let percentage = Double(round(100*progress)/100)
            
            self.delegate?.progressDelegate(progres: percentage, size: readableRemainingSize)
            
            do {
                // save the data to the temp download file
                let documentsURL = try FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false)
                let savedURL = documentsURL.appendingPathComponent("\( dataTask.originalRequest?.url?.lastPathComponent ?? "")")
                
                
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
                if let error = error as? NSError {
                    SCLAlertView().showError("Error \(error.code)", subTitle: error.localizedDescription)
            }
            }
        }
        
        func calculteSpeed() {
            var preDownloadedBytes = 0
            timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true, block: { [self] (timer) in
                                            if let _ = downloadTask {
                                                
                                                let pre = preDownloadedBytes
                                                let now = buffer
                                                let speed = now - pre
                                                preDownloadedBytes = now
                                                let remainSize = expectedContentLength - buffer
                                                if speed != 0 {
                                                let remaingTime = remainSize / speed
                                                let hours = Int(remaingTime) / 3600
                                                let minutes = Int(remaingTime) / 60 % 60
                                                let seconds = Int(remaingTime) % 60
                                                
                                                let remaingTimeString = String(format:"%02i:%02i:%02i", hours, minutes, seconds)
                                                let speedString = Units(bytes: Int64(speed)).getReadableUnit()
                                                    self.delegate?.speedDelegate(speed: speedString, time: remaingTimeString, name: (downloadTask?.response?.suggestedFilename ?? downloadURL?.lastPathComponent) ?? "")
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


