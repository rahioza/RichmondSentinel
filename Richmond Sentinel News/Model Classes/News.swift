//
//  News.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-01-22.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class News: NSObject
{
    var NewsId : String = ""
    var NewsTitle : String = ""
    var CategoryId : String = ""
    var SubCategoryId : String = ""
    var NewsImage : String = ""
    var Newsdatetime : String = ""
    var AuthorImage : String = ""
    var AuthorName : String = ""
    var NewsSummary : String = ""
    var IsYoutubeVideo : String = ""
    var htmlForVideo : String = ""
    
    init(NId : String, NTitle : String, CId : String, SubCId : String, NImg : String, Ndt : String, AImg : String, ANm : String, NSumm : String, IsYoutubeVideo : String, htmlForVideo : String)
    {
        self.NewsId = NId
        self.NewsTitle = NTitle
        self.CategoryId = CId
        self.SubCategoryId = SubCId
        self.NewsImage = NImg
        self.Newsdatetime = Ndt
        self.AuthorImage = AImg
        self.AuthorName = ANm
        self.NewsSummary = NSumm
        self.IsYoutubeVideo = IsYoutubeVideo
        self.htmlForVideo = htmlForVideo
    }
    
    override init() {
        
    }
}
