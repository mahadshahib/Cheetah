//
//  MoreViewController.swift
//  Cheetah
//
//  Created by Mamad Shahib on 3/30/1400 AP.
//  Copyright © 1400 AP Mamad Shahib. All rights reserved.
//

import UIKit


enum Sort : String {
    case date = "date"
    case size = "size"
    case name = "name"
}
struct Settings : Codable {
    var backgroundDownloads : Bool = true
    var SortBy : String = Sort.date.rawValue
    var queueDownloads : Bool = false
}

class MoreViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    var checkedIndexPathes : [IndexPath] = []

    var purchaseState : Bool = false
    var settings : Settings? {
        didSet {
            saveData()
            checkedIndexPathes.removeAll()
            if settings?.backgroundDownloads == true {
                checkedIndexPathes.append(IndexPath(row: 0, section: 1))
            }
            if settings?.queueDownloads == true {
                checkedIndexPathes.append(IndexPath(row: 1, section: 1))
            }
            switch settings?.SortBy {
            case Sort.name.rawValue:
                checkedIndexPathes.append(IndexPath(row: 0, section: 0))
            case Sort.size.rawValue:
                checkedIndexPathes.append(IndexPath(row: 1, section: 0))
            case Sort.date.rawValue:
                checkedIndexPathes.append(IndexPath(row: 2, section: 0))
            default:
                print("")
            }
            tableView.reloadData()
           _ = isAlreadyLaunchedOnce()
        }
    }
    override func viewDidLoad() {
        super.viewDidLoad()
           fetchData()
        // Do any additional setup after loading the view.
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(true)
        fetchData()
    }
    func fetchData() {
        if let receivedData = KeyChain.load(key: "paid") {
            purchaseState = receivedData.to(type: Bool.self)
        }
        
        let data = KeyChain.load(key: "settings")
        let decoder = JSONDecoder()
        if let decoded = try? decoder.decode(Settings.self, from: data!) {
           settings = decoded
        }
    }
    func saveData() {
        let encoder = JSONEncoder()
        if let encoded = try? encoder.encode(settings) {
            print(KeyChain.save(key: "settings", data: encoded))
        }
    }

}
extension MoreViewController : UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 5
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0:
            return 3
        case 1:
            return 2
        case 2:
            return 1
        case 3:
            return 1
        case 4:
            return 3
        default:
            return 0
        }
    }
  
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch section {
        case 0:
            return "Sort Files by"
        case 1:
            return "Downloads"
        case 2:
            return "Purchase"
        case 3:
            return "Shortcuts"
        case 4:
            return "About Us"
        default:
            return ""
        }
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "moreCell", for: indexPath)
        if #available(iOS 13.0, *) {
            cell.textLabel?.textColor = .label
        } else {
            cell.textLabel?.textColor = .black
        }
        if checkedIndexPathes.contains(indexPath) {
            cell.accessoryType = .checkmark
        } else {
            cell.accessoryType = .none
        }
        switch indexPath.section {
        case 0:
            switch indexPath.row{
            case 0:
                cell.textLabel?.text = "Name"
            case 1:
                cell.textLabel?.text = "Size"
            case 2:
                cell.textLabel?.text = "Date"
            default:
                cell.textLabel?.text = ""
            }
        case 1:
            switch indexPath.row{
            case 0:
                cell.textLabel?.text = "Background Downloads"
            case 1:
                cell.textLabel?.text = "Queue Downloads"
            default:
                cell.textLabel?.text = ""
            }
        case 2:
            switch indexPath.row{
            case 0:
                if purchaseState == false {
                cell.textLabel?.text = "Purchase -  خرید و بازیابی اشتراک"
                } else {
                    cell.textLabel?.text = "Active - اشتراک فعال"
                    cell.textLabel?.textColor = .green
                }
            default:
                cell.textLabel?.text = ""
            }
        case 3 :
            cell.textLabel?.text = "Add Extract URLs Shortcut to Safari"
        case 4:
            switch indexPath.row{
            case 0:
                cell.textLabel?.text = "More Apps"
            case 1:
                cell.textLabel?.text = "Terms and Conditions"
            case 2:
                cell.textLabel?.text = "Telegram Support"
            default:
                cell.textLabel?.text = ""
            }
        default:
            print("defualts")
        }
        return cell
        
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
       
        switch indexPath.section {
        case 0:
            switch indexPath.row {
            case 0:
                settings?.SortBy = Sort.name.rawValue
            case 1:
                settings?.SortBy = Sort.size.rawValue
            case 2:
                settings?.SortBy = Sort.date.rawValue
            default:
                print("")
            }
        case 1 :
            switch indexPath.row {
            case 0:
                let a  = settings?.backgroundDownloads
                settings?.backgroundDownloads = !a!
                if !a! == true {
                    SoundPlayer.sharedInstance.playSound()
                } else {
                    SoundPlayer.sharedInstance.stop()
                }
            case 1:
                let a  = settings?.queueDownloads
                settings?.queueDownloads = !a!
            default:
                print("")
            }
        case 2 :
            if purchaseState == false {
                let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "license")
                present(vc, animated: true, completion: nil)
            } else {
                print("ALredy Purchased")
            }
        case 3 :
        self.openUrl("https://www.icloud.com/shortcuts/eccebc1ac64a40e8942129edf1263b40", "https://www.icloud.com/shortcuts/eccebc1ac64a40e8942129edf1263b40")
        case 4 :
            switch indexPath.row {
            case 0:
           
                self.openUrl("tg://resolve?domain=cheetateam&post=354", "https://t.me/cheetateam/354")
            case 1:
                self.openUrl("https://cheetateam.ir/terms/", "https://cheetateam.ir/terms/")
            case 2:
                self.openUrl("tg://resolve?domain=cheetateam_support", "https://t.me/cheetateam_support")
            default:
                print("")
            }
            
        default:
            print("")
        }
        self.tableView.deselectRow(at: indexPath, animated: true)
    }
    
    
}
extension UIViewController {
    func openUrl( _ url1:String , _ url2:String) {
        let url = URL.init(string: url1)
        let urlSafari = URL.init(string: url2)
        
        if UIApplication.shared.canOpenURL(url!) {
            UIApplication.shared.open(url!)
            
        } else {
            // Telegram is not installed.
            UIApplication.shared.open(urlSafari!)
        }
    }
}
extension MoreViewController {
    func isAlreadyLaunchedOnce()->Bool{
        if let _ = UserDefaults.standard.string(forKey: "isMoreAlreadyLaunchedOnce"){
            print("App already launched")
            return true
        }else{
            UserDefaults.standard.set(true, forKey: "isMoreAlreadyLaunchedOnce")
          showInfo()
            return false
         
        }
    }
    
    
    func showInfo()  {
        let navlabel = LabelDescriptor(for: "تنظیمات اپلیکیشن و قسمت خرید اشتراک و ارتباط با ما در این قسمت قرار دارد")
        navlabel.position = .bottom
        let nav = HoleViewDescriptor(view: navigationController!.navigationBar, type: .rect(cornerRadius: 8, margin: 5))
        nav.labelDescriptor = navlabel
        
        let sortlabel = LabelDescriptor(for: "در این قسمت میتونید پیش فرض دسته بندی فایل های خود را تغییر دهید تا مثلا به ترتیب حجم نمایش داده شوند")
        sortlabel.position = .bottom
        let sort = HoleViewDescriptor(view: tableView.cellForRow(at: IndexPath(row: 0, section: 0))!, type: .rect(cornerRadius: 8, margin: 5))
        sort.labelDescriptor = sortlabel
        
        let backlabel = LabelDescriptor(for: "این گزینه دانلود در پس زمینه را برای اپلیکیشن شما فعال میکند اما ممکنه در روند دانلود اختلال ایجاد کند")
        backlabel.position = .top
        let back = HoleViewDescriptor(view: tableView.cellForRow(at: IndexPath(row: 0, section: 1))!, type: .rect(cornerRadius: 8, margin: 5))
        back.labelDescriptor = backlabel
        
        let queuelabel = LabelDescriptor(for: "در صورت فعال بودن این گزینه در صورت دانلود موفق دانلود بعدی به صورت خودکار اغاز میشود - بعد از فعال کردن نیاز به باز و بسته کردن برنامه دارید")
        queuelabel.position = .top
        let queue = HoleViewDescriptor(view: tableView.cellForRow(at: IndexPath(row: 1, section: 1))!, type: .rect(cornerRadius: 8, margin: 5))
        queue.labelDescriptor = queuelabel
        
        let shortlabel = LabelDescriptor(for: " با اضافه کردن شورتکات زیر در مرورگر سافاری با زدن دکمه اشتراک گذاری و انتخاب کردن گزینه استخراج لینک با چیتا تمام لینک های قابل دانلود در اون صفحه به شما نمایش داده میشه و میتونید به لیست دانلود اضافه کنید")
        shortlabel.position = .top
        let short = HoleViewDescriptor(view: tableView.cellForRow(at: IndexPath(row: 0, section: 3))!, type: .rect(cornerRadius: 8, margin: 5))
        short.labelDescriptor = shortlabel
        
        let lislabel = LabelDescriptor(for: "در این گزینه اقدام به خرید اشتراک یا بازیابی اشتراک خریداری شده کنید")
        lislabel.position = .top
        let lis = HoleViewDescriptor(view: tableView.cellForRow(at: IndexPath(row: 0, section: 2))!, type: .rect(cornerRadius: 8, margin: 5))
        lis.labelDescriptor = lislabel
        
        
        let task = PassthroughTask(with: [nav])
        let task3 = PassthroughTask(with: [sort])
        let task4 = PassthroughTask(with: [back])
        let task5 = PassthroughTask(with: [queue])
        let task2 = PassthroughTask(with: [short])
        let task6 = PassthroughTask(with: [lis])
        PassthroughManager.shared.display(tasks: [task,task3,task4,task5,task6,task2])
    }
}
