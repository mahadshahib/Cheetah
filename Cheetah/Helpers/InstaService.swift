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
    
    private static func getJson(_ link: String, completion: @escaping (InstagramResponse?) -> ()) {
        if let cookie = UserDefaults.standard.string(forKey: "cookie") {
            let url0 = URL(string: "\(link)?__a=1")!
            var request = URLRequest(url: url0 ,timeoutInterval: Double.infinity)
            request.addValue(cookie, forHTTPHeaderField: "Cookie")
            
            request.httpMethod = "GET"
            
            URLSession.shared.dataTask(with: request) { data, response, error in
                
                guard let data = data, error == nil else {
                    
                    return completion(nil)
                }
                
                if let InstagramResponse = try? JSONDecoder().decode(InstagramResponse.self, from: data) {
                    completion(InstagramResponse)
                    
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
                        let InstagramResponse = try! JSONDecoder().decode(InstagramResponse.self, from: data2)
                        
                        completion(InstagramResponse)
                        
                        
                    }
                    semaphore.signal()
                    task.resume()
                    semaphore.wait()
                }
            }.resume()
            
            
            
            
        }
    }
    
    private static func parseJson(_ json: InstagramResponse, completion: @escaping ([URL]) -> ()) {
       
        var urls = [URL]()
        if let item = json.items?.first {
            if let count = item.carouselMediaCount {
                if let medias = item.carouselMedia {
                    medias.forEach({ media in
                        if media.mediaType == 1 {
                            let urlString = media.imageVersions2?.candidates?.first?.url
                            urls.append(URL(string: urlString!)!)
                            
                        } else {
                            let urlString = media.videoVersions?.first?.url
                            urls.append(URL(string: urlString!)!)
                        }
                    })
                } else { print("THERE IS NO MEDIA")}
            } else {
                if item.mediaType == 1 {
                    let urlString = item.imageVersions2?.candidates?.first?.url
                    urls.append(URL(string: urlString!)!)
                    
                } else {
                    let urlString = item.videoVersions?.first?.url
                    urls.append(URL(string: urlString!)!)
                }
            }
            
        } else { print("THERE IS NO ITEMS")}
        
        
        
        
        completion(urls)
    }
}



