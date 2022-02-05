//
//  FileModel.swift
//  Cheetah
//
//  Created by Mamad Shahib on 3/23/1400 AP.
//  Copyright © 1400 AP Mamad Shahib. All rights reserved.
//

import UIKit
import QuickLook


class File : NSObject , QLPreviewItem {
    var previewItemURL: URL?
    
    var filePath : NSString!
    var size : Int64 = 0
    var type : String = ""
    var date : Date?
    var isDirectory = false
    var name = ""
    var mimeType : String?
    var mimeName : UTI?
    init(with path:String) {
        filePath = path as NSString
        previewItemURL = FileManager.default.DocumentDir().appendingPathComponent(path)
        do {
            let attr = try FileManager.default.attributesOfItem(atPath: previewItemURL!.path)
            size = attr[.size] as! Int64
            type = attr[.type] as! String
            date = attr[.creationDate] as! Date
            name = previewItemURL!.lastPathComponent
            mimeType = previewItemURL!.pathExtension
            mimeName = UTI(filenameExtension: previewItemURL!.pathExtension)
            if type == "NSFileTypeDirectory" {
                isDirectory = true
                size = 0
            }
            print(isDirectory)
        } catch  {
            print(error.localizedDescription)
        }
        
        
    }
}
extension FileManager {
    func getDirContent(_ dir:String? = nil) -> [File]  {
            let data = KeyChain.load(key: "settings")
            let decoder = JSONDecoder()
             let decoded = try! decoder.decode(Settings.self, from: data!)
        var contents = [File]()
        let fileManager = FileManager.default
        var isDir : ObjCBool = false
        var fullPath = FileManager.default.DocumentDir()
        if dir != nil {
            fullPath = fullPath.appendingPathComponent(dir!)
        }
        if fileManager.fileExists(atPath: fullPath.path, isDirectory:&isDir) {
            if isDir.boolValue {
                // file exists and is a directory
                do {
                    let content = try FileManager.default.contentsOfDirectory(atPath: fullPath.path)
                    content.forEach { file in
                        if dir == nil {
                        let sandbox = File(with: file)
                        contents.append(sandbox)
                        } else {
                            let sandbox = File(with: ("\(dir!)/\(file)"))
                            contents.append(sandbox)
                        }
                    }
                    print(decoded.SortBy)
                    switch decoded.SortBy {
                    case Sort.name.rawValue :
                        contents.sort {
                            $0.name < $1.name
                        }
                    case Sort.size.rawValue :
                        contents.sort {
                            $0.size > $1.size
                        }
                    default:
                        contents.sort {
                            $0.date ?? Date() > $1.date ?? Date()
                        }
                    }
                } catch  {
                    print(error.localizedDescription)
                }
            } else {
                // file exists and is not a directory
            }
        } else {
            // file does not exist
        }
        return contents
        
        
    }
    
}

