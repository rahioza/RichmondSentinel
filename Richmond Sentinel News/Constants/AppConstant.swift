//
//  AppConstant.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-01-16.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

let currentDeviceType = "1"
let SortRowHeight : CGFloat = 35.0

struct StoryBoardConstant
{
    static let COUPON_STORYBOARD : UIStoryboard = UIStoryboard(name: "Coupon", bundle: Bundle.main)
    static let MAIN_STORYBOARD : UIStoryboard = UIStoryboard(name: "Main", bundle: Bundle.main)
    static let SCONTENT_STORYBOARD : UIStoryboard = UIStoryboard(name: "StaticContent", bundle: Bundle.main)
}

struct AdvertisementType
{
    static let BannerAdv = "banner"
    static let SquareAdv = "square"
}

struct API
{
    //static let baseURL = "http://richmondsentinel.intelligrp.com/api/"
    static let baseURL = "https://richmondsentinel.ca/api/"
    //static let baseURL = "https://canadasentinel.ca/richmondsentinel/public/api/"
    //static let baseURL = "http://192.168.1.43/api/"
    static let category_list_api = "category-list"
    static let set_user_on_server_api = "set-user-data"
    static let set_category_notification_settings_api = "update-category-notification-setting"
    static let update_device_token_api = "update-device-token"
    static let update_location_api = "update-user-location"
    static let update_location_detection_settings_api = "update-location-detection"
    static let get_featured_news_api = "get-featured-article"
    static let get_news_details_api = "article-by-id"
    static let set_user_bookmark_api = "update-bookmark-status"
    static let get_user_bookmark_api = "get-article-bookmark-status"
    static let update_user_news_read_api = "update-article-read-status"
    static let category_wise_news_api = "categorywise-article"
    static let get_new_API_token_api = "update-auth-token"
    static let get_static_content_api = "get-footer-content"
    static let get_coupon_list_by_category_api = "get-coupon-list-by-category"
    static let get_coupon_details_api = "get-coupon-by-id"
    static let get_search_result_api = "search-data"
    static let get_videos_list_api = "get-videos"
    static let get_video_details_api = "video-by-id"
    static let update_sound_alert_api = "update-notification-alert"
}

struct ErrorMsg
{
    static let keyTurnOnAppCellularData = "You can turn on cellular data for this app in Settings."
}

struct StaticContentRequestTypeKeys
{
    static let keyRequestParam = "request_type"
    static let keyAboutUs = "about_us"
    static let keyContactUs = "contact_us"
    static let keyOurTeam = "our_team"
    static let keyPrivacyPolicy = "privacy_policy"
    static let keyTermsOfUse = "terms_of_use"
}

struct StaticContentResponseKeys
{
    static let keyMainResponse = "content"
    static let keyContactEmailId = "about_us_email"
    static let keyAdvEmailId = "email_id"
    static let keyContactPhone = "phone"
    static let keyAdvPhone = "place_an_ad_phone"
    static let keyOfficeDays = "office_days"
    static let keyOfficeHours = "office_hours"
    static let keyMailingAddress = "mailing_address"
    static let keyContentDescription = "description"
    static let keyPlaceAnAdvImage = "place_an_ad_image"
    static let keyTabPlaceAnAdvImage = "place_an_ad_image_tablet"
    static let keyGoogleMapUrl = "google_map_url"
}

struct CategoryKeys
{
    static let CategoryId = "id"
    static let CategoryName = "name"
    static let ParentId = "parentId"
    static let Level = "level"
    static let IsActualCategory = "isActualCategory"
    static let IsDisplayInMenu = "isDisplayInMenu"
    static let IsDisplayInMore = "isDisplayInMore"
    static let IsNotificationOn = "isNotificationOn"
    static let IconImage = "iconImage"
    static let Childs = "childList"
}


struct ArticleKeys {
    static let NewsId = "article_id"
    static let NewsTitle = "title"
    static let NewsSummary = "summary"
    static let NewsDescription = "description"
    static let NewsHeading = "heading"
    static let CategoryId = "category_id"
    static let CategoryName = "category_name"
    static let ParentCategoryId = "parent_id"
    static let ParentCategoryName = "parent_name"
    static let AuthorId = "author_id"
    static let AuthorName = "author_name"
    static let AuthorImage = "author_image_name"
    static let ImageCaption = "image_caption"
    static let ImageCredit = "image_credit"
    static let VerticalImage = "vertical_image"
    static let LandscapeImage = "landscape_image"
    static let NewsPublishDate = "publish_date"
    static let NewsVideoFile = "video_file"
    static let NewsSource = "source"
    static let NewsIsBookmarked = "is_bookmarked"
    static let NewsIsRead = "is_read"
    static let UpdatedDate = "last_updated"
    static let ArticleType = "article_type"
    static let IsVideo = "is_video"
    static let VideoCredit = "video_credit"
    static let VideoHTML = "video_html"
    static let VideoThumbnailURL = "video_thumbnail_url"
    static let VideoType = "video_type"
    static let YouTubeId = "youtube_url"
    static let AdvertisementId = "advertisement_id"
    static let IsAdvertisement = "is_advertisement"
    static let AdvertisementType = "ad_image_type"
    static let AdvertisementURL = "ad_image_url"
    static let TabAdvertisementURL = "ad_tablet_image_url"
    static let AdvertisementLink = "ad_link"
    static let ArticleShareURL = "share_link"
    static let VideoLength = "video_duration"
    static let isUserZoneAdv = "is_userzone_ad"
    static let SliderImages = "slider_images"
    static let LongestCreditIndex = "max_credit_index"
    static let LongestCaptionIndex = "max_caption_index"
}

