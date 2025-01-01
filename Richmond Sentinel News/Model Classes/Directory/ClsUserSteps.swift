//
//  Category.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-01-22.
//  Copyright © 2019 Intelli. All rights reserved.
//

import Foundation
import SwiftyJSON

class ClsCategory : NSObject
{
    var CategoryId : Int!
    var CategoryName : String!
    var ParentId : Int!
    var Childs : [ClsCategory] = []
    var Level : String!
    var IsActualCategory : String!
    var IsDisplayInMenu : String!
    var IsDisplayInMore : String!
    var IsNotificationOn : String!
    var IconImage : String!
    
    
    override init() {
        
    }
    
    init?(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        self.CategoryId = json[CategoryKeys.CategoryId].intValue
        self.CategoryName = json[CategoryKeys.CategoryName].stringValue
        self.ParentId = json[CategoryKeys.ParentId].intValue
        self.Level = json[CategoryKeys.Level].stringValue
        self.IsActualCategory = json[CategoryKeys.IsActualCategory].stringValue
        self.IsDisplayInMenu = json[CategoryKeys.IsDisplayInMenu].stringValue
        self.IsDisplayInMore = json[CategoryKeys.IsDisplayInMore].stringValue
        self.IsNotificationOn = json[CategoryKeys.IsNotificationOn].stringValue
        self.IconImage = json[CategoryKeys.IconImage].stringValue
        self.Childs = json[CategoryKeys.Childs].arrayValue.compactMap(ClsCategory.init)
    }
}
