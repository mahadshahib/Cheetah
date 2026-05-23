//
//  AddLinkViewController.swift
//  Cheetah
//

import UIKit

enum Service: Int {
    case url = 0
}

protocol AddLinkDelegate {
    func didAddLink(for service: Service, url: String)
}

class AddLinkViewController: UIViewController {

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var pasteButton: UIButton!
    @IBOutlet weak var addButton: UIButton!
    @IBOutlet weak var urlTextField: UITextField!

    var delegate: AddLinkDelegate?
    private let selectedService = Service.url

    override func viewDidLoad() {
        super.viewDidLoad()
        configure()
    }

    private func configure() {
        collectionView.allowsMultipleSelection = false
        collectionView.selectItem(at: IndexPath(row: 0, section: 0), animated: false, scrollPosition: .centeredHorizontally)
        configureViews()
    }

    private func configureViews() {
        pasteButton.layer.cornerRadius = 8
        addButton.layer.cornerRadius = 8
        cardView.setRadiusWithShadow(8)

        urlTextField.delegate = self
        urlTextField.placeholder = "Paste or type a download URL"
        urlTextField.keyboardType = .URL
        urlTextField.autocorrectionType = .no
        urlTextField.autocapitalizationType = .none

        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    @IBAction func pasteButtonTapped(_ sender: Any) {
        guard let txt = UIPasteboard.general.string else { return }
        dismiss(animated: true) {
            self.delegate?.didAddLink(for: self.selectedService, url: txt)
        }
    }

    @IBAction func addButtonTapped(_ sender: Any) {
        guard let txt = urlTextField.text, !txt.isEmpty else { return }
        dismiss(animated: true) {
            self.delegate?.didAddLink(for: self.selectedService, url: txt)
        }
    }

    @objc private func keyboardWillHide() {
        view.endEditing(true)
        UIView.animate(withDuration: 0.4, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 1, options: .curveEaseOut) {
            self.cardView.transform = .identity
        }
    }

    @objc private func keyboardWillShow(_ notification: Notification) {
        guard let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue else { return }
        let keyboardHeight = frame.cgRectValue.height
        UIView.animate(withDuration: 0.4, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 1, options: .curveLinear) {
            self.cardView.transform = CGAffineTransform(translationX: 0, y: -keyboardHeight)
        }
    }
}

// MARK: - CollectionView (single URL service cell)

extension AddLinkViewController: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 1
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "serviceCell", for: indexPath) as! ServiceCollectionViewCell
        cell.iconView.image = UIImage(named: "0")
        cell.label.text = "URL"
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let itemSize = collectionView.frame.height
        return CGSize(width: itemSize, height: itemSize)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: true)
    }
}

// MARK: - UITextFieldDelegate

extension AddLinkViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        keyboardWillHide()
        guard let txt = urlTextField.text, !txt.isEmpty else { return true }
        dismiss(animated: true) {
            self.delegate?.didAddLink(for: self.selectedService, url: txt)
        }
        return true
    }

    func textFieldDidEndEditing(_ textField: UITextField) {
        keyboardWillHide()
    }
}