struct ArticleSlider
{
    static let Duration = "duration"
    static let MediaType = "type"
    static let URL = "url"
    static let VideoURL = "video_url"
    static let Caption = "caption"
    static let Credit = "credit"
}

struct CouponKeys
{
    static let CouponId = "id"
    static let CouponName = "name"
    static let CouponHeading = "heading"
    static let CategoryId = "categoryId"
    static let BannerImage = "bannerImage"
    static let ThumbnailImage = "thumbnailImage"
    static let OriginalPrice = "originalPrice"
    static let DiscountPrice = "discountPrice"
    static let Highlights = "highlights"
    static let FinePrints = "finePrints"
    static let CouponDetails = "detail"
    static let CompanyName = "companyName"
    static let CompanyPhone = "companyPhone"
    static let CompanyEmail = "companyEmail"
    static let CompanyAddress = "companyAddress"
    static let OfferDetails = "offerDetail"
    static let PublishDate = "publishDate"
    static let DateAndTime = "daywiseTime"
    static let ArBannerImages = "allBannerImages"
}

struct AuthorKey
{
    static let Id = "id"
    static let Name = "name"
}

struct TeamMemberKey
{
    static let Name = "name"
    static let ProfileImage = "profile_image"
    static let Designation = "position"
    static let TwitterURL = "twitter_handle"
    static let EmailId = "email_id"
    static let Description = "description"
}


struct UserDefaultKey {
    static let keyAPNsDeviceToken = "APNsDeviceToken"
    static let keyUniqueDeviceId = "UniqueDeviceId"
    static let keyUserId = "UserId"
    static let keyAllowAllNotificationSettings = "AllowAllNotificationSettings"
    static let keyUserLatitude = "UserLatitude"
    static let keyUserLongitude = "UserLongitude"
    static let keyLocationDetectionSettings = "LocationDetectionSettings"
    static let keyIsSoundAlertOn = "IsSoundAlertOn"
    static let keyAPIToken = "APIToken"
}

struct SetUserRequestKey {
    static let keyDeviceType = "type"
    static let keyDeviceUniqueId = "deviceId"
    static let keyUserId = "user_id"
    static let keyiPadOriPhone = "deviceType"
}

struct GetUserResponseKey {
    static let keyUserId = "user_id"
    static let keyAllowAllNotificationSettings = "allow_all_notifications"
    static let keyLocationDetection = "location_detection"
    static let keyAuthenticationToken  = "authentication_token"
}

struct SetUserTokenKey
{
    static let keyDeviceToken = "device_token"
}

struct SetUserLocationKey
{
    static let keyLatitude = "latitude"
    static let keyLongitude = "longitude"
}

struct SetSoundAlertKey
{
    static let keyType = "type"
    static let keySoundStatus = "status"
    static let keySoundType = "sound"
}

struct SetCategoryNotificationStatusKey
{
    static let keyCategoryId = "category_id"
    static let keyNotificationStatus = "notification_status"
}

struct SetLocationDetectionSettingsKey
{
    static let keyLocationDetectionStatus = "location_detection"
}

struct SetUserBookmarkStatusKey
{
    static let keyNewsId = "article_id"
    static let keyBookmarkStatus = "status"
}

struct SetUserNewsReadStatusKey
{
    static let keyNewsId = "article_id"
    static let keyReadStatus = "status"
}

struct GetFeaturedNewsKey
{
    static let keyPageNumber = "active_page"
    static let keyPageSize = "total_records"
    static let keyPageSizeNumber = "10"
    static let keyAdvertisemntIds = "ad_ids"
}

struct GetNewsDetailsKey
{
    static let keyNewsId = "article_id"
}

struct GetCategoryWiseNewsKey
{
    static let keyCategoryId = "category_id"
    static let keyPageNumber = "active_page"
    static let keyPageSize = "total_records"
    static let keyPageSizeNumber = "10"
    static let keyAdvertisemntIds = "ad_ids"
}

struct GetBookmarkListKey
{
    static let keyPageNumber = "active_page"
    static let keyPageSize = "total_records"
    static let keyPageSizeNumber = "10"
    static let keyCategoryIds = "category_ids"
    static let keyAuthorIds = "author_ids"
    static let keyStartDate = "start_date"
    static let keyEndDate = "end_date"
    static let keySortColumn = "sort_column"
    static let keyIsVideoIncluded = "is_video"
    static let keyAdvertisemntIds = "ad_ids"
}

