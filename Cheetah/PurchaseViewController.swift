//
//  PurchaseViewController.swift
//  Cheetah
//
//  Created by Mamad Shahib on 6/2/1397 AP.
//  Copyright © 1397 AP Mamad Shahib. All rights reserved.
//

import UIKit
import SCLAlertView
import ProgressHUD
import Parse
import SibcheStoreKit


class PurchaseViewController: UIViewController  , UITextFieldDelegate {
    var sibcheVar = false
    let me = PFQuery(className: "Cheetah")
    let me2 = PFQuery(className: "Sibche")
    let defualts = UserDefaults.standard
    
    @IBOutlet weak var firstButton: UIButton!
    
    @IBOutlet weak var secondButton: UIButton!
    
    @IBOutlet weak var scrollView: UIView!
    
    @objc func payment(notification: NSNotification){
        //load data here
        sucessfulPayment()
        firstButton.makeRound()
        secondButton.makeRound()
    }
    
    
    
    @IBOutlet weak var emailTextField: UITextField!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        firstButton.makeRound()
        secondButton.makeRound()
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(payment(notification:)), name: NSNotification.Name(rawValue: "load"), object: nil)
        self.hideKeyboardWhenTappedAround()
        
        
        
        // Do any additional setup after loading the view.
    }
    override func viewDidAppear(_ animated: Bool) {
        emailTextField.delegate = self

        emailTextField.returnKeyType = .done
        
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    @IBAction func telegramButton(_ sender: Any) {
        
        let botURL = URL.init(string: "tg://resolve?domain=cheetateam")
        let botURLsafari = URL.init(string: "https://telegram.me/cheetateam")
        
        if UIApplication.shared.canOpenURL(botURL!) {
            UIApplication.shared.open(botURL!)
            
        } else {
            // Telegram is not installed.
            
            UIApplication.shared.open(botURLsafari!)
        }
    }
    
    @IBAction func buyButton(_ sender: Any) {
        ProgressHUD.show()
        self.view.isUserInteractionEnabled = false
        
        if self.isValidEmail(testStr: self.emailTextField.text!) == true {
            me.whereKey("Email", contains: emailTextField.text!)
            me.findObjectsInBackground { (object, error) in
                
                ProgressHUD.dismiss()
                self.view.isUserInteractionEnabled = true
                if object?.isEmpty == false {
                    
                    SCLAlertView().showNotice("لایسنس یافت شد", subTitle: "برای این ایمیل لایسنس موجود است از دکمه فعالسازی دوباره استفاده کنید ")
                    
                }
                else {
                    
                    if self.isValidEmail(testStr: self.emailTextField.text!) == true  {
                        self.defualts.set(self.emailTextField.text!, forKey: "userEmail")
                        let alert = SCLAlertView()
                        
//                                                // MARK: - SibChe
////
//                                                self.me2.whereKey("sibcheVar", contains: "sibcheVar")
//                                                self.me2.findObjectsInBackground { (object, error) in
//                                                       let objectt = object![0] as PFObject
//                                                    self.sibcheVar = objectt["statebool"] as! Bool
//
//                                                if self.sibcheVar == false {
//                                                alert.addButton("پرداخت با زرین پال") {
//                                                      let cheetaurl = URL.init(string: "https://cheetateam.ir/cheeta.php?Code=\(self.emailTextField.text!)")
//
//                                                                               if UIApplication.shared.canOpenURL(cheetaurl!) {
//                                                                                   UIApplication.shared.open(cheetaurl!)
//
//                                                                               } else {
//                                                                                   // Telegram is not installed.
//                                                                                   UIApplication.shared.open(cheetaurl!)
//                                                                               }
//                                                    }
//
//                                                }
//                                                if self.sibcheVar == true {
//                                                alert.addButton("پرداخت با سیبجه") {
//
//                                                    self.sibchePurchase()
//                                                                  }
//
//                                                }
//                                                 alert.showNotice("خرید", subTitle: "خرید لایسنس دانلود منیجر چیتا")
//                                                }


//
//                         MARK: - ZarinPal

                        alert.addButton("پرداخت با زرین پال") {
                            let cheetaurl = URL.init(string: "https://cheetateam.ir/cheeta.php?Code=\(self.emailTextField.text!)")

                            if UIApplication.shared.canOpenURL(cheetaurl!) {
                                UIApplication.shared.open(cheetaurl!)

                            } else {
                                // Telegram is not installed.
                                UIApplication.shared.open(cheetaurl!)
                            }
                        }


                        alert.showNotice("خرید", subTitle: "خرید لایسنس دانلود منیجر چیتا")

//
                    }
                    else {
                        ProgressHUD.dismiss()
                        self.view.isUserInteractionEnabled = true
                        SCLAlertView().showError("ناموفق", subTitle: "ایمیل را به صورت صحیح وارد کنید")
                    }
                    
                }
                
            }
        }
        else {
            ProgressHUD.dismiss()
            self.view.isUserInteractionEnabled = true
            SCLAlertView().showError("ناموفق", subTitle: "ایمیل را به صورت صحیح وارد کنید")
        }
        
    }
    
    
    @IBAction func reButton(_ sender: Any) {
        checkLicense()
        
    }
    
    
    func isValidEmail(testStr:String) -> Bool {
        // print("validate calendar: \(testStr)")
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        
        let emailTest = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailTest.evaluate(with: testStr)
    }
    
    func saveLicense() {
        let appUser = PFObject(className:"Cheetah")
        DispatchQueue.main.async {
            appUser["Email"] = self.emailTextField.text!
        }
        appUser["state"] = "Active"
        
        
        
    }
    
    
    func sibchePurchase() {
        SibcheStoreKit.purchasePackage("cheetahxxx") { (isSuc, err, packageArray) in
                     // Your block code for handling of purchase callback
               if isSuc == true {
                   self.sucessfulPayment()
               }
               else {
                   SCLAlertView().showError("خرید ناموفق", subTitle:  "تراکنش انجام نشد .  برای دریافت کد های تخفیف جذاب به کانال ما مراجعه کنید!")
               }
        }
        
    }
    
    
    
    func checkLicense() {
        ProgressHUD.show()
        self.view.isUserInteractionEnabled = false
        if isValidEmail(testStr: emailTextField.text!) == true {
            me.whereKey("Email", contains: emailTextField.text!)
            me.findObjectsInBackground { (object, error) in
                ProgressHUD.dismiss()
                self.view.isUserInteractionEnabled = true
                if error == nil && object?.isEmpty == false {
                    let status = KeyChain.save(key: "paid", data: Data(from: true))
                    print("saved \(status)")
                    self.defualts.set(self.emailTextField.text!, forKey: "userEmail")
                    self.dismiss(animated: true, completion: nil)
               
                    /*
                     if object["state"] as! String == "DeActive" {
                     
                     object["state"] = "Active"
                     object.saveInBackground(block: { (state, error) in
                     if state == true {
                     //   self.defualts.set(true, forKey: "buy")
                     //  self.defualts.set(true, forKey: "licenseState")
                     //  self.defualts.set(self.emailTextField.text!, forKey: "userEmail")
                     //   self.dismiss(animated: true, completion: nil)
                     }
                     else {
                     SCLAlertView().showError("ناموفق", subTitle: "از اتصال اینترنت خود اطمینان حاصل کنید و دوباره امتحان کنید")
                     }
                     })
                     
                     
                     }
                     else {
                     SCLAlertView().showError("ناموفق", subTitle: "لایسنس روی دستگاه دیگری فعال است")
                     }
                     */
                    
   
                }
                else {
                    SCLAlertView().showError("ناموفق", subTitle: "لایسنسی برای این ایمیل ثبت نشده")
                }
                
                
                
            }
            
            
        }
        else {
            ProgressHUD.dismiss()
            self.view.isUserInteractionEnabled = true
            SCLAlertView().showError("ناموفق", subTitle: "ایمیل را به صورت صحیح وارد کنید")
        }
    }
    
    func resetLicense(email : String)  {
        
        me.whereKey("Email", contains: email)
        me.findObjectsInBackground { (object, error) in
            
            let object = object![0] as PFObject
            object["state"] = "DeActive"
            object.saveInBackground()
        }
        
    }
    func sucessfulPayment() {
   
        print(defualts.bool(forKey: "licenseState"))
        let appUser = PFObject(className:"Cheetah")
        appUser["Email"] = defualts.string(forKey: "userEmail")
        appUser["state"] = "Active"
        appUser.saveInBackground()
        let status = KeyChain.save(key: "paid", data: Data(from: true))
        print("saved \(status)")
        DispatchQueue.main.async {
            let appearance = SCLAlertView.SCLAppearance(
                showCloseButton: false
            )
            let alertView = SCLAlertView(appearance: appearance)
            
            alertView.addButton("Enter") {
                self.dismiss(animated: true, completion: nil)
            }
            alertView.showSuccess("تراکنش موفق", subTitle: "خرید با موفقیت انجام شد ‌")
            
        }
        
    }
    override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        let alert = SCLAlertView()
        let txt = alert.addTextField("ایمیل خود را وارد کنید")
        alert.addButton("nddnd") {
            if txt.text?.isEmpty == false {
                self.resetLicense(email: txt.text!)
                
            }
            
        }
        alert.showEdit("jbnjdd", subTitle: "jdnd")
    }
    
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool
    {
        textField.resignFirstResponder()
        return true
    }
}

extension UIViewController {
    func hideKeyboardWhenTappedAround() {
        let tap: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(UIViewController.dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
}

extension UIButton {
    func makeRound()  {
        self.contentEdgeInsets = UIEdgeInsets(top: 5, left: 5, bottom: 5, right: 5)
        self.layer.cornerRadius = 20
        self.layer.shadowColor = UIColor.black.cgColor
        self.layer.shadowOffset = .zero
        self.layer.shadowOpacity = 1.0
        self.layer.shadowRadius = 3
        self.layer.masksToBounds = false
        self.layer.cornerRadius = 4.0
    
    }
}
