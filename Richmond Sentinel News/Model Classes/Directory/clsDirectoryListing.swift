//
//  clsDirectoryListing.swift
//  Richmond Sentinel News
//
//  Created by Intelli on 2020-11-10.
//  Copyright © 2020 Intelli. All rights reserved.
//

import Foundation
import SwiftyJSON

class clsDirectoryListing : NSObject
{
    var Id : Int!
    var Name : String!
    var Childs : [clsBusiness] = []
    var isExpanded : Int = 0
        
    override init() {
        
    }
    
    init?(fromJson json: JSON!)
    {
        if json.isEmpty{
            return
        }
        self.Id = json[DirectoryListingKeys.Id].intValue
        self.Name = json[DirectoryListingKeys.Name].stringValue
        if(json[DirectoryListingKeys.Childs].arrayValue.count > 0)
        {
            self.Childs = json[DirectoryListingKeys.Childs].arrayValue.compactMap(clsBusiness.init)
        }
    }
}

