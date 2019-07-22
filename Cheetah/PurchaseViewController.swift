//
//  PurchaseViewController.swift
//  Cheetah
//
//  Created by Mamad Shahib on 6/2/1397 AP.
//  Copyright © 1397 AP Mamad Shahib. All rights reserved.
//

import UIKit
import ZarinPalSDKPayment
import SCLAlertView
import ProgressHUD
import Parse


class PurchaseViewController: UIViewController , ZarinPalPaymentDelegate , UITextFieldDelegate {
    let me = PFQuery(className: "Cheetah")
    let defualts = UserDefaults.standard
    
    
    
    @IBOutlet weak var scrollView: UIView!
    
    func didSuccess(refID: String, authority: String, builder: ZarinPal.Builder) {
        
        
        self.defualts.set(true, forKey: "licenseState")
        print(defualts.bool(forKey: "licenseState"))
        let appUser = PFObject(className:"Cheetah")
        appUser["Email"] = defualts.string(forKey: "userEmail")
        appUser["state"] = "Active"
        appUser.saveInBackground()
        defualts.set(true, forKey: "buy")
        DispatchQueue.main.async {
            let appearance = SCLAlertView.SCLAppearance(
                showCloseButton: false
            )
            let alertView = SCLAlertView(appearance: appearance)
            
            alertView.addButton("ٍٍEnter") {
                self.dismiss(animated: true, completion: nil)
            }
            alertView.showSuccess("تراکنش موفق", subTitle: "خرید با موفقیت انجام شد شماره ‌تراکنش \(refID) ")
            
        }
    }
    func didFailure(code: Int, authority: String?) {
        
        SCLAlertView().showError("خرید ناموفق", subTitle:  "تراکنش انجام نشد . اگر از قیمت رضایت ندارید برای دریافت کد های تخفیف جذاب به کانال ما مراجعه کنید!")
        
    }
    
    
    @IBOutlet weak var emailTextField: UITextField!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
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
                    if self.isValidEmail(testStr: self.emailTextField.text!) == true {
                        self.defualts.set(self.emailTextField.text!, forKey: "userEmail")
                        let zarinpal =   ZarinPal.Builder(vc: self, merchantID: "8c789116-a9bf-11e8-9cc0-005056a205be", amount: 9900, description: "لایسنس دانلود منیجر چیتا ");
                        
                        zarinpal.indicatorColor = UIColor.black;  //this set indicator color *optional
                        zarinpal.title = "صفحه پرداخت";  //this set title of payment page *optional
                        zarinpal.pageBackgroundColor = UIColor.lightGray; // this set background payment color *optional
                        zarinpal.email = "mahadshahib@gmail.com"; //this set email *optional
                        zarinpal
                            .build()
                            .start(delegate: self);
                        
                    }
                        /*
                         else if self.isValidEmail(testStr: self.emailTextField.text!) == true && self.resetTextField.text == "" {
                         SCLAlertView().showError("ناموفق", subTitle: "یک کد دلخواه برای ریست لایسنس وارد کرده و بخاطر بسپارید اگر بدون جداسازی لایسنس اپلیکشن را حذف کردید با این کد میتوانید لایسنس را ریست کرده و از دکمه ری اکتیو استفاده کنید")
                         }
                         */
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
    /*
     @IBAction func deActiveButton(_ sender: Any) {
     ProgressHUD.show()
     self.view.isUserInteractionEnabled = false
     if isValidEmail(testStr: emailTextField.text!) == true {
     db.collection("Cheetah").document(emailTextField.text!).getDocument { (document, error) in
     ProgressHUD.dismiss()
     self.view.isUserInteractionEnabled = true
     if let document = document, document.exists {
     let dataDescription = document.data() as! [String : String]
     if dataDescription["resetCode"] == self.resetTextField.text {
     
     self.db.collection("Cheetah").document(self.emailTextField.text!).updateData(["state" : "DeActive"])
     SCLAlertView().showSuccess("موفق", subTitle: "لایسنس شما ریست شد از دکمه فعالسازی مجدد استفاده کنید")
     }
     else {
     SCLAlertView().showError("ناموفق", subTitle: "کد لایسنس اشتباه است")
     }
     } else {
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
     */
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
    
    
    
    
    
    
    func checkLicense() {
        ProgressHUD.show()
        self.view.isUserInteractionEnabled = false
        if isValidEmail(testStr: emailTextField.text!) == true {
            me.whereKey("Email", contains: emailTextField.text!)
            me.findObjectsInBackground { (object, error) in
                ProgressHUD.dismiss()
                self.view.isUserInteractionEnabled = true
                if error == nil && object?.isEmpty == false {
                    let object = object![0] as PFObject
                    if object["state"] as! String == "DeActive" {
                        
                        object["state"] = "Active"
                        object.saveInBackground(block: { (state, error) in
                            if state == true {
                                self.defualts.set(true, forKey: "buy")
                                self.defualts.set(true, forKey: "licenseState")
                                self.defualts.set(self.emailTextField.text!, forKey: "userEmail")
                                self.dismiss(animated: true, completion: nil)
                            }
                            else {
                                SCLAlertView().showError("ناموفق", subTitle: "از اتصال اینترنت خود اطمینان حاصل کنید و دوباره امتحان کنید")
                            }
                        })
                        
                        
                    }
                    else {
                        SCLAlertView().showError("ناموفق", subTitle: "لایسنس روی دستگاه دیگری فعال است")
                    }
                    
                    
                    
                    
                    
                    
                    
                    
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

