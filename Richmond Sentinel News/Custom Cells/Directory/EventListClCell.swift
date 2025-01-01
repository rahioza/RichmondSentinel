//
//  EventListClCell.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-06.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class EventListClCell: UICollectionViewCell {

    @IBOutlet weak var lblDate: UILabel!
    @IBOutlet weak var btnMoreInfo: UIButton!
    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var imgBanner: UIImageView!
    @IBOutlet weak var lblPrice: UILabel!
    @IBOutlet weak var lblDateWidth : NSLayoutConstraint!
    @IBOutlet weak var lblPriceHeight : NSLayoutConstraint!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
            self.lblDateWidth.constant = 200
            self.lblPriceHeight.constant = 21
            self.lblPrice.layer.cornerRadius = 4.0
        }
        else
        {
            self.lblDateWidth.constant = 150
            self.lblPriceHeight.constant = 15
            self.lblPrice.layer.cornerRadius = 3.0
        }
        
        self.btnMoreInfo.layer.cornerRadius = self.btnMoreInfo.frame.size.height/2
    }

}
