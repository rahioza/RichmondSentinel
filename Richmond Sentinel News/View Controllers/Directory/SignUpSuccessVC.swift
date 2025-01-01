//
//  SignUpSuccessVC.swift
//  iTask
//
//  Created by Intelli on 2019-09-27.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class SignUpSuccessVC: UIViewController {

    @IBOutlet weak var btncontinue: UIButton!
    @IBOutlet weak var cns_leftToView: NSLayoutConstraint!
    @IBOutlet weak var cns_txtHeight: NSLayoutConstraint!
    @IBOutlet weak var vw_bg: UIView!
    @IBOutlet weak var vw_ipad_bg: UIView!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        appDelegate.blockRotation = true
        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
            self.cns_leftToView.constant = (35*UIScreen.main.bounds.size.width)/320
            self.cns_txtHeight.constant = 70
        }
        else
        {
            self.cns_leftToView.constant = (27*UIScreen.main.bounds.size.width)/320
            self.cns_txtHeight.constant = (35*UIScreen.main.bounds.size.width)/320
        }
        
        
        self.btncontinue.layer.cornerRadius = self.cns_txtHeight.constant/2
        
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
    
    @IBAction func btnContinue_Clicked(_ sender: Any)
    {
        if(AppDelegate.sharedDelegate().FetchMotionAuthStatus() == "Authorized")
        {
            if(AppDelegate.sharedDelegate().countFetchingSetupDone == false)
            {
                AppDelegate.sharedDelegate().setTotalSteps()
            }
            self.getListing()
        }
        else
        {
            CommonUtility.shared.showErrorAlertOnWindow(message: "Please allow Motion & Fitness permission for this app from Settings to keep counting your steps.")
            self.tabBarController?.tabBar.isHidden = false
            self.navigationController?.popToRootViewController(animated: false)
        }
    }
    override func viewDidLayoutSubviews()
    {
        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
            self.vw_bg.isHidden = true
            self.vw_ipad_bg.layer.cornerRadius = self.vw_ipad_bg.frame.size.height/2
        }
        else
        {
            self.vw_bg.layer.cornerRadius = self.vw_bg.frame.size.height/2
            self.vw_ipad_bg.isHidden = true
        }
    }
    
    
    func getListing()
    {
         self.act_indicator.startAnimating()
         self.view.isUserInteractionEnabled = false
         NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.users_steps_listing_api, parameters: nil)
         {
              (response) in

             self.act_indicator.stopAnimating()
             self.view.isUserInteractionEnabled = true

             if (response.error == nil)
             {
                 if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                 {
                                     
                    let DBVC = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "DashboardVC") as! DashboardVC
                    DBVC.Maxsteps = response.result[MainResponseListingConstant.keyUserMaxSteps].intValue
                    DBVC.userRank = response.result[MainResponseListingConstant.keyUserRank].intValue
                    DBVC.arUsers = response.result[MainResponseListingConstant.keyAllUsersListing].arrayValue.compactMap(ClsUser.init)
                    self.tabBarController?.tabBar.isHidden = true
                    self.navigationController?.pushViewController(DBVC, animated: false)
                    
                 }
                 else
                 {
                     self.showErrorAlert(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                 }
             }
             else
             {
                 if(response.error!.localizedDescription == ErrorMsg.keyTurnOnAppCellularData)
                 {
                     self.showAppCellularDataAlert(message: response.error!.localizedDescription)
                 }
                 else
                 {
                     self.showErrorAlert(message: response.error!.localizedDescription)
                 }
             }
         }
    }
}
