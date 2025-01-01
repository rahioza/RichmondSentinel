//
//  SignUpVC.swift
//  iTask
//
//  Created by Intelli on 2019-08-19.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import CropViewController
import MobileCoreServices

class SignUpVC: UIViewController, CropViewControllerDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    @IBOutlet weak var txtPassword: UITextField!
    @IBOutlet weak var txtEmailId: UITextField!
    @IBOutlet weak var txtFullName: UITextField!
    @IBOutlet weak var vw_txtEmailContainer: UIView!
    @IBOutlet weak var vw_txtPsdContainer: UIView!
    @IBOutlet weak var vw_txtFullNameContainer: UIView!
    @IBOutlet weak var cns_LogoProfileWidth: NSLayoutConstraint!
    @IBOutlet weak var cns_leftToView: NSLayoutConstraint!
    @IBOutlet weak var cns_txtHeight: NSLayoutConstraint!
    @IBOutlet weak var cns_iconHeight: NSLayoutConstraint!
    @IBOutlet weak var cns_iconLeft: NSLayoutConstraint!
    @IBOutlet weak var cns_backWidth: NSLayoutConstraint!
    @IBOutlet weak var cns_goWidth: NSLayoutConstraint!
    @IBOutlet weak var cns_txtLeft: NSLayoutConstraint!
    @IBOutlet weak var cns_createAccHeight: NSLayoutConstraint!
    @IBOutlet weak var cns_createBtmHeight: NSLayoutConstraint!
    @IBOutlet weak var cns_txtContainerTop: NSLayoutConstraint!
    @IBOutlet weak var cns_goTop: NSLayoutConstraint!
    @IBOutlet weak var lblErrorMessage: UILabel!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet weak var btnProfilePic: UIButton!
    @IBOutlet weak var btnProfileBottomIcon: UIButton!
    
    let imagePicker = UIImagePickerController()
    var SelectedImage : Data? = nil
    var isExist = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        appDelegate.blockRotation = true
        self.imagePicker.delegate = self
        
        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
            self.cns_leftToView.constant = (35*UIScreen.main.bounds.size.width)/320
            self.cns_LogoProfileWidth.constant = (72*UIScreen.main.bounds.size.width)/320
            self.cns_txtHeight.constant = 70
            self.cns_iconHeight.constant = 35
            self.cns_iconLeft.constant = (self.cns_txtHeight.constant/2) - 10
            //self.cns_backWidth.constant = 22
            self.cns_goWidth.constant = 84
            self.cns_txtLeft.constant = 14
            self.cns_createAccHeight.constant = 60
            self.cns_createBtmHeight.constant = 4
            self.cns_txtContainerTop.constant = 60
            self.cns_goTop.constant = 60
        }
        else
        {
            self.cns_leftToView.constant = (27*UIScreen.main.bounds.size.width)/320
            self.cns_LogoProfileWidth.constant = (92*UIScreen.main.bounds.size.width)/320
            self.cns_txtHeight.constant = (35*UIScreen.main.bounds.size.width)/320
            self.cns_iconHeight.constant = (20*self.cns_txtHeight.constant)/40
            self.cns_iconLeft.constant = (self.cns_txtHeight.constant/2) - 8
            self.cns_goWidth.constant = (44*UIScreen.main.bounds.size.width)/320
        }
        
        self.btnProfilePic.layer.cornerRadius = self.cns_LogoProfileWidth.constant/2
        self.btnProfileBottomIcon.layer.cornerRadius = self.btnProfileBottomIcon.frame.size.width/2
        
        self.vw_txtEmailContainer.layer.cornerRadius = self.cns_txtHeight.constant/2
        self.vw_txtPsdContainer.layer.cornerRadius = self.cns_txtHeight.constant/2
        self.vw_txtFullNameContainer.layer.cornerRadius = self.cns_txtHeight.constant/2
        
        self.txtEmailId.attributedPlaceholder = NSAttributedString(string: "Email",
                                                                   attributes: [NSAttributedString.Key.foregroundColor: UIColor.white,NSAttributedString.Key.font:UIFont(name: "Helvetica", size: (UIDevice.current.userInterfaceIdiom == .pad) ? 20 : 15)!])
        self.txtPassword.attributedPlaceholder = NSAttributedString(string: "Mobile No",
                                                                    attributes: [NSAttributedString.Key.foregroundColor: UIColor.white,NSAttributedString.Key.font:UIFont(name: "Helvetica", size: (UIDevice.current.userInterfaceIdiom == .pad) ? 20 : 15)!])
        self.txtFullName.attributedPlaceholder = NSAttributedString(string: "Name",
                                                                   attributes: [NSAttributedString.Key.foregroundColor: UIColor.white,NSAttributedString.Key.font:UIFont(name: "Helvetica", size: (UIDevice.current.userInterfaceIdiom == .pad) ? 20 : 15)!])
       
        // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool)
    {
        super.viewWillAppear(animated)
        let value = UIInterfaceOrientation.portrait.rawValue
        UIDevice.current.setValue(value, forKey: "orientation")
    }
    
    override func viewWillDisappear(_ animated: Bool)
    {
        super.viewWillDisappear(animated)
        //appDelegate.blockRotation = false
    }
    
    @IBAction func btnSubmit_Clicked(_ sender: Any)
    {
        self.view.endEditing(true)
        let MobCount = (self.txtPassword.text?.trimmingCharacters(in: .whitespacesAndNewlines).count)!
        if(self.txtFullName.text?.trimmingCharacters(in: .whitespacesAndNewlines).count == 0)
        {
            //self.showMessageAlert(message: "Please enter Full name.")
            self.lblErrorMessage.text = "Please enter name."
        }
        else if(self.txtEmailId.text?.trimmingCharacters(in: .whitespacesAndNewlines).count == 0)
        {
            //self.showMessageAlert(message: "Please enter EmailId.")
            self.lblErrorMessage.text = "Please enter email."
        }
        else if(!self.txtEmailId.isValidEmail())
        {
            //self.showMessageAlert(message: "Please enter valid EmailId.")
            self.lblErrorMessage.text = "Please enter valid email."
        }
        else if(MobCount == 0)
        {
            //self.showMessageAlert(message: "Please enter EmailId.")
            self.lblErrorMessage.text = "Please enter mobile number."
        }
        else if(MobCount > 0 && (MobCount < 10 || MobCount > 10))
        {
            self.lblErrorMessage.text = "Please enter 10 digit mobile number."
        }
        else
        {
//            if(AppDelegate.sharedDelegate().FetchMotionAuthStatus() == "Authorized")
//            {
                self.view.isUserInteractionEnabled = false
                self.act_indicator.startAnimating()
                self.CallRegisterService()
//            }
//            else
//            {
//                 self.showErrorAlert(message: "Please allow Motion & Fitness permission for this app from Settings to continue.")
//            }
        }
    }
    
    func CallRegisterService()
    {
          
        let params : [String : Any] = [RegisterParam.keyName : self.txtFullName.text!, RegisterParam.keyEmailId : self.txtEmailId.text!, RegisterParam.keyMobile : self.txtPassword.text!, RegisterParam.keyIsExist : "\(self.isExist)"]

        //NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.register_api, parameters: params) { (response) in
        print("input para are \(params)")
        NetworkUtilities.shared.makePOSTwithMultipartFormDataRequest(with: API.baseURL + API.register_step_api, fromWhere: "", parameters: params, imageParameters: [:], VideoParameters : [:], DocumentParameters: [:], ImgData: self.SelectedImage, VideoData: nil) { (response) in
                 
            self.view.isUserInteractionEnabled =  true
            self.act_indicator.stopAnimating()
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    AppDelegate.sharedDelegate().UserEmail = self.txtEmailId.text!
                    AppDelegate.sharedDelegate().UserName = self.txtFullName.text!
                    AppDelegate.sharedDelegate().UserMob = self.txtPassword.text!
                    AppDelegate.sharedDelegate().UserPic = response.result[GetUserResponseKey.keyUserPic].stringValue

                    let vc : EnterVCodeVC = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "EnterVCodeVC") as! EnterVCodeVC
                    vc.emailId = self.txtEmailId.text!
                    vc.IsCodeSent = "YES"
                    self.tabBarController?.tabBar.isHidden = true
                    self.navigationController?.pushViewController(vc, animated: false)
                    self.clearAllData()
                }
                else if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeFour)
                {
            
                    let alert = UIAlertController(title: "Error", message: "Account with same Email or Mobile Number exist. Click Continue to use that account in this device but all the steps data will be cleared. Click Cancel to enter another Email or Mobile Number.", preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: "Continue", style: .default, handler: { (action) in
                        self.view.isUserInteractionEnabled = false
                        self.act_indicator.startAnimating()
                        self.isExist = 1
                        self.CallRegisterService()
                    }))
                    alert.addAction(UIAlertAction(title: "Cancel", style: .default, handler: { (action) in
                    }))
                    self.present(alert, animated: true, completion: nil)
                }
                else
                {
                    //self.showMessageAlert(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                    self.lblErrorMessage.text = response.result[MainResponseCodeConstant.keyResponseText].stringValue
                }
            }
            else
            {
                //self.showMessageAlert(message: response.error!.localizedDescription)
                self.lblErrorMessage.text = response.error!.localizedDescription
            }
        }
    }
    
    @IBAction func btnBack_Clicked(_ sender: Any)
    {
        appDelegate.blockRotation = false
        self.navigationController?.popViewController(animated: false)
    }
        
    func clearAllData()
    {
//        self.txtEmailId.text = ""
//        self.txtPassword.text = ""
//        self.txtFullName.text = ""
        self.view.endEditing(true)
//        self.lblErrorMessage.text = ""
    }
    
    @IBAction func btnProfilePic_Clicked(_ sender: Any)
    {
        let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)

            let cmAction  = UIAlertAction(title: "Camera", style: .default , handler:{ (UIAlertAction)in

                   if (UIImagePickerController.isSourceTypeAvailable(.camera))
                   {
                       self.imagePicker.allowsEditing = false
                       self.imagePicker.sourceType = .camera
                       self.imagePicker.mediaTypes = [kUTTypeImage] as [String]
                       self.present(self.imagePicker, animated: true, completion: nil)
                   }

               })
           alert.addAction(cmAction)

           alert.addAction(UIAlertAction(title: "Photo & Video Library", style: .default , handler:{ (UIAlertAction)in
                self.imagePicker.allowsEditing = false
                self.imagePicker.sourceType = .photoLibrary
                self.imagePicker.mediaTypes = [kUTTypeImage] as [String]
                self.present(self.imagePicker, animated: true, completion: nil)

            }))
        
          if(self.SelectedImage != nil)
          {
                alert.addAction(UIAlertAction(title: "No Image", style: .default , handler:{ (UIAlertAction)in
                    self.SelectedImage = nil
                    self.btnProfileBottomIcon.isHidden = true
                    self.btnProfilePic.setImage(UIImage(named: "icon_profile"), for: .normal)
                }))
          }
       
           alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler:{ (UIAlertAction)in
               print("User click Dismiss button")
           }))
       
           DispatchQueue.main.async
           {
               if ( UIDevice.current.model.range(of: "iPad") != nil)
               {
                   alert.popoverPresentationController?.sourceView = self.view
                   alert.popoverPresentationController?.sourceRect = self.view.bounds
                   self.present(alert, animated: true, completion: nil)
               }
               else
               {
                   self.present(alert, animated: true, completion: nil)
               }
           }
    }
    
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any])
    {
        let mediaType = info[UIImagePickerController.InfoKey.mediaType] as AnyObject
        
        if mediaType as! String == kUTTypeImage as String
        {
            if (info[UIImagePickerController.InfoKey.originalImage] as? UIImage) != nil
            {

                 let cImage = info[UIImagePickerController.InfoKey.originalImage] as! UIImage
  
//                var sImage = cImage
//                if(picker.sourceType == .camera)
//                {
//                    sImage = cImage.scaleAndRotateImages()!
//                    self.SelectedImage = (sImage.jpegData(compressionQuality:1)!)
//                }
//                else
//                {
                        let selectedImage = (cImage.jpegData(compressionQuality:1)!)
//                }
//
               if(Double(selectedImage.count/1000000) > 5)
               {
                   //self.showMessageAlert(message: "Image size must be less than 5 MB.")
                   self.lblErrorMessage.text = "Image size must be less than 5 MB."
               }
               else
               {
                    let cropController = CropViewController(croppingStyle: .default, image: cImage)
                    //cropController.modalPresentationStyle = .fullScreen
                    cropController.delegate = self
                    cropController.aspectRatioPreset = .presetSquare
                    cropController.aspectRatioPickerButtonHidden = true
                    cropController.rotateButtonsHidden = true
                    cropController.rotateClockwiseButtonHidden = true
                    cropController.resetButtonHidden = true
                    
                    if picker.sourceType == .camera {
                          picker.dismiss(animated: true, completion: {
                          })
                          self.present(cropController, animated: true, completion: nil)
                    } else {
                        picker.pushViewController(cropController, animated: true)
                    }
                }
            }
        }
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        self.dismiss(animated: true, completion: nil)
    }
    
    public func cropViewController(_ cropViewController: CropViewController, didCropToImage image: UIImage, withRect cropRect: CGRect, angle: Int) {
        updateImageViewWithImage(image, fromCropViewController: cropViewController)
    }
    
    public func cropViewController(_ cropViewController: CropViewController, didCropToCircularImage image: UIImage, withRect cropRect: CGRect, angle: Int) {
        updateImageViewWithImage(image, fromCropViewController: cropViewController)
    }
    
    public func updateImageViewWithImage(_ image: UIImage, fromCropViewController cropViewController: CropViewController) {
        self.btnProfilePic.setImage(image, for: .normal)
        self.btnProfileBottomIcon.isHidden = false
       // layoutImageView()
        cropViewController.dismiss(animated: true, completion: nil)
        self.SelectedImage = image.jpegData(compressionQuality:1)
    }

}
