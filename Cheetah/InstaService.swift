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
    
    static func getMediaPost(with link: String, completion: @escaping (Post?) -> ()) {
        getJson(link) { json in
            guard let json = json else {
                return DispatchQueue.main.async {
                    completion(nil)
                }
            }
            parseJson(json) { post in
                DispatchQueue.main.async {
                    completion(post)
                }
            }
        }
    }
    
    private static func getJson(_ link: String, completion: @escaping (Json?) -> ()) {
        
        let url = URL(string: "\(link)?__a=1")!
        print(url)
        URLSession.shared.dataTask(with: url) { data, response, error in
         
            guard let data = data, error == nil else {
                
                return completion(nil)
            }
           
            if let json = (try? JSONSerialization.jsonObject(with: data)) as? Json {
              completion(json)
           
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
                   if let json = (try? JSONSerialization.jsonObject(with: data2)) as? [String:Any] {
                                print(json)
                            completion(json)
                          } else {
                              
                            completion(nil)
                          }
                   
              
               }
               semaphore.signal()
               task.resume()
               semaphore.wait()
            }
        }.resume()
        
        

        
        
    }
    
     private static func getJsonPrivate(link: String, completion: @escaping (Json?) -> ()) {
    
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
            if let json = (try? JSONSerialization.jsonObject(with: data2)) as? [String:Any] {
                         
                     completion(json)
                   } else {
                       
                     completion(nil)
                   }
            
       
        }
        semaphore.signal()
        task.resume()
        semaphore.wait()
    
    }
    private static func parseJson(_ json: Json, completion: @escaping (Post?) -> ()) {
        guard let graph = json["graphql"] as? Json,
            let media = graph["shortcode_media"] as? Json,
            let owner = media["owner"] as? Json else {
                return completion(nil)
        }
        
        guard let username = owner["username"] as? String,
            let avatarUrl = (owner["profile_pic_url"] as? String)?.url else {
                return completion(nil)
        }
        
        let user = User(username: username, avatarUrl: avatarUrl)
        
        URLSession.getImage(url: avatarUrl) { avatarImage in
            user.avatarImage = avatarImage
            
            guard let imageUrl = (media["display_url"] as? String)?.url else {
                return completion(nil)
            }
            
            URLSession.getImage(url: imageUrl) { image in
                guard let image = image else {
                    return completion(nil)
                }
                
                let videoUrl = (media["video_url"] as? String)?.url
                
                let post = Post(user: user, imageUrl: imageUrl, videoUrl: videoUrl)
                post.image = image
                
                completion(post)
            }
        }
    }
}

