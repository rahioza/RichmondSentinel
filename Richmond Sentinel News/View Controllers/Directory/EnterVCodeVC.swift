//
//  EnterVCodeVC.swift
//  iTask
//
//  Created by Intelli on 2019-09-27.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class EnterVCodeVC: UIViewController, UITextFieldDelegate {

    @IBOutlet weak var cns_leftToView: NSLayoutConstraint!
    @IBOutlet weak var cns_backWidth: NSLayoutConstraint!
    @IBOutlet weak var cns_goWidth: NSLayoutConstraint!
    @IBOutlet weak var cns_goTop: NSLayoutConstraint!
    @IBOutlet weak var cns_createAccHeight: NSLayoutConstraint!
    @IBOutlet weak var cns_createBtmHeight: NSLayoutConstraint!
    @IBOutlet weak var cns_codeViewWidth: NSLayoutConstraint!
    @IBOutlet weak var cns_codeViewHeight: NSLayoutConstraint!
    @IBOutlet weak var vw_Number1: UIView!
    @IBOutlet weak var txtNumber4: UITextField!
    @IBOutlet weak var txtNumber3: UITextField!
    @IBOutlet weak var txtNumber2: UITextField!
    @IBOutlet weak var txtNumber1: UITextField!
    @IBOutlet weak var vw_Number4: UIView!
    @IBOutlet weak var vw_Number3: UIView!
    @IBOutlet weak var vw_Number2: UIView!
    @IBOutlet weak var cns_txtMargin: NSLayoutConstraint!
    @IBOutlet weak var lblErrorMessage: UILabel!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    
    var emailId : String = ""
    var IsCodeSent : String = "NO"
    var isExist = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        appDelegate.blockRotation = true
        
        if(self.IsCodeSent == "YES")
        {
            self.showErrorAlert("", message: "Verification code has been sent on \"\(AppDelegate.sharedDelegate().UserEmail)\"") //UserMob
        }
        
        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
            self.cns_leftToView.constant = (35*UIScreen.main.bounds.size.width)/320
            //self.cns_backWidth.constant = 22
            self.cns_goWidth.constant = 84
            self.cns_createAccHeight.constant = 60
            self.cns_createBtmHeight.constant = 4
            self.cns_codeViewHeight.constant = 90
            self.cns_codeViewWidth.constant = (self.cns_codeViewHeight.constant * 4) + 30
            
            self.vw_Number1.layer.cornerRadius = 9.0
            self.vw_Number2.layer.cornerRadius = 9.0
            self.vw_Number3.layer.cornerRadius = 9.0
            self.vw_Number4.layer.cornerRadius = 9.0
            self.txtNumber1.layer.cornerRadius = 9.0
            self.txtNumber2.layer.cornerRadius = 9.0
            self.txtNumber3.layer.cornerRadius = 9.0
            self.txtNumber4.layer.cornerRadius = 9.0
            
            self.cns_txtMargin.constant = -6
            
        }
        else
        {
            self.cns_leftToView.constant = (27*UIScreen.main.bounds.size.width)/320
            self.cns_goWidth.constant = (44*UIScreen.main.bounds.size.width)/320
        }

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
    
    func clearAllData()
    {
        self.txtNumber1.text = ""
        self.txtNumber2.text = ""
        self.txtNumber3.text = ""
        self.txtNumber4.text = ""
        self.view.endEditing(true)
        self.lblErrorMessage.text = ""
    }
    
    @IBAction func btnBack_Clicked(_ sender: Any)
    {
        appDelegate.blockRotation = false
        self.navigationController?.popViewController(animated: false)
    }

    @IBAction func btnResendCode_Clicked(_ sender: Any)
    {
        //UserMob
        let alert = UIAlertController(title: "Alert", message: "Verification code will be send on \(AppDelegate.sharedDelegate().UserEmail). Click Continue to send it. Click Change to change the Email.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Continue", style: .default, handler: { (action) in
            self.view.isUserInteractionEnabled = false
            self.act_indicator.startAnimating()
            self.CallResendCodeService()
        }))
        alert.addAction(UIAlertAction(title: "Change", style: .default, handler: { (action) in
            self.dismiss(animated: true, completion: nil)
            
            let alert2 = UIAlertController(title: "Change Email", message: "Enter the Email", preferredStyle: .alert)
            alert2.addTextField()
            alert2.addAction(UIAlertAction(title: "Change", style: .default, handler: { (action) in
                
                if(alert2.textFields!.count > 0)
                {
                    let textField = alert2.textFields![0]
                    if(textField.text?.trimmingCharacters(in: .whitespacesAndNewlines).count == 0)
                    {
                        //self.showMessageAlert(message: "Please enter EmailId.")
                        self.lblErrorMessage.text = "Please enter email."
                    }
                    else if(!textField.isValidEmail())
                    {
                        //self.showMessageAlert(message: "Please enter valid EmailId.")
                        self.lblErrorMessage.text = "Please enter valid email."
                    }
//                    let MobCount = (self.textField.text?.trimmingCharacters(in: .whitespacesAndNewlines).count)!
//                    else if(MobCount == 0)
//                    {
//                        //self.showMessageAlert(message: "Please enter EmailId.")
//                        self.lblErrorMessage.text = "Please enter mobile number."
//                    }
//                    else if(MobCount > 0 && (MobCount < 10 || MobCount > 10))
//                    {
//                        self.lblErrorMessage.text = "Please enter 10 digit mobile number."
//                    }
                    else
                    {
                        self.view.isUserInteractionEnabled = false
                        self.act_indicator.startAnimating()
                        self.CallChangeEmailMobileService(Value : textField.text!)
                    }
                }
            }))
            alert2.addAction(UIAlertAction(title: "Cancel", style: .default, handler: { (action) in
                self.dismiss(animated: true, completion: nil)
            }))
            self.present(alert2, animated: true, completion: nil)
            
        }))
        alert.addAction(UIAlertAction(title: "Cancel", style: .default, handler: { (action) in
            self.dismiss(animated: true, completion: nil)
        }))
        self.present(alert, animated: true, completion: nil)
    }
    
    @IBAction func btnVerificationCodeEntered(_ sender: Any)
    {
        self.view.endEditing(true)
        if(self.txtNumber1.text!.count == 1 && self.txtNumber2.text!.count == 1 && self.txtNumber3.text!.count == 1 && self.txtNumber4.text!.count == 1)
        {
//            if(AppDelegate.sharedDelegate().FetchMotionAuthStatus() == "Authorized")
//            {
                self.view.isUserInteractionEnabled = false
                self.act_indicator.startAnimating()
                self.CallVerificationCodeService()
//            }
//            else
//            {
//                self.showErrorAlert(message: "Please allow Motion & Fitness permission for this app from Settings to continue.")
//            }
        }
        else
        {
            //self.showMessageAlert(message: "Please enter Verification Code.")
            self.lblErrorMessage.text = "Please enter verification code."
        }
    }
    
    func CallVerificationCodeService()
    {
        let params : [String : Any] = [VerifyCodeParam.keyEmailId : self.emailId, VerifyCodeParam.keyVerificationCode : self.txtNumber1.text! + self.txtNumber2.text! + self.txtNumber3.text! + self.txtNumber4.text!]

        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.verify_code_api, parameters: params) { (response) in

            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    AppDelegate.sharedDelegate().UserIsVerified = "1"
                    self.clearAllData()
                    AppDelegate.sharedDelegate().StepsSetUp()
                    let SuccessVC = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "SignUpSuccessVC")
                    self.navigationController?.pushViewController(SuccessVC, animated: false)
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
    
    func CallResendCodeService()
    {
        let params : [String : Any] = [ResendCodeParam.keyEmailId : self.emailId]

        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.resend_code_api, parameters: params) { (response) in

            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    self.lblErrorMessage.text =  response.result[MainResponseCodeConstant.keyResponseText].stringValue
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
    
    func CallChangeEmailMobileService(Value : String)
    {
        let params : [String : Any] = [ChangeEmailMobileParam.keyName : ChangeEmailMobileParam.keyTypeEmail, ChangeEmailMobileParam.keyValue : Value, ChangeEmailMobileParam.keyIsExist : "\(self.isExist)"]

        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.update_user_data_api, parameters: params) { (response) in

            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    AppDelegate.sharedDelegate().UserEmail = Value
                    ///////////////////////////////// IF EMAIL ID CHANGED /////////////////
                    self.emailId = AppDelegate.sharedDelegate().UserEmail
                    self.lblErrorMessage.text =  response.result[MainResponseCodeConstant.keyResponseText].stringValue
                }
                else if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeFour)
                {
            
                    let alert = UIAlertController(title: "Error", message: "Account with same Email exist. Click Continue to use that account in this device but all the steps data will be cleared. Click Cancel to enter another Email.", preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: "Continue", style: .default, handler: { (action) in
                        self.view.isUserInteractionEnabled = false
                        self.act_indicator.startAnimating()
                        self.isExist = 1
                        self.CallChangeEmailMobileService(Value : Value)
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
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let maxLength = 1
        let currentString: NSString = textField.text! as NSString
        let newString: NSString =
            currentString.replacingCharacters(in: range, with: string) as NSString
    
        
        
        if(newString.length == maxLength)
        {
            self.perform(#selector(moveToNextTxtFld), with: textField.tag, afterDelay: 0.1)
        }
    
        return newString.length <= maxLength
    }
    
    @objc func moveToNextTxtFld(_ tg : NSNumber)
    {
        if let txtField1 = self.view.viewWithTag(Int(truncating: tg) + 1) as? UITextField {
            txtField1.becomeFirstResponder()
        }
    }

}
