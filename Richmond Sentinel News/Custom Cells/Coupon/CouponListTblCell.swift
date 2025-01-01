//
//  CouponListTblCell.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-04.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class CouponListTblCell: UITableViewCell {

    @IBOutlet weak var btnOffText: UIButton!
    @IBOutlet weak var lblListedPrice: UILabel!
    @IBOutlet weak var lblOriginalPrice: UILabel!
    @IBOutlet weak var lblCouponSubtitle: UILabel!
    @IBOutlet weak var lblCoupontitle: UILabel!
    @IBOutlet weak var imgCoupon: UIImageView!
    @IBOutlet weak var vw_container: UIView!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        self.btnOffText.layer.cornerRadius = 8
        self.btnOffText.layer.borderWidth = 1
        self.btnOffText.layer.borderColor = UIColor(red: 85/255.0, green: 180/255.0, blue: 44/255.0, alpha: 1.0).cgColor
        
//        self.vw_container.layer.borderColor = UIColor.lightGray.cgColor
//        self.vw_container.layer.borderWidth = 1
        self.vw_container.layer.shadowColor = UIColor.lightGray.cgColor
        self.vw_container.layer.shadowOffset = CGSize.zero
        self.vw_container.layer.shadowRadius = 1
        self.vw_container.layer.shadowOpacity = 1
        //self.vw_container.layer.shouldRasterize = true
        self.vw_container.layer.masksToBounds = false
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
