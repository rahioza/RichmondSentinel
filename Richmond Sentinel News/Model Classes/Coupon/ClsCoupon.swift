//
//  ClsCoupon.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-04.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import SwiftyJSON

class ClsCoupon: NSObject
{
    
    var CouponId : Int!
    var CouponName : String = ""
    var CouponHeading : String = ""
    var CategoryId : String = ""
    var BannerImage : String = ""
    var ThumbnailImage : String = ""
    var OriginalPrice : String = ""
    var DiscountPrice : String = ""
    var Highlights : String = ""
    var FinePrints : String = ""
    var CouponDetails : String = ""
    var CompanyName : String = ""
    var CompanyPhone : String = ""
    var CompanyEmail : String = ""
    var CompanyAddress : String = ""
    var OfferDetails : String = ""
    var PublishDate : String = ""
    var DateAndTime : [ClsDayAndTime]!
    var ArBannerImages : [String] = []
    
    override init() {
        
    }
    
    init?(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        self.CouponId = json[CouponKeys.CouponId].intValue
        self.CouponName = json[CouponKeys.CouponName].stringValue
        self.CouponHeading = json[CouponKeys.CouponHeading].stringValue
        self.CategoryId = json[CouponKeys.CategoryId].stringValue
        self.BannerImage = json[CouponKeys.BannerImage].stringValue
        self.ThumbnailImage = json[CouponKeys.ThumbnailImage].stringValue
        self.OriginalPrice = json[CouponKeys.OriginalPrice].stringValue
        self.DiscountPrice = json[CouponKeys.DiscountPrice].stringValue
        self.Highlights = json[CouponKeys.Highlights].stringValue
        self.FinePrints = json[CouponKeys.FinePrints].stringValue
        self.CouponDetails = json[CouponKeys.CouponDetails].stringValue
        self.CompanyName = json[CouponKeys.CompanyName].stringValue
        self.CompanyPhone = json[CouponKeys.CompanyPhone].stringValue
        self.CompanyEmail = json[CouponKeys.CompanyEmail].stringValue
        self.CompanyAddress = json[CouponKeys.CompanyAddress].stringValue
        self.OfferDetails = json[CouponKeys.OfferDetails].stringValue
        self.PublishDate = json[CouponKeys.PublishDate].stringValue
        self.DateAndTime =  json[CouponKeys.DateAndTime].arrayValue.compactMap(ClsDayAndTime.init)
        if let imgArray = json[CouponKeys.ArBannerImages].arrayObject as? [String]
        {
            self.ArBannerImages = imgArray
        }
    }
}
