//
//  Coupon.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-04.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class Coupon: NSObject
{

    var CouponId : String = ""
    var CouponTitle : String = ""
    var couponSubTitle : String = ""
    var CategoryId : String = ""
    var CouponImage : String = ""
    var OriginalPrice : String = ""
    var ListedPrice : String = ""
    var OffText : String = ""
    
    init(CId : String, CTitle : String, CSubtitle : String, CatId : String, CImg : String, OPrc : String, LPrc : String, OffTxt : String)
    {
        self.CouponId = CId
        self.CouponTitle = CTitle
        self.couponSubTitle = CSubtitle
        self.CategoryId = CatId
        self.CouponImage = CImg
        self.OriginalPrice = OPrc
        self.ListedPrice = LPrc
        self.OffText = OffTxt
    }
    
    override init() {
        
    }
    
}
