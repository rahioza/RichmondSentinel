//
//  StaticDataViewController.swift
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
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    
    var ContentFor = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.txtSearchbox.setUpTopSearchBoxAttributes()
        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        //self.view.backgroundColor = UIColor.ColorCodes.navigationbar
        
        if(ContentFor == "PrivacyPolicy")
        {
            self.lblHeaderTitle.text = "PRIVACY POLICY"
        }
        else if(ContentFor == "TermsOfUse")
        {
            self.lblHeaderTitle.text = "TERMS OF USE"
        }
        else if(ContentFor == "AboutUs")
        {
            self.lblHeaderTitle.text = "ABOUT US"
        }
        
        self.act_indicator.startAnimating()
        self.getContent()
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
    
    func getContent()
    {
        var params : [String : Any]? = nil
        
        if(ContentFor == "PrivacyPolicy")
        {
            params = [StaticContentRequestTypeKeys.keyRequestParam : StaticContentRequestTypeKeys.keyPrivacyPolicy]
        }
        else if(ContentFor == "TermsOfUse")
        {
            params = [StaticContentRequestTypeKeys.keyRequestParam : StaticContentRequestTypeKeys.keyTermsOfUse]
        }
        else if(ContentFor == "AboutUs")
        {
            params = [StaticContentRequestTypeKeys.keyRequestParam : StaticContentRequestTypeKeys.keyAboutUs]
        }
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.get_static_content_api, parameters: params) { (response) in
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    if(response.result[StaticContentResponseKeys.keyMainResponse].exists())
                    {
                        let contact_us_data = response.result[StaticContentResponseKeys.keyMainResponse].arrayValue[0].dictionaryValue
                        let static_Data = contact_us_data[StaticContentResponseKeys.keyContentDescription]?.stringValue
                        
                        //let dataToConvert = "<style type='text/css'>p{color: #333333;font: 16.0px 'Helvetica';text-align: justify}h3{text-transform: uppercase;color: #3a53a0;font: 18.0px 'MyraidPro-Bold';font-weight: bold}</style>" + static_Data!
                        
                        let data = static_Data!.data(using: String.Encoding.unicode)! // mind "!"
                        let attrStr = try? NSMutableAttributedString( // do catch
                            data: data,
                            options: [NSAttributedString.DocumentReadingOptionKey.documentType: NSAttributedString.DocumentType.html],
                            documentAttributes: nil)
                        
                        
                        //attrStr!.addAttributes([NSAttributedString.Key.foregroundColor: UIColor.ColorCodes.MorePageCategoryColor,NSAttributedString.Key.font: CustomFont.getHelveticaRegularWithSize(size: 16.0)], range: NSMakeRange(0, attrStr!.length))
                        
                        self.txtContent.attributedText = attrStr
                    }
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
            self.act_indicator.stopAnimating()
        }
    }
}
