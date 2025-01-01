//
//  Category.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-01-22.
//  Copyright © 2019 Intelli. All rights reserved.
//

import Foundation
import SwiftyJSON

class ClsUser : NSObject
{
    var UserId : Int!
    var UserName : String!
    var UserEmail : String!
    var UserProfilePic : String!
    var UserRank : String!
    var TotalSteps : String!
    
    
    override init() {
        
    }
    
    init?(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        self.UserId = json[UserKeys.UserId].intValue
        self.UserName = json[UserKeys.UserName].stringValue
        self.UserEmail = json[UserKeys.UserEmail].stringValue
        self.UserProfilePic = json[UserKeys.UserProfilePic].stringValue
        self.UserRank = json[UserKeys.UserRank].stringValue
        self.TotalSteps = json[UserKeys.TotalSteps].stringValue
    }
}
