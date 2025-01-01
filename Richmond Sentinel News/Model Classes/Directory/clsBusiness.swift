//
//  clsBusiness.swift
//  Richmond Sentinel News
//
//  Created by Intelli on 2020-11-10.
//  Copyright © 2020 Intelli. All rights reserved.
//

import Foundation
import SwiftyJSON
import CoreLocation

class clsBusiness : NSObject
{
    var Id : Int!
    var Name : String!
    var Phone : String!
    var Address : String!
    var Email : String!
    var Logo : String!
    var Website : String!
    var About : String!
    var Categories : String!
    var DateAndTime : [ClsDayAndTime]!
    var ArPhotos : [String] = []
    var IsFeatured : Int!
    let geoCoder = CLGeocoder()
    var StoreLatitude : Double = 0.0
    var StoreLongitude : Double = 0.0
    var distance : Double  = 0.0
    let currLoc = CLLocation(latitude: AppDelegate.sharedDelegate().userLatitude.toDouble(), longitude: AppDelegate.sharedDelegate().userLongitude.toDouble())
      
    override init() {
   
    }
    
    init?(fromJson json: JSON!)
    {
        if json.isEmpty{
            return
        }
        
        self.Id = json[BusinessKeys.Id].intValue
        self.Name = json[BusinessKeys.Name].stringValue
        self.Phone = json[BusinessKeys.Phone].stringValue
        self.Address = json[BusinessKeys.Address].stringValue
        self.Email = json[BusinessKeys.Email].stringValue
        self.Logo = json[BusinessKeys.Logo].stringValue
        self.Website = json[BusinessKeys.Website].stringValue
        self.About = json[BusinessKeys.About].stringValue
        self.Categories = json[BusinessKeys.Categories].stringValue
        self.DateAndTime =  json[BusinessKeys.DateAndTime].arrayValue.compactMap(ClsDayAndTime.init)
        if let imgArray = json[BusinessKeys.ArPhotos].arrayObject as? [String]
        {
            self.ArPhotos = imgArray
        }
        self.IsFeatured = json[BusinessKeys.IsFeatured].intValue
        self.StoreLatitude = json[BusinessKeys.StoreLatitude].doubleValue
        self.StoreLongitude = json[BusinessKeys.StroeLongitude].doubleValue
        
        if(AppDelegate.sharedDelegate().LocationDetectionSetting == "1")
        {
            let busLoc = CLLocation(latitude: self.StoreLatitude, longitude: self.StoreLongitude)
            let dst = Measurement(value: busLoc.distance(from: self.currLoc), unit: UnitLength.meters).converted(to: UnitLength.kilometers).value
                   //let dst = busLoc.distance(from: self.currLoc)/1609.344
            self.distance = dst.roundToDecimal(2)
        }
    }
}

