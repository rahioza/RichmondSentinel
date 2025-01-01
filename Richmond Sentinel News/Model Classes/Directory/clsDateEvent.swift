//
//  clsEvent.swift
//  Richmond Sentinel News
//
//  Created by Intelli on 2020-11-30.
//  Copyright © 2020 Intelli. All rights reserved.
//

import Foundation
import SwiftyJSON

class clsDateEvent : NSObject
{
    var EDate : String!
    var iDate : Date!
    var EData : [clsEvent]!
  
    override init() {
        
    }
    
    init?(fromJson json: JSON!)
    {
        if json.isEmpty{
            return
        }
        self.EDate = json[EventKeys.EDate].stringValue
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "YYYY-MM-dd"
        self.iDate = dateFormatter.date(from: self.EDate)!
        self.EData =  json[EventKeys.EData].arrayValue.compactMap(clsEvent.init)
           
    }
}

