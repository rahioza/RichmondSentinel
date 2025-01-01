//
//  SubCategoryNewsViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-01.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import TabPageViewController

class SubCategoryNewsViewController: UIViewController {
    
    @IBOutlet weak var vw_container: UIView!
    var TabItemsArray : [(String,String)] = []
    var objNewsCategory = ClsCategory()
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.

        let tabPageViewController = TabPageViewController.create(tag: 1)
        
        for i in 0..<objNewsCategory.Childs.count
        {
            if(self.objNewsCategory.Childs[i].CategoryName == "Events")
            {
               let childVC = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "EListVC") as! EListVC
                //self.tabBarController?.tabBar.isHidden = true
                //self.navigationController?.pushViewController(EventsVC, animated: false)
                tabPageViewController.tabItems.append((childVC, self.objNewsCategory.Childs[i].CategoryName!.uppercased()))
            }
            else
            {
                let childVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "CategoryNewsViewController") as! CategoryNewsViewController
                //\(self.objNewsCategory.CategoryName!) >
                childVC.NewsCategory = "\(self.objNewsCategory.Childs[i].CategoryName!)"
                childVC.categoryId = self.objNewsCategory.Childs[i].CategoryId!
                tabPageViewController.tabItems.append((childVC,self.objNewsCategory.Childs[i].CategoryName!.uppercased()))
            }
        }

        CommonUtility.shared.setTabPageControllerOptions(tabPageViewController: tabPageViewController)
        self.addChild(tabPageViewController)
        self.vw_container.addSubview(tabPageViewController.view)
        tabPageViewController.view.frame = CGRect(x: 0, y: tabPageViewController.view.frame.origin.y, width: self.vw_container.frame.size.width, height: self.vw_container.frame.size.height)
        tabPageViewController .didMove(toParent: self)
    
    }
   
}
