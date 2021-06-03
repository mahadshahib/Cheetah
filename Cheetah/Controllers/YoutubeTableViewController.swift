//
//  TableViewController.swift
//  Cheetah
//
//  Created by Mamad Shahib on 8/29/1397 AP.
//  Copyright © 1397 AP Mamad Shahib. All rights reserved.
//

import UIKit

class TableViewController: UITableViewController {


    var dataModel : YouTube?
    var items = [Format]()
    
  
    
    override func viewDidLoad() {
        super.viewDidLoad()
    
        dataModel?.formats?.forEach({ (format) in
            if format.filesize != nil {
                items.append(format)
                
            }
        })
        print(items)
        tableView.reloadData()
        self.view.backgroundColor = ColorCompatibility.secondarySystemBackground
        self.tableView.backgroundColor = ColorCompatibility.secondarySystemBackground
        
        // Uncomment the following line to preserve selection between presentations
        // self.clearsSelectionOnViewWillAppear = false
       
        // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
        // self.navigationItem.rightBarButtonItem = self.editButtonItem
    }

    
    // MARK: - Table view data source
    
    override func numberOfSections(in tableView: UITableView) -> Int {
        // #warning Incomplete implementation, return the number of sections
        return 3
    }
    
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // #warning Incomplete implementation, return the number of rows
        switch section {
        case 0:
           return 1
        case 1:
            return 1
        default:
           return items.count
        }
    }
    
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell2", for: indexPath)
   
        switch indexPath.section {
        case 0:
            cell.textLabel?.numberOfLines = 1
            cell.textLabel?.text = "Use VPN for YouTube Download"
            cell.textLabel?.textColor = .systemRed
        case 1:
            cell.textLabel?.numberOfLines = 2
              cell.textLabel?.text = dataModel?.title ?? ""
       cell.textLabel?.textColor = ColorCompatibility.label
        default:
            let fileSize = items[indexPath.row].filesize
        let readableFileSize = Units(bytes: fileSize ?? 0).getReadableUnit()
        print(readableFileSize)
            cell.textLabel?.text = "\(items[indexPath.row].format ?? "") - \(readableFileSize) - \(items[indexPath.row].ext ?? "")"
            cell.textLabel?.textColor = .systemGreen
        }
  
         cell.textLabel?.textAlignment = .center
        

        // Configure the cell...
               return cell
 
    }
    


    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.row >= 2 {
            if let url = items[indexPath.row - 1].url {
            let link:[String: String] = ["link": url]
                UserDefaults.standard.set(items[indexPath.row - 1].ext, forKey: url)
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "youtube"), object: nil, userInfo: link)
            } }
        tableView.deselectRow(at: indexPath, animated: true)
    }
    

    
    /*
     // Override to support conditional editing of the table view.
     override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
     // Return false if you do not want the specified item to be editable.
     return true
     }
     */
    
    /*
     // Override to support editing the table view.
     override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCellEditingStyle, forRowAt indexPath: IndexPath) {
     if editingStyle == .delete {
     // Delete the row from the data source
     tableView.deleteRows(at: [indexPath], with: .fade)
     } else if editingStyle == .insert {
     // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view
     }
     }
     */
    
    /*
     // Override to support rearranging the table view.
     override func tableView(_ tableView: UITableView, moveRowAt fromIndexPath: IndexPath, to: IndexPath) {
     
     }
     */
    
    /*
     // Override to support conditional rearranging of the table view.
     override func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool {
     // Return false if you do not want the item to be re-orderable.
     return true
     }
     */
    
    /*
     // MARK: - Navigation
     
     // In a storyboard-based application, you will often want to do a little preparation before navigation
     override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
     // Get the new view controller using segue.destination.
     // Pass the selected object to the new view controller.
     }
     */


}

