//
//  CommonUtility.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-13.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import TabPageViewController

class CommonUtility: NSObject
{
     static let shared = CommonUtility()
    
    let soundVal = UserDefaults.standard.string(forKey: "isSoundOn") ?? "true"
    
    
    func setStepsCount(str : String)
    {
        let encodedData = NSKeyedArchiver.archivedData(withRootObject: str)
        UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyUserStepsCount)
        UserDefaults.standard.synchronize()
    }
    
    func getStepsCount() -> String
    {
        if UserDefaults.standard.object(forKey: UserDefaultKey.keyUserStepsCount) == nil{
            let encodedData = NSKeyedArchiver.archivedData(withRootObject:  "0")
            UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyUserStepsCount)
            UserDefaults.standard.synchronize()
        }
        let decoded = UserDefaults.standard.object(forKey: UserDefaultKey.keyUserStepsCount) as? Data
        let decodedData =  try? (NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(decoded!) as! String)
        //NSKeyedUnarchiver.unarchiveObject(with: decoded! ) as! String
        return decodedData!
    }
    
    func setIsTutorialShown(str : String)
    {
        let encodedData = NSKeyedArchiver.archivedData(withRootObject: str)
        UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyIsTutorialShown)
        UserDefaults.standard.synchronize()
    }
    
    func getIsTutorialShown() -> String
    {
        if UserDefaults.standard.object(forKey: UserDefaultKey.keyIsTutorialShown) == nil{
            let encodedData = NSKeyedArchiver.archivedData(withRootObject:  "NO")
            UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyIsTutorialShown)
            UserDefaults.standard.synchronize()
        }
        let decoded = UserDefaults.standard.object(forKey: UserDefaultKey.keyIsTutorialShown) as? Data
        let decodedData =  try? (NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(decoded!) as! String)
        //NSKeyedUnarchiver.unarchiveObject(with: decoded! ) as! String
        return decodedData!
    }
    
    func setIsDoNotShowCheckPermissionPopUp(str : String)
    {
        let encodedData = NSKeyedArchiver.archivedData(withRootObject: str)
        UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyIsDoNotShowCheckPermissionPopUp)
        UserDefaults.standard.synchronize()
    }
    
    func getIsDoNotShowCheckPermissionPopUp() -> String
    {
        if UserDefaults.standard.object(forKey: UserDefaultKey.keyIsDoNotShowCheckPermissionPopUp) == nil{
            let encodedData = NSKeyedArchiver.archivedData(withRootObject:  "NO")
            UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyIsDoNotShowCheckPermissionPopUp)
            UserDefaults.standard.synchronize()
        }
        let decoded = UserDefaults.standard.object(forKey: UserDefaultKey.keyIsDoNotShowCheckPermissionPopUp) as? Data
        let decodedData =  try? (NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(decoded!) as! String)
        //NSKeyedUnarchiver.unarchiveObject(with: decoded! ) as! String
        return decodedData!
    }
    
    
    func setUserId(str : String)
    {
        
        let encodedData = NSKeyedArchiver.archivedData(withRootObject: str)
        UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyUserId)
        UserDefaults.standard.synchronize()
    }
    
    func getUserId() -> String
    {
        if UserDefaults.standard.object(forKey: UserDefaultKey.keyUserId) == nil{
            let encodedData = NSKeyedArchiver.archivedData(withRootObject:  "")
            UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyUserId)
            UserDefaults.standard.synchronize()
        }
        let decoded = UserDefaults.standard.object(forKey: UserDefaultKey.keyUserId) as? Data
        let decodedData =  try? (NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(decoded!) as! String)
        //NSKeyedUnarchiver.unarchiveObject(with: decoded! ) as! String
        return decodedData!
    }

    func setUniqueDeviceId(str : String)
    {
        let encodedData = NSKeyedArchiver.archivedData(withRootObject: str)
        UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyUniqueDeviceId)
        UserDefaults.standard.synchronize()
    }
    
    func getUniqueDeviceId() -> String
    {
        if UserDefaults.standard.object(forKey: UserDefaultKey.keyUniqueDeviceId) == nil{
            let encodedData = NSKeyedArchiver.archivedData(withRootObject: "")
            UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyUniqueDeviceId)
            UserDefaults.standard.synchronize()
        }
        let decoded = UserDefaults.standard.object(forKey: UserDefaultKey.keyUniqueDeviceId) as? Data
        let decodedData =  try? NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(decoded!) as? String
        //NSKeyedUnarchiver.unarchiveObject(with: decoded! ) as! String
        return decodedData!
    }
    
    func setAPNsDeviceToken(str : String)
    {
        let encodedData = NSKeyedArchiver.archivedData(withRootObject: str)
        UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyAPNsDeviceToken)
        UserDefaults.standard.synchronize()
    }
    
    func getAPNsDeviceToken() -> String
    {
        if UserDefaults.standard.object(forKey: UserDefaultKey.keyAPNsDeviceToken) == nil{
            let encodedData = NSKeyedArchiver.archivedData(withRootObject: "")
            UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyAPNsDeviceToken)
            UserDefaults.standard.synchronize()
        }
        let decoded = UserDefaults.standard.object(forKey: UserDefaultKey.keyAPNsDeviceToken) as? Data
        let decodedData =  try? NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(decoded!) as? String
            //NSKeyedUnarchiver.unarchiveObject(with: decoded! ) as! String
        return decodedData!
    }
    
    func setAPIToken(str : String)
    {
        let encodedData = NSKeyedArchiver.archivedData(withRootObject: str)
        UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyAPIToken)
        UserDefaults.standard.synchronize()
    }
    
    func getAPIToken() -> String
    {
        if UserDefaults.standard.object(forKey: UserDefaultKey.keyAPIToken) == nil{
            let encodedData = NSKeyedArchiver.archivedData(withRootObject: "")
            UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyAPIToken)
            UserDefaults.standard.synchronize()
        }
        let decoded = UserDefaults.standard.object(forKey: UserDefaultKey.keyAPIToken) as? Data
        let decodedData =  try? NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(decoded!) as? String
        //NSKeyedUnarchiver.unarchiveObject(with: decoded! ) as! String
        return decodedData!
    }
    
    func setAllowAllNotificationSettings(str : String)
    {
        let encodedData = NSKeyedArchiver.archivedData(withRootObject: str)
        UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyAllowAllNotificationSettings)
        UserDefaults.standard.synchronize()
    }
    
    func getAllowAllNotificationSettings() -> String
    {
        if UserDefaults.standard.object(forKey: UserDefaultKey.keyAllowAllNotificationSettings) == nil{
            let encodedData = NSKeyedArchiver.archivedData(withRootObject: "")
            UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyAllowAllNotificationSettings)
            UserDefaults.standard.synchronize()
        }
        let decoded = UserDefaults.standard.object(forKey: UserDefaultKey.keyAllowAllNotificationSettings) as? Data
        let decodedData =  try? NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(decoded!) as? String
        //NSKeyedUnarchiver.unarchiveObject(with: decoded! ) as! String
        return decodedData!
    }
    
    func setLocationDetectionSettings(str : String)
    {
        let encodedData = NSKeyedArchiver.archivedData(withRootObject: str)
        UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyLocationDetectionSettings)
        UserDefaults.standard.synchronize()
    }
    
    func getLocationDetectionSettings() -> String
    {
        if UserDefaults.standard.object(forKey: UserDefaultKey.keyLocationDetectionSettings) == nil{
            let encodedData = NSKeyedArchiver.archivedData(withRootObject: "")
            UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyLocationDetectionSettings)
            UserDefaults.standard.synchronize()
        }
        let decoded = UserDefaults.standard.object(forKey: UserDefaultKey.keyLocationDetectionSettings) as? Data
        let decodedData =  try? NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(decoded!) as? String
        //NSKeyedUnarchiver.unarchiveObject(with: decoded! ) as! String
        return decodedData!
    }
    
    func setUserLatitude(str : String)
    {
        let encodedData = NSKeyedArchiver.archivedData(withRootObject: str)
        UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyUserLatitude)
        UserDefaults.standard.synchronize()
    }
    
    func getUserLatitude() -> String
    {
        if UserDefaults.standard.object(forKey: UserDefaultKey.keyUserLatitude) == nil{
            let encodedData = NSKeyedArchiver.archivedData(withRootObject: "")
            UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyUserLatitude)
            UserDefaults.standard.synchronize()
        }
        let decoded = UserDefaults.standard.object(forKey: UserDefaultKey.keyUserLatitude) as? Data
        let decodedData =  try? NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(decoded!) as? String
        //NSKeyedUnarchiver.unarchiveObject(with: decoded! ) as! String
        return decodedData!
    }
    
    func setUserLongitude(str : String)
    {
        let encodedData = NSKeyedArchiver.archivedData(withRootObject: str)
        UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyUserLongitude)
        UserDefaults.standard.synchronize()
    }
    
    func getUserLongitude() -> String
    {
        if UserDefaults.standard.object(forKey: UserDefaultKey.keyUserLongitude) == nil{
            let encodedData = NSKeyedArchiver.archivedData(withRootObject: "")
            UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyUserLongitude)
            UserDefaults.standard.synchronize()
        }
        let decoded = UserDefaults.standard.object(forKey: UserDefaultKey.keyUserLongitude) as? Data
        let decodedData =  try? NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(decoded!) as? String
        //NSKeyedUnarchiver.unarchiveObject(with: decoded! ) as! String
        return decodedData!
    }

    func setIsSoundAlertOn(str : String)
    {
        let encodedData = NSKeyedArchiver.archivedData(withRootObject: str)
        UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyIsSoundAlertOn)
        UserDefaults.standard.synchronize()
    }
    
    func getIsSoundAlertOn() -> String
    {
        if UserDefaults.standard.object(forKey: UserDefaultKey.keyIsSoundAlertOn) == nil{
            let encodedData = NSKeyedArchiver.archivedData(withRootObject: "")
            UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyIsSoundAlertOn)
            UserDefaults.standard.synchronize()
        }
        let decoded = UserDefaults.standard.object(forKey: UserDefaultKey.keyIsSoundAlertOn) as? Data
        let decodedData =  try? NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(decoded!) as? String
        return decodedData!
    }
    
    func setLatestSearch(Lsrc : [Int])
    {
        let encodedData = NSKeyedArchiver.archivedData(withRootObject: Lsrc)
        UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyLatestSearch)
        UserDefaults.standard.synchronize()
    }
    
    func getLatestSearch() -> [Int]
    {
        if UserDefaults.standard.object(forKey: UserDefaultKey.keyLatestSearch) == nil{
            let encodedData = NSKeyedArchiver.archivedData(withRootObject: [])
            UserDefaults.standard.set(encodedData, forKey: UserDefaultKey.keyLatestSearch)
            UserDefaults.standard.synchronize()
        }
        let decoded = UserDefaults.standard.object(forKey: UserDefaultKey.keyLatestSearch) as? Data
        let decodedData =  try? NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(decoded!) as? [Int]
        return decodedData!
    }
    
    func TabBarAppearanceSetUp()
    {
        UITabBar.appearance().barTintColor = UIColor.white
        UITabBar.appearance().tintColor = UIColor.ColorCodes.tabselectedfontcolor
        UITabBar.appearance().unselectedItemTintColor = UIColor.ColorCodes.tabsunelectedfontcolor
        var tabBarFont : CGFloat = 10.0
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
            tabBarFont = 15.0
        }
        let attributes = [NSAttributedString.Key.font:CustomFont.getHelveticaRegularWithSize(size: tabBarFont)]
        UITabBarItem.appearance().setTitleTextAttributes(attributes, for: .normal)
        UITabBarItem.appearance().setTitleTextAttributes(attributes, for: .selected)
    }
    
    func setStatusBarAppearance()
    {
        if #available(iOS 13.0, *)
        {           
            if((AppDelegate.sharedDelegate().CurrentDevice == "iphone" && UIDevice.current.orientation == .portrait) || (AppDelegate.sharedDelegate().CurrentDevice == "ipad"))
            {
              
                //print("FRame here is ........... \(UIApplication.shared.keyWindow?.safeAreaLayoutGuide.layoutFrame)")
                let frm = UIApplication.shared.keyWindow?.safeAreaLayoutGuide.layoutFrame
                //let height = UIApplication.shared.keyWindow?.windowScene?.statusBarManager?.statusBarFrame ?? .zero
                let statusBar1 =  UIView()
                statusBar1.tag = 18345
                //statusBar1.frame = UIApplication.shared.statusBarFrame
                statusBar1.layer.zPosition = 999999
                statusBar1.frame = CGRect(x: 0,y: 0,width: (frm?.size.width)!,height: (frm?.origin.y)!) //UIApplication.shared.keyWindow?.windowScene?.statusBarManager!.statusBarFrame as! CGRect
                statusBar1.backgroundColor = UIColor.ColorCodes.statusbar
                
                UIApplication.shared.keyWindow?.addSubview(statusBar1)
                   
            }
        }
        else
        {
           let statusBar1: UIView = UIApplication.shared.value(forKey: "statusBar") as! UIView
           statusBar1.backgroundColor = UIColor.ColorCodes.statusbar
        }
        
    }
    
    func showErrorAlertOnWindow(_ title: String = "Error", message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Ok", style: .default, handler: { (action) in
        }))
        
        DispatchQueue.main.async {
            AppDelegate.sharedDelegate().window?.rootViewController?.present(alert, animated: true, completion: nil)
        }
    }
    
    func showAppCellularDataAlertOnWindow(_ title: String = "Cellular Data is Turned Off for \"Richmond Sentinel News\"", message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "Settings", style: .default, handler: { (action) in
            
                guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else {
                    return
                }

                if UIApplication.shared.canOpenURL(settingsUrl) {
                    UIApplication.shared.open(settingsUrl, completionHandler: { (success) in
                        print("Settings opened: \(success)") // Prints true
                    })
                }
            
               }))
        
        alert.addAction(UIAlertAction(title: "Ok", style: .default, handler: { (action) in
        }))
        
        DispatchQueue.main.async {
            AppDelegate.sharedDelegate().window?.rootViewController?.present(alert, animated: true, completion: nil)
        }
    }
    
    func setUpSortOption() -> [ClsSortOptions]
    {
        var Options : [ClsSortOptions] = []
       
        Options.append(ClsSortOptions.init(title: "Date Desc" , selectedVal: "1", columnKey: "DateDesc" ))
        Options.append(ClsSortOptions.init(title: "Date Asc" , selectedVal: "0", columnKey: "DateAsc" ))
        Options.append(ClsSortOptions.init(title: "A - Z" , selectedVal: "0", columnKey: "A-Z" ))
        Options.append(ClsSortOptions.init(title: "Z - A" , selectedVal: "0", columnKey: "Z-A" ))
        Options.append(ClsSortOptions.init(title: "Most Viewed" , selectedVal: "0", columnKey: "Popular" ))
        Options.append(ClsSortOptions.init(title: "Featured" , selectedVal: "0", columnKey: "Featured" ))
        Options.append(ClsSortOptions.init(title: "Trending" , selectedVal: "0", columnKey: "Trending" ))
        Options.append(ClsSortOptions.init(title: SortOptionsKey.keyAdvanceFilters , selectedVal: "0", columnKey: "" ))
    
        return Options
    }
    
    func setUserBookmarkStatus(news_id : Int, article_status : Int, _ completion: @escaping (APIResponse) -> Void)
    {
        let params : [String : Any] = [SetUserBookmarkStatusKey.keyNewsId : news_id, SetUserBookmarkStatusKey.keyBookmarkStatus : "\(article_status)"]
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.set_user_bookmark_api, parameters: params) { (response) in
            completion(response)
        }
    }
    
    func setUserNewsReadStatus(news_id : Int, read_status : Int, _ completion: @escaping (APIResponse) -> Void)
    {
        let params : [String : Any] = [SetUserNewsReadStatusKey.keyNewsId : news_id, SetUserNewsReadStatusKey.keyReadStatus : "\(read_status)"]
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.update_user_news_read_api, parameters: params) { (response) in
            completion(response)
        }
    }
    
    
    func getCategoryWiseNews(category_id : Int, pageNumber : Int, adv_ids : String, _ completion: @escaping (APIResponse) -> Void)
    {
        let params : [String : Any] = [GetCategoryWiseNewsKey.keyCategoryId : category_id, GetCategoryWiseNewsKey.keyPageNumber : pageNumber, GetCategoryWiseNewsKey.keyPageSize : GetCategoryWiseNewsKey.keyPageSizeNumber, GetCategoryWiseNewsKey.keyAdvertisemntIds : adv_ids]
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.category_wise_news_api, parameters: params) { (response) in
            completion(response)
        }
    }
    
    func getNewAPIToken( _ completion: @escaping (APIResponse) -> Void)
    {
        let params : [String : Any] = [SetUserRequestKey.keyUserId : AppDelegate.sharedDelegate().UserId]
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.get_new_API_token_api, parameters: params) { (response) in
            completion(response)
        }
    }
    
    func UpdateLocationSettingsOnserver(status_val : String, _ completion: @escaping (APIResponse) -> Void)
    {
        let params : [String : Any] = [SetLocationDetectionSettingsKey.keyLocationDetectionStatus : status_val]
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.update_location_detection_settings_api, parameters: params) { (response) in
            completion(response)
        }
    }
    
    func UpdateSoundAlertSettingsOnserver(status_val : String, _ completion: @escaping (APIResponse) -> Void)
    {
        let params : [String : Any] = [SetSoundAlertKey.keyType : SetSoundAlertKey.keySoundType, SetSoundAlertKey.keySoundStatus : status_val]
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.update_sound_alert_api, parameters: params) { (response) in
            completion(response)
        }
    }
    
    func UpdateNotificationSettingsOnserver(CategoryId : Int, status_val : String, _ completion: @escaping (APIResponse) -> Void)
    {
         let params : [String : Any] = [SetCategoryNotificationStatusKey.keyCategoryId : CategoryId, SetCategoryNotificationStatusKey.keyNotificationStatus : status_val]
        
         NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.set_category_notification_settings_api, parameters: params) { (response) in
            completion(response)
        }
    }
    
    func setTabPageControllerOptions(tabPageViewController : TabPageViewController)
    {
        tabPageViewController.option.currentColor = UIColor.ColorCodes.homeSelectedCategory
        tabPageViewController.option.defaultColor = UIColor.ColorCodes.homeUnselectedCategory
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
            tabPageViewController.option.selectedFont = CustomFont.getHelveticaBoldWithSize(size: 20.0)
            tabPageViewController.option.unselectedFont = CustomFont.getHelveticaBoldWithSize(size: 20.0)
        }
        else
        {
            tabPageViewController.option.selectedFont = CustomFont.getHelveticaBoldWithSize(size: 15.0)
            tabPageViewController.option.unselectedFont = CustomFont.getHelveticaBoldWithSize(size: 15.0)
        }
        tabPageViewController.option.currentBarHeight = 0
    }
    
    
    func lockOrientation(_ orientation: UIInterfaceOrientationMask)
    {
        AppDelegate.sharedDelegate().orientationLock = orientation
    }

    /// OPTIONAL Added method to adjust lock and rotate to the desired orientation
    func lockOrientation(_ orientation: UIInterfaceOrientationMask, andRotateTo rotateOrientation:UIInterfaceOrientation)
    {
           self.lockOrientation(orientation)

           UIDevice.current.setValue(rotateOrientation.rawValue, forKey: "orientation")
           UINavigationController.attemptRotationToDeviceOrientation()
    }
}
