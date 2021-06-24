//
//  AddLinksFromSiriViewController.swift
//  Cheetah
//
//  Created by Mamad Shahib on 4/2/1400 AP.
//  Copyright © 1400 AP Mamad Shahib. All rights reserved.
//

import UIKit

class AddLinksFromSiriViewController: UIViewController , UITableViewDelegate , UITableViewDataSource{
    

    

    @IBOutlet weak var addButton: UIButton!
    @IBOutlet weak var tableView: UITableView!
    var urls : [URL]! 
    override func viewDidLoad() {
        super.viewDidLoad()
        addButton.makeRound()
        addButton.backgroundColor = ColorCompatibility.gradMid
        tableView.allowsMultipleSelection = true
        
        // Do any additional setup after loading the view.
    }
    

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */
    @IBAction func buttonTapped(_ sender: Any) {
        var sandboxUrls = [URL]()
        let indexes = tableView.indexPathsForSelectedRows
        indexes?.forEach {index in
            let url = urls[index.row]
            sandboxUrls.append(url)
        }
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "siriAddLink"), object: nil, userInfo: ["urls":sandboxUrls])
        self.dismiss(animated: true, completion: nil)
            
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return urls.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "siriCell", for: indexPath)
        cell.selectionStyle = .default
        cell.textLabel?.text = urls[indexPath.row].absoluteString
        cell.textLabel?.numberOfLines = 0
        let backgroundView = UIView()
        backgroundView.backgroundColor = ColorCompatibility.gradMid.withAlphaComponent(0.5)
        cell.selectedBackgroundView = backgroundView
        return cell
    }
    
    
}
