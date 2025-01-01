//
//  ClsDayAndTime.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-03-14.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import SwiftyJSON

class ClsDayAndTime: NSObject
{
    var Day : String = ""
    var Timing : String = ""
    var TimeSlot : [String] = []
    
    override init() {
        
    }
    
    init?(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        self.Day = json[DateAndTimingKey.keyDay].stringValue
        self.Timing = json[DateAndTimingKey.keyTiming].stringValue
        if let timeArray = json[DateAndTimingKey.keyTimeSlot].arrayObject as? [String]
        {
            self.TimeSlot = timeArray
        }
    }
}

