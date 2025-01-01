//
//  ClsSortOptions.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-22.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class ClsSortOptions: NSObject
{
    var OptionTitle : String = ""
    var isSelected : String = "0"
    var SortColumnKey : String = ""
    
    init(title : String, selectedVal : String, columnKey : String) {
        self.OptionTitle = title
        self.isSelected = selectedVal
        self.SortColumnKey = columnKey
    }
}
