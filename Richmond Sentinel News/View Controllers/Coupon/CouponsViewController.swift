//
//  CouponsViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-01-30.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import TabPageViewController
import IQKeyboardManagerSwift

class CouponsViewController: UIViewController, UITextFieldDelegate {

    
    @IBOutlet weak var vw_container: UIView!
    @IBOutlet weak var vw_navigation: UIView!
    @IBOutlet weak var txtSearchbox: UITextField!
    @IBOutlet weak var imgLogo: UIImageView!
    @IBOutlet weak var btnSearch: UIButton!
    
    
    var TabItemsArray : [(String,String)] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        //self.view.backgroundColor = UIColor.ColorCodes.navigationbar
        self.txtSearchbox.setUpTopSearchBoxAttributes()
        self.txtSearchbox.iq.addRightButton(
            target: self,
            configuration: IQBarButtonItemConfiguration(title: "Cancel", action: #selector(self.dismissKeyboard))
        )
        let tabPageViewController = TabPageViewController.create(tag: 11)
    
        for i in 0..<AppDelegate.sharedDelegate().CouponCategoryArray.count
        {
            let childVC = StoryBoardConstant.COUPON_STORYBOARD.instantiateViewController(withIdentifier: "CouponCategoryWiseListViewController") as! CouponCategoryWiseListViewController
            childVC.CouponCategory = AppDelegate.sharedDelegate().CouponCategoryArray[i].CategoryName.uppercased()
            childVC.CategoryId = AppDelegate.sharedDelegate().CouponCategoryArray[i].CategoryId
        tabPageViewController.tabItems.append((childVC,AppDelegate.sharedDelegate().CouponCategoryArray[i].CategoryName.uppercased()))
        }
        
        CommonUtility.shared.setTabPageControllerOptions(tabPageViewController: tabPageViewController)
        self.addChild(tabPageViewController)
        self.vw_container.addSubview(tabPageViewController.view)
        tabPageViewController.view.frame = CGRect(x: 0, y: tabPageViewController.view.frame.origin.y, width: self.vw_container.frame.size.width, height: self.vw_container.frame.size.height)
        tabPageViewController .didMove(toParent: self)
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.tabBarController?.tabBar.isHidden = false
    }
    
    @IBAction func btnHome_Clicked(_ sender: Any) {
        AppDelegate.sharedDelegate().loadTabView()
    }
    
    @objc func dismissKeyboard()
    {
        self.txtSearchbox.text = ""
        self.txtSearchbox.resignFirstResponder()
        self.imgLogo.isHidden = false
        self.txtSearchbox.isHidden = true
        self.btnSearch.tag = 0
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.MoveToSearchPage()
        return true
    }
    
    func MoveToSearchPage()
    {
        if(self.txtSearchbox.checkIfEmpty())
        {
            self.showErrorAlert(message: "Please Enter Keywords to search.")
            if(!self.txtSearchbox.isFirstResponder)
            {
                self.txtSearchbox.becomeFirstResponder()
            }
        }
        else
        {
            self.imgLogo.isHidden = false
            self.txtSearchbox.isHidden = true
            self.btnSearch.tag = 0
            self.txtSearchbox.resignFirstResponder()
            let searchvc = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "SearchViewController") as! SearchViewController
            searchvc.SearchedText = self.txtSearchbox.text!
            self.txtSearchbox.text = ""
            self.navigationController?.pushViewController(searchvc, animated: false)
        }
    }
    
    @IBAction func btnSearch_Clicked(_ sender: Any)
    {
        if(self.btnSearch.tag == 0)
        {
            self.imgLogo.isHidden = true
            self.txtSearchbox.isHidden = false
            self.txtSearchbox.becomeFirstResponder()
            self.btnSearch.tag = 1
        }
        else
        {
            self.MoveToSearchPage()
        }
    }

}
