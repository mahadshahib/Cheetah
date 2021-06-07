//
//  AddLinkViewController.swift
//  Cheetah
//
//  Created by Mamad Shahib on 3/16/1400 AP.
//  Copyright © 1400 AP Mamad Shahib. All rights reserved.
//

import UIKit
enum Service : Int {
    case url = 0
    case instagram = 1
    case youtube = 2
    case radiojavan = 3
}
protocol AddLinkDelegate {
    func didAddLink(for service:Service,url:String)
}
class AddLinkViewController: UIViewController {
    

    
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var pasteButton: UIButton!
    @IBOutlet weak var addButton: UIButton!
    @IBOutlet weak var urlTextField: UITextField!
    var viewTranslation = CGPoint(x: 0, y: 0)
    let swipeThreshold: CGFloat = 200
    
    var delegate : AddLinkDelegate?
    var selectedService = Service.url
    override func viewDidLoad() {
        super.viewDidLoad()

        configure()
        // Do any additional setup after loading the view.
   
    }
    
    func configure() {
        self.collectionView.allowsMultipleSelection = false
        self.collectionView.selectItem(at: IndexPath(row: 0, section: 0), animated: true, scrollPosition: .centeredHorizontally)
        configureViews()
    }
    
    func configureViews() {
        let panGestureRecognizer = UIPanGestureRecognizer(target: self, action: #selector(handleDismiss(recognizer:)))
        panGestureRecognizer.cancelsTouchesInView = false
        view.addGestureRecognizer(panGestureRecognizer)
        pasteButton.backgroundColor = .green
        addButton.backgroundColor = .blue
        pasteButton.layer.cornerRadius = 8
        addButton.layer.cornerRadius = 8
        cardView.layer.cornerRadius = 8
        
        // MARK: - Notifications
        urlTextField.delegate = self
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(dismissKeyboard2),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
        
    }
    @objc func handleDismiss (recognizer: UIPanGestureRecognizer) {
       
            switch recognizer.state {
            case .changed:
                viewTranslation = recognizer.translation(in: view)
                UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 1, options: .curveLinear, animations: {
                    guard self.viewTranslation.y > 0 else {return}
                    self.cardView.transform = CGAffineTransform(translationX: 0, y: self.viewTranslation.y)
                })
            case .ended:
                if viewTranslation.y < swipeThreshold {
                    UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 1, options: .curveEaseOut, animations: {
                        self.cardView.transform = .identity
                        self.view.endEditing(true)
                    })
                } else {
                    dismiss(animated: true, completion: nil)
                }
            default:
                break
            }
        }
    
    @IBAction func pasteButtonTapped(_ sender: Any) {
        
        if let txt = UIPasteboard.general.string {

            self.dismiss(animated: true) {
                self.delegate?.didAddLink(for: self.selectedService, url: txt)
            }
    }
    }
    
    @IBAction func addButtonTapped(_ sender: Any) {
        if let txt = urlTextField.text {
            if txt != "" {
                self.dismiss(animated: true) {
                    self.delegate?.didAddLink(for: self.selectedService, url: txt)
                }
            }
        }
    }


}
extension AddLinkViewController : UICollectionViewDataSource , UICollectionViewDelegate , UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 4
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "serviceCell", for: indexPath as IndexPath) as! ServiceCollectionViewCell
    
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let itemSize = collectionView.frame.height
        
        return CGSize(width: itemSize, height: itemSize)
    }
  
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: true)
        switch indexPath.row {
        case 1:
            selectedService = .instagram
        case 2:
            selectedService = .youtube
        case 3:
            selectedService = .radiojavan
            self.dismiss(animated: true) {
                self.delegate?.didAddLink(for: self.selectedService, url: "")
            }
        default:
            selectedService = .url
        }
        
    }
    
    
    @objc func dismissKeyboard2() {
        view.endEditing(true)

         // MARK: - HandleKeybardHide
        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 1, options: .curveEaseOut, animations: {
            self.cardView.transform = .identity
        })
    }

    
    @objc func keyboardWillShow(_ notification: Notification) {
   
        if let keyboardFrame: NSValue = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue {
            let keyboardRectangle = keyboardFrame.cgRectValue
            let keyboardHeight = keyboardRectangle.height

            // MARK: - HandleKeyboardShow
            UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 1, options: .curveLinear, animations: {
                
                self.cardView.transform = CGAffineTransform(translationX: 0, y: -keyboardHeight)
            })
                    }
    }
    
    
    
}
extension AddLinkViewController : UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        dismissKeyboard2()
        if let txt = urlTextField.text {
            if txt != "" {
                self.dismiss(animated: true) {
                    self.delegate?.didAddLink(for: self.selectedService, url: txt)
                }
            }
        }
        return true
    }
    func textFieldDidEndEditing(_ textField: UITextField) {
        dismissKeyboard2()
     
    }

    }

    

