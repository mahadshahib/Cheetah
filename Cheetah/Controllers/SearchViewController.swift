//
//  SearchTableViewController.swift
//  Cheetah
//
//  Created by Mamad Shahib on 3/22/1400 AP.
//  Copyright © 1400 AP Mamad Shahib. All rights reserved.
//

import UIKit

class SearchViewController: UIViewController {
// MARK: - Outlets
    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var searchTableView: UITableView!
    @IBOutlet weak var tableViewBottomAnchor: NSLayoutConstraint!
    // MARK: - MainVariables
    var files = [File]() {
        didSet {
            if files.isEmpty == true {
                searchTableView.backgroundColor = .clear
            } else {
                searchTableView.backgroundColor = self.view.backgroundColor
            }
            self.searchTableView.reloadData()
        }
    }
    

    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(true)
        searchBar.becomeFirstResponder()
    }
    override func viewDidLoad() {
        super.viewDidLoad()
    configure()
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(true)
        fetchData { data in
            self.filterData(data)
        }
    }
    // MARK: - Config Functions
    func configure() {
        searchBar.delegate = self
        searchTableView.register(UINib(nibName: "FileTableViewCell", bundle: nil), forCellReuseIdentifier: "fileCell")
        fetchData { data in
            self.filterData(data)
        }
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(dismissKeyboard3),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
        
    }
    // MARK: - FileManageer
    func fetchData(handler : @escaping ([File])->())  {
        let data = FileManager.default.getDirContent()
      let dataWithoutFolder = data.filter {$0.isDirectory == false}
        handler(dataWithoutFolder)
    }
    func filterData(_ data:[File])  {
        if searchBar.text?.lowercased() != "" {
            files  = data.filter { $0.name.lowercased().contains((searchBar.text?.lowercased())!) }
        } else {
            files = data
        }
    }
    
    
    @objc func dismissKeyboard3() {
        view.endEditing(true)

         // MARK: - HandleKeybardHide
        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 1, options: .curveEaseOut, animations: {
            self.tableViewBottomAnchor.constant = 0
            self.view.layoutIfNeeded()
        })
    }

    
    @objc func keyboardWillShow(_ notification: Notification) {
   
        if let keyboardFrame: NSValue = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue {
            let keyboardRectangle = keyboardFrame.cgRectValue
            let keyboardMinY = keyboardRectangle.minY
            let keyboardMaxY = keyboardRectangle.maxY
            let height = keyboardMaxY - keyboardMinY
            let keyboardToSafeArea = view.safeAreaLayoutGuide.layoutFrame.maxY - keyboardMinY
            print(height)
            // MARK: - HandleKeyboardShow
            UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 1, options: .curveLinear, animations: { [self] in
                let window = UIApplication.shared.windows[0]
                  let bottomPadding = window.safeAreaInsets.bottom
                tableViewBottomAnchor.constant = keyboardToSafeArea + 10
                self.view.layoutIfNeeded()
                
            })
                    }
    }
    
    
}

extension SearchViewController: UITableViewDelegate , UITableViewDataSource {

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

    
}
extension SearchViewController : UISearchBarDelegate {

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        fetchData { data in
            self.filterData(data)
        }
    }
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        dismissKeyboard3()
    }
    
}
