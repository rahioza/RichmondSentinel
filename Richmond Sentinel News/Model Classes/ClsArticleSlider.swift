//
//  Category.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-01-22.
//  Copyright © 2019 Intelli. All rights reserved.
//

import Foundation
import SwiftyJSON

class ClsArticleSlider : NSObject
{
    var MediaType : String!
    var URL : String!
    var VideoURL : String!
    var Duration : String!
    var Caption : String!
    var Credit : String!
    
    override init() {
        
    }
    
    init?(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        self.MediaType = json[ArticleSlider.MediaType].stringValue
        self.URL = json[ArticleSlider.URL].stringValue
        self.VideoURL = json[ArticleSlider.VideoURL].stringValue
        self.Duration = json[ArticleSlider.Duration].stringValue
        self.Caption = json[ArticleSlider.Caption].stringValue
        self.Credit = json[ArticleSlider.Credit].stringValue
    }
}
