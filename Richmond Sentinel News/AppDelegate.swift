//
//  AppDelegate.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-01-16.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import IQKeyboardManagerSwift
import UserNotifications
import CoreLocation
import KeychainAccess
//import Fabric
//import Crashlytics


 var appDelegate: AppDelegate = UIApplication.shared.delegate as! AppDelegate

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate, UITabBarControllerDelegate, UNUserNotificationCenterDelegate, CLLocationManagerDelegate {

    var window: UIWindow?
    var AllCategoryArray = [ClsCategory]()
    var ArticleCategoryArray = [ClsCategory]()
    var MoreCategoryArray = [ClsCategory]()
    var CouponCategoryArray = [ClsCategory]()
    var AuthorArray = [ClsAuthor]()
    var MoreArray = [ClsCategory]()
    var SelectedCatTitle = ""
    var locationManager:CLLocationManager!
    var StaticMoreRows = 7
    var MoreSeparatorArray : [Int] = []
    var UniqueDeviceId : String = ""
    var UserId : String = ""
    var deviceToken : String = ""
    var allowAllNotificationsSetting : String = ""
    var LocationDetectionSetting : String = ""
    var userLatitude : String = ""
    var userLongitude : String = ""
    var isSoundAlertOn : String = ""
    var BookmarkSortOptions : [ClsSortOptions] = []
    var SearchSortOptions : [ClsSortOptions] = []
    var isDeviceTokenSet : Bool = false
    var AuthenticationToken : String = ""
    var ContactEmailId = ""
    var AdvEmailId = ""
    var ContactPhone = ""
    var AdvPhone = [String]()
    var OfficeDays = ""
    var OfficeHours = ""
    var MailingAddress = ""
    var GoogleMapUrl = ""
    var PlaceAnAdvImageUrl = ""
    var TabPlaceAnAdvImageUrl = ""
    var StartDateRange_for_bookmark : Date?
    var EndDateRange_for_bookmark : Date?
    var arr_selected_author_for_bookmark = [Int]()
    var arr_selected_category_for_bookmark = [Int]()
    var isDateFilterApplied_for_bookmark = false
    var isVideos_selected_for_bookmark = false
    var StartDateRange_for_search : Date?
    var EndDateRange_for_search : Date?
    var arr_selected_author_for_search = [Int]()
    var arr_selected_category_for_search = [Int]()
    var isDateFilterApplied_for_search = false
    var isVideos_selected_for_search = false
    var LocationPermissionAskedAndAllowed = false
    var isFromAppLaunch = true
    var isvideoListingSoundOn = false
    var isLocationChanged = false
    var LastlySelectedIndex = 0
    var CurrentDevice = "iphone"
    
    //MARK:- Shared Delegate
    class func sharedDelegate() -> AppDelegate
    {
        return appDelegate
    }
    
    //MARK:- LifeCycle Methods
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.

        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
            CurrentDevice = "ipad"
        }
        
        //Fabric.with([Crashlytics.self])
        IQKeyboardManager.shared.enable = true
        IQKeyboardManager.shared.toolbarConfiguration.placeholderConfiguration.showPlaceholder = false
        
        locationManager = CLLocationManager()
        locationManager.delegate = self
        
        self.deviceToken = CommonUtility.shared.getAPNsDeviceToken()
        CommonUtility.shared.TabBarAppearanceSetUp()
        self.configureNotification()
        
        self.BookmarkSortOptions = CommonUtility.shared.setUpSortOption()
        self.SearchSortOptions = CommonUtility.shared.setUpSortOption()
        
        self.allowAllNotificationsSetting = CommonUtility.shared.getAllowAllNotificationSettings()
