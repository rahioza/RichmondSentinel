//
//  TabbarVC.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-01-24.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class TabbarVC: UITabBarController, UITabBarControllerDelegate {

    
//    override func viewDidLoad() {
//        self.setUpTabbarVC()
//        self.tabBarController?.delegate = self
//    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUpTabbarVC()
        self.delegate = self // or just "delegate = self"
        self.tabBarController?.delegate = self
    }
    
    func setUpTabbarVC()
    {
        
        let NewsVC  = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "NewsViewController")
        let NavNewsVC  = UINavigationController(rootViewController: NewsVC)
        NavNewsVC.tabBarItem = UITabBarItem(title: "News", image: UIImage(named: "TabHome"), selectedImage: UIImage(named: "TabHomeSelected")?.withRenderingMode(.alwaysOriginal))
        NavNewsVC.navigationBar.isHidden = true
        
        
        let CoupnsVC  = StoryBoardConstant.COUPON_STORYBOARD.instantiateViewController(withIdentifier: "CouponsViewController")
        let NavCouponsVC  = UINavigationController(rootViewController: CoupnsVC)
        NavCouponsVC.tabBarItem = UITabBarItem(title: "CouponZone", image: UIImage(named: "TabCoupon"), selectedImage: UIImage(named: "TabCouponSelected")?.withRenderingMode(.alwaysOriginal))
        NavCouponsVC.navigationBar.isHidden = true
    
        let VideoVC  = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "VideosViewController") //VideosViewController
        let NavVideosVC  = UINavigationController(rootViewController: VideoVC)
        NavVideosVC.tabBarItem = UITabBarItem(title: "Video", image: UIImage(named: "TabVideo"), selectedImage: UIImage(named: "TabVideoSelected")?.withRenderingMode(.alwaysOriginal))
        NavVideosVC.navigationBar.isHidden = true
        
        
        let PlaceAnAdVC  = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "DirectoryListingViewController")
        let NavDirectoryListing  = UINavigationController(rootViewController: PlaceAnAdVC)
        NavDirectoryListing.tabBarItem = UITabBarItem(title: "Store Directory", image: UIImage(named: "TabDirectory"), selectedImage: UIImage(named: "TabDirectorySelected")?.withRenderingMode(.alwaysOriginal))
        NavDirectoryListing.navigationBar.isHidden = true
        
        
//        let soundVal = UserDefaults.standard.string(forKey: "isSoundOn") ?? "true"
//
//
//        let SoundVC = EmptyViewController()
//        if(soundVal == "true")
//        {
//            SoundVC.tabBarItem = UITabBarItem(title: "Sound Off", image: UIImage(named: "TabSoundOff"), selectedImage: UIImage(named: "TabSoundOffSelected")?.withRenderingMode(.alwaysOriginal))
//            SoundVC.tabBarItem.tag = 0
//        }
//        else
//        {
//            SoundVC.tabBarItem = UITabBarItem(title: "Sound On", image: UIImage(named: "TabSoundOn"), selectedImage: UIImage(named: "TabSoundOnSelected")?.withRenderingMode(.alwaysOriginal))
//            SoundVC.tabBarItem.tag = 1
//        }
        
        let settingVC  = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "MoreViewController")
        let NavSettingsVC  = UINavigationController(rootViewController: settingVC)
        NavSettingsVC.tabBarItem = UITabBarItem(title: "More", image: UIImage(named: "TabMore"), selectedImage: UIImage(named: "TabMoreSelected")?.withRenderingMode(.alwaysOriginal))
        NavSettingsVC.navigationBar.isHidden = true
        
                           
        self.viewControllers = [NavNewsVC,NavVideosVC,NavDirectoryListing,NavSettingsVC]
//        ,NavCouponsVC
    }
    
    
   
//    func tabBarController(_ tabBarController: UITabBarController, shouldSelect viewController: UIViewController) -> Bool
//    {
//        print("in tab current is \(tabBarController.selectedIndex)")
//
//        if let navController = viewController as? UINavigationController, navController.topViewController is DashboardVC {
//              CommonUtility.shared.lockOrientation(.portrait, andRotateTo: .portrait)
//        } else {
//            CommonUtility.shared.lockOrientation(.allButUpsideDown)
//        }
//
//        return true
//    }
//
//
//
//    func tabBarControllerSupportedInterfaceOrientations(_ tabBarController: UITabBarController) -> UIInterfaceOrientationMask {
//
//        if let navController = tabBarController.selectedViewController as? UINavigationController, navController.topViewController is DashboardVC
//        {
//            return .portrait
//        }
//        else
//        {
//            return .allButUpsideDown
//        }
//        if tabBarController.selectedViewController is MyViewControllerNotInANavigationControllerThatShouldRotate {
//            return .allButUpsideDown
//        } else if let navController = tabBarController.selectedViewController as? UINavigationController, navController.topViewController is MyViewControllerInANavControllerThatShouldRotate {
//            return .allButUpsideDown
//        } else {
//            //Lock view that should not be able to rotate
//            return .portrait
//        }
//    }

//    func tabBarController(_ tabBarController: UITabBarController, shouldSelect viewController: UIViewController) -> Bool {
//        if viewController is MyViewControllerNotInANavigationControllerThatShouldRotate {
//            OrientationLock.lock(to: .allButUpsideDown)
//        } else if let navController = viewController as? UINavigationController, navController.topViewController is MyViewControllerInANavigationControllerThatShouldRotate {
//            OrientationLock.lock(to: .allButUpsideDown)
//        } else {
//            //Lock orientation and rotate to desired orientation
//            OrientationLock.lock(to: .portrait, andRotateTo: .portrait)
//        }
//        return true
//    }
    
}

