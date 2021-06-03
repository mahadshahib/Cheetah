//
//  InstaService.swift
//  InstaSave
//
//  Created by Vladyslav Yakovlev on 3/1/19.
//  Copyright © 2019 Vladyslav Yakovlev. All rights reserved.
//

import UIKit

final class InstaService {
    
    static func checkLink(_ link: String) -> String? {
        let regex = try! NSRegularExpression(pattern: "^https://(www.)?instagram.com/.*/", options: .caseInsensitive)
        let matches = regex.matches(in: link, options: [], range: NSMakeRange(0, link.count))
        guard !matches.isEmpty else {
            return nil
        }
        if let activeLink = link.components(separatedBy: "?").first {
            return activeLink
        } else {
            return nil
        }
    
    }
    
    static func getMediaPost(with link: String, completion: @escaping ([URL]?) -> ()) {
        getJson(link) { json in
            guard let json = json else {
                return DispatchQueue.main.async {
                    completion(nil)
                }
            }
            parseJson(json) { (urls) in
                DispatchQueue.main.async {
                 completion(urls)
                }
            }
                
            
        }
    }
    
    private static func getJson(_ link: String, completion: @escaping (InstagramModel?) -> ()) {
        if let cookie = UserDefaults.standard.string(forKey: "cookie") {
        let url0 = URL(string: "\(link)?__a=1")!
        var request = URLRequest(url: url0 ,timeoutInterval: Double.infinity)
        request.addValue(cookie, forHTTPHeaderField: "Cookie")

        request.httpMethod = "GET"

        URLSession.shared.dataTask(with: request) { data, response, error in
         
            guard let data = data, error == nil else {
                
                return completion(nil)
            }
        
            if let instagramModel = try? JSONDecoder().decode(InstagramModel.self, from: data) {
              completion(instagramModel)
           
            } else {
                print("here")
               let privateUrl = link.replacingOccurrences(of: "https://www.", with: "https://i.")
               let url = URL(string: "\(privateUrl)?__a=1")
               let semaphore = DispatchSemaphore (value: 0)

               var request = URLRequest(url: url! ,timeoutInterval: Double.infinity)
                request.addValue(cookie, forHTTPHeaderField: "Cookie")

               request.httpMethod = "GET"

               let task = URLSession.shared.dataTask(with: request) { data, response, error in
                 guard let data2 = data else {
                   print(String(describing: error))
                   return
                 }
                  let instagramModel = try! JSONDecoder().decode(InstagramModel.self, from: data2) 
                             
                         completion(instagramModel)
                       
              
               }
               semaphore.signal()
               task.resume()
               semaphore.wait()
            }
        }.resume()
        
        

        
    }
    }
    
    private static func parseJson(_ json: InstagramModel, completion: @escaping ([URL]) -> ()) {
        
        var urls = [URL]()

        let count = json.graphql?.shortcodeMedia?.edgeSidecarToChildren?.edges
        let videoUrl = json.graphql?.shortcodeMedia?.videoURL

        if count == nil && videoUrl != nil {
            urls.append((json.graphql?.shortcodeMedia?.videoURL?.url)!)
        } else if count == nil && videoUrl == nil {
            urls.append((json.graphql?.shortcodeMedia?.displayURL?.url)!)
        } else if count != nil {
            count?.forEach({ (post) in
                if post.node?.videoURL != nil {
                    urls.append((post.node?.videoURL?.url!)!)
                } else {
                    urls.append((post.node?.displayURL?.url)!)
                }
            })
        }



        completion(urls)
    }
}