//        if(self.allowAllNotificationsSetting == "")
//        {
//            self.allowAllNotificationsSetting = "1"
//        }
        
        self.LocationDetectionSetting = CommonUtility.shared.getLocationDetectionSettings()
        if(self.LocationDetectionSetting == "")
        {
            self.LocationDetectionSetting = "0"
            self.LocationPermissionAskedAndAllowed = true
            self.determineMyCurrentLocation()
        }
        else if(self.LocationDetectionSetting == "1")
        {
            self.determineMyCurrentLocation()
        }
        
        self.AuthenticationToken = CommonUtility.shared.getAPIToken()
        if(AuthenticationToken.count > 0)
        {
            self.isDeviceTokenSet = true
        }
    
        self.userLatitude = CommonUtility.shared.getUserLatitude()
        self.userLongitude = CommonUtility.shared.getUserLongitude()
        
        self.UserId = CommonUtility.shared.getUserId()
        if(self.UserId == "")
        {
            self.setUpUserDetailsOnServer()
            //self.isSoundAlertOn = "1"
            //CommonUtility.shared.setIsSoundAlertOn(str: self.isSoundAlertOn)
        }
        else
        {
            self.CallgetAllCategoryList()
            self.isSoundAlertOn = CommonUtility.shared.getIsSoundAlertOn()
        }
        
        NotificationCenter.default.addObserver(self, selector: #selector(AppDelegate.rotated), name: UIDevice.orientationDidChangeNotification, object: nil)
        
//        let notificationOption = launchOptions?[.remoteNotification]
//
//        // 1
//        if let notification = notificationOption as? [String: AnyObject]{
//            //,let aps = notification["aps"] as? [String: AnyObject] {
//
//            if(notification[PushNotificationKeysConstant.keyArticleId] != nil)
//            {
//                let ArticleId = notification[PushNotificationKeysConstant.keyArticleId] as! String
//                self.RedirectToNewsDetails(ArticleId)
//            }
//           print("sent dictionary information is \(notification)")
//        }
        
        return true
    }
    
    @objc func rotated()
    {
        if #available(iOS 13.0, *), CurrentDevice == "iphone"
        {
           // print("FRame here is ........... \(window!.safeAreaLayoutGuide.layoutFrame)")
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.0)
            {
                if let vw = UIApplication.shared.keyWindow?.viewWithTag(18345)
                {
                    UIApplication.shared.keyWindow?.viewWithTag(18345)?.layoutIfNeeded()
                    switch UIDevice.current.orientation {
                    case .portrait:
                        vw.isHidden = false
                    case .landscapeLeft:
                        vw.isHidden = true
                    case .landscapeRight:
                        vw.isHidden = true
                    default:
                        print("no change needed")
                    }
                }
                else
                {
                    CommonUtility.shared.setStatusBarAppearance()
                }
            }
        }
