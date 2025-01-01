//
//  ClsAuthor.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-03-11.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import SwiftyJSON

class ClsAuthor: NSObject
{
    var Id : Int = 0
    var Name : String = ""
    
    
    init?(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        self.Id = json[AuthorKey.Id].intValue
        self.Name = json[AuthorKey.Name].stringValue
    }
}

