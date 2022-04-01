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
        getJson(link) { oldApi,newApi  in
            if let newApi = newApi {
                     parseNewJson(newApi) { urls in
                         DispatchQueue.main.async {
                             completion(urls)
                         }
                     }
            } else  if let oldApi = oldApi {
                parseOldJson(oldApi) { urls in
                    DispatchQueue.main.async {
                        completion(urls)
                    }
                }
            } else {
                DispatchQueue.main.async {
                    completion(nil)
                }
              
            }
            
        }
    }
    //instagramModel is the old api
    private static func getJson(_ link: String, completion: @escaping (InstagramModel?,InstagramResponse?) -> ()) {
        if let cookie = UserDefaults.standard.string(forKey: "cookie") {
        let url0 = URL(string: "\(link)?__a=1")!
        var request = URLRequest(url: url0 ,timeoutInterval: Double.infinity)
        request.addValue(cookie, forHTTPHeaderField: "Cookie")

        request.httpMethod = "GET"

        URLSession.shared.dataTask(with: request) { data, response, error in
         
            guard let data = data, error == nil else {
                return completion(nil, nil)
            }
            print(String(data: data, encoding: .utf8))
            do {
                let graphqlJson = try JSONDecoder().decode(InstagramModel.self, from: data)
                completion(graphqlJson,nil)
                print("Json Decoded from graphql api succesfully")
            } catch {
                print("there is no graphql avalible trying items api \(error.localizedDescription) ")
                do {
                    let itemsJson = try JSONDecoder().decode(InstagramResponse.self, from: data)
                    completion(nil,itemsJson)
                    print("Json Decoded from items api succesfully")
                } catch  {
                    print("both apis not avaliable \(error.localizedDescription) ")
                    completion(nil,nil)
                }
            }
        
           
        }.resume()
        
        

        
    }
    }
    
    // MARK: - parse new items json model
    private static func parseNewJson(_ json: InstagramResponse, completion: @escaping ([URL]) -> ()) {
       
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
    
    // MARK: - parse old graphql json model
    private static func parseOldJson(_ json: InstagramModel, completion: @escaping ([URL]) -> ()) {
        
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


