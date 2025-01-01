//
//  NewsViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-01-29.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import TabPageViewController

class NewsViewController: UIViewController, UITextFieldDelegate {

    @IBOutlet weak var vw_container: UIView!
    @IBOutlet weak var vw_navigation: UIView!
    @IBOutlet weak var txtSearchbox: UITextField!
    @IBOutlet weak var btn_richmond_width: NSLayoutConstraint!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet weak var vw_stepsApp: UIView!
    @IBOutlet weak var vw_nav_height: NSLayoutConstraint!
    @IBOutlet weak var btn_step_app_height: NSLayoutConstraint!
    @IBOutlet weak var lblRSTitle: UILabel!
    @IBOutlet weak var RSTitle_leading: NSLayoutConstraint!
    @IBOutlet weak var img_hand: UIImageView!
    @IBOutlet weak var img_hand_height: NSLayoutConstraint!
    @IBOutlet weak var img_hand_leading: NSLayoutConstraint!
    
    var timer: Timer?
    let textanimationTime = 0.07
    let newText = "Step Up Richmond"
    var AllanimationTime = 0.0
    
    override func viewDidLoad() {
        super.viewDidLoad()
       
        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
           // self.btn_richmond_width.constant = 346
            self.vw_nav_height.constant = 110 //40
            self.btn_step_app_height.constant = 72
            self.img_hand_height.constant = 32
            self.img_hand_leading.constant = 12
           // self.vw_stepsApp.isHidden = true
        }
        
        RSTitle_leading.constant = (UIScreen.main.bounds.size.width / 1024) * 434//44
        self.AllanimationTime = Double(self.newText.count) * self.textanimationTime
        
        self.lblRSTitle.text = ""
        self.lblRSTitle.animate(newText: newText, characterDelay: textanimationTime)
        self.HandAnimation()//2.4
        self.timer = Timer.scheduledTimer(timeInterval: self.AllanimationTime  + 5.5,
                                          target: self,
                                          selector: #selector(self.RepeatAnimation(timer:)),
                                          userInfo: nil,
                                          repeats: true)
        
        self.txtSearchbox.setUpTopSearchBoxAttributes()
        self.txtSearchbox.addRightButtonOnKeyboardWithText("Cancel", target: self, action: #selector(self.dismissKeyboard), titleText: "")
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
//        if(self.timer != nil)
//        {
//            self.timer = Timer.scheduledTimer(timeInterval: self.AllanimationTime  + 2.4,
//                                              target: self,
//                                              selector: #selector(self.RepeatAnimation(timer:)),
//                                              userInfo: nil,
//                                              repeats: true)
//        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
//        if(self.timer != nil)
//        {
//            self.timer?.invalidate()
//        }
    }
    
    @objc func RepeatAnimation(timer: Timer!)
    {
        self.lblRSTitle.text = ""
        self.img_hand.isHidden = true
        DispatchQueue.main.async {
            self.lblRSTitle.animate(newText: self.newText, characterDelay: self.textanimationTime)
        }
             
        self.HandAnimation()
    }
    
    func HandAnimation()
    {
        DispatchQueue.main.asyncAfter(deadline: .now() +  self.AllanimationTime + 0.2) {
                self.img_hand.isHidden = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        self.img_hand.isHidden = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            self.img_hand.isHidden = false
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                    self.img_hand.isHidden = true
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                        self.img_hand.isHidden = false
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                                self.img_hand.isHidden = true
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                                    self.img_hand.isHidden = false
                                                }
                                        }
                                    }
                            }
                        }
                }
        }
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
    
    @IBAction func btnStepsApp_Clicked(_ sender: Any)
    {
        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
            self.getListing()
            return
        }
        
        if(AppDelegate.sharedDelegate().UserEmail.count > 0)
        {
            if(AppDelegate.sharedDelegate().UserIsVerified == "1")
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
                     self.showErrorAlert(message: "Please allow Motion & Fitness permission for this app from Settings to continue.")
                }
            }
            else
            {
                let vc : EnterVCodeVC = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "EnterVCodeVC") as! EnterVCodeVC
                vc.emailId = AppDelegate.sharedDelegate().UserEmail
                self.tabBarController?.tabBar.isHidden = true
                self.navigationController?.pushViewController(vc, animated: false)
            }
        }
        else
        {
            let RegVC = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "SignUpVC") as! SignUpVC
            self.tabBarController?.tabBar.isHidden = true
            self.navigationController?.pushViewController(RegVC, animated: false)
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
