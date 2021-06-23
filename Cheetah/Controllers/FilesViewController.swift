//
//  FilesViewController.swift
//  Cheetah
//
//  Created by Mamad Shahib on 3/22/1400 AP.
//  Copyright © 1400 AP Mamad Shahib. All rights reserved.
//

import UIKit
import QuickLook

class FilesViewController: UIViewController {
    // MARK: - Outlets
    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var filesTableView: UITableView!
    
    var files = [File]() {
        didSet {
           
                if files.isEmpty == true {
                    filesTableView.backgroundColor = .clear
                } else {
                    filesTableView.backgroundColor = self.view.backgroundColor
                }
            
            self.filesTableView.reloadSections(IndexSet(0...0), with: .automatic)
        }
    }

 
    override func viewDidLoad() {
        super.viewDidLoad()
        configure()
        // Do any additional setup after loading the view.
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(true)
        fetchData()
        isAlreadyLaunchedOnce()
    }
    // MARK: - Config Functions
    func configure() {
        searchBar.delegate = self
      
        filesTableView.register(UINib(nibName: "FileTableViewCell", bundle: nil), forCellReuseIdentifier: "fileCell")
        fetchData()
    }

  
    
   
    // MARK: - FileManageer
        func fetchData() {
            files = FileManager.default.getDirContent()
            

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
extension FilesViewController : UITableViewDelegate , UITableViewDataSource , UIDocumentInteractionControllerDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return files.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "fileCell", for: indexPath) as! FileTableViewCell
        let file = files[indexPath.row]
        cell.nameLabel.text = file.name
        cell.dateLabel.text = file.date?.string()
        cell.sizeLabel.text = Units(bytes: file.size).getReadableUnit()

        switch file.isDirectory {
        case true:
            cell.iconView.image = #imageLiteral(resourceName: "folder")
            cell.sizeLabel.text = "⟫"
        default:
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
        }
    
        

        return cell
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let file = files[indexPath.row]
        switch file.isDirectory {
        case true:
            tableView.deselectRow(at: indexPath, animated: true)
            let folderVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "folder") as! FolderViewController
            folderVC.title = file.name
            folderVC.dir = file.name
            self.navigationController?.pushViewController(folderVC, animated: true)
        default:
            // 1
            let quickLookViewController = QLPreviewController()
            // 2
            quickLookViewController.dataSource = self
            // 4
            present(quickLookViewController, animated: true)
     
            
                }
            }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return true
    }

    func tableView(_ tableView: UITableView,
                   editingStyleForRowAt indexPath: IndexPath) -> UITableViewCell.EditingStyle {
        return .none
    }
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
   
        let delete = UIContextualAction(style: .normal, title: "Delete") { [self] action, view, cl in
            do {
                let file = self.files[indexPath.row]
                try FileManager.default.removeItem(at: file.previewItemURL!)
                fetchData()
            } catch {
                print(error.localizedDescription)
            }
        }
        
        delete.backgroundColor = .systemRed
        return UISwipeActionsConfiguration(actions: [delete])
    }
 


}
// MARK: - QLPreviewControllerDataSource
extension FilesViewController: QLPreviewControllerDataSource {
  func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
    return 1
  }

  func previewController(
    _ controller: QLPreviewController,
    previewItemAt index: Int
  ) -> QLPreviewItem {
    let indexPath = filesTableView.indexPathForSelectedRow
    filesTableView.deselectRow(at: indexPath!, animated: true)
    return files[indexPath!.row].previewItemURL! as NSURL
  }
}

extension FilesViewController : UISearchBarDelegate {
    func searchBarShouldBeginEditing(_ searchBar: UISearchBar) -> Bool {
        performSegue(withIdentifier: "searchSegue", sender: self)
        return false
    }

}

extension FilesViewController {
    func isAlreadyLaunchedOnce()->Bool{
        if let _ = UserDefaults.standard.string(forKey: "isFileAlreadyLaunchedOnce"){
            print("App already launched")
            return true
        }else{
            UserDefaults.standard.set(true, forKey: "isFileAlreadyLaunchedOnce")
          showInfo()
            return false
         
        }
    }
    func showInfo()  {
        let navlabel = LabelDescriptor(for: "فایل های شما در زیر نمایش داده میشوند برای مشاهده و اشتراک گذاری تپ کنید و برای حذف انگشت به سمت چپ بکشید")
        navlabel.position = .bottom
        let nav = HoleViewDescriptor(view: navigationController!.navigationBar, type: .rect(cornerRadius: 8, margin: 5))
        nav.labelDescriptor = navlabel
        
        let addlabel = LabelDescriptor(for: "از طریق این نوار میتونید در لیست فایل ها جستجو کنید")
        addlabel.position = .bottom
        let add = HoleViewDescriptor(view: searchBar, type: .rect(cornerRadius: 8, margin: 5))
        add.labelDescriptor = addlabel
        
        
        let task = PassthroughTask(with: [nav])
        let task2 = PassthroughTask(with: [add])
        PassthroughManager.shared.display(tasks: [task,task2])
    }
}