//        else if #available(iOS 13.0, *), CurrentDevice == "ipad"
//        {
//            if let vw = UIApplication.shared.keyWindow?.viewWithTag(18345)
//            {
//                vw.setNeedsLayout()
//                vw.layoutIfNeeded()
//            }
//        }
    }
    
    @objc func RedirectToNewsDetails(_ userInfo : NSDictionary)
    {
        if((self.window?.rootViewController as? UITabBarController) != nil)
        {
            let ArticleId = userInfo[PushNotificationKeysConstant.keyId] as! String
            let NewsDetailVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "NewsDetailsViewController") as! NewsDetailsViewController
            NewsDetailVC.HeaderTitle = userInfo[PushNotificationKeysConstant.keyTitle] as! String
            NewsDetailVC.NewsId = Int(ArticleId)!
            
            let tabbarVC = self.window?.rootViewController as! UITabBarController
            let navVC = tabbarVC.selectedViewController as! UINavigationController
            tabbarVC.tabBar.isHidden = true
            navVC.pushViewController(NewsDetailVC, animated: false)
        }
        else
        {
            self.perform(#selector(RedirectToNewsDetails(_ :)), with: userInfo, afterDelay: 1)
        }
    }
    
    @objc func RedirectToVideoDetails(_ userInfo : NSDictionary)
    {
        if((self.window?.rootViewController as? UITabBarController) != nil)
        {
            let VideoId = userInfo[PushNotificationKeysConstant.keyId] as! String
            let NewsDetailVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "VideoDetailsViewController") as! VideoDetailsViewController
            NewsDetailVC.HeaderTitle = userInfo[PushNotificationKeysConstant.keyTitle] as! String
            NewsDetailVC.NewsId = Int(VideoId)!
            
            let tabbarVC = self.window?.rootViewController as! UITabBarController
            let navVC = tabbarVC.selectedViewController as! UINavigationController
            tabbarVC.tabBar.isHidden = true
            navVC.pushViewController(NewsDetailVC, animated: false)
        }
        else
        {
            self.perform(#selector(RedirectToVideoDetails(_ :)), with: userInfo, afterDelay: 1)
        }
    }
    
    @objc func RedirectToCouponDetails(_ userInfo : NSDictionary)
    {
        if((self.window?.rootViewController as? UITabBarController) != nil)
        {
            let CouponId = userInfo[PushNotificationKeysConstant.keyId] as! String
            let CouponDetailVC = StoryBoardConstant.COUPON_STORYBOARD.instantiateViewController(withIdentifier: "CouponDetailsViewController") as! CouponDetailsViewController
            CouponDetailVC.CouponId = Int(CouponId)!
            CouponDetailVC.CouponCategory = userInfo[PushNotificationKeysConstant.keyTitle] as! String
            
            let tabbarVC = self.window?.rootViewController as! UITabBarController
            let navVC = tabbarVC.selectedViewController as! UINavigationController
            tabbarVC.tabBar.isHidden = true
            navVC.pushViewController(CouponDetailVC, animated: false)
        }
        else
        {
            self.perform(#selector(RedirectToCouponDetails(_ :)), with: userInfo, afterDelay: 1)
        }
    }
    
    func applicationWillResignActive(_ application: UIApplication) {
        // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
        // Use this method to pause ongoing tasks, disable timers, and invalidate graphics rendering callbacks. Games should use this method to pause the game.
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
        // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
    }

    func applicationWillEnterForeground(_ application: UIApplication) {
        // Called as part of the transition from the background to the active state; here you can undo many of the changes made on entering the background.
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        
        if(self.isFromAppLaunch)
        {
            self.isFromAppLaunch = false
        }
        else
        {
            self.determineMyCurrentLocation()
        }
        
        if CommonUtility.shared.getAllowAllNotificationSettings() != ""
        {
//            if(CommonUtility.shared.getAllowAllNotificationSettings() == "0" && self.deviceToken == "")
//            {
//                UIApplication.shared.registerForRemoteNotifications()
//            }
            self.CheckNotificationPermission()
            {
                (permission) in
                if(permission){
                }
                else
                {
                    self.updateNotificationSettingsOnServer("0")
                }
            }
        }
        
        if CommonUtility.shared.getIsSoundAlertOn() != ""
            //, #available(iOS 10.0, *) {
        {
            self.CheckNotificationSoundPermission()
            {
                (permission) in
                if(permission){}
                else
                {
                    self.updateSoundAlertSettingsOnServer("0")
                }
            }
        
//            UNUserNotificationCenter.current().getNotificationSettings(){ (setttings) in
//
//                if(setttings.soundSetting == .enabled)
//                {
//                    //self.updateSoundAlertSettingsOnServer("1")
//                }
//                else
//                {
//                    self.updateSoundAlertSettingsOnServer("0")
//                }
//            }
        }
        
        // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
    }

    func CheckNotificationPermission(withCompletionHandler completionHandler: @escaping (Bool) -> Void)
    {
        //if #available(iOS 10.0, *) {
            UNUserNotificationCenter.current().getNotificationSettings() { (settings) in
                if settings.authorizationStatus == .authorized
                {
                    completionHandler(true)
                }
                else
                {
                     completionHandler(false)
                }
            }
       // }
        
       // completionHandler(true)
    }
    
    func CheckNotificationSoundPermission(withCompletionHandler completionHandler: @escaping (Bool) -> Void)
    {
       // if #available(iOS 10.0, *) {
            UNUserNotificationCenter.current().getNotificationSettings() { (settings) in
                if settings.authorizationStatus == .authorized
                {
                    if(settings.soundSetting == .enabled)
                    {
                        completionHandler(true)
                    }
                    else
                    {
                        completionHandler(false)
                    }
                }
                else
                {
                    completionHandler(false)
                }
                
            }
      //  }
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
    }
    
   
    //MARK:- Set Up user, device Id
    
    func setUpUserDetailsOnServer()
    {
        self.UniqueDeviceId = CommonUtility.shared.getUniqueDeviceId()
        if(self.UniqueDeviceId == "")
        {
            self.FetchOrSetDeviceId()
        }
        self.CallUserSetUpService()
    }
    
    func FetchOrSetDeviceId()
    {
        let keychain = Keychain(service: "RSUniqueIDs")
        if(keychain["UIDForSinglePush"] == nil)
        {
            keychain["UIDForSinglePush"] = UUID().uuidString
            CommonUtility.shared.setUniqueDeviceId(str: keychain["UIDForSinglePush"]!)
        }
        else
        {
            CommonUtility.shared.setUniqueDeviceId(str: keychain["UIDForSinglePush"]!)
        }
        
        self.UniqueDeviceId = keychain["UIDForSinglePush"]!
    }
    
    func CallUserSetUpService()
    {
        let params : [String : Any] = [SetUserRequestKey.keyDeviceType : currentDeviceType, SetUserRequestKey.keyDeviceUniqueId : self.UniqueDeviceId, SetUserRequestKey.keyiPadOriPhone : (self.CurrentDevice == "ipad") ? "2" : "1"]
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.set_user_on_server_api, parameters: params) { (response) in
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    self.UserId = response.result[GetUserResponseKey.keyUserId].stringValue
                    CommonUtility.shared.setUserId(str: self.UserId)
                    
//                 if(response.result[GetUserResponseKey.keyAllowAllNotificationSettings].exists())
//                    {
//                        self.allowAllNotificationsSetting = response.result[GetUserResponseKey.keyAllowAllNotificationSettings].stringValue
//                        CommonUtility.shared.setAllowAllNotificationSettings(str: self.allowAllNotificationsSetting)
//                    }
//                    if(response.result[GetUserResponseKey.keyLocationDetection].exists())
//                    {
//                        self.LocationDetectionSetting = response.result[GetUserResponseKey.keyLocationDetection].stringValue
//                        CommonUtility.shared.setLocationDetectionSettings(str: self.LocationDetectionSetting)
//                    }
                    if(response.result[GetUserResponseKey.keyAuthenticationToken].exists())
                    {
                        self.AuthenticationToken = response.result[GetUserResponseKey.keyAuthenticationToken].stringValue
                        CommonUtility.shared.setAPIToken(str: self.AuthenticationToken)
                        self.isDeviceTokenSet = true
                    }
                    self.CallgetAllCategoryList()
                }
                else
                {
                     CommonUtility.shared.showErrorAlertOnWindow(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                }
            }
            else
            {
                  if(response.error!.localizedDescription == ErrorMsg.keyTurnOnAppCellularData)
                  {
                      CommonUtility.shared.showAppCellularDataAlertOnWindow(message: response.error!.localizedDescription)
                  }
                  else
                  {
                      CommonUtility.shared.showErrorAlertOnWindow(message: response.error!.localizedDescription)
                  }
            }
        }
    }
    
    
    @objc func CallUpdateUserToken()
    {
        if(self.UserId != "")
        {
            let params : [String : Any] = [SetUserTokenKey.keyDeviceToken : self.deviceToken]
            NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.update_device_token_api, parameters: params) { (response) in
            
                if (response.error == nil)
                {
                    if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                    {
                    }
                    else
                    {
                        CommonUtility.shared.showErrorAlertOnWindow(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                    }
                }
                else
                {
                     if(response.error!.localizedDescription == ErrorMsg.keyTurnOnAppCellularData)
                     {
                         CommonUtility.shared.showAppCellularDataAlertOnWindow(message: response.error!.localizedDescription)
                     }
                     else
                     {
                         CommonUtility.shared.showErrorAlertOnWindow(message: response.error!.localizedDescription)
                     }
                }
            }
        }
        else
        {
            self.perform(#selector(CallUpdateUserToken), with: nil, afterDelay: 1)
        }
    }
    
    
    @objc func CallUpdateUserLocation()
    {
        if(self.UserId != "")
        {
            let params : [String : Any] = [SetUserLocationKey.keyLatitude : self.userLatitude, SetUserLocationKey.keyLongitude : self.userLongitude]
            NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.update_location_api, parameters: params) { (response) in
                
                if (response.error == nil)
                {
                    if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                    {
                    }
                    else
                    {
                        CommonUtility.shared.showErrorAlertOnWindow(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                    }
                }
                else
                {
                    if(response.error!.localizedDescription == ErrorMsg.keyTurnOnAppCellularData)
                    {
                        CommonUtility.shared.showAppCellularDataAlertOnWindow(message: response.error!.localizedDescription)
                    }
                    else
                    {
                        CommonUtility.shared.showErrorAlertOnWindow(message: response.error!.localizedDescription)
                    }
                }
            }
        }
        else
        {
            self.perform(#selector(CallUpdateUserLocation), with: nil, afterDelay: 1)
        }
    }
    
    
    //MARK:- Categories Fetch
    func CallgetAllCategoryList()
    {
       // let param : [String : Any] = [SetUserRequestKey.keyUserId : self.UserId]
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.category_list_api, parameters: nil) { (response) in
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    if(self.ArticleCategoryArray.count == 0)
                    {
                        self.AllCategoryArray = response.result[MainResponseListingConstant.keyCategoryListing].arrayValue.compactMap(ClsCategory.init)
                    
                        self.CouponCategoryArray = response.result[MainResponseListingConstant.keyCouponCategoryListing].arrayValue.compactMap(ClsCategory.init)
                        
                        self.AuthorArray = response.result[MainResponseListingConstant.keyAuthorListing].arrayValue.compactMap(ClsAuthor.init)
                    
                        self.ArticleCategoryArray = response.result[MainResponseListingConstant.keyMenuCategoryListing].arrayValue.compactMap(ClsCategory.init)
                            //AppDelegate.sharedDelegate().AllCategoryArray.filter({ $0.IsDisplayInMenu == "1"})
                    
                        self.MoreArray = response.result[MainResponseListingConstant.keyMoreCategoryListing].arrayValue.compactMap(ClsCategory.init)
                        //AppDelegate.sharedDelegate().AllCategoryArray.filter({ $0.IsDisplayInMore == "1"})
                    
                        self.MoreCategoryArray = []
                        for cat in self.MoreArray
                        {
                            self.checkSubCategoryExistAndAdd(catobj: cat)
                        }
                        
                        for i in 0..<self.MoreCategoryArray.count
                        {
                            if(self.MoreCategoryArray[i].Childs.count > 0)
                            {
                                let LastChildIndex = i + self.MoreCategoryArray[i].Childs.filter({ $0.IsDisplayInMore == "1"}).count
                                self.MoreSeparatorArray.append(self.StaticMoreRows + LastChildIndex)
                            }
                        }
                        
                        let contact_us_data = response.result[MainResponseListingConstant.keyContactUsData].dictionaryValue
                        self.ContactEmailId = (contact_us_data[StaticContentResponseKeys.keyContactEmailId]?.stringValue)!
                        self.ContactPhone = (contact_us_data[StaticContentResponseKeys.keyContactPhone]?.stringValue)!
                        self.AdvEmailId = (contact_us_data[StaticContentResponseKeys.keyAdvEmailId]?.stringValue)!
                        self.AdvPhone = ((contact_us_data[StaticContentResponseKeys.keyAdvPhone]?.arrayObject as? [String])!)
                        self.OfficeDays = (contact_us_data[StaticContentResponseKeys.keyOfficeDays]?.stringValue)!
                        self.OfficeHours = (contact_us_data[StaticContentResponseKeys.keyOfficeHours]?.stringValue)!
                        self.MailingAddress = (contact_us_data[StaticContentResponseKeys.keyMailingAddress]?.stringValue)!
                        self.PlaceAnAdvImageUrl = (contact_us_data[StaticContentResponseKeys.keyPlaceAnAdvImage]?.stringValue)!
                        self.TabPlaceAnAdvImageUrl = (contact_us_data[StaticContentResponseKeys.keyTabPlaceAnAdvImage]?.stringValue)!
                        if(contact_us_data[StaticContentResponseKeys.keyGoogleMapUrl] != nil)
                        {
                            self.GoogleMapUrl = (contact_us_data[StaticContentResponseKeys.keyGoogleMapUrl]?.stringValue)!
                        }
                        else
                        {
                            self.GoogleMapUrl = "https://www.google.com/maps/d/u/0/embed?mid=1D2Xlmy-e_rmvtnVQEgjdwaceA_-tUGP0"
                        }
                    
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyContactInformationFetchedNotification), object: nil, userInfo: nil)
                        
                        self.loadTabView()
                    }
                }
                else if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeEleven)
                {
                    CommonUtility.shared.getNewAPIToken({ (response) in
                        if (response.error == nil)
                        {
                          if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                            {
                            if(response.result[GetUserResponseKey.keyAuthenticationToken].exists())
                                {
                                    self.AuthenticationToken = response.result[GetUserResponseKey.keyAuthenticationToken].stringValue
                                    CommonUtility.shared.setAPIToken(str: self.AuthenticationToken)
                                    self.isDeviceTokenSet = true
                                    self.CallgetAllCategoryList()
                                }
                            }
                            else
                            {
                                CommonUtility.shared.showErrorAlertOnWindow(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                            }
                        }
                        else
                        {
                            if(response.error!.localizedDescription == ErrorMsg.keyTurnOnAppCellularData)
                            {
                                CommonUtility.shared.showAppCellularDataAlertOnWindow(message: response.error!.localizedDescription)
                            }
                            else
                            {
                                CommonUtility.shared.showErrorAlertOnWindow(message: response.error!.localizedDescription)
                            }
                        }
                    })
                }
                else
                {
                    CommonUtility.shared.showErrorAlertOnWindow(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                }
            }
            else
            {
                if(response.error!.localizedDescription == ErrorMsg.keyTurnOnAppCellularData)
                {
                    CommonUtility.shared.showAppCellularDataAlertOnWindow(message: response.error!.localizedDescription)
                }
                else
                {
                    CommonUtility.shared.showErrorAlertOnWindow(message: response.error!.localizedDescription)
                }
            }
        }
    }
    
    func checkSubCategoryExistAndAdd(catobj : ClsCategory)
    {
        if(catobj.IsDisplayInMore == "1")
        {
            self.MoreCategoryArray.append(catobj)
            
            if(catobj.Childs.count > 0)
            {
                for cat in catobj.Childs
                {
                    checkSubCategoryExistAndAdd(catobj: cat)
                }
            }
        }
    }
    
    func loadTabView()
    {
        let tabvc = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "TabBarVC") as! TabbarVC
       // self.isLocationChanged = false
        self.window?.rootViewController = tabvc
        self.window?.makeKeyAndVisible()
        if let vw = UIApplication.shared.keyWindow?.viewWithTag(18345)
        {
           vw.removeFromSuperview()
        }
        CommonUtility.shared.setStatusBarAppearance()
    }
    
    // MARK:- Location methods
    
    func determineMyCurrentLocation() {
        locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        locationManager.distanceFilter = 500
       // locationManager.pausesLocationUpdatesAutomatically = false
       // locationManager.allowsBackgroundLocationUpdates = true
        
        locationManager.requestAlwaysAuthorization()
        
        if CLLocationManager.locationServicesEnabled() && (CLLocationManager.authorizationStatus() == .authorizedAlways || CLLocationManager.authorizationStatus() == .authorizedWhenInUse){
            // locationManager.startMonitoringSignificantLocationChanges()
            locationManager.startUpdatingLocation()
            //locationManager.startUpdatingHeading()
        }
        else
        {
            self.UpdateLocationSettingsOnserver("0")
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyLocationSettingsChangedNotification), object: self, userInfo: nil)
        }
    }
    
    @objc func UpdateLocationSettingsOnserver(_ status_val : String)
    {
        if(self.UserId != "")
        {
            CommonUtility.shared.UpdateLocationSettingsOnserver(status_val: status_val){
                (response) in
                
                if (response.error == nil)
                {
                    if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                    {
                        self.LocationDetectionSetting = status_val
                        CommonUtility.shared.setLocationDetectionSettings(str: self.LocationDetectionSetting)
                    }
                    else
                    {
                        CommonUtility.shared.showErrorAlertOnWindow(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                    }
                }
                else
                {
                    if(response.error!.localizedDescription == ErrorMsg.keyTurnOnAppCellularData)
                    {
                        CommonUtility.shared.showAppCellularDataAlertOnWindow(message: response.error!.localizedDescription)
                    }
                    else
                    {
                        CommonUtility.shared.showErrorAlertOnWindow(message: response.error!.localizedDescription)
                    }
                }
            }
        }
        else
        {
            self.perform(#selector(UpdateLocationSettingsOnserver(_ :)), with: status_val, afterDelay: 1)
        }
    }
    
    func stopFetchingCurrentLocation()
    {
        //locationManager.stopMonitoringSignificantLocationChanges()
        locationManager.stopUpdatingLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let userLocation:CLLocation = locations[0] as CLLocation
        
        // Call stopUpdatingLocation() to stop listening for location updates,
        // other wise this function will be called every time when user location changes.
       //  manager.stopUpdatingLocation()
        
        if(self.LocationPermissionAskedAndAllowed)
        {
            self.LocationPermissionAskedAndAllowed = false
            self.UpdateLocationSettingsOnserver("1")
        }
        
        self.userLatitude = "\(userLocation.coordinate.latitude)"
        self.userLongitude = "\(userLocation.coordinate.longitude)"
        CommonUtility.shared.setUserLatitude(str: self.userLatitude)
        CommonUtility.shared.setUserLongitude(str: self.userLongitude)
        print("user latitude = \(userLocation.coordinate.latitude)")
        print("user longitude = \(userLocation.coordinate.longitude)")
        self.CallUpdateUserLocation()
     
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error)
    {
        print("Error \(error)")
    }
    
    
    // MARK:- Notification methods
    
    func configureNotification()
    {
        if #available(iOS 10.0, *) {
            
            UIApplication.shared.registerForRemoteNotifications()
            let center  = UNUserNotificationCenter.current()
            center.delegate = self
            center.requestAuthorization(options: [.sound, .alert, .badge]) { (granted, error) in
                if granted {
                    if(CommonUtility.shared.getIsSoundAlertOn() == "")
                    {
                        self.updateSoundAlertSettingsOnServer("1")
                    }
                    
                    if(CommonUtility.shared.getAllowAllNotificationSettings() == "")
                    {
                        self.updateNotificationSettingsOnServer("1")
                    }
                    
//                    DispatchQueue.main.async(execute: {
//                        UIApplication.shared.registerForRemoteNotifications()
//                    })
                }
                else
                {
                    if(CommonUtility.shared.getIsSoundAlertOn() == "")
                    {
                        self.updateSoundAlertSettingsOnServer("0")
                    }
                    
                    if(CommonUtility.shared.getAllowAllNotificationSettings() == "")
                    {
                        self.updateNotificationSettingsOnServer("0")
                    }
                }
            }
        }
        else {
            UIApplication.shared.registerUserNotificationSettings(UIUserNotificationSettings(types: [.sound, .alert, .badge], categories: nil))
            UIApplication.shared.registerForRemoteNotifications()
        }
    }
    
    @objc func updateSoundAlertSettingsOnServer(_ status_val : String)
    {
        if(self.UserId != "")
        {
            CommonUtility.shared.UpdateSoundAlertSettingsOnserver(status_val: status_val)
            {
                (response) in
            
                if (response.error == nil)
                {
                    if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                    {
                        self.isSoundAlertOn = status_val
                        CommonUtility.shared.setIsSoundAlertOn(str: status_val)
                        DispatchQueue.main.async(execute: {
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keySoundAlertSettingsChangedNotification), object: nil, userInfo: nil)
                        })
                    }
                    else
                    {
                        CommonUtility.shared.showErrorAlertOnWindow(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                    }
                }
                else
                {
                       if(response.error!.localizedDescription == ErrorMsg.keyTurnOnAppCellularData)
                       {
                           CommonUtility.shared.showAppCellularDataAlertOnWindow(message: response.error!.localizedDescription)
                       }
                       else
                       {
                           CommonUtility.shared.showErrorAlertOnWindow(message: response.error!.localizedDescription)
                       }
                }
            }
        }
        else
        {
            self.perform(#selector(updateSoundAlertSettingsOnServer(_ :)), with: status_val, afterDelay: 1)
        }
        
    }
        
    @objc func updateNotificationSettingsOnServer(_ status_val : String)
    {
        if(self.UserId != "" && self.MoreCategoryArray.count > 0)
        {
            CommonUtility.shared.UpdateNotificationSettingsOnserver(CategoryId: 0, status_val: status_val)
            {
                (response) in
                
                if (response.error == nil)
                {
                    if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                    {
                        self.MoreCategoryArray.forEach({ $0.IsNotificationOn = status_val})
                        self.allowAllNotificationsSetting = status_val
                        CommonUtility.shared.setAllowAllNotificationSettings(str: status_val)
                        
                        if(status_val == "0")
                        {
                            DispatchQueue.main.async(execute: {
                                NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyNotificationSettingsChangedNotification), object: nil, userInfo: nil)
                            })
                        }
                    }
                    else
                    {
                        CommonUtility.shared.showErrorAlertOnWindow(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                    }
                }
                else
                {
                      if(response.error!.localizedDescription == ErrorMsg.keyTurnOnAppCellularData)
                      {
                          CommonUtility.shared.showAppCellularDataAlertOnWindow(message: response.error!.localizedDescription)
                      }
                      else
                      {
                          CommonUtility.shared.showErrorAlertOnWindow(message: response.error!.localizedDescription)
                      }
                }
            }
        }
        else if(self.UserId == "")
        {
            self.perform(#selector(updateNotificationSettingsOnServer(_ :)), with: status_val, afterDelay: 1)
        }
        else
        {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0, execute: {
                self.updateNotificationSettingsOnServer(status_val)
            })
        }
        
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let deviceTokenString = deviceToken.reduce("", {$0 + String(format: "%02X", $1)})
        print("APNs device token: \(deviceTokenString)")
        self.deviceToken = deviceTokenString
        CommonUtility.shared.setAPNsDeviceToken(str: deviceTokenString)
        self.CallUpdateUserToken()
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("Failed to register for remote notification with error : \(error.localizedDescription)")
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void)
    {
        print("UserNotification Did receive")
        // 1
        let userInfo = response.notification.request.content.userInfo
        
        // 2
        //if let aps = userInfo["aps"] as? [String: AnyObject]{
        
        if(userInfo[PushNotificationKeysConstant.keyType] != nil && userInfo[PushNotificationKeysConstant.keyId] != nil)
        {
            if(userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeArticle)
            {
                self.RedirectToNewsDetails(userInfo as NSDictionary)
            }
            else if(userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeVideo)
            {
                self.RedirectToVideoDetails(userInfo as NSDictionary)
            }
            else if(userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeCoupon)
            {
                self.RedirectToCouponDetails(userInfo as NSDictionary)
            }
        }
        print("sent dictionary information is \(userInfo)")
        // }
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        print("UserNotification will present")
        completionHandler([.sound, .alert, .badge])
    }
    
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any], fetchCompletionHandler completionHandler: @escaping(UIBackgroundFetchResult) -> Void) {
        print("Did receive remote fetch completion")
    }
    
    
    // MARK:- Tabbar method
    
