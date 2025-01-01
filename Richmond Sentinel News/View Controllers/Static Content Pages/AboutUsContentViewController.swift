//
//  AboutUsContentViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-08.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class AboutUsContentViewController: UIViewController {

    @IBOutlet weak var txtContent: UILabel!
    @IBOutlet weak var img_top_margin : NSLayoutConstraint!
    @IBOutlet weak var imgAdv: UIImageView!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.act_indicator.startAnimating()
        self.imgAdv.isHidden = true
        self.getContent()
             
//        if(self.txtContent.frame.size.height > )
//        {
//
//        }
//        self.img_top_margin.constant = self.imgAdv.frame.origin.y + self.imgAdv.frame.size.height
        // Do any additional setup after loading the view.
    }
    
    
    func getContent()
    {
        let params : [String : Any] = [StaticContentRequestTypeKeys.keyRequestParam : StaticContentRequestTypeKeys.keyAboutUs]
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.get_static_content_api, parameters: params) { (response) in
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                   if(response.result[StaticContentResponseKeys.keyMainResponse].exists())
                    {
                        let contact_us_data = response.result[StaticContentResponseKeys.keyMainResponse].arrayValue[0].dictionaryValue
                        let static_Data =  contact_us_data[StaticContentResponseKeys.keyContentDescription]?.stringValue
                        
                        //let dataToConvert = "<style type='text/css'>p{color: #333333;font: 16.0px 'Helvetica';text-align: justify}h3{text-transform: uppercase;color: #3a53a0;font: 18.0px 'MyraidPro-Bold';font-weight: bold}</style>" + static_Data!
                        
                        let data = static_Data!.data(using: String.Encoding.unicode)! // mind "!"
                        let attrStr = try? NSMutableAttributedString( // do catch
                            data: data,
                            options: [NSAttributedString.DocumentReadingOptionKey.documentType: NSAttributedString.DocumentType.html],
                            documentAttributes: nil)
                        
                        //attrStr!.addAttributes([NSAttributedString.Key.foregroundColor: UIColor.ColorCodes.MorePageCategoryColor,NSAttributedString.Key.font: CustomFont.getHelveticaRegularWithSize(size: 16.0)], range: NSMakeRange(0, attrStr!.length))
                        
                        self.txtContent.attributedText = attrStr
                        self.imgAdv.isHidden = false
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
