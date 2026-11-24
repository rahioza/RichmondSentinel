//
//  TabbarVC.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-01-24.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class TabbarVC: UITabBarController, UITabBarControllerDelegate {

    
    override func viewDidLoad() {
        
        if #available(iOS 18.0, *), UIDevice.current.userInterfaceIdiom == .pad {
                    // Forces the classic bottom tab bar on iPad
                    traitOverrides.horizontalSizeClass = .compact
                }
        self.setUpTabbarVC()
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
        
        
        let PlaceAnAdVC  = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "BookAnAdViewController")
        let NavPlaceAnAdVC  = UINavigationController(rootViewController: PlaceAnAdVC)
        NavPlaceAnAdVC.tabBarItem = UITabBarItem(title: "Place An Ad", image: UIImage(named: "TabAdvertisement"), selectedImage: UIImage(named: "TabAdvertisementSelected")?.withRenderingMode(.alwaysOriginal))
        NavPlaceAnAdVC.navigationBar.isHidden = true
        
        //richmondsentinel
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
        self.viewControllers = [NavNewsVC,NavVideosVC,NavPlaceAnAdVC,NavSettingsVC]
        //NavCouponsVC,
    }
    
    
   
    func tabBarController(_ tabBarController: UITabBarController, shouldSelect viewController: UIViewController) -> Bool
    {
        print("in tab current is \(tabBarController.selectedIndex)")
        return true
    }
    
    
}

