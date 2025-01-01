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
    /////////// This is original static let baseURL = "https://richmondsentinel.ca/api/"
    //static let baseURL = "http://intelligrp.com/richmond_sentinel/public/api/"
    
    //static let baseURL = "https://richmondsentinel.ca/api/"
    //This is latest URL .................
    static let baseURL = "http://rs.intelligrp.com/api/"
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
    static let get_directory_list_api = "business-list"
    static let get_directory_search_list_api = "search-list"
    static let get_business_details_api = "business-by-id"
    static let get_event_list = "event-list"
    static let get_event_list_by_date = "event-list-by-date"
    static let get_event_details = "event-by-id"
    static let search_all_data_api = "search-all-data"
    static let register_step_api = "register-stepup"
    static let resend_code_api = "resend-verification-code"
    static let verify_code_api = "verify-code"
    static let update_steps_api = "update-steps"
    static let users_steps_listing_api = "steps-leaderboard"
    static let steps_Statictics_api = "steps-statistics"
    static let update_profile_api = "update-avatar"
    static let update_user_data_api = "update-user-data"
    static let get_competition_dates_api = "get-competition-dates"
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

struct RegisterParam
{
    static let keyName = "name"
    static let keyEmailId = "email"
    static let keyMobile = "phoneNo"
    static let keyIsAvatarDeleted = "isAvatarDeleted"
    static let keyIsExist = "is_exist"
}

struct UpdateStepsParam
{
    static let keyTotalSteps = "totalSteps"
    static let keyTodaySteps = "todaySteps"
    static let keyTodayDate = "stepDatetime"
    static let keyTimeZone = "timezone"
}

struct GetStatisticsParam {
    static let keyDuration = "duration"
    static let keyStartDate = "start_date"
    static let keyEndDate = "end_date"
}

struct ResendCodeParam
{
    static let keyEmailId = "email"
}

struct ChangeEmailMobileParam
{
    static let keyName = "name"
    static let keyValue = "value"
    static let keyTypeEmail = "email"
    static let keyTypeMobile = "phoneNo"
    static let keyIsExist = "is_exist"
}

struct VerifyCodeParam
{
    static let keyEmailId = "email"
    static let keyVerificationCode = "verificationCode"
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

struct UserKeys
{
    static let UserId = "id"
    static let UserName = "name"
    static let UserEmail = "email"
    static let UserProfilePic = "avatar"
    static let UserRank = "rank"
    static let TotalSteps = "totalSteps"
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

struct DirectoryListingKeys
{
    static let Id = "id"
    static let Name = "name"
    static let Childs = "childs"
}

struct BusinessKeys
{
    static let Id = "id"
    static let Name = "name"
    static let Phone = "phone"
    static let Address = "address"
    static let Email = "email"
    static let Logo = "logo"
    static let Website = "website"
    static let About = "about"
    static let Categories = "categories"
    static let DateAndTime = "opening_hours"
    static let ArPhotos = "images"
    static let IsFeatured = "is_featured"
    static let StoreLatitude = "latitude"
    static let StroeLongitude = "longitude"
}

struct EventKeys
{
    static let Id = "id"
    static let Name = "name"
    static let Description = "description"
    static let Date = "eventDate"
    static let Time = "event_time"
    static let EventDateTime = "event_date"
    static let VenueAddress = "venueAddress"
    static let BannerImage = "banner_image"
    static let BookingLink = "booking_link"
    static let Price = "price"
    static let BusinessId = "businessId"
    static let LinkText = "link_text"
    static let Cost = "cost"
    static let VenuePhone = "venuePhone"
    static let Venue = "venue"
    static let OrganizerName = "organizer_name"
    static let OrganizerPhone = "organizer_phone"
    static let OrganizerEmail = "organizer_email"
    static let OrganizerWebsite = "organizer_website"
    static let EDate = "date"
    static let EData = "data"
    static let ShareLink = "share_link"
    static let CategoryName = "category_name"
    static let BusinessCategory = "business_category"
    static let BusinessName = "business_name"
    static let BusinessURL = "business_url"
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
    static let keyLatestSearch = "LatestSearch"
    static let keyUserStepsCount = "RSUserStepsCount"
    static let keyIsTutorialShown = "RSIsTutorialShown"
    static let keyIsDoNotShowCheckPermissionPopUp = "RSIsDoNotShowCheckPermissionPopUp"
}

struct SetUserRequestKey {
    static let keyDeviceType = "type"
    static let keyDeviceUniqueId = "deviceId"
    static let keyUserId = "user_id"
    static let keyiPadOriPhone = "deviceType"
    static let keyTodayDate = "stepDate"
}

struct GetUserResponseKey {
    static let keyUserId = "user_id"
    static let keyUserName = "name"
    static let keyUserEmail = "email"
    static let keyUserMob = "phoneNo"
    static let keyUserPic = "avatar"
    static let keyIsUserVerified = "isVerified"
    static let keyAllowAllNotificationSettings = "allow_all_notifications"
    static let keyLocationDetection = "location_detection"
    static let keyAuthenticationToken  = "authentication_token"
    static let keyUserJoinedDate = "updatedAt"
    static let keyTodaySteps = "totalSteps"
    static let keyCompStartDate = "competition_start_date"
    static let keyCompEndDate = "competition_end_date"
    static let keyLastCompDate = "last_competition_date"
    static let keyNextCompDate = "next_competition_date"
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

struct GetBusinessDetailsKey
{
    static let keyBusinessId = "businessId"
}

struct GetEventListKey
{
    static let keyEventDate = "event_date"
    static let keyStartDate = "start_date"
}

struct GetEventDetailsKey
{
    static let keyEventId = "eventId"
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
    static let keyType = "type"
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
    static let keyTimeSlot = "time_slot"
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
    static let keyLatestArticlesListing = "top_stories"
    static let keyAdvertisementListing = "advertisement_data"
    static let keyVideoDetails = "video_detail"
    static let keyFeaturedDirectoryListing = "featured"
    static let keyCategoryDirectoryListing = "category"
    static let keyAlphabeticalDirectoryListing = "alphabetical_category"
    static let keyBusinessDetails = "business_detail"
    static let keyRelatedStories = "related_stories"
    static let keyBusinessSearchResult = "search_result"
    static let keyEventsListing = "events"
    static let keyCouponsListing = "coupons"
    static let keyEventDetails = "event_detail"
    static let keySearchData = "data"
    static let keyAllUsersListing = "all_users"
    static let keyUserRank = "user_rank"
    static let keyTotalSteps = "totalSteps"
    static let keyStatisticData = "data"
    static let keyUserMaxSteps = "max_steps"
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
    static let keyLocationUpdated = "LocationUpdated"
    static let keyStepsCountUpdated = "StepsCountUpdated"
    static let keyChartDataUpdated = "ChartDataUpdated"
}

struct TypeConstants
{
    static let keyArticleTypeImage = "image_article"
    static let keyArticleTypeVideo = "video_article"
    static let keyVideoType = "video"
    static let keyImageType = "image"
}

struct SearchType
{
    static let keyNews = "news"
    static let keyEvent = "event"
    static let keyDirectory = "directory"
    static let keyCoupon = "coupon"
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
    static let keyTypeEvent = "event"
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
