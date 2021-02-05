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
        
        let url = URL(string: "\(link)?__a=1")!
        print(url)
        URLSession.shared.dataTask(with: url) { data, response, error in
         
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
               request.addValue("shbid=1590; ig_did=89E2129E-01D0-4591-BCB5-5E5C0F60EC5A; mid=XueAfQAEAAGV9BoTho2japBsDEIc; shbts=1592230320.1490526; rur=FRC; ds_user_id=37343427796; sessionid=37343427796%3AYIsRBYxWPj3ka0%3A22; csrftoken=gyxRWTeXycGVLaYbK1u8nRLUIU40Er0J; urlgen=\"{\\\"45.152.180.252\\\": 9009}:1jl4RA:hPV29orZt5EkPbj3dV2i06ysS8A\"", forHTTPHeaderField: "Cookie")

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
    
     private static func getJsonPrivate(link: String, completion: @escaping (InstagramModel?) -> ()) {
    
        let privateUrl = link.replacingOccurrences(of: "https://www.", with: "https://i.")
        let url = URL(string: "\(privateUrl)?__a=1")
        let semaphore = DispatchSemaphore (value: 0)

        var request = URLRequest(url: url! ,timeoutInterval: Double.infinity)
        request.addValue("shbid=1590; ig_did=89E2129E-01D0-4591-BCB5-5E5C0F60EC5A; mid=XueAfQAEAAGV9BoTho2japBsDEIc; shbts=1592230320.1490526; rur=FRC; ds_user_id=37343427796; sessionid=37343427796%3AYIsRBYxWPj3ka0%3A22; csrftoken=gyxRWTeXycGVLaYbK1u8nRLUIU40Er0J; urlgen=\"{\\\"45.152.180.252\\\": 9009}:1jl4RA:hPV29orZt5EkPbj3dV2i06ysS8A\"", forHTTPHeaderField: "Cookie")

        request.httpMethod = "GET"

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
          guard let data2 = data else {
            print(String(describing: error))
            return
          }
            
            if  let instagramModel = try? JSONDecoder().decode(InstagramModel.self, from: data2) {
                         
                     completion(instagramModel)
                   } else {
                       
                     completion(nil)
                   }
            
       
        }
        semaphore.signal()
        task.resume()
        semaphore.wait()
    
    }
    private static func parseJson(_ json: InstagramModel, completion: @escaping ([URL]) -> ()) {
        var urls = [URL]()
        let count = json.graphql?.shortcodeMedia?.edgeSidecarToChildren?.edges
        
        count?.forEach({ (post) in
            if post.node?.isVideo == true {
                urls.append((post.node?.videoURL?.url!)!)
            } else {
                urls.append((post.node?.displayURL?.url)!)
            }
        })
    print(urls)
        completion(urls)
    }
}



