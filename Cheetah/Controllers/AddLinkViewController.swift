//
//  AddLinkViewController.swift
//  Cheetah
//
//  Created by Mamad Shahib on 3/16/1400 AP.
//  Copyright © 1400 AP Mamad Shahib. All rights reserved.
//

import UIKit

class AddLinkViewController: UIViewController {
    

    
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var pasteButton: UIButton!
    @IBOutlet weak var addButton: UIButton!
    @IBOutlet weak var urlTextField: UITextField!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configure()
        // Do any additional setup after loading the view.
    }
    func configure() {
        configureViews()
    }
    
    func configureViews() {
        pasteButton.backgroundColor = .green
        addButton.backgroundColor = .blue
        pasteButton.layer.cornerRadius = 8
        addButton.layer.cornerRadius = 8
    }

    
    @IBAction func pasteButtonTapped(_ sender: Any) {
    }
    
    @IBAction func addButtonTapped(_ sender: Any) {
    }
    @IBAction func textFieldDidEndEditing(_ sender: Any) {
    }
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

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
  
    
    
}
