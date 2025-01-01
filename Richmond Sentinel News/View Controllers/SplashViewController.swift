//
//  SplashViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-12.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class SplashViewController: UIViewController {


    override func viewDidLoad() {
        super.viewDidLoad()
        //self.view.backgroundColor = UIColor.ColorCodes.navigationbar
        //DispatchQueue.main.asyncAfter(deadline: .now() + 20.0) {}
        // Do any additional setup after loading the view.
        
        NotificationCenter.default.addObserver(self, selector: #selector(InternetStatusChanged), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyInternetStatusChanged), object: nil)
    }
    
    @objc func InternetStatusChanged(notification : NSNotification)
    {
        AppDelegate.sharedDelegate().configureNotification()
        AppDelegate.sharedDelegate().determineMyCurrentLocation()

        if(AppDelegate.sharedDelegate().UserId == "")
        {
            AppDelegate.sharedDelegate().setUpUserDetailsOnServer()
        }
        else
        {
            AppDelegate.sharedDelegate().CallgetAllCategoryList()
        }
    }
    
}
