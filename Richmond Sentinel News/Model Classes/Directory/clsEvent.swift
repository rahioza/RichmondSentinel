//
//  clsEvent.swift
//  Richmond Sentinel News
//
//  Created by Intelli on 2020-11-30.
//  Copyright © 2020 Intelli. All rights reserved.
//

import Foundation
import SwiftyJSON

class clsEvent : NSObject
{
    var Id : Int!
    var Name : String!
    var Description : String!
    var EventDate : String!
    var EventTime : String!
    var VenueAddress : String!
    var BannerImage : String!
    var BookingLink : String!
    var Price : String!
    var businessId : Int!
    var LinkText : String!
    var Cost : String!
    var EventDateTime : String!
    var VenuePhone : String!
    var Venue : String!
    var OrganizerName : String!
    var OrganizerEmail : String!
    var OrganizerPhone : String!
    var OrganizerWebsite : String!
    var ShareLink : String!
    var CategoryName : String!
    var BusinessCategory : String!
    var BusinessName : String!
    var BusinessURL : String!
    
    override init() {
        
    }
    
    init?(fromJson json: JSON!)
    {
        if json.isEmpty{
            return
        }
        self.Id = json[EventKeys.Id].intValue
        self.Name = json[EventKeys.Name].stringValue
        self.Description = json[EventKeys.Description].stringValue
        self.EventDate = json[EventKeys.Date].stringValue
        self.EventTime = json[EventKeys.Time].stringValue
        self.VenueAddress = json[EventKeys.VenueAddress].stringValue
        self.BannerImage = json[EventKeys.BannerImage].stringValue
        self.BookingLink = json[EventKeys.BookingLink].stringValue
        self.Price = json[EventKeys.Price].stringValue
        self.businessId = json[EventKeys.BusinessId].intValue
        self.LinkText = json[EventKeys.LinkText].stringValue
        self.Cost = json[EventKeys.Cost].stringValue
        self.EventDateTime = json[EventKeys.EventDateTime].stringValue
        self.VenuePhone = json[EventKeys.VenuePhone].stringValue
        self.Venue = json[EventKeys.Venue].stringValue
        self.OrganizerName = json[EventKeys.OrganizerName].stringValue
        self.OrganizerEmail = json[EventKeys.OrganizerEmail].stringValue
        self.OrganizerPhone = json[EventKeys.OrganizerPhone].stringValue
        self.OrganizerWebsite = json[EventKeys.OrganizerWebsite].stringValue
        self.ShareLink = json[EventKeys.ShareLink].stringValue
        self.CategoryName = json[EventKeys.CategoryName].stringValue
        self.BusinessCategory = json[EventKeys.BusinessCategory].stringValue
        self.BusinessName = json[EventKeys.BusinessName].stringValue
        self.BusinessURL = json[EventKeys.BusinessURL].stringValue
    }
}

