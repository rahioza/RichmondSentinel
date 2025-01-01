//
//  BookAnAdViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-08.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import WebKit
import MessageUI

class BookAnAdViewController: UIViewController, WKNavigationDelegate, WKUIDelegate, MFMailComposeViewControllerDelegate{

    @IBOutlet weak var lblHeaderTitle: UILabel!
    @IBOutlet weak var vw_navigation: UIView!
    @IBOutlet weak var txtSearchbox: UITextField!
    @IBOutlet weak var btnSearch: UIButton!
    @IBOutlet weak var vw_web_container : UIView!
    
    @IBOutlet weak var TopToNavigation: NSLayoutConstraint!
    @IBOutlet weak var LeadingToSuperview: NSLayoutConstraint!
    @IBOutlet weak var LeadingToBack: NSLayoutConstraint!
    @IBOutlet weak var btn_back: UIButton!
    
    @IBOutlet weak var lblOfficeTime: UILabel!
    @IBOutlet weak var lblOfficeDays: UILabel!
    @IBOutlet weak var btnPhoneNo: UIButton!
    @IBOutlet weak var btnPhoneNo1: UIButton!
    @IBOutlet weak var btnEmailAdd: UIButton!
    @IBOutlet weak var imgPlaceAnAdv: UIImageView!
    @IBOutlet weak var lblOfcDaysWidth : NSLayoutConstraint!
    @IBOutlet weak var lblOfctimeWidth : NSLayoutConstraint!
    @IBOutlet weak var lblCall_height : NSLayoutConstraint!
    @IBOutlet var iphone_ratio: NSLayoutConstraint!
    @IBOutlet var ipad_ratio: NSLayoutConstraint!
    @IBOutlet weak var sclScrollView: UIScrollView!
 
