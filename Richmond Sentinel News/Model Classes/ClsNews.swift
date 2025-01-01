//
//  ClsNews.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-13.
//  Copyright © 2019 Intelli. All rights reserved.
//


import UIKit
import SwiftyJSON

class ClsNews: NSObject
{
    var NewsId : Int!
    var NewsTitle : String!
    var NewsSummary : String!
    var NewsDescription : String!
    var NewsHeading : String!
    var CategoryId : Int!
    var CategoryName : String!
    var ParentCategoryId : Int!
    var ParentCategoryName : String!
    var AuthorId : Int!
    var AuthorName : String!
    var AuthorImage : String!
    var ImageCaption : String!
    var ImageCredit : String!
    var VerticalImage : String!
    var LandscapeImage : String!
    var NewsPublishDate : String!
    var NewsVideoFile : String!
    var NewsSource : String!
    var NewsIsBookmarked : Int!
    var NewsIsRead : Int!
    var UpdatedDate : String!
    var ArticleType : String!
    var IsVideo : Int!
    var VideoCredit : String!
    var VideoHTML : String!
    var VideoThumbnailURL : String!
    var VideoType : String!
    var YouTubeId : String!
    var AdvertisementId : Int!
    var IsAdvertisement : Int!
    var AdvertisementType : String!
    var AdvertisementURL : String!
    var TabAdvertisementURL : String!
    var AdvertisementLink : String!
    var ArticleShareURL : String!
    var VideoLength : String!
    var isUserZoneAdv : Int!
    var SliderImages : [JSON]!
    var LongestCreditIndex : Int!
    var LongestCaptionIndex : Int!
    
    override init() {
        
    }
    
    init?(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        self.NewsId = json[ArticleKeys.NewsId].intValue
        self.NewsTitle = json[ArticleKeys.NewsTitle].stringValue
        self.NewsSummary = json[ArticleKeys.NewsSummary].stringValue
        self.NewsDescription = json[ArticleKeys.NewsDescription].stringValue
        self.NewsHeading = json[ArticleKeys.NewsHeading].stringValue
        self.CategoryId = json[ArticleKeys.CategoryId].intValue
        self.CategoryName = json[ArticleKeys.CategoryName].stringValue
        self.ParentCategoryId = json[ArticleKeys.ParentCategoryId].intValue
        self.ParentCategoryName = json[ArticleKeys.ParentCategoryName].stringValue
        self.AuthorId = json[ArticleKeys.AuthorId].intValue
        self.AuthorName = json[ArticleKeys.AuthorName].stringValue
        self.AuthorImage = json[ArticleKeys.AuthorImage].stringValue
        self.ImageCaption = json[ArticleKeys.ImageCaption].stringValue
        self.ImageCredit = json[ArticleKeys.ImageCredit].stringValue
        self.VerticalImage = json[ArticleKeys.VerticalImage].stringValue
        self.LandscapeImage = json[ArticleKeys.LandscapeImage].stringValue
        self.NewsPublishDate = json[ArticleKeys.NewsPublishDate].stringValue
        self.NewsVideoFile = json[ArticleKeys.NewsVideoFile].stringValue
        self.NewsSource = json[ArticleKeys.NewsSource].stringValue
        self.NewsIsBookmarked = json[ArticleKeys.NewsIsBookmarked].intValue
        self.NewsIsRead = json[ArticleKeys.NewsIsRead].intValue
        self.UpdatedDate =  json[ArticleKeys.UpdatedDate].stringValue
        self.ArticleType = json[ArticleKeys.ArticleType].stringValue
        self.IsVideo = json[ArticleKeys.IsVideo].intValue
        self.VideoCredit =  json[ArticleKeys.VideoCredit].stringValue
        self.VideoHTML = json[ArticleKeys.VideoHTML].stringValue
        self.VideoThumbnailURL = json[ArticleKeys.VideoThumbnailURL].stringValue
        self.VideoType =  json[ArticleKeys.VideoType].stringValue
        self.YouTubeId =  json[ArticleKeys.YouTubeId].stringValue
        self.AdvertisementId =  json[ArticleKeys.AdvertisementId].intValue
        self.IsAdvertisement =  json[ArticleKeys.IsAdvertisement].intValue
        self.AdvertisementType =  json[ArticleKeys.AdvertisementType].stringValue
        self.AdvertisementURL =  json[ArticleKeys.AdvertisementURL].stringValue
        self.TabAdvertisementURL =  json[ArticleKeys.TabAdvertisementURL].stringValue
        self.AdvertisementLink =  json[ArticleKeys.AdvertisementLink].stringValue
        self.ArticleShareURL =  json[ArticleKeys.ArticleShareURL].stringValue
        self.VideoLength =  json[ArticleKeys.VideoLength].stringValue
        self.isUserZoneAdv = json[ArticleKeys.isUserZoneAdv].intValue
        self.SliderImages = json[ArticleKeys.SliderImages].arrayValue
        self.LongestCreditIndex = json[ArticleKeys.LongestCreditIndex].intValue
        self.LongestCaptionIndex = json[ArticleKeys.LongestCaptionIndex].intValue
    }
}
