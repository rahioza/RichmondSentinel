//
//  MoreViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-18.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import SVProgressHUD
import CoreLocation

class MoreViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    @IBOutlet weak var vw_navigation: UIView!
    @IBOutlet weak var tblMoreList: UITableView!
    var MoreList : [(String, String)] = []
    var isSettingOpened : Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        //self.view.backgroundColor = UIColor.ColorCodes.navigationbar
        //("Step Up Richmond","icon_step_up"),
        self.MoreList = [("Contact Us","Contact"), ("About Us","AboutUs"), ("Place An Ad","PlaceAnAdv"), ("Privacy Policy", "Privacy"), ("Terms Of Use", "Terms"), ("Settings", "Settings")]
        
        self.tblMoreList.register(UINib.init(nibName: "MoreTblCell", bundle: nil), forCellReuseIdentifier: "MoreTblCell")
        self.tblMoreList.register(UINib.init(nibName: "MoreStaticSettingsTblCell", bundle: nil), forCellReuseIdentifier: "MoreStaticSettingsTblCell")
        
        NotificationCenter.default.addObserver(self, selector: #selector(LocationStatusUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyLocationSettingsChangedNotification), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(SoundAlertStatusUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keySoundAlertSettingsChangedNotification), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(NotificationStatusUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyNotificationSettingsChangedNotification), object: nil)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.tabBarController?.tabBar.isHidden = false
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: NotificationNamesConstant.keyLocationSettingsChangedNotification), object: nil)
    }
    
    // MARK: - TableView
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return (indexPath.row == AppDelegate.sharedDelegate().StaticMoreRows - 1) ?  218.0 : 44.0
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return (self.isSettingOpened) ? self.MoreList.count + 1 + AppDelegate.sharedDelegate().MoreCategoryArray.count : self.MoreList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {

        if(indexPath.row == AppDelegate.sharedDelegate().StaticMoreRows - 1)
        {
            let cell = tableView.dequeueReusableCell(withIdentifier: "MoreStaticSettingsTblCell", for: indexPath) as! MoreStaticSettingsTblCell
            cell.selectionStyle = .none
            
            cell.sw_sound_notification.addTarget(self, action: #selector(SoundNotificationchanged), for: .valueChanged)
            cell.sw_sound_notification.isOn = (AppDelegate.sharedDelegate().isSoundAlertOn == "1")
            
            cell.sw_all_notification.addTarget(self, action: #selector(AllNotificationchanged), for: .valueChanged)
            cell.sw_all_notification.isOn = (AppDelegate.sharedDelegate().allowAllNotificationsSetting == "1")
            cell.sw_location_detection.addTarget(self, action: #selector(LocationSwitchchanged), for: .valueChanged)
            cell.sw_location_detection.isOn = (AppDelegate.sharedDelegate().LocationDetectionSetting == "1")

            return cell
        }
        else
        {
            let cell = tableView.dequeueReusableCell(withIdentifier: "MoreTblCell", for: indexPath) as! MoreTblCell
        
            cell.selectionStyle = .none
            cell.imgLeadingConstrant.constant = 15
            cell.imgIcon.isHidden = false
        
            if(indexPath.row < AppDelegate.sharedDelegate().StaticMoreRows - 1)
            {
                cell.sw_notification.isHidden = true
                cell.lblTitle?.text = self.MoreList[indexPath.row].0
                cell.imgIcon.image = UIImage(named: self.MoreList[indexPath.row].1)
                cell.lblSeparator.isHidden = false
                cell.lblTitle?.textColor = UIColor.ColorCodes.MorePageCategoryColor
            }
            else
            {
                let objCat =  AppDelegate.sharedDelegate().MoreCategoryArray[indexPath.row - AppDelegate.sharedDelegate().StaticMoreRows]
                cell.sw_notification.isHidden = false
                cell.sw_notification.addTarget(self, action: #selector(notificationsettingschanged), for: .valueChanged)
                cell.sw_notification.tag = indexPath.row - AppDelegate.sharedDelegate().StaticMoreRows

                cell.sw_notification.isOn = (Int(objCat.IsNotificationOn) == 1)

                cell.imgLeadingConstrant.constant = 51
                if(objCat.Childs.count > 0 || Int(objCat.Level)! > 0)
                {
                    cell.lblSeparator.isHidden = true
                }
                else
                {
                    cell.lblSeparator.isHidden = false
                }

                if(AppDelegate.sharedDelegate().MoreSeparatorArray.contains(indexPath.row))
                {
                    cell.lblSeparator.isHidden = false
                }

                if(Int(objCat.Level) == 0)
                {
                    cell.imgIcon.isHidden = false
                    cell.imgIcon.sd_setImage(with: URL(string: objCat.IconImage!.ChangeSpacetoPer20()), placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
                    cell.lblTitle?.text = objCat.CategoryName
                    cell.lblTitle?.textColor = UIColor.ColorCodes.MorePageCategoryColor
                }
                else
                {
                    cell.imgIcon.isHidden = true
                    cell.lblTitle?.text = objCat.CategoryName
                    cell.lblTitle?.textColor = UIColor.ColorCodes.MorePageSubCategoryColor
                }
            }
        
            return cell
        }
        
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
     
        if(indexPath.row < AppDelegate.sharedDelegate().StaticMoreRows - 2)
        {
            self.tabBarController?.tabBar.isHidden = true
        }
        
//        if(indexPath.row == 0)
//        {
//            if(AppDelegate.sharedDelegate().UserEmail.count > 0)
//            {
//                if(AppDelegate.sharedDelegate().UserIsVerified == "1")
//                {
//                    if(AppDelegate.sharedDelegate().FetchMotionAuthStatus() == "Authorized")
//                    {
//                        let DBVC = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "DashboardVC") as! DashboardVC
//                        self.tabBarController?.tabBar.isHidden = true
//                        self.navigationController?.pushViewController(DBVC, animated: false)
//                    }
//                    else
//                    {
//                         self.showErrorAlert(message: "Please allow Motion & Fitness permission for this app from Settings to continue.")
//                    }
//                }
//                else
//                {
//                    let vc : EnterVCodeVC = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "EnterVCodeVC") as! EnterVCodeVC
//                    vc.emailId = AppDelegate.sharedDelegate().UserEmail
//                    self.tabBarController?.tabBar.isHidden = true
//                    self.navigationController?.pushViewController(vc, animated: false)
//                }
//            }
//            else
//            {
//                let RegVC = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "SignUpVC") as! SignUpVC
//                self.tabBarController?.tabBar.isHidden = true
//                self.navigationController?.pushViewController(RegVC, animated: false)
//            }
//        }
        
        if(indexPath.row == 0)
        {
            let VC = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "ContactUsViewController") as! ContactUsViewController
            self.navigationController?.pushViewController(VC, animated: false)
        }
        else if(indexPath.row == 2)
        {
            let VC = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "BookAnAdViewController") as! BookAnAdViewController
            VC.calledFrom = "ContactUs"
            self.navigationController?.pushViewController(VC, animated: false)
        }
        else if(indexPath.row == 1 ||  indexPath.row == 3 || indexPath.row == 4)
        {
            let VC = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "StaticDataViewController") as! StaticDataViewController
            VC.ContentFor = (indexPath.row == 1) ? "AboutUs" : ((indexPath.row == 3) ? "PrivacyPolicy" : "TermsOfUse")
            self.navigationController?.pushViewController(VC, animated: false)
        }
        else if(indexPath.row == AppDelegate.sharedDelegate().StaticMoreRows - 2)
        {
            self.isSettingOpened = !self.isSettingOpened
            self.tblMoreList.reloadData()
        }
    }
    
    @IBAction func btnHome_Clicked(_ sender: Any) {
        AppDelegate.sharedDelegate().loadTabView()
    }
    
    func checkLocationisEnabaledAndAllowed() -> Bool
    {
        var isOn = false
        if CLLocationManager.locationServicesEnabled()
        {
            switch CLLocationManager.authorizationStatus()
            {
                case .notDetermined, .restricted, .denied:
                    isOn = false
                case .authorizedAlways, .authorizedWhenInUse:
                    isOn = true
            @unknown default:
                 isOn = false
            }
        }
        return isOn
    }
    
    func RedirectToAppSettings(Msg : String)
    {
        let alert = UIAlertController(title: title, message: Msg, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Ok", style: .default, handler: { (action) in
            
                guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else {
                    return
                }
                
                if UIApplication.shared.canOpenURL(settingsUrl) {
                    UIApplication.shared.open(settingsUrl, completionHandler: { (success) in
                        print("Settings opened: \(success)") // Prints true
                    })
                }
        }))
        
        DispatchQueue.main.async {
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
    
    @objc func LocationStatusUpdated(notification : NSNotification)
    {
        if(self.isSettingOpened)
        {
            let tblcell = self.tblMoreList.cellForRow(at: IndexPath(row: AppDelegate.sharedDelegate().StaticMoreRows - 1, section: 0)) as! MoreStaticSettingsTblCell
            tblcell.sw_location_detection.isOn = false
        }
    }
    
    @objc func SoundAlertStatusUpdated(notification : NSNotification)
    {
        if(self.isSettingOpened)
        {
            let tblcell = self.tblMoreList.cellForRow(at: IndexPath(row: AppDelegate.sharedDelegate().StaticMoreRows - 1, section: 0)) as! MoreStaticSettingsTblCell
            tblcell.sw_sound_notification.isOn = false
        }
    }
    
    @objc func NotificationStatusUpdated(notification : NSNotification)
    {
        self.tblMoreList.reloadData()
//        let tblcell = self.tblMoreList.cellForRow(at: IndexPath(row: AppDelegate.sharedDelegate().StaticMoreRows - 1, section: 0)) as! MoreStaticSettingsTblCell
//        tblcell.sw_all_notification.isOn = false
    }
    
    @objc func LocationSwitchchanged(sw : UISwitch)
    {
        let val : Int = sw.isOn ? 1 : 0
        if(sw.isOn)
        {
            if(self.checkLocationisEnabaledAndAllowed() == true)
            {
                AppDelegate.sharedDelegate().determineMyCurrentLocation()
                self.UpdateLocationSettingsOnserver(status_val: "\(val)")
            }
            else
            {
                self.RedirectToAppSettings(Msg : "Please turn on location for this app from device Settings.")
                let tblcell = self.tblMoreList.cellForRow(at: IndexPath(row: AppDelegate.sharedDelegate().StaticMoreRows - 1, section: 0)) as! MoreStaticSettingsTblCell
                tblcell.sw_location_detection.isOn = false
            }
        }
        else
        {
            AppDelegate.sharedDelegate().stopFetchingCurrentLocation()
            self.UpdateLocationSettingsOnserver(status_val: "\(val)")
        }
    }
    
    
    @objc func SoundNotificationchanged(sw : UISwitch)
    {
        let val : Int = sw.isOn ? 1 : 0
        
        if(sw.isOn)
        {
            AppDelegate.sharedDelegate().CheckNotificationSoundPermission(){ (permission) in
                    if(permission == true)
                    {
                        self.UpdateSoundSettingsOnServer(val: val)
                    }
                    else
                    {
                        DispatchQueue.main.async(execute: {
                            self.RedirectToAppSettings(Msg : "Please turn on Sound Notification for this app from device Settings.")
                            let tblcell = self.tblMoreList.cellForRow(at: IndexPath(row: AppDelegate.sharedDelegate().StaticMoreRows - 1, section: 0)) as! MoreStaticSettingsTblCell
                            tblcell.sw_sound_notification.isOn = false
                        })
                    }
                }
        }
        else
        {
            self.UpdateSoundSettingsOnServer(val: val)
        }
            
    }
        
    func UpdateSoundSettingsOnServer(val : Int)
    {
        self.tblMoreList.isUserInteractionEnabled = false
        SVProgressHUD.show()
        
        CommonUtility.shared.UpdateSoundAlertSettingsOnserver(status_val: "\(val)")
        {
            (response) in
            
            var isfailure : Bool = true
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    isfailure = false
                    AppDelegate.sharedDelegate().isSoundAlertOn = "\(val)"
                    CommonUtility.shared.setIsSoundAlertOn(str: "\(val)")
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
            
            if(isfailure)
            {
                let tblcell = self.tblMoreList.cellForRow(at: IndexPath(row: AppDelegate.sharedDelegate().StaticMoreRows - 1, section: 0)) as! MoreStaticSettingsTblCell
                tblcell.sw_sound_notification.isOn = !tblcell.sw_sound_notification.isOn
            }
            SVProgressHUD.dismiss()
            self.tblMoreList.isUserInteractionEnabled = true
        }
    }
    
    @objc func AllNotificationchanged(sw : UISwitch)
    {
        let val : Int = sw.isOn ? 1 : 0
        if(sw.isOn)
        {
            AppDelegate.sharedDelegate().CheckNotificationPermission(){ (permission) in
                if(permission == true)
                {
                    self.ChangeSettingsOnserver(objCat: ClsCategory(), status_val: "\(val)", isAll : true)
                }
                else
                {
                    DispatchQueue.main.async(execute: {
                        self.RedirectToAppSettings(Msg : "Please turn on Notification for this app from device Settings.")
                        let tblcell = self.tblMoreList.cellForRow(at: IndexPath(row: AppDelegate.sharedDelegate().StaticMoreRows - 1, section: 0)) as! MoreStaticSettingsTblCell
                        tblcell.sw_all_notification.isOn = false
                    })
                }
            }
        }
        else
        {
            self.ChangeSettingsOnserver(objCat: ClsCategory(), status_val: "\(val)", isAll : true)
        }
        
    }
    
    @objc func notificationsettingschanged(sw : UISwitch)
    {
        //print("tag is \(sw.tag) and val is \(sw.isOn)")
        let objCat = AppDelegate.sharedDelegate().MoreCategoryArray[sw.tag]
        let val : Int = sw.isOn ? 1 : 0
        
        if(sw.isOn)
        {
            AppDelegate.sharedDelegate().CheckNotificationPermission(){ (permission) in
                if(permission == true)
                {
                    self.ChangeSettingsOnserver(objCat: objCat, status_val: "\(val)", currentTag : sw.tag)
                }
                else
                {
                    DispatchQueue.main.async(execute: {
                        self.RedirectToAppSettings(Msg : "Please turn on Notification for this app from device Settings.")
                        let tblcell = self.tblMoreList.cellForRow(at: IndexPath(row: AppDelegate.sharedDelegate().StaticMoreRows + sw.tag, section: 0)) as! MoreTblCell
                        tblcell.sw_notification.isOn = !tblcell.sw_notification.isOn
                    })
                }
            }
        }
        else
        {
            self.ChangeSettingsOnserver(objCat: objCat, status_val: "\(val)", currentTag : sw.tag)
        }
    }
    
    func findSubCategoriesAndApplyValues(subCategories : [ClsCategory], sw_val : String)
    {
        if(subCategories.count > 0)
        {
            for subcat in subCategories
            {
                subcat.IsNotificationOn = sw_val
                self.findSubCategoriesAndApplyValues(subCategories: subcat.Childs, sw_val: sw_val)
            }
        }
    }
    
    
    func ChangeSettingsOnserver(objCat : ClsCategory, status_val : String, isAll : Bool = false, currentTag : Int = 0)
    {
        self.tblMoreList.isUserInteractionEnabled = false
        SVProgressHUD.show()
        
        if(isAll)
        {
           objCat.CategoryId = 0
        }
       
        var isfailure : Bool = true
        
        CommonUtility.shared.UpdateNotificationSettingsOnserver(CategoryId:  objCat.CategoryId, status_val: status_val)
        {
            (response) in
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    isfailure = false
                    if(isAll)
                    {
                        AppDelegate.sharedDelegate().MoreCategoryArray.forEach({ $0.IsNotificationOn = status_val})
                        AppDelegate.sharedDelegate().allowAllNotificationsSetting = status_val
                        CommonUtility.shared.setAllowAllNotificationSettings(str: status_val)
                        self.tblMoreList.reloadData()
                    }
                    else
                    {
                        objCat.IsNotificationOn = status_val
                        if(objCat.ParentId == 0 && objCat.Childs.count > 0)
                        {
                            self.findSubCategoriesAndApplyValues(subCategories: objCat.Childs, sw_val : objCat.IsNotificationOn)
                            self.tblMoreList.reloadData()
                        }
                    }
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
            
            if(isfailure)
            {
                if(isAll)
                {
                       let tblcell = self.tblMoreList.cellForRow(at: IndexPath(row: AppDelegate.sharedDelegate().StaticMoreRows - 1, section: 0)) as! MoreStaticSettingsTblCell
                       tblcell.sw_all_notification.isOn = !tblcell.sw_all_notification.isOn
                }
                else
                {
                    let tblcell = self.tblMoreList.cellForRow(at: IndexPath(row: AppDelegate.sharedDelegate().StaticMoreRows + currentTag, section: 0)) as! MoreTblCell
                    tblcell.sw_notification.isOn = !tblcell.sw_notification.isOn
                }
            }
            SVProgressHUD.dismiss()
            self.tblMoreList.isUserInteractionEnabled = true
        }
    }
    
    
    func UpdateLocationSettingsOnserver(status_val : String)
    {
        self.tblMoreList.isUserInteractionEnabled = false
        SVProgressHUD.show()
        
        CommonUtility.shared.UpdateLocationSettingsOnserver(status_val: status_val){
            (response) in
        
            var isfailure : Bool = true
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    isfailure = false
                    AppDelegate.sharedDelegate().LocationDetectionSetting = status_val
                    CommonUtility.shared.setLocationDetectionSettings(str: status_val)
                    
                    AppDelegate.sharedDelegate().isLocationChanged = true
                }
                else
                {
                    self.showErrorAlert(message: response.error!.localizedDescription)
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
            
            if(isfailure)
            {

                let tblcell = self.tblMoreList.cellForRow(at: IndexPath(row: AppDelegate.sharedDelegate().StaticMoreRows - 1, section: 0)) as! MoreStaticSettingsTblCell
                tblcell.sw_location_detection.isOn = !tblcell.sw_location_detection.isOn
            }
            SVProgressHUD.dismiss()
            self.tblMoreList.isUserInteractionEnabled = true
        }
    }
}
