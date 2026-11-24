//
//  NewsViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-01-29.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import TabPageViewController
import IQKeyboardManagerSwift



class NewsViewController: UIViewController, UITextFieldDelegate {

    @IBOutlet weak var vw_container: UIView!
    @IBOutlet weak var vw_navigation: UIView!
    @IBOutlet weak var txtSearchbox: UITextField!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
       
        self.txtSearchbox.setUpTopSearchBoxAttributes()
        self.txtSearchbox.iq.addRightButton(
            target: self,
            configuration: IQBarButtonItemConfiguration(title: "Cancel", action: #selector(self.dismissKeyboard))
        )
        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        //self.view.backgroundColor = UIColor.ColorCodes.navigationbar
        let tabPageViewController = TabPageViewController.create(tag: 0)
        
        self.tabBarController?.delegate = UIApplication.shared.delegate as? UITabBarControllerDelegate
        
        for i in 0..<AppDelegate.sharedDelegate().ArticleCategoryArray.count
        {
            let objCat : ClsCategory = AppDelegate.sharedDelegate().ArticleCategoryArray[i]
            
            if(objCat.CategoryName == "Top Stories")
            {
                let child = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "TopStoriesViewController") as! TopStoriesViewController
                child.HeaderTitle = objCat.CategoryName.uppercased()
                tabPageViewController.tabItems.append((child, objCat.CategoryName.uppercased()))
            }
            else if(objCat.CategoryName == "Place An Ad")
            {
                 let child = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "BookAnAdViewController") as! BookAnAdViewController
                 tabPageViewController.tabItems.append((child, objCat.CategoryName.uppercased()))
            }
            else if(objCat.IsActualCategory == "1" && objCat.Childs.count == 0)
            {
                let child = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "CategoryNewsViewController") as! CategoryNewsViewController
                child.NewsCategory = objCat.CategoryName.uppercased()
                child.categoryId = objCat.CategoryId
                tabPageViewController.tabItems.append((child, objCat.CategoryName.uppercased()))
            }
            else if(objCat.IsActualCategory == "1" && objCat.Childs.count > 0)
            {
                let child = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "SubCategoryNewsViewController") as! SubCategoryNewsViewController
                child.objNewsCategory = objCat
                tabPageViewController.tabItems.append((child, objCat.CategoryName.uppercased()))
            }
            else
            {
                 let child = EmptyViewController()
                 tabPageViewController.tabItems.append((child, objCat.CategoryName.uppercased()))
            }
        }
       
       // tabPageViewController.tabItems = [(child_1, "TOP STORIES"), (child_2, "COMMUNITY"), (child_3, "CANADA"),(child_4, "INTERNATIONAL"), (child_6, "COUPON ZONE"), (child_7, "BOOK AN ADD")] //(child_5, "social Media")
        CommonUtility.shared.setTabPageControllerOptions(tabPageViewController: tabPageViewController)
        self.addChild(tabPageViewController)
        self.vw_container.addSubview(tabPageViewController.view)
        tabPageViewController.view.frame = CGRect(x: 0, y: tabPageViewController.view.frame.origin.y, width: self.vw_container.frame.size.width, height: self.vw_container.frame.size.height)
        tabPageViewController .didMove(toParent: self)
        
        if(AppDelegate.sharedDelegate().isLocationChanged)
        {
            AppDelegate.sharedDelegate().isLocationChanged = false
            self.tabBarController!.selectedIndex = AppDelegate.sharedDelegate().LastlySelectedIndex
        }
        
       // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.tabBarController?.tabBar.isHidden = false
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool
    {
        self.MoveToSearchPage()
        return true
    }
    
    @objc func dismissKeyboard()
    {
        self.txtSearchbox.text = ""
        self.txtSearchbox.resignFirstResponder()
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
            self.txtSearchbox.resignFirstResponder()
            let searchvc = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "SearchViewController") as! SearchViewController
            searchvc.SearchedText = self.txtSearchbox.text!
            self.txtSearchbox.text = ""
            self.tabBarController?.tabBar.isHidden = true
            self.navigationController?.pushViewController(searchvc, animated: false)
        }
    }
    
    @IBAction func btnSearch_Clicked(_ sender: Any)
    {
        self.MoveToSearchPage()
    }
    
    @IBAction func btnBookmark_Clicked(_ sender: Any)
    {
        let bookmarkvc = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "BookmarkedListViewController") as! BookmarkedListViewController
        self.tabBarController?.tabBar.isHidden = true
        self.navigationController?.pushViewController(bookmarkvc, animated: false)
    }
}