    var calledFrom = ""
    var webView = WKWebView()
    var TopAndBottomInsetHeight : CGFloat = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
            self.lblOfcDaysWidth.constant = 160
            self.lblOfctimeWidth.constant = 185
            self.lblCall_height.constant = 25
            
        }
        else
        {
            self.lblOfcDaysWidth.constant = 120
            self.lblOfctimeWidth.constant = 135
            self.lblCall_height.constant = 20
        }
        
        self.TopToNavigation.constant = 0
        //self.vw_navigation.isHidden = false
        
        if(self.calledFrom == "ContactUs")
        {
            self.btn_back.isHidden = false
            self.LeadingToBack.isActive = true
            self.LeadingToSuperview.isActive = false
        }
        else
        {

            self.btn_back.isHidden = true
            self.LeadingToBack.isActive = false
            self.LeadingToSuperview.isActive = true
            self.LeadingToSuperview.constant = 12
//            self.TopToNavigation.constant = -4
//            self.vw_navigation.isHidden = true
        }
        
    
        
        self.txtSearchbox.setUpTopSearchBoxAttributes()
        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        //self.view.backgroundColor = UIColor.ColorCodes.navigationbar
        
        webView = WKWebView(frame:  CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width, height: self.vw_web_container.frame.size.height), configuration: WKWebViewConfiguration())
        
        if #available(iOS 11.0, *) {
            let window = UIApplication.shared.keyWindow
            let topPadding = window?.safeAreaInsets.top
            let bottomPadding = window?.safeAreaInsets.bottom
            self.TopAndBottomInsetHeight = (topPadding ?? 0) + (bottomPadding ?? 0)
        }
        
        let bound = UIScreen.main.bounds
        
        if(bound.size.width > bound.size.height)
        {
            if #available(iOS 11.0, *) {
                let window = UIApplication.shared.keyWindow
                let topPadding = window?.safeAreaInsets.left
                let bottomPadding = window?.safeAreaInsets.right
                self.TopAndBottomInsetHeight = (topPadding ?? 0) + (bottomPadding ?? 0)
            }
            
            if AppDelegate.sharedDelegate().CurrentDevice == "ipad" {
                webView.frame = CGRect(x: 0, y: 0, width: (UIScreen.main.bounds.size.width), height: self.vw_web_container.frame.size.height)
            } else {
                webView.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width - 30 - self.TopAndBottomInsetHeight, height: self.vw_web_container.frame.size.height)
            }
        }
        
        //webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.navigationDelegate = self
        self.vw_web_container.addSubview(webView)
        
        let url = URL(string: AppDelegate.sharedDelegate().GoogleMapUrl.ChangeSpacetoPer20())
        let request = URLRequest(url: url!)
        webView.load(request)
        
        NotificationCenter.default.addObserver(self, selector: #selector(ContactUsInformationFetched), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyContactInformationFetchedNotification), object: nil)
        self.setUpInformation()
    }
    
    override func viewDidLayoutSubviews()
    {
        let bound = UIScreen.main.bounds
        
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad" || (bound.size.width > bound.size.height))
        {
            self.iphone_ratio.isActive = false
            self.ipad_ratio.isActive = true
            self.imgPlaceAnAdv.sd_setImage(with: URL(string: AppDelegate.sharedDelegate().TabPlaceAnAdvImageUrl.ChangeSpacetoPer20()), placeholderImage: nil, options: .refreshCached, completed: nil)
        }
        else
        {
            self.iphone_ratio.isActive = true
            self.ipad_ratio.isActive = false
            self.imgPlaceAnAdv.sd_setImage(with: URL(string: AppDelegate.sharedDelegate().PlaceAnAdvImageUrl.ChangeSpacetoPer20()), placeholderImage: nil, options: .refreshCached, completed: nil)
        }
    }

    
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {}
        else
        {
            if(self.iphone_ratio != nil && self.ipad_ratio != nil)
            {
                if(UIDevice.current.orientation.isLandscape)
                {
                    self.iphone_ratio.isActive = false
                    self.ipad_ratio.isActive = true
                    self.imgPlaceAnAdv.sd_setImage(with: URL(string: AppDelegate.sharedDelegate().TabPlaceAnAdvImageUrl.ChangeSpacetoPer20()), placeholderImage: nil, options: .refreshCached, completed: nil)
                }
                else
                {
                    self.iphone_ratio.isActive = true
                    self.ipad_ratio.isActive = false
                    self.imgPlaceAnAdv.sd_setImage(with: URL(string: AppDelegate.sharedDelegate().PlaceAnAdvImageUrl.ChangeSpacetoPer20()), placeholderImage: nil, options: .refreshCached, completed: nil)
                }
            }
        }
        
        if(self.vw_web_container != nil)
        {
            if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
            {
                if UIDevice.current.orientation.isLandscape {
                    webView.frame = CGRect(x: 0, y: 0, width: (UIScreen.main.bounds.size.width), height: self.vw_web_container.frame.size.height)
                } else {
                    webView.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.height, height: self.vw_web_container.frame.size.height)
                }
            }
            else
            {
                if UIDevice.current.orientation.isLandscape {
                    webView.frame = CGRect(x: 0, y: 0, width: (UIScreen.main.bounds.size.height - 30 - self.TopAndBottomInsetHeight), height: self.vw_web_container.frame.size.height)
                } else {
                    webView.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.height, height: self.vw_web_container.frame.size.height)
                }
            }
        }
    }
    
    @objc func ContactUsInformationFetched(notification : NSNotification)
    {
         self.setUpInformation()
    }
    
    func setUpInformation()
    {
        self.lblOfficeDays.text = AppDelegate.sharedDelegate().OfficeDays
        self.lblOfficeTime.text = AppDelegate.sharedDelegate().OfficeHours
        
        if((AppDelegate.sharedDelegate().AdvEmailId.count) > 0)
        {
            var fontSize : CGFloat = 14.0
            if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
            {
                fontSize = 19.0
            }
            
            let attributeString =  NSMutableAttributedString(string: AppDelegate.sharedDelegate().AdvEmailId)
            attributeString.addAttribute(NSAttributedString.Key.underlineStyle, value: 1, range: NSMakeRange(0, attributeString.length))
            attributeString.addAttributes([NSAttributedString.Key.font : CustomFont.getHelveticaRegularWithSize(size: fontSize)], range: NSMakeRange(0, attributeString.length))
            attributeString.addAttributes([NSAttributedString.Key.foregroundColor : UIColor.ColorCodes.homeSelectedCategory], range: NSMakeRange(0, attributeString.length))
            self.btnEmailAdd.setAttributedTitle(attributeString, for: .normal)
            //btnEmailAdd.attributedText = attributeString
        }
        
        if((AppDelegate.sharedDelegate().AdvPhone.count) > 0)
        {
            let phoneStr = NSMutableString(string: AppDelegate.sharedDelegate().AdvPhone[0])
            self.btnPhoneNo.setTitle(phoneStr as String, for: .normal)
            if(AppDelegate.sharedDelegate().AdvPhone.count > 1)
            {
                    self.btnPhoneNo1.setTitle(NSMutableString(string: AppDelegate.sharedDelegate().AdvPhone[1]) as String, for: .normal)
            }
                //.text = phoneStr.PhoneNumberFormate()
        }
    }
    
    @IBAction func btnBack_Clicked(_ sender: Any) {
        self.navigationController?.popViewController(animated: false)
    }
    
    @IBAction func btnHome_Clicked(_ sender: Any) {
        AppDelegate.sharedDelegate().loadTabView()
    }
    
    @IBAction func btnCall_Clicked(_ sender: Any)
    {
        let btn = sender as! UIButton
        if let url = URL(string: "tel://\(btn.titleLabel?.text! ?? "")"), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
    
    @IBAction func btnEmail_Clciked(_ sender: Any)
    {
        if MFMailComposeViewController.canSendMail()
        {
            let mail = MFMailComposeViewController()
            mail.setToRecipients([AppDelegate.sharedDelegate().AdvEmailId])
            mail.setMessageBody("", isHTML: true)
            mail.mailComposeDelegate = self
            
            self.present(mail, animated: true, completion: nil)
        }
        else
        {
            print("mail not supported")
        }
    }
    
    
    func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
        controller.dismiss(animated: true, completion: nil)
    }

}
