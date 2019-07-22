//
//  ExtractTableViewController.swift
//  Cheetah
//
//  Created by Mamad Shahib on 7/29/1397 AP.
//  Copyright © 1397 AP Mamad Shahib. All rights reserved.
//

import UIKit

class ExtractTableViewController: UITableViewController {
    
    var rjArray : [NSString] = UserDefaults.standard.array(forKey: "rjArray") as! [NSString]
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.reloadData()
        print(rjArray)
        // Uncomment the following line to preserve selection between presentations
        // self.clearsSelectionOnViewWillAppear = false

        // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
        // self.navigationItem.rightBarButtonItem = self.editButtonItem
    }
    override func viewDidDisappear(_ animated: Bool) {
        let emptyArray : Array = [String]()
        print("raftttt")
        UserDefaults.standard.set(emptyArray, forKey: "rjArray")
    }

    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        // #warning Incomplete implementation, return the number of sections
        return 1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // #warning Incomplete implementation, return the number of rows
        return rjArray.count
    }

    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "reuseIdentifier", for: indexPath)
        let name = rjArray[indexPath.row].deletingPathExtension as NSString
       cell.textLabel?.text = name.lastPathComponent
        // Configure the cell...
        return cell
    }
    

    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
         NotificationCenter.default.post(name: NSNotification.Name(rawValue: "load"), object: nil)
         UserDefaults.standard.set(rjArray[indexPath.row], forKey: "link")
        
    }
   
    
    
}
