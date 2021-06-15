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
    init(with path:NSString) {
        filePath = path
        previewItemURL = FileManager.default.DocumentDir().appendingPathComponent(path.lastPathComponent)
        do {
            let attr = try FileManager.default.attributesOfItem(atPath: path as String)
            size = attr[.size] as! Int64
            type = attr[.type] as! String
            date = attr[.creationDate] as! Date
            name = path.lastPathComponent
            mimeType = path.pathExtension
            mimeName = UTI(filenameExtension: path.pathExtension)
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
    func getDocDirContent() -> [File]  {
        var contents = [File]()
        do {
            let content = try FileManager.default.contentsOfDirectory(atPath: FileManager.default.DocumentDir().path)
            content.forEach { file in
                let sandbox = File(with: FileManager.default.DocumentDir().appendingPathComponent(file).path as NSString)
                contents.append(sandbox)
            }
           
        } catch  {
            print(error.localizedDescription)
        }
        return contents
    }
    
}