//    func tabBarController(_ tabBarController: UITabBarController, shouldSelect viewController: UIViewController) -> Bool
//    {
//        if(viewController.classForCoder == EmptyViewController.classForCoder())
//        {
//            let tbItm = tabBarController.tabBar.items![3]
//
//            if(tbItm.tag == 0)
//            {
//                //tbItm = UITabBarItem(title: "Sound On", image: UIImage(named: "TabSoundOn"), selectedImage: UIImage(named: "TabSoundOnSelected"))
//                tbItm.title = "Sound On"
//                tbItm.image = UIImage(named: "TabSoundOn")
//                tbItm.selectedImage = UIImage(named: "TabSoundOnSelected")?.withRenderingMode(.alwaysOriginal)
//                UserDefaults.standard.set("false", forKey: "isSoundOn")
//            }
//            else
//            {
//                tbItm.title = "Sound Off"
//                tbItm.image = UIImage(named: "TabSoundOff")
//                tbItm.selectedImage = UIImage(named: "TabSoundOffSelected")?.withRenderingMode(.alwaysOriginal)
//                UserDefaults.standard.set("true", forKey: "isSoundOn")
//               // tbItm = UITabBarItem(title: "Sound Off", image: UIImage(named: "TabSoundOff"), selectedImage: UIImage(named: "TabSoundOffSelected"))
//            }
//
//            tbItm.tag =  Int(!Bool(truncating: tbItm.tag as NSNumber))
//
//            return false
//        }
//
//        print("current is \(tabBarController.selectedIndex)")
//        return true
//
//    }
    
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
//        if(tabBarController.selectedIndex == 0)
//        {
//            let nav = tabBarController.viewControllers![0] as! UINavigationController
//            nav.popToRootViewController(animated: false)
//        }
        self.LastlySelectedIndex = tabBarController.selectedIndex
        if(self.isLocationChanged)
        {
            self.loadTabView()
        }
    }
    
}


