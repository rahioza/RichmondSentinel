//
//  ContactUsViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-08.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import WebKit
import MessageUI

class ContactUsViewController: UIViewController,WKNavigationDelegate, WKUIDelegate, MFMailComposeViewControllerDelegate {

    @IBOutlet weak var lblHeaderTitle: UILabel!
    @IBOutlet weak var vw_navigation: UIView!
    @IBOutlet weak var txtSearchbox: UITextField!
    @IBOutlet weak var btnSearch: UIButton!
    @IBOutlet weak var vw_web_container : UIView!
    
    @IBOutlet weak var lblAddress: UILabel!
    @IBOutlet weak var lblOfficeTime: UILabel!
    @IBOutlet weak var lblOfficeDays: UILabel!
    @IBOutlet weak var btnPhoneNo: UIButton!
    @IBOutlet weak var btnPhoneNo1: UIButton!
    @IBOutlet weak var btnEmailAdd: UIButton!
    @IBOutlet weak var lblPhoneTitle: UILabel!
    @IBOutlet weak var lblOfcDaysWidth : NSLayoutConstraint!
    @IBOutlet weak var lblOfctimeWidth : NSLayoutConstraint!
    @IBOutlet weak var lblCall_height : NSLayoutConstraint!
    
    var webView = WKWebView()
    var TopAndBottomInsetHeight : CGFloat = 0

    override func viewDidLoad() {
        super.viewDidLoad()

        self.txtSearchbox.setUpTopSearchBoxAttributes()
        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        //self.view.backgroundColor = UIColor.ColorCodes.navigationbar
        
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
        
        if #available(iOS 11.0, *) {
            let window = UIApplication.shared.keyWindow
            let topPadding = window?.safeAreaInsets.top
            let bottomPadding = window?.safeAreaInsets.bottom
            self.TopAndBottomInsetHeight = (topPadding ?? 0) + (bottomPadding ?? 0)
        }
        
        webView = WKWebView(frame:  CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width, height: self.vw_web_container.frame.size.height), configuration: WKWebViewConfiguration())
        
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
        
        //let myBlog = "https://www.google.com/maps/d/u/0/embed?mid=1D2Xlmy-e_rmvtnVQEgjdwaceA_-tUGP0"       //"https://www.google.com/maps/d/viewer?hl=en&ll=49.152709866977474%2C-123.07968374999996&z=12&mid=1D2Xlmy-e_rmvtnVQEgjdwaceA_-tUGP0"
        //"https://www.google.ca/maps/d/embed?mid=1BL9QeDl8gd3xGQVpzOpoM3k6Xsk"
        let url = URL(string: AppDelegate.sharedDelegate().GoogleMapUrl.ChangeSpacetoPer20())
        let request = URLRequest(url: url!)
        
        // init and load request in webview.
        webView.load(request)
                
        NotificationCenter.default.addObserver(self, selector: #selector(ContactUsInformationFetched), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyContactInformationFetchedNotification), object: nil)
       self.setUpInformation()
    }
    
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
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
                    webView.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.height - 30 - self.TopAndBottomInsetHeight, height: self.vw_web_container.frame.size.height)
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
        self.lblAddress.text = AppDelegate.sharedDelegate().MailingAddress
        
        var fontSize : CGFloat = 14.0
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
            fontSize = 19.0
        }
        
        if((AppDelegate.sharedDelegate().ContactEmailId.count) > 0)
        {
            let attributeString =  NSMutableAttributedString(string: AppDelegate.sharedDelegate().ContactEmailId)
            attributeString.addAttribute(NSAttributedString.Key.underlineStyle, value: 1, range: NSMakeRange(0, attributeString.length))
            attributeString.addAttributes([NSAttributedString.Key.font : CustomFont.getHelveticaRegularWithSize(size: fontSize)], range: NSMakeRange(0, attributeString.length))
            attributeString.addAttributes([NSAttributedString.Key.foregroundColor : UIColor.ColorCodes.homeSelectedCategory], range: NSMakeRange(0, attributeString.length))
            self.btnEmailAdd.setAttributedTitle(attributeString, for: .normal)
        }
        
        if((AppDelegate.sharedDelegate().ContactPhone.count) > 0)
        {
            
            let phoneStr = NSMutableString(string: AppDelegate.sharedDelegate().AdvPhone[0])
            self.btnPhoneNo.setTitle(phoneStr as String, for: .normal)
            
            if(AppDelegate.sharedDelegate().AdvPhone.count > 1)
            {
                self.btnPhoneNo1.setTitle(NSMutableString(string: AppDelegate.sharedDelegate().AdvPhone[1]) as String, for: .normal)
                self.lblPhoneTitle.text = "Editorial"
            }
        }
    }
    
    private func webView(webView: WKWebView!, createWebViewWithConfiguration configuration: WKWebViewConfiguration!, forNavigationAction navigationAction: WKNavigationAction!, windowFeatures: WKWindowFeatures!) -> WKWebView! {
        if navigationAction.targetFrame == nil {
            webView.load(navigationAction.request)
        }
        return nil
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        print("Finished navigating to url \(String(describing: webView.url))")
       
        //let scriptString = "document.getElementsByClassName('i4ewOd-pzNkMb-haAclf')[0];"
        //.style.visibility = 'hidden'
//        let scriptString = "document.documentElement.outerHTML.toString();"
//        webView.evaluateJavaScript(scriptString, completionHandler: { (object, error) in
//              if error == nil {
//                 print(object as Any)
//            }
//        })
        
//        webView.evaluateJavaScript("document.documentElement.outerHTML.toString()", completionHandler: { (html: AnyObject?, error: NSError?) in
//            print(html!)
//            } as? (Any?, Error?) -> Void)
        
//        webView.evaluateJavaScript("alert('hi')") { (result, error) in
//            //("document.getElementById('someElement').innerText") { (result, error) in
//            if error != nil {
//                print(result as Any)
//            }
//        }
    }
    
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
       // let shouldLoad = shouldStartLoad(with: navigationAction.request) // check the url if necessary
        
        if navigationAction.targetFrame == nil {
            // WKWebView ignores links that open in new window
            webView.load(navigationAction.request)
        }
        
        // always pass a policy to the decisionHandler
        decisionHandler(.allow )
    }

    @IBAction func btnBack_Clicked(_ sender: Any) {
        self.navigationController?.popViewController(animated: false)
    }
    
    @IBAction func MoveToBookAnAddView(_ sender: Any)
    {
        let VC = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "BookAnAdViewController") as! BookAnAdViewController
        VC.calledFrom = "ContactUs"
        self.navigationController?.pushViewController(VC, animated: false)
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
            mail.setToRecipients([AppDelegate.sharedDelegate().ContactEmailId])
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
        controller.dismiss(animated: true)
    }
}
