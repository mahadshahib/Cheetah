//
//  FilesViewController.swift
//  Cheetah
//
//  Created by Mamad Shahib on 3/22/1400 AP.
//  Copyright © 1400 AP Mamad Shahib. All rights reserved.
//

import UIKit

class FilesViewController: UIViewController {
    // MARK: - Outlets
    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var filesTableView: UITableView!
    var files = [File]() {
        didSet {
            print(files)
            self.filesTableView.reloadData()
        }
    }

 
    override func viewDidLoad() {
        super.viewDidLoad()
        configure()
        // Do any additional setup after loading the view.
    }
    
    // MARK: - Config Functions
    func configure() {
        searchBar.delegate = self
        filesTableView.register(UINib(nibName: "FileTableViewCell", bundle: nil), forCellReuseIdentifier: "fileCell")
        fetchData()
    }

  
    
   
    // MARK: - FileManageer
        func fetchData() {
            files = FileManager.default.getDocDirContent()

        }
 
    
    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // other preparations

        let transition: CATransition = CATransition()
        transition.duration = 0.3
        transition.type = CATransitionType.fade
        navigationController?.view.layer.add(transition, forKey: nil)
    }
    

}
extension FilesViewController : UITableViewDelegate , UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return files.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "fileCell", for: indexPath) as! FileTableViewCell
        let file = files[indexPath.row]
        cell.nameLabel.text = file.name
        cell.dateLabel.text = file.date?.string()
        cell.sizeLabel.text = Units(bytes: file.size).getReadableUnit()

        
        switch file.mimeType  {
        case "mp3" , "ogg" , "m4a" , "wav":
            cell.iconView.image = #imageLiteral(resourceName: "sound")
        case "mp4" , "mkv" , "avi" , "flv" , "mov" , "3gp" :
            cell.iconView.image = #imageLiteral(resourceName: "video")
        case "rar" , "7z" :
            cell.iconView.image = #imageLiteral(resourceName: "rar")
        case "zip" :
            cell.iconView.image = #imageLiteral(resourceName: "zip")
        case "jpg" , "jpeg" , "gif"  , "psd" , "tiff" , "hevc" :
            cell.iconView.image = #imageLiteral(resourceName: "jpg")
        case "pdf" :
            cell.iconView.image = #imageLiteral(resourceName: "pdf")
        case "doc" :
            cell.iconView.image = #imageLiteral(resourceName: "doc")
        case "png" :
            cell.iconView.image = #imageLiteral(resourceName: "png")
        default:
            cell.iconView.image = #imageLiteral(resourceName: "file")
        }
        

        return cell
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 50
    }
    
}
extension FilesViewController : UISearchBarDelegate {
    func searchBarShouldBeginEditing(_ searchBar: UISearchBar) -> Bool {
        performSegue(withIdentifier: "searchSegue", sender: self)
        return false
    }

}

