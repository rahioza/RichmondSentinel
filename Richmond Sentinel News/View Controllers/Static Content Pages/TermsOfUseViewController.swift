//
//  TermsOfUseViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-08.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class StaticDataViewController: UIViewController {

    @IBOutlet weak var lblHeaderTitle: UILabel!
    @IBOutlet weak var vw_navigation: UIView!
    @IBOutlet weak var txtSearchbox: UITextField!
    @IBOutlet weak var btnSearch: UIButton!
    @IBOutlet weak var txtContent: UITextView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.txtSearchbox.setUpTopSearchBoxAttributes()
        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        
        
      
        let htmlString =  "<style>div.container {background-color: #ffffff;}div.container p {font-family: Helvetica;font-size: 14px;font-style: normal;font-weight: normal;text-decoration: none;text-transform: none;color: #333333;background-color: #ffffff;}</style><div class='container'><p>Our Mandate</p><p></p><p>    •    Bring the community together by strengthening cultural  </p><p>        connections; </p><p></p><p>    •    Broaden the community’s understanding of social,</p><p>        cultural, political, educational and economic issues;</p><p></p><p>    •    Foster healthy discussion and debate; facilitate Canadian literacy, </p><p>        especially among youth and immigrants;</p><p></p><p>    •    Serve as a knowledge bridge between seniors and youth;</p><p></p><p>    •    Provide a communication platform where the public and </p><p>        government can express themselves;</p><p></p><p>    •    And provide a safe and secure environment in which people can </p><p>        share their ideas, stories and perspectives.</p><p></p><p></p><p>The Richmond Sentinel is a community newspaper organization that provides balanced and relevant news and information to the community of Richmond, B.C., Canada. Launched out of a steadfast belief that community news media should be a civic resource and a public trust, The Richmond Sentinel is committed to serving the public good.</p><p></p><p>Published by Intelli Management Group — a Richmond, B.C. management consulting firm which opened in 2002 — The Sentinel will strive to celebrate the community’s accomplishments while addressing its challenges. With most cities in B.C. now served solely by one newspaper, The Richmond Sentinel aims to address this paucity of perspectives by diversifying the local media landscape in a fashion that is economically sustainable.</p><p></p><p>The Richmond Sentinel will rely on community, business and government support to fulfill its civic responsibilities and obligations, with any profits used to either bolster The Sentinel’s staff and resources, or donated to the community.</p><p></p><p>To advertise in The Richmond Sentinel, or seeking media sponsorship for your event ?</p><p></p><p>Call 778-297-5005 or email sales@richmondsentinel.ca</p></div>"
        
        let data = htmlString.data(using: String.Encoding.unicode)! // mind "!"
        let attrStr = try? NSAttributedString( // do catch
            data: data,
            options: [NSAttributedString.DocumentReadingOptionKey.documentType: NSAttributedString.DocumentType.html],
            documentAttributes: nil)
        
        self.txtContent.attributedText = attrStr
        self.txtContent.isEditable = false
        self.txtContent.showsVerticalScrollIndicator = false
        // Do any additional setup after loading the view.
    }
    
    @IBAction func btnBack_Clicked(_ sender: Any) {
        self.navigationController?.popViewController(animated: false)
    }
    
    @IBAction func btnHome_Clicked(_ sender: Any) {
        AppDelegate.sharedDelegate().loadTabView()
    }
}
