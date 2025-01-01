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
import Fabric
import Crashlytics
import CoreMotion
import HealthKit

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
    var UserName : String = ""
    var UserEmail : String = ""
    var UserMob : String = ""
    var UserPic : String = ""
    var UserIsVerified : String = ""
    var UserJoinedDate : String = Date().toString(dateFormat: "yyyy-MM-dd HH:mm:ss")
    var CompStartDate : String = ""
    var CompEndDate : String = ""
    var LastCompDate : String = ""
    var NextCompDate : String = ""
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
    var ArLastSearchedBusiness : [Int] = []
    var topPadding : CGFloat = 0
    var bottomPadding : CGFloat = 0
    let activityManager = CMMotionActivityManager()
    let pedometer = CMPedometer()
    var startCount = "0"
    var currentDate = Date()
    var todayCount = "0"
    var todayAllCount = "0"
    var isUserAuthorizedforMotion = false
    /// set orientations you want to be allowed in this property by default
    var orientationLock = UIInterfaceOrientationMask.all
    var blockRotation: Bool = false
    var isTutorialShown = "NO"
    var IsDoNotShowCheckPermissionPopUp = "NO"
    
    var healthStore = HKHealthStore()
    var isUserAuthorizedforHealthKit = false
    let healthKitTypes: Set = [ HKObjectType.quantityType(forIdentifier: HKQuantityTypeIdentifier.stepCount)! ]
    let stepsQuantityType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
    var LastUserStepsOnServer = "0"
    var countFetchingSetupDone = false
   
    //MARK:- Shared Delegate
    class func sharedDelegate() -> AppDelegate
    {
        return appDelegate
    }
    
