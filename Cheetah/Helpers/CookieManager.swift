//
//  CookieManager.swift
//  InstaSave
//
//  Created by Mamad Shahib on 2/14/1400 AP.
//  Copyright © 1400 AP Vladyslav Yakovlev. All rights reserved.
//

import Foundation

class CookieManager {
    init() {
        getCookie { str in
            print(str)
            UserDefaults.standard.setValue(str, forKey: "cookie")
        }
    }
    var cookie = "csrftoken=9C99Em2QM9YWABExm40zoOU5Tu9pVzhp; ds_user_id=47443156564; ig_did=D534B103-6328-4697-8B16-1B1AEA66DCC5;ig_nrcb=1; mid=YJA6cAAEAAHhaTiWjuPHqRUeF1za; rur=PRN; sessionid=47443156564%3AwaRuQUh0ZEZRkp%3A22"
    func getCookie(handler: @escaping((String   ) -> Void)) {
        let semaphore = DispatchSemaphore (value: 0)

        var request = URLRequest(url: URL(string: "https://cheetateam.ir/i.php")!,timeoutInterval: Double.infinity)
        request.httpMethod = "GET"

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
          guard let data = data else {
            print(String(describing: error))
            semaphore.signal()
            return
          }
         let string = String(data: data, encoding: .utf8)!
            handler(string)
          semaphore.signal()
        }

        task.resume()
        semaphore.wait()

    }
}