struct SearchResultListKey
{
    static let keySearchText = "search_keyword"
    static let keyPageNumber = "active_page"
    static let keyPageSize = "total_records"
    static let keyPageSizeNumber = "10"
    static let keyCategoryIds = "category_ids"
    static let keyAuthorIds = "author_ids"
    static let keyStartDate = "start_date"
    static let keyEndDate = "end_date"
    static let keySortColumn = "sort_column"
    static let keyIsVideoIncluded = "is_video"
    static let keyAdvertisemntIds = "ad_ids"
}

struct GetVideosKey
{
    static let keyPageNumber = "active_page"
    static let keyPageSize = "total_records"
    static let keyPageSizeNumber = "10"
    static let keyAdvertisemntIds = "ad_ids"
}

struct GetVideoDetailsKey
{
    static let keyVideoId = "video_id"
    static let keyPageNumber = "active_page"
    static let keyPageSize = "total_records"
    static let keyPageSizeNumber = "10"
    static let keyAdvertisemntIds = "ad_ids"
}

struct GetCouponListByCategoryKey
{
    static let keyCategoryId = "category_id"
    static let keyPageNumber = "active_page"
    static let keyPageSize = "total_records"
    static let keyPageSizeNumber = "10"
}

struct GetCouponDetailsKey
{
    static let keyCouponId = "coupon_id"
}

struct DateAndTimingKey
{
    static let keyDay = "day"
    static let keyTiming = "timing"
}

//MARK:- Main Response Code
struct MainResponseCodeConstant{
    static let keyStatusCode = "StatusCode"
    static let keyResult = "Result"
    static let keyMessage = "Message"
    static let keyResponseCode = "ResponseCode"
    static let keyResponseText = "ResponseText"
    static let keyResponseCodeZero = 0
    static let keyResponseCodeOne = 1
    static let keyResponseCodeTwo = 2
    static let keyResponseCodeThree = 3
    static let keyResponseCodeFour = 4
    static let keyResponseCodeFive = 5
    static let keyResponseCodeSix = 6
    static let keyResponseCodeSeven = 7
    static let keyResponseCodeEight = 8
    static let keyResponseCodeEleven = 11
    static let keyTotalRecords = "total_records"
}

struct MainResponseListingConstant{
    static let keyAuthorListing = "author_data"
    static let keyCategoryListing = "category_list"
    static let keyCouponCategoryListing = "coupon_category_list"
    static let keyFeaturedNewsListing = "featured_articles"
    static let keyNewsDetailsListing = "article_data"
    static let keyNewsBookmarksListing = "user_bookmarked_articles"
    static let keySliderNewsListing = "top_five_articles"
    static let keyCouponListing = "coupon_data"
    static let keyMoreStoriesListing = "category_wise_article"
    static let keyVideoListing = "video_data"
    static let keyContactUsData = "contact_us_data"
    static let keyMenuCategoryListing = "menu_category"
    static let keyMoreCategoryListing = "more_category"
    static let keyAdvertisementIDs = "advertisement_ids"
    static let keyLatestVideosListing = "latest_video"
    static let keyLatestArticlesListing = "top_articles"
    static let keyAdvertisementListing = "advertisement_data"
    static let keyVideoDetails = "video_detail"
}

struct NotificationNamesConstant
{
    static let keyUpdateBookmarkStatusNotification = "UpdateBookmarkStatus"
    static let keyContactInformationFetchedNotification = "ContactInformationFetched"
    static let keyUpdateReadStatusNotification = "UpdateReadStatus"
    static let keyBookmarkFilterAppliedNotification = "BookmarkFilterApplied"
    static let keySearchFilterAppliedNotification = "SearchFilterApplied"
    static let keyDateRangeSelectedNotification = "DateRangeSelected"
    static let keyLocationSettingsChangedNotification = "LocationSettingsChanged"
    static let keySoundAlertSettingsChangedNotification = "SoundAlertSettingsChanged"
    static let keyNotificationSettingsChangedNotification = "NotificationSettingsChanged"
    static let keyInternetStatusChanged = "InternetStatusChanged"
}

struct TypeConstants
{
    static let keyArticleTypeImage = "image_article"
    static let keyArticleTypeVideo = "video_article"
    static let keyVideoType = "video"
    static let keyImageType = "image"
}

struct SortOptionsKey
{
    static let keyAdvanceFilters = "Advance Filters"
}

struct PushNotificationKeysConstant
{
    static let keyId = "id"
    static let keyTitle = "title"
    static let keyType = "type"
    static let keyTypeArticle = "article"
    static let keyTypeVideo = "video"
    static let keyTypeCoupon = "coupon"
}

struct LoadImagesBaseUrls
{
    static let keyArticleImageUrl = ""
    static let keyMemberImageUrl = ""
    static let keyCouponImageUrl = ""
    static let keyPlaceAnAdvImageUrl = "http://richmondsentinel.intelligrp.com/uploads/advertisement/place_an_ad.jpg"
//    static let keyArticleImageUrl = "http://www.richmondsentinel.ca/uploads/article/"
//    static let keyMemberImageUrl = "http://www.richmondsentinel.ca/uploads/team/"
//    static let keyCouponImageUrl = "http://www.richmondsentinel.ca/"
}
