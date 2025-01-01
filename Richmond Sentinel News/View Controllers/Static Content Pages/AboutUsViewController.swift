//
//  AboutUsViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-08.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import TabPageViewController

class AboutUsViewController: UIViewController {

    
    @IBOutlet weak var vw_container: UIView!
    @IBOutlet weak var lblHeaderTitle: UILabel!
    @IBOutlet weak var vw_navigation: UIView!
    @IBOutlet weak var txtSearchbox: UITextField!
    @IBOutlet weak var btnSearch: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.txtSearchbox.setUpTopSearchBoxAttributes()
        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        //self.view.backgroundColor = UIColor.ColorCodes.navigationbar
        
        let tabPageViewController = TabPageViewController.create(tag: 21)
        
        let child_1 = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "AboutUsContentViewController") as! AboutUsContentViewController
        
        let child_2 = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "OurTeamContentViewController") as! OurTeamContentViewController
        
        tabPageViewController.tabItems = [(child_1, "ABOUT US"), (child_2, "OUR TEAM")]
        CommonUtility.shared.setTabPageControllerOptions(tabPageViewController: tabPageViewController)
       
        self.addChild(tabPageViewController)
        self.vw_container.addSubview(tabPageViewController.view)
        tabPageViewController.view.frame = CGRect(x: 0, y: tabPageViewController.view.frame.origin.y, width: self.vw_container.frame.size.width, height: self.vw_container.frame.size.height)
        tabPageViewController .didMove(toParent: self)
        
        // Do any additional setup after loading the view.
    }
    

    @IBAction func btnBack_Clicked(_ sender: Any) {
        self.navigationController?.popViewController(animated: false)
    }
    
    @IBAction func btnHome_Clicked(_ sender: Any) {
        AppDelegate.sharedDelegate().loadTabView()
    }
}