//    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
//        print("url is ............=== \(url.absoluteString)")
////        if(url.absoluteString.lowercased().contains("http://rs.intelligrp.com"))
////        {
////            return true
////        }
////        else
////        {
////            return false
////        }
//        return true
//    }
    
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        if(self.blockRotation)
        {
            return .portrait
        }
        else
        {
            return .allButUpsideDown
        }
    }
    
    @objc func openArticleSharedLink(AId : String)
    {
        if((self.window?.rootViewController as? UITabBarController) != nil)
        {
            let NewsDetailVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "NewsDetailsViewController") as! NewsDetailsViewController
            NewsDetailVC.HeaderTitle = "Shared Story"
            NewsDetailVC.NewsId = Int(AId)!
            
            let tabbarVC = self.window?.rootViewController as! UITabBarController
            let navVC = tabbarVC.selectedViewController as! UINavigationController
            tabbarVC.tabBar.isHidden = true
            navVC.pushViewController(NewsDetailVC, animated: false)
        }
        else
        {
            self.perform(#selector(openArticleSharedLink(AId:)), with: AId, afterDelay: 1)
        }
    }
    
    func application(_ application: UIApplication,
                     continue userActivity: NSUserActivity,
                     restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool
    {
       //  Get URL components from the incoming user activity.
        guard userActivity.activityType == NSUserActivityTypeBrowsingWeb,
            let incomingURL = userActivity.webpageURL,
            let components = NSURLComponents(url: incomingURL, resolvingAgainstBaseURL: true) else {
            return false
        }
        
        // Check for specific URL components that you need.
        guard let path = components.path else {
//        let params = components.queryItems else {
            return false
        }
        print("path = \(path)")
        
//        //https://richmondsentinel.ca/article-detail/13567/man-dies-after-falling-down-stairs
        let arPaths = path.components(separatedBy: "/")
        if(arPaths.count > 2)
        {
            if(arPaths[1] == "article-detail")
            {
                self.openArticleSharedLink(AId: arPaths[2])
                return true
            }
            else
            {
                return false
            }
        }
        else
        {
            return false
        }
        
//        if let albumName = params.first(where: { $0.name == "albumname" } )?.value,
//            let photoIndex = params.first(where: { $0.name == "index" })?.value {
//
//            print("album = \(albumName)")
//            print("photoIndex = \(photoIndex)")
//            return true
//
//        } else {
//            print("Either album name or photo index missing")
//            return false
//        }
    }
    
    //MARK:- LifeCycle Methods
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.
        
        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
            CurrentDevice = "ipad"
        }
  
        print("timezone \(TimeZone.current.identifier) and oher is ======= \(NSTimeZone.system) and current date is \(self.currentDate)")
               
        if #available(iOS 11.0, *)
        {
            let window = UIApplication.shared.windows[0]
            let orient = UIApplication.shared.statusBarOrientation
            
            if (self.CurrentDevice == "ipad")
            {
                self.topPadding = window.safeAreaInsets.top
                self.bottomPadding = window.safeAreaInsets.bottom
            }
            else
            {
                switch orient
                {
                    case .portrait:
                        self.topPadding = window.safeAreaInsets.top
                        self.bottomPadding = window.safeAreaInsets.bottom
                        break
                        // Do something
                    case .portraitUpsideDown:
                        self.topPadding = window.safeAreaInsets.bottom
                        self.bottomPadding = window.safeAreaInsets.top
                        break
                    case .landscapeLeft:
                        self.topPadding = window.safeAreaInsets.left
                        self.bottomPadding = window.safeAreaInsets.right
                        if(self.topPadding == 0 && self.bottomPadding == 0)
                        {
                            self.topPadding = 20
                        }
                        break
                    case .landscapeRight:
                        self.topPadding = window.safeAreaInsets.right
                        self.bottomPadding = window.safeAreaInsets.left
                        if(self.topPadding == 0 && self.bottomPadding == 0)
                        {
                            self.topPadding = 20
                        }
                        break
                    default:
                        // Do something else
                        self.topPadding = window.safeAreaInsets.top
                        self.bottomPadding = window.safeAreaInsets.bottom
                        break
                }
            }
        }
        
        Fabric.with([Crashlytics.self])
        IQKeyboardManager.shared.enable = true
        IQKeyboardManager.shared.shouldShowToolbarPlaceholder = false
        
        locationManager = CLLocationManager()
        locationManager.delegate = self
        
        self.deviceToken = CommonUtility.shared.getAPNsDeviceToken()
        CommonUtility.shared.TabBarAppearanceSetUp()
        self.configureNotification()
        
        self.BookmarkSortOptions = CommonUtility.shared.setUpSortOption()
        self.SearchSortOptions = CommonUtility.shared.setUpSortOption()
        //self.ArLastSearchedBusiness = CommonUtility.shared.getLatestSearch()
        self.isTutorialShown = CommonUtility.shared.getIsTutorialShown()
        self.IsDoNotShowCheckPermissionPopUp = CommonUtility.shared.getIsDoNotShowCheckPermissionPopUp()
        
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
        
        NotificationCenter.default.addObserver(self, selector: #selector(AppDelegate.timeChanged), name: UIApplication.significantTimeChangeNotification, object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(AppDelegate.timeChanged), name: .NSCalendarDayChanged, object: nil)
        
//        let calendar = Calendar.current
//
//        let now = Calendar.current.date(byAdding: .day, value: 1, to: Date())
//        let date = calendar.date(
//              bySettingHour: 17,
//              minute: 27,
//              second: 0,
//              of: Date())!
//
//          let timer = Timer(fireAt: date, interval: 0, target: self, selector: #selector(AppDelegate.timeChanged), userInfo: nil, repeats: true)
//
//        RunLoop.main.add(timer, forMode: RunLoop.Mode.common)
        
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
    
    @objc func timeChanged()
    {
        print("^^^^^^^^^ Triggered and comp end date is \(self.CompEndDate) and next comp date is \(self.NextCompDate)")
        if(UIDevice.current.userInterfaceIdiom == .phone)
        {
            //let today = Date() // Date(timeInterval: -86400, since: Date())
            //let tomorrow = Date() // Date(timeInterval: 86400, since: Date())
            self.resetDataForNextDay()
        }
    }

    func resetDataForNextDay()
    {
        //let diff = Date().interval(ofComponent: .day, fromDate: self.currentDate)
        let isSame = (self.currentDate.toString(dateFormat: "yyyy-MM-dd") == Date().toString(dateFormat: "yyyy-MM-dd"))
        print("Different between is \(isSame) date is \(Date()) and current date value is \(self.currentDate)")
        print("Different between string date is \(Date().toString(dateFormat: "yyyy-MM-dd")) and current date is \(self.currentDate.toString(dateFormat: "yyyy-MM-dd"))")
        if(!isSame && self.isUserAuthorizedforMotion == true && self.UserIsVerified == "1" && self.FetchHealthAuthStatus() != "")
        {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
            var isCompChanges = false
             //"next_competition_date": 2021-09-10 00:00:00,
            if(self.CompEndDate.count > 0)
            {
                let Enddt = dateFormatter.date(from: self.CompEndDate)
                if(self.currentDate.toString(dateFormat: "yyyy-MM-dd") == Enddt!.toString(dateFormat: "yyyy-MM-dd"))
                {
                    print("Scored set as 0 from end date match")
                    CommonUtility.shared.setStepsCount(str: "0")
                    isCompChanges = true
                }
            }
            if(self.NextCompDate.count > 0)
            {
                let nextdt = dateFormatter.date(from: self.NextCompDate)
                if(Date().toString(dateFormat: "yyyy-MM-dd") == nextdt!.toString(dateFormat: "yyyy-MM-dd"))
                {
                    print("Scored set as 0 from next date match")
                    CommonUtility.shared.setStepsCount(str: "0")
                    isCompChanges = true
                }
            }
         
            self.currentDate = Date()
            self.LastUserStepsOnServer = CommonUtility.shared.getStepsCount()
            
            pedometer.stopUpdates()
                //            self.todayCount = "0"
                //            self.todayAllCount = "0"
                //            NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyStepsCountUpdated), object: self, userInfo: nil)
            if(isCompChanges)
            {
                self.getLatestCompDates()
            }
            else
            {
                self.setTotalSteps()
            }
        }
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
        else if #available(iOS 13.0, *), CurrentDevice == "ipad"
        {
            if let vw = UIApplication.shared.keyWindow?.viewWithTag(18345)
            {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.0)
                {
                    let frm = UIApplication.shared.keyWindow?.safeAreaLayoutGuide.layoutFrame
                    vw.frame = CGRect(x: 0,y: 0,width: (frm?.size.width)!,height: (frm?.origin.y)!)
                }
            }
        }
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
    
    @objc func RedirectToEvents(_ userInfo : NSDictionary)
    {
        if((self.window?.rootViewController as? UITabBarController) != nil)
        {
            let childVC = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "EListVC") as! EListVC
            childVC.isFromPush = true
            let tabbarVC = self.window?.rootViewController as! UITabBarController
            let navVC = tabbarVC.selectedViewController as! UINavigationController
            tabbarVC.tabBar.isHidden = true
            navVC.pushViewController(childVC, animated: false)
//            self.loadTabView()
        }
        else
        {
            self.perform(#selector(RedirectToEvents(_ :)), with: userInfo, afterDelay: 1)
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
        print("this is called after permission changed")
//        var isUpdateStopped = false
//        var isCompChanges = false
        if(UIDevice.current.userInterfaceIdiom == .phone)
        {
            if(self.isUserAuthorizedforMotion == true && self.UserIsVerified == "1" && self.FetchHealthAuthStatus() != "")
            {
                
                //let diff = Date().interval(ofComponent: .day, fromDate: self.currentDate)
//                let isSame = (self.currentDate.toString(dateFormat: "yyyy-MM-dd") == Date().toString(dateFormat: "yyyy-MM-dd"))
//                print("Different between is \(isSame) date is \(Date()) and current date value is \(self.currentDate)")
//                print("Different between string date is \(Date().toString(dateFormat: "yyyy-MM-dd")) and current date is \(self.currentDate.toString(dateFormat: "yyyy-MM-dd"))")
//                if(!isSame)
//                {
//                    let dateFormatter = DateFormatter()
//                    dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
//
//                    if(self.CompEndDate.count > 0)
//                    {
//                        let Enddt = dateFormatter.date(from: self.CompEndDate)
//                        if(self.currentDate.toString(dateFormat: "yyyy-MM-dd") == Enddt!.toString(dateFormat: "yyyy-MM-dd"))
//                        {
//                            print("Scored set as 0 from end date match - relaunch")
//                            CommonUtility.shared.setStepsCount(str: "0")
//                            isCompChanges = true
//                        }
//                    }
//                    if(self.NextCompDate.count > 0)
//                    {
//                        let nextdt = dateFormatter.date(from: self.NextCompDate)
//                        if(Date().toString(dateFormat: "yyyy-MM-dd") == nextdt!.toString(dateFormat: "yyyy-MM-dd"))
//                        {
//                            print("Scored set as 0 from next date match - relaunch")
//                            CommonUtility.shared.setStepsCount(str: "0")
//                            isCompChanges = true
//                        }
//                    }
//                    self.currentDate = Date()
//                    self.LastUserStepsOnServer = CommonUtility.shared.getStepsCount()
//                    pedometer.stopUpdates()
//                    isUpdateStopped = true
//                }
                
//                if(isCompChanges)
//                {
//                    self.getLatestCompDates(isFromRalaunch : true, isUpdateStopped : isUpdateStopped)
//                }
//                else
//                {
                    self.setTotalSteps(isFromRelaunch: true, isUpdateStopped : false)
//                }
                
                //CommonUtility.shared.showErrorAlertOnWindow(message: "enter foreground")
              
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyChartDataUpdated), object: self, userInfo: nil)
            }
        }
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
                print("response here is \(response)")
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
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyLocationUpdated), object: nil, userInfo: nil)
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
       // let param : [String : Any] = [SetUserRequestKey.keyTodayDate : Date().toString(dateFormat: "yyyy-MM-dd")]
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.category_list_api, parameters: nil) { (response) in
            //[UpdateStepsParam.keyTotalSteps : "1"]
            //CommonUtility.shared.getStepsCount()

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
                        
                        self.UserEmail = response.result[GetUserResponseKey.keyUserEmail].stringValue
                        self.UserName = response.result[GetUserResponseKey.keyUserName].stringValue
                        self.UserMob = response.result[GetUserResponseKey.keyUserMob].stringValue
                        self.UserPic = response.result[GetUserResponseKey.keyUserPic].stringValue
                        self.UserIsVerified = response.result[GetUserResponseKey.keyIsUserVerified].stringValue
                        self.UserJoinedDate = response.result[GetUserResponseKey.keyUserJoinedDate].stringValue
                        print("user joined date is \(self.UserJoinedDate)")
                        self.CompStartDate = response.result[GetUserResponseKey.keyCompStartDate].stringValue
                        self.CompEndDate = response.result[GetUserResponseKey.keyCompEndDate].stringValue
                        self.LastCompDate = response.result[GetUserResponseKey.keyLastCompDate].stringValue
                        self.NextCompDate = response.result[GetUserResponseKey.keyNextCompDate].stringValue
                        //response.result[MainResponseListingConstant.keyTotalSteps].stringValue
//                        self.todayCount = response.result[GetUserResponseKey.keyTodaySteps].stringValue
//                        self.todayAllCount = self.todayCount
                        self.LastUserStepsOnServer = response.result[MainResponseListingConstant.keyTotalSteps].stringValue
                        self.loadTabView()
                        
                        if(UIDevice.current.userInterfaceIdiom == .phone)
                        {
                            self.checkAuthorizationStatus()
                            self.checkHealthKitAuthorizationStatus()
                        }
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
    
    private func checkAuthorizationStatus() {
      
        switch CMMotionActivityManager.authorizationStatus() {
        case CMAuthorizationStatus.denied:
//            activityManager.stopActivityUpdates()
//            pedometer.stopUpdates()
//            pedometer.stopEventUpdates()
            print("pedo denied")
            if(self.UserIsVerified == "1")
            {
                 CommonUtility.shared.showErrorAlertOnWindow(message: "Please allow Motion & Fitness permission for this app from Settings to keep counting your steps.")
            }
        case CMAuthorizationStatus.authorized:
            print("pedo authorized")

           self.isUserAuthorizedforMotion = true
            if(self.UserIsVerified == "1" && self.FetchHealthAuthStatus() != "")
           {
               self.setTotalSteps()
           }
                                    
        case .notDetermined:
            print("pedo not determined yet")
            
            self.pedometer.queryPedometerData(from: Date(), to: Date()) {
                       [weak self] pedometerData, error in
                       if let error = error {
                           //self?.on(error: error)
                           print("error here is --->  \(error.localizedDescription)")
                            if(self!.UserIsVerified == "1")
                            {
                                CommonUtility.shared.showErrorAlertOnWindow(message: "Please allow Motion & Fitness permission for this app from Settings to keep counting your steps.")
                            }
                       } else if pedometerData != nil {
                            print("succes for ---> steps fetch")
                            self!.isUserAuthorizedforMotion = true
                        if(self!.UserIsVerified == "1" && self?.FetchHealthAuthStatus() != "")
                            {
                                self?.setTotalSteps()
                            }
                       }
                   }
            default:break
        }
    }
    
    func checkHealthKitAuthorizationStatus() {
       switch self.healthStore.authorizationStatus(for: HKObjectType.quantityType(forIdentifier: HKQuantityTypeIdentifier.stepCount)!)
       {
            case HKAuthorizationStatus.sharingDenied:
               print("health denied")
                                  
                   self.healthStore.requestAuthorization(toShare: nil, read: self.healthKitTypes) { (bool, error) in
                       if (bool) {}
                   }
           
            case HKAuthorizationStatus.sharingAuthorized:
                self.isUserAuthorizedforMotion = true
            case HKAuthorizationStatus.notDetermined:
                print("health not determined yet")
                   // Check for Authorization
                self.healthStore.requestAuthorization(toShare: nil, read: self.healthKitTypes) { (bool, error) in
                    if (bool) {
                        if(self.UserIsVerified == "1" )
                        {
                            self.setTotalSteps()
                        }
                       // Authorization Successful
                        //DispatchQueue.main.async {
                           if(self.healthStore.authorizationStatus(for: HKObjectType.quantityType(forIdentifier: HKQuantityTypeIdentifier.stepCount)!) == HKAuthorizationStatus.sharingAuthorized)
                           {
                               self.isUserAuthorizedforHealthKit = true
                           }
                           else
                           {
                                print("ask user to accept")
                           }
                        //}
                    } // end if
                } // end of checking authorization
                                                       
            default:break
        }
    }
   
    func FetchHealthAuthStatus()-> String
    {
        switch self.healthStore.authorizationStatus(for: HKObjectType.quantityType(forIdentifier: HKQuantityTypeIdentifier.stepCount)!)
        {
            case HKAuthorizationStatus.sharingAuthorized:
               self.isUserAuthorizedforHealthKit = true
               return "Authorized"
            case HKAuthorizationStatus.sharingDenied:
               return "Denied"
            default:
               return ""
        }
    }

    func FetchMotionAuthStatus()-> String
    {
        switch CMMotionActivityManager.authorizationStatus()
        {
            case CMAuthorizationStatus.authorized:
                self.isUserAuthorizedforMotion = true
                return "Authorized"
            case CMAuthorizationStatus.denied:
                return "Denied"
            default:
                return ""
        }
    }
    
//    last 7 days count is 1949.0 and e date is 08-Mar-2021 and enddate is 07-Apr-2021 and total is 1949
//    last 7 days count is 868.0 and e date is 07-Apr-2021 and enddate is 07-May-2021 and total is 2817
//    last 7 days count is 255.0 and e date is 07-May-2021 and enddate is 06-Jun-2021 and total is 3072
//    last 7 days count is 755.0 and e date is 06-Jun-2021 and enddate is 06-Jul-2021 and total is 3827
    
//    last 7 days count is 1949.0 and e date is 08-Mar-2021 and enddate is 07-Apr-2021 and total is 1949
//    last 7 days count is 868.0 and e date is 07-Apr-2021 and enddate is 07-May-2021 and total is 2817
//    last 7 days count is 255.0 and e date is 07-May-2021 and enddate is 06-Jun-2021 and total is 3072
//    last 7 days count is 801.0 and e date is 06-Jun-2021 and enddate is 06-Jul-2021 and total is 3873
        
    func setTotalSteps(isFromRelaunch : Bool = false, isUpdateStopped : Bool = false)
    {
        var total = 0
        let endDate = Date()
        //let endDate = Calendar.current.date(byAdding: DateComponents(day: 0), to: now)!
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        var fetchStepsFrom = self.CompStartDate
        if(self.CompStartDate.count == 0)
        {
            fetchStepsFrom = self.LastCompDate
            if(self.LastCompDate.count == 0)
            {
                if(self.UserJoinedDate.count == 0)
                {
                    self.UserJoinedDate = Date().toString(dateFormat: "yyyy-MM-dd HH:mm:ss")
                }
                fetchStepsFrom = self.UserJoinedDate
            }
        }
        print("fetchStepsFrom date is \(fetchStepsFrom)")
        let startOfSevenDaysAgo = Calendar.current.startOfDay(for: dateFormatter.date(from: fetchStepsFrom)!) //self.UserJoinedDate
        let startOfEndDay = Calendar.current.startOfDay(for: endDate)
        let predicate = HKQuery.predicateForSamples(withStart: startOfSevenDaysAgo, end: startOfEndDay, options: .strictStartDate)
        
        print("end date is \(startOfEndDay.toString(dateFormat: "dd-MMM-yyyy"))")
        
        // SET TODAY STEP
        var cal = NSCalendar.current
        var comps = cal.dateComponents([.year , .month , .day , .hour , .minute , .second], from: Date())
        //var comps = cal.components( fromDate: NSDate())
        comps.hour = 0
        comps.minute = 0
        comps.second = 0
        let timeZone = NSTimeZone.system
        cal.timeZone = timeZone
        let midnightOfToday = cal.date(from: comps)

        if(UIDevice.current.userInterfaceIdiom == .phone)
        {
            self.pedometer.queryPedometerData(from: midnightOfToday!, to: Date()) {
                [weak self] pedometerData, error in
                if let error = error {
                    //self?.on(error: error)
                    self!.setCounts(total: total,isFromRelaunch : isFromRelaunch, isUpdateStopped : isUpdateStopped)
                    print(error.localizedDescription)
                } else if let pedometerData = pedometerData {
                    DispatchQueue.main.async {
                        if(isFromRelaunch == false || isUpdateStopped == true)
                        {
                            self!.todayCount = String(describing: pedometerData.numberOfSteps)
                        }
                        self!.todayAllCount = String(describing: pedometerData.numberOfSteps)
                        print("today steps set as \(self!.todayCount)")
                        total = Int(self!.todayAllCount)!
                                            
                        let query = HKStatisticsQuery(quantityType: self!.stepsQuantityType, quantitySamplePredicate: predicate, options: .cumulativeSum)
                        { _, result, _ in
                              
                            guard let result = result, let sum = result.sumQuantity() else {
                                print("entered loop but returned from here")
                                self!.setCounts(total: total,isFromRelaunch : isFromRelaunch, isUpdateStopped : isUpdateStopped)
                                return
                            }
                            
                            let stepValue = sum.doubleValue(for: HKUnit.count())
                            total = total + Int(stepValue)
                            print("last 7 days count is \(stepValue) and e date is \(result.startDate.toString(dateFormat: "dd-MMM-yyyy")) and enddate is \(result.endDate.toString(dateFormat: "dd-MMM-yyyy")) and total is \(total)")
                            self!.setCounts(total: total, isFromRelaunch : isFromRelaunch, isUpdateStopped : isUpdateStopped)
                        }
                        
                        HKHealthStore().execute(query)
                        
                    }
                }
            }
        
        }
//       let query = HKStatisticsCollectionQuery.init(quantityType: stepsQuantityType,
//                                                     quantitySamplePredicate: nil,
//                                                     options: .cumulativeSum,
//                                                     anchorDate: startOfSevenDaysAgo,
//                                                     intervalComponents: DateComponents(day: 30))
            
//        query.initialResultsHandler = { query, results, error in
//            guard let statsCollection = results else {
//                // Perform proper error handling here...
//                return
//            }
//            print("end date for query is \(endDate.toString(dateFormat: "dd-MMM-yyyy"))")
//            statsCollection.enumerateStatistics(from: startOfSevenDaysAgo, to: endDate) { statistics, stop in
//
//                if let quantity = statistics.sumQuantity() {
//                    let stepValue = quantity.doubleValue(for: HKUnit.count())
//                    total = total + Int(stepValue)
//                    print("last 7 days count is \(stepValue) and e date is \(statistics.startDate.toString(dateFormat: "dd-MMM-yyyy")) and enddate is \(statistics.endDate.toString(dateFormat: "dd-MMM-yyyy")) and total is \(total)")
//                }
//            }
//
//               ///// SET UP CODE WAS HERE //////////
//        }
//
//        HKHealthStore().execute(query)
    }
    
    func setCounts(total : Int, isFromRelaunch : Bool, isUpdateStopped : Bool = false)
    {
        if(isFromRelaunch)
        {
            let lastscore = CommonUtility.shared.getStepsCount()
            if(total > 0 && (total > Int(lastscore)!))
            {
                print("steps sets from permission on and total is \(total) and last on server is \(lastscore)------------")
                CommonUtility.shared.setStepsCount(str: "\(total)")
                self.startCount =  "\(Int(self.startCount)! + (total - Int(lastscore)!))"
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyStepsCountUpdated), object: self, userInfo: nil)
                self.updateScoreOnServer()
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyStepsCountUpdated), object: self, userInfo: nil)
            }
            
            if(isUpdateStopped)
            {
                self.StepsSetUp()
            }
        }
        else
        {
            if(total > 0 && (total > Int(self.LastUserStepsOnServer)!))
            {
                print("steps sets from healthkit and total is \(total) and last on server is \(self.LastUserStepsOnServer)------------")
                CommonUtility.shared.setStepsCount(str: "\(total)")
                
            }
            else
            {
                print("steps sets from last score and total is \(total) and last on server is \(self.LastUserStepsOnServer)------------")
                CommonUtility.shared.setStepsCount(str:self.LastUserStepsOnServer)
            }
            
            self.updateScoreOnServer()
            self.StepsSetUp()
        }
    }
    
    
    func StepsSetUp()
    {
        if(UIDevice.current.userInterfaceIdiom == .phone)
        {
//            let dateFormatter = DateFormatter()
//            dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
//            let today = Calendar.current.date(byAdding: DateComponents(day: -1), to: Date())!.toString(dateFormat: "yyyy-MM-dd")
//            let startDate = today + " 12:00:00"
//            let endDate = today + " 18:00:00"
//            self.pedometer.queryPedometerData(from: dateFormatter.date(from: startDate)!, to: dateFormatter.date(from: endDate)!) {
//                       [weak self] pedometerData, error in
//                       if let error = error {
//                           //self?.on(error: error)
//                           print(error.localizedDescription)
//                       } else if let pedometerData = pedometerData {
//                            //let hour = Date().toString(dateFormat: "HH")
//                            print("===== Total from pedo is \(String(describing: pedometerData.numberOfSteps)) and hour is \(Int("06")!)")
//                       }
//                   }
            
            self.startCount = CommonUtility.shared.getStepsCount()
            
            if CMPedometer.isStepCountingAvailable()
            {
                //updateStepsCountLabelUsing(startDate: Date())
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyStepsCountUpdated), object: self, userInfo: nil)
                self.startCountingSteps()
            }
        }
    }
    
    private func startCountingSteps() {
        //
        pedometer.startUpdates(from: Date()) {
            [weak self] pedometerData, error in
            guard let pedometerData = pedometerData, error == nil else { return }

            DispatchQueue.main.async {
                self!.countFetchingSetupDone = true
                let LatestCount = (Int(self!.startCount)! + pedometerData.numberOfSteps.intValue)
                self?.todayAllCount = "\((Int(self!.todayCount)! + pedometerData.numberOfSteps.intValue))"
                // print ("distance is \(String (describing: pedometerData.distance?.floatValue))") // distance
               // CommonUtility.shared.showErrorAlertOnWindow(message: "distance is \(String (describing: pedometerData.distance?.floatValue))")
                //self?.stepsCountLabel.text = ""
                CommonUtility.shared.setStepsCount(str: "\(LatestCount)")
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyStepsCountUpdated), object: self, userInfo: nil)
                self!.updateScoreOnServer()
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
        if(self.isTutorialShown == "YES")
        {
            let tabvc = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "TabBarVC") as! TabbarVC
           // self.isLocationChanged = false
            self.window?.rootViewController = tabvc
            self.window?.makeKeyAndVisible()
            if let vw = UIApplication.shared.keyWindow?.viewWithTag(18345)
            {
               //vw.removeFromSuperview()
            }
            else
            {
                CommonUtility.shared.setStatusBarAppearance()
            }
        }
        else
        {
            let tabvc = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "CarouselViewController") as! CarouselViewController
            self.window?.rootViewController = tabvc
            self.window?.makeKeyAndVisible()
        }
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
    
    func updateScoreOnServer()
    {
        if(self.UserId != "")
        {
            
            let diff = Date().interval(ofComponent: .day, fromDate: self.currentDate)
                  //print("Different between is \(diff)")
            if(diff > 0)
            {
              ////////////////////////////TEMPORARY COMMENT NEED TO RESET   self.currentDate = Date()
//                pedometer.stopUpdates()
//                self.setTotalSteps()
                
//                self.todayCount = "0"
//                self.todayAllCount = "0"
//                NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyStepsCountUpdated), object: self, userInfo: nil)
                
            }
            print("uploaded total steps is -------------- \(CommonUtility.shared.getStepsCount())")
            print("time zone is \(TimeZone.current.identifier)")
            NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.update_steps_api, parameters: [UpdateStepsParam.keyTotalSteps : CommonUtility.shared.getStepsCount(), UpdateStepsParam.keyTodaySteps : self.todayAllCount, UpdateStepsParam.keyTodayDate : Date().toString(dateFormat: "yyyy-MM-dd hh:mm a"), UpdateStepsParam.keyTimeZone : TimeZone.current.identifier ])
            {
                (response) in
            
                if (response.error == nil)
                {
                    if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                    {
                        print("score Updated \(CommonUtility.shared.getStepsCount())")
                        //CommonUtility.shared.showErrorAlertOnWindow(message: "Count : \(self.todayAllCount) and total is \(CommonUtility.shared.getStepsCount())")
                        //DispatchQueue.main.async(execute: {
                            // CommonUtility.shared.showErrorAlertOnWindow(message: "count : \(Date().toString(dateFormat: "yyyy-MM-dd hh:mm a"))")
                        //})
                    }
                    else
                    {
                      //  CommonUtility.shared.showErrorAlertOnWindow(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                    }
                }
                else
                {
//                       if(response.error!.localizedDescription == ErrorMsg.keyTurnOnAppCellularData)
//                       {
//                           CommonUtility.shared.showAppCellularDataAlertOnWindow(message: response.error!.localizedDescription)
//                       }
//                       else
//                       {
//                           CommonUtility.shared.showErrorAlertOnWindow(message: response.error!.localizedDescription)
//                       }
                }
            }
        }
        
    }
    
    func getLatestCompDates(isFromRalaunch : Bool = false, isUpdateStopped : Bool = false)
    {
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.get_competition_dates_api, parameters: nil) { (response) in
            
            if (response.error == nil)
            {
//                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
//                {
                    self.CompStartDate = response.result[GetUserResponseKey.keyCompStartDate].stringValue
                    self.CompEndDate = response.result[GetUserResponseKey.keyCompEndDate].stringValue
                    self.LastCompDate = response.result[GetUserResponseKey.keyLastCompDate].stringValue
                    self.NextCompDate = response.result[GetUserResponseKey.keyNextCompDate].stringValue
                    if(self.isFromAppLaunch)
                    {
                        self.setTotalSteps(isFromRelaunch: true, isUpdateStopped : isUpdateStopped)
                    }
                    else
                    {
                        self.setTotalSteps()
                    }
//                }
//                else
//                {
//                    if(self.isFromAppLaunch)
//                    {
//                        self.setTotalSteps(isFromRelaunch: true, isUpdateStopped : isUpdateStopped)
//                    }
//                    else
//                    {
//                        self.setTotalSteps()
//                    }
//                }
            }
            else
            {
                if(self.isFromAppLaunch)
                {
                    self.setTotalSteps(isFromRelaunch: true, isUpdateStopped : isUpdateStopped)
                }
                else
                {
                    self.setTotalSteps()
                }
            }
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
            else if(userInfo[PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeEvent)
            {
                self.RedirectToEvents(userInfo as NSDictionary)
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


