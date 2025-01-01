//
//  SearchViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-06.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import TabPageViewController
import CRRefresh
import MapKit

class SearchViewController: UIViewController, UITextFieldDelegate , UITableViewDelegate, UITableViewDataSource, UIGestureRecognizerDelegate {
    
    @IBOutlet weak var tblNews: UITableView!
    @IBOutlet weak var txtSearchbox: UITextField!
    @IBOutlet weak var vw_navigation: UIView!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet var tblSortOptions: UITableView!
    @IBOutlet var vw_bg: UIView!
    @IBOutlet weak var lblSearchResult_width : NSLayoutConstraint!
    @IBOutlet weak var cns_vw_cust_hgt: NSLayoutConstraint!
    @IBOutlet weak var btnArticles: UIButton!
    @IBOutlet weak var btnDirectory: UIButton!
    @IBOutlet weak var btnEvents: UIButton!
    @IBOutlet weak var btnCoupons: UIButton!
    @IBOutlet weak var btn_container: UIStackView!
    @IBOutlet weak var btnCustomize: UIButton!
    
    var NewsList : [ClsNews] = []
    var currentPage = 1
    var TotalRecords = 0
    var SearchedText = ""
    var params = [String : String]()
    var AdvIds = [String]()
    var BannerAdvsArray : [ClsNews] = []
    var UserZoneBannerAdvsArray : [ClsNews] = []
    var CurrentUserZoneBannerAdvsCount = 0
    var timer: Timer?
    var isRefreshing = false
    var arCoupons : [ClsCoupon] = []
    var arEvents : [clsDateEvent] = []
    var arDirectory : [clsBusiness] = []
    var AllcurrentPage = 1
    var AllTotalRecords = 0
    var currentSelection = SearchType.keyNews
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        //self.btnArticles.backgroundColor = UIColor.ColorCodes.navigationbar
        self.btnArticles.setTitleColor(UIColor.ColorCodes.homeSelectedCategory, for: .normal)

        self.tblSortOptions.layer.borderWidth = 1
        self.tblSortOptions.layer.borderColor = UIColor.ColorCodes.MorePageSubCategoryColor.cgColor
        self.tblSortOptions.register(UINib.init(nibName: "SortOptionTblCell", bundle: nil), forCellReuseIdentifier: "SortOptionTblCell")
        self.tblNews.register(UINib.init(nibName: "NewsListTblCell", bundle: nil), forCellReuseIdentifier: "NewsListTblCell")
        self.tblNews.register(UINib.init(nibName: "BannerAdvtTblCell", bundle: nil), forCellReuseIdentifier: "BannerAdvtTblCell")
        self.tblNews.register(UINib.init(nibName: "CouponListTblCell", bundle: nil), forCellReuseIdentifier: "CouponListTblCell")
        self.tblNews.register(UINib.init(nibName: "DirectoryListTblCell", bundle: nil), forCellReuseIdentifier: "DirectoryListTblCell")
        self.tblNews.register(UINib.init(nibName: "EventListTblCell", bundle: nil), forCellReuseIdentifier: "EventListTblCell")
        
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
            self.lblSearchResult_width.constant = 153
        }
        else
        {
            self.lblSearchResult_width.constant = 123
        }
        
        self.txtSearchbox.setUpTopSearchBoxAttributes()
        self.txtSearchbox.addRightButtonOnKeyboardWithText("Cancel", target: self, action: #selector(self.dismissKeyboard), titleText: "")
        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        //self.view.backgroundColor = UIColor.ColorCodes.navigationbar
        self.txtSearchbox.text = self.SearchedText
        //self.SetUpSortTableLayout()
        self.act_indicator.startAnimating()
        self.SetUpSearchData()
        
        NotificationCenter.default.addObserver(self, selector: #selector(FilterApplied), name: NSNotification.Name(rawValue: NotificationNamesConstant.keySearchFilterAppliedNotification), object: nil)

        self.SetUpPagination()
      //  self.SetUpRefresh()
    }
    
    func SetUpRefresh()
    {
        self.tblNews.cr.addHeadRefresh {

            self.isRefreshing = true
            self.view.isUserInteractionEnabled = false
            self.tabBarController?.tabBar.isUserInteractionEnabled = false
            switch self.currentSelection
            {
                 case  SearchType.keyCoupon:
                    self.invalidateTimer()
                    self.AllcurrentPage = 1
                    self.AllTotalRecords = 0
                    self.arCoupons = []
                    self.GetAllSearchResult()
                 case SearchType.keyEvent:
                    self.invalidateTimer()
                    self.AllcurrentPage = 1
                    self.AllTotalRecords = 0
                    self.arEvents = []
                    self.GetAllSearchResult()
                 case  SearchType.keyDirectory:
                    self.invalidateTimer()
                    self.AllcurrentPage = 1
                    self.AllTotalRecords = 0
                    self.arDirectory = []
                    self.GetAllSearchResult()
                 default:
                    self.SetUpSearchData()
            }
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        if(self.timer != nil)
        {
            self.timer = Timer.scheduledTimer(timeInterval: 4.0,
                                              target: self,
                                              selector: #selector(self.ChangeAds(timer:)),
                                              userInfo: nil,
                                              repeats: true)
            self.CurrentUserZoneBannerAdvsCount = 0
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        self.invalidateTimer()
    }
    
    func invalidateTimer()
    {
        if(self.timer != nil)
        {
            self.timer?.invalidate()
        }
    }
    
    func SetUpSearchData()
    {
        AppDelegate.sharedDelegate().SearchSortOptions.forEach({ $0.isSelected = "0"})
        AppDelegate.sharedDelegate().SearchSortOptions[0].isSelected = "1"
        self.tblSortOptions.reloadData()
        
        AppDelegate.sharedDelegate().isDateFilterApplied_for_search = false
        AppDelegate.sharedDelegate().isVideos_selected_for_search = false
        AppDelegate.sharedDelegate().StartDateRange_for_search = nil
        AppDelegate.sharedDelegate().EndDateRange_for_search = nil
        AppDelegate.sharedDelegate().arr_selected_author_for_search = []
        AppDelegate.sharedDelegate().arr_selected_category_for_search = []
        
        self.params[SearchResultListKey.keyCategoryIds] = ""
        self.params[SearchResultListKey.keyAuthorIds] = ""
        self.params[SearchResultListKey.keyStartDate] = ""
        self.params[SearchResultListKey.keyEndDate] = ""
        self.params[SearchResultListKey.keyIsVideoIncluded] = ""
        self.params[SearchResultListKey.keySortColumn] = AppDelegate.sharedDelegate().SearchSortOptions[0].SortColumnKey
        
//        let arSelectedSort = AppDelegate.sharedDelegate().SearchSortOptions.filter({$0.isSelected == "1" }).map({ $0.SortColumnKey })
//        self.params[SearchResultListKey.keySortColumn] = arSelectedSort[0]
        self.invalidateTimer()
        self.currentPage = 1
        self.TotalRecords = 0
        self.NewsList = []
        self.AdvIds = []
        self.BannerAdvsArray = []
        self.UserZoneBannerAdvsArray = []
        self.CurrentUserZoneBannerAdvsCount = 0
        self.GetSearchResult(isLoadMore : false)
    }
    
    func SetUpPagination()
    {
        self.tblNews.PaginationSetUp()
        
        // Add infinite scroll handler
        self.tblNews.addInfiniteScroll { [weak self] (tableView) -> Void in
            if(self?.currentSelection ==  SearchType.keyDirectory)
            {
                self!.AllcurrentPage = (self?.AllcurrentPage)! + 1
                self!.GetAllSearchResult(isLoadMore: true)
            }
            else if(self?.currentSelection == SearchType.keyEvent)
            {
                self!.AllcurrentPage = (self?.AllcurrentPage)! + 1
                self!.GetAllSearchResult(isLoadMore: true)
            }
            else if(self?.currentSelection ==  SearchType.keyCoupon)
            {
                self!.AllcurrentPage = (self?.AllcurrentPage)! + 1
                self!.GetAllSearchResult(isLoadMore: true)
            }
            else
            {
                self!.currentPage = (self?.currentPage)! + 1
                self!.GetSearchResult(isLoadMore: true)
            }
        }
        
        self.tblNews.setShouldShowInfiniteScrollHandler { [weak self] (tableView) -> Bool in
            // Only show up to 5 pages then prevent the infinite scroll
            if(self?.currentSelection ==  SearchType.keyDirectory)
            {
                return ((self?.arDirectory.count)! < (self?.AllTotalRecords)!);
            }
            else if(self?.currentSelection == SearchType.keyEvent)
            {
                return ((self?.arEvents.count)! < (self?.AllTotalRecords)!);
            }
            else if(self?.currentSelection ==  SearchType.keyCoupon)
            {
                return ((self?.arCoupons.count)! < (self?.AllTotalRecords)!);
            }
            else
            {
                return ((self?.NewsList.count)! - ((self?.AdvIds.count)!) < (self?.TotalRecords)!);
            }
        }
    }
    
    func SetUpSortTableLayout()
    {
        self.tblSortOptions.layer.cornerRadius = 3.0
        self.tblSortOptions.layer.shadowColor = UIColor.lightGray.cgColor
        self.tblSortOptions.layer.shadowOffset = CGSize.zero
        self.tblSortOptions.layer.shadowRadius = 1
        self.tblSortOptions.layer.shadowOpacity = 1
        self.tblSortOptions.layer.shouldRasterize = true
        self.tblSortOptions.layer.masksToBounds = false
    }
    
    @objc func dismissKeyboard()
    {
        self.txtSearchbox.text = self.SearchedText
        self.txtSearchbox.resignFirstResponder()
    }
    

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.MoveToSearchPage()
        return true
    }
    
    func MoveToSearchPage()
    {
        if(self.txtSearchbox.checkIfEmpty())
        {
            self.showErrorAlert(message: "Please Enter Keywords to search.")
            if(!self.txtSearchbox.isFirstResponder)
            {
                self.txtSearchbox.becomeFirstResponder()
            }
        }
        else
        {
            self.txtSearchbox.resignFirstResponder()
            if(self.txtSearchbox.text! != self.SearchedText)
            {
                self.SearchedText = self.txtSearchbox.text!
                self.act_indicator.startAnimating()
                switch self.currentSelection
                {
                      case  SearchType.keyCoupon:
                         self.invalidateTimer()
                         self.AllcurrentPage = 1
                         self.AllTotalRecords = 0
                         self.arCoupons = []
                         self.GetAllSearchResult()
                      case SearchType.keyEvent:
                         self.invalidateTimer()
                         self.AllcurrentPage = 1
                         self.AllTotalRecords = 0
                         self.arEvents = []
                         self.GetAllSearchResult()
                      case  SearchType.keyDirectory:
                         self.invalidateTimer()
                         self.AllcurrentPage = 1
                         self.AllTotalRecords = 0
                         self.arDirectory = []
                         self.GetAllSearchResult()
                      default:
                         self.SetUpSearchData()
                }
            }
        }
    }
    
    @IBAction func btnSearch_Clicked(_ sender: Any)
    {
        self.MoveToSearchPage()
    }
    
    @IBAction func btnBack_Clicked(_ sender: Any) {
        self.navigationController?.popViewController(animated: false)
    }
    
    @IBAction func btnHome_Clicked(_ sender: Any) {
       AppDelegate.sharedDelegate().loadTabView()
    }

    
    // MARK: - tableView methods
        
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String?
    {
        if(self.currentSelection != SearchType.keyEvent || self.arEvents.count == 0) { return "" }
        return self.arEvents[section].iDate.WithDayString(dateFormat: "MMM dd")
        //return self.selectedDate.WithDayString(dateFormat: "MMM dd")
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat
    {
        if(self.currentSelection != SearchType.keyEvent) { return 0 }
        if(self.arEvents.count == 0) { return 0 } //18 }
        return 40.0
    }
    
    func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int)
    {
        if(self.currentSelection == SearchType.keyEvent)
        {
            if let header = view as? UITableViewHeaderFooterView
            {
                header.textLabel!.font = CustomFont.getHelveticaBoldWithSize(size: (AppDelegate.sharedDelegate().CurrentDevice == "ipad") ? 25 : 20)
                header.textLabel!.textColor = UIColor.ColorCodes.homeUnselectedCategory
                header.textLabel!.text = (self.arEvents.count == 0) ? "" : self.arEvents[section].iDate.WithDayString(dateFormat: "MMM dd")
                    //self.selectedDate.WithDayString(dateFormat: "MMM dd")
                //"Mon, Oct 8"
                header.textLabel!.backgroundColor = UIColor.clear                
                header.contentView.backgroundColor = (self.arEvents.count == 0) ? UIColor.white : UIColor.ColorCodes.NewsSeperator
            }
        }
    }

    func numberOfSections(in tableView: UITableView) -> Int {
        if(self.currentSelection != SearchType.keyEvent) { return 1 }
        return self.arEvents.count
            //(self.arEvents.count == 0) ? 1 :
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        if(tableView == self.tblSortOptions)
        {
            return SortRowHeight
        }
        return 200.0
//        switch self.currentSelection {
//        case "news":
//            return 200.0
//        default:
//            return UITableView.automaticDimension
//        }
        
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        if(tableView == self.tblSortOptions)
        {
            return SortRowHeight
        }
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if(tableView == self.tblSortOptions)
        {
              return AppDelegate.sharedDelegate().SearchSortOptions.count
        }
        switch self.currentSelection
        {
              case  SearchType.keyCoupon:
                return self.arCoupons.count
              case SearchType.keyEvent:
                return self.arEvents[section].EData.count
              case  SearchType.keyDirectory:
                return self.arDirectory.count
              default:
                return self.NewsList.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if(tableView == self.tblSortOptions)
        {
            let cell = tableView.dequeueReusableCell(withIdentifier: "SortOptionTblCell", for: indexPath) as! SortOptionTblCell
            
            cell.selectionStyle = .none
            
            let currentOpt = AppDelegate.sharedDelegate().SearchSortOptions[indexPath.row]
            
            if(currentOpt.isSelected == "1")
            {
                cell.imgSelected.image = UIImage(named: "btn_radio_selected.png")
            }
            else
            {
                cell.imgSelected.image = UIImage(named: "btn_radio_unselected.png")
            }
            
            cell.lblSortOption.text = currentOpt.OptionTitle
            return cell
        }
        else
        {
            if(self.currentSelection ==  SearchType.keyCoupon)
            {
                let cell = tableView.dequeueReusableCell(withIdentifier: "CouponListTblCell", for: indexPath) as! CouponListTblCell
                cell.selectionStyle = .none
                
                if(indexPath.row < self.arCoupons.count)
                {
                    let objCoupon = self.arCoupons[indexPath.row]
                    
                    cell.lblCoupontitle?.text = objCoupon.CouponHeading.uppercased()
                    cell.lblCouponSubtitle?.text = objCoupon.CouponName
                    
                    let attributeString: NSMutableAttributedString =  NSMutableAttributedString(string:  objCoupon.OriginalPrice)
                    attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 2, range: NSMakeRange(0, attributeString.length))
                    cell.lblOriginalPrice?.attributedText = attributeString
                    cell.lblListedPrice?.text = objCoupon.DiscountPrice
                    
                    cell.btnOffText.setTitle(objCoupon.OfferDetails, for: .normal)
                    
                    cell.imgCoupon.sd_setImage(with: URL(string: LoadImagesBaseUrls.keyCouponImageUrl + objCoupon.ThumbnailImage.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
                }
                
                return cell
            }
            else if(self.currentSelection ==  SearchType.keyDirectory)
            {
                let cell = tableView.dequeueReusableCell(withIdentifier: "DirectoryListTblCell", for: indexPath) as! DirectoryListTblCell
                cell.selectionStyle = .none
               
                if(indexPath.row < self.arDirectory.count)
                {
                    cell.btn_Call.tag = indexPath.row
                    cell.btn_Call.addTarget(self, action: #selector(btnCall_Clicked(sender:)), for: .touchUpInside)
                   
                    cell.btn_Direction.tag = indexPath.row
                    cell.btn_Direction.addTarget(self, action: #selector(btnGetDirections_Clicked(sender:)), for: .touchUpInside)
                   
                    cell.btn_Website.tag = indexPath.row
                    cell.btn_Website.addTarget(self, action: #selector(btnWebsite_Clicked(sender:)), for: .touchUpInside)
                    cell.lblBusinessTitle?.text = self.arDirectory[indexPath.row].Name
                    cell.lblBusinessAddress.text = self.arDirectory[indexPath.row].Address
                    cell.cns_ImageTop.constant = (indexPath.row == 0) ? 8 : 0
                    let website = self.arDirectory[indexPath.row].Website
                    let phone = self.arDirectory[indexPath.row].Phone
                    let logo = self.arDirectory[indexPath.row].Logo
                    
                    cell.btn_Website.isHidden = (website == "") ? true : false
                    if(phone == "")
                    {
                        cell.cns_btnCallWidth.constant = 0
                        cell.cns_btnDirectionLeft.constant = 0
                    }
                    else
                    {
                        cell.cns_btnCallWidth.constant = 20
                        cell.cns_btnDirectionLeft.constant = 15
                    }
                    
                    if(logo!.count > 0)
                    {
                        cell.imgNews!.sd_setImage(with: URL(string: logo!.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
                    }
                }
                
                return cell
            }
            else if(self.currentSelection == SearchType.keyEvent)
            {
                let cell = tableView.dequeueReusableCell(withIdentifier: "EventListTblCell", for: indexPath) as! EventListTblCell
                cell.selectionStyle = .none
                cell.lblNoEvents.isHidden = true
                
                if(indexPath.section < self.arEvents.count)
                {
                    let objEvent = self.arEvents[indexPath.section].EData[indexPath.row]
                    cell.lblEventTitle.text = objEvent.Name
                    let time = objEvent.EventTime
                    let ar_time = time?.split(separator: " ").map({ String($0)})

                    cell.lblTime.text = ar_time![0]
                    cell.lblAMPM.text = ar_time![1]

                    let cst = objEvent.Cost
                    cell.lblEventFee.text = (cst!.count > 0) ? "$ \(cst!)" : objEvent.Price
                    if(objEvent.BookingLink.count > 0)
                    {
                        cell.btnTicketURL.isHidden = false
                        cell.btnTicketURL.setTitle("  \(objEvent.LinkText!)  ", for: .normal)
                    }
                    else
                    {
                        cell.btnTicketURL.isHidden = true
                    }
                    
                    cell.btnTicketURL.tag = (indexPath.section * 1000) + indexPath.row
                    cell.btnTicketURL.addTarget(self, action: #selector(btnURL_Clicked(sender:)), for: .touchUpInside)
                }
                return cell
            }
            
            if(indexPath.row < self.NewsList.count)
            {
                let objNews = self.NewsList[indexPath.row]
                if(objNews.IsAdvertisement == 1 && objNews.AdvertisementType == AdvertisementType.BannerAdv)
                {
                    let cell = tableView.dequeueReusableCell(withIdentifier: "BannerAdvtTblCell", for: indexPath) as! BannerAdvtTblCell
                    cell.selectionStyle = .none
                    cell.bottom_margin.constant = 10
                    cell.top_margin.constant = 0
                    cell.vw_separator.isHidden = true
                    cell.imgAdvt.sd_setBackgroundImage(with: URL(string: objNews.AdvertisementURL.ChangeSpacetoPer20())!, for: .normal, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
                    cell.imgAdvt.tag = indexPath.row
                    cell.imgAdvt.addTarget(self, action: #selector(RedirectToAdv), for: .touchUpInside)
                    cell.imgAdvt.subviews.first?.contentMode = .scaleAspectFill
                    return cell
                }
                else
                {
                    let cell = tableView.dequeueReusableCell(withIdentifier: "NewsListTblCell", for: indexPath) as! NewsListTblCell
                    cell.selectionStyle = .none
                    
                    if(objNews.ArticleType == TypeConstants.keyArticleTypeImage)
                    {
                        //cell.video_length.isHidden = true
                        cell.imgNews.sd_setImage(with: URL(string: LoadImagesBaseUrls.keyArticleImageUrl + objNews.LandscapeImage.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
                    }
                    else
                    {
                        //cell.video_length.isHidden = true
                        //cell.video_length.text = (objNews.VideoLength.count > 0) ? "\(objNews.VideoLength!)  " : "0:00  "
                        if(objNews.VideoThumbnailURL.count > 0)
                        {
                            cell.imgNews.sd_setImage(with: URL(string: LoadImagesBaseUrls.keyArticleImageUrl + objNews.VideoThumbnailURL.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
                        }
                    }
                    
                    cell.lblNewsTitle?.text = objNews.NewsHeading
                    cell.lblNewsDate?.text = objNews.NewsPublishDate
                    
                    return cell
                }
            }
            else
            {
                let cell = tableView.dequeueReusableCell(withIdentifier: "NewsListTblCell", for: indexPath) as! NewsListTblCell
                cell.selectionStyle = .none
                return cell
            }
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        if(tableView == self.tblSortOptions)
        {
            if(indexPath.row == AppDelegate.sharedDelegate().SearchSortOptions.count - 1)
            {
                let OptionVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "SearchFilterViewController") as! SearchFilterViewController
                OptionVC.FilteringFor = "Search"
                self.navigationController?.pushViewController(OptionVC, animated: false)
            }
            else
            {
                AppDelegate.sharedDelegate().SearchSortOptions.forEach({
                    if($0.OptionTitle == SortOptionsKey.keyAdvanceFilters){}
                    else{
                        $0.isSelected = "0"}
                })
                
                AppDelegate.sharedDelegate().SearchSortOptions[indexPath.row].isSelected = "1"
                
                self.params[SearchResultListKey.keySortColumn] = AppDelegate.sharedDelegate().SearchSortOptions[indexPath.row].SortColumnKey
                self.tblSortOptions.reloadData()
                self.act_indicator.startAnimating()
                self.invalidateTimer()
                self.currentPage = 1
                self.TotalRecords = 0
                self.NewsList = []
                self.GetSearchResult(isLoadMore: false)
                
            }
            
            self.tblSortOptions.removeFromSuperview()
            self.vw_bg.removeFromSuperview()
        }
        else if(self.currentSelection == SearchType.keyNews)
        {
            if(self.NewsList[indexPath.row].IsAdvertisement == 1)
            {
            }
            else
            {
                if(self.NewsList[indexPath.row].ArticleType.count > 0)
                    // == TypeConstants.keyArticleTypeImage)
                {
                    let NewsDetailVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "NewsDetailsViewController") as! NewsDetailsViewController
                    NewsDetailVC.NewsId = self.NewsList[indexPath.row].NewsId
                    NewsDetailVC.HeaderTitle = "SEARCH RESULT"
                    self.tabBarController?.tabBar.isHidden = true
                    self.navigationController?.pushViewController(NewsDetailVC, animated: false)
                }
                else
                {
                    let NewsDetailVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "VideoDetailsViewController") as! VideoDetailsViewController
                    NewsDetailVC.HeaderTitle = "SEARCH RESULT"
                    NewsDetailVC.NewsId = self.NewsList[indexPath.row].NewsId
                    self.tabBarController?.tabBar.isHidden = true
                    self.navigationController?.pushViewController(NewsDetailVC, animated: false)
                }
            }
        }
        else if(self.currentSelection == SearchType.keyCoupon)
        {
            let CouponDetailVC = StoryBoardConstant.COUPON_STORYBOARD.instantiateViewController(withIdentifier: "CouponDetailsViewController") as! CouponDetailsViewController
            //CouponDetailVC.objCouponDetail = self.CouponList[indexPath.row]
            CouponDetailVC.CouponId = self.arCoupons[indexPath.row].CouponId
            CouponDetailVC.CouponCategory = ""
            self.tabBarController?.tabBar.isHidden = true
            self.navigationController?.pushViewController(CouponDetailVC, animated: false)
        }
        else if(self.currentSelection == SearchType.keyDirectory)
        {
            let storeDetailsVC = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "StoreDetailsViewController") as! StoreDetailsViewController
            storeDetailsVC.businessId = self.arDirectory[indexPath.row].Id
            self.tabBarController?.tabBar.isHidden = true
            self.navigationController?.pushViewController(storeDetailsVC, animated: false)
        }
        else if(self.currentSelection == SearchType.keyEvent)
        {
            if(self.arEvents[indexPath.section].EData.count > 0)
            {
                let eventDetailsVC = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "EventDetailsViewController") as! EventDetailsViewController
                eventDetailsVC.EventId = self.arEvents[indexPath.section].EData[indexPath.row].Id
                self.tabBarController?.tabBar.isHidden = true
                self.navigationController?.pushViewController(eventDetailsVC, animated: false)
            }
        }
    }
    
    @objc func FilterApplied(notification : NSNotification)
    {
        self.params = notification.userInfo as! [String : String]
        
        let arSelectedSort = AppDelegate.sharedDelegate().SearchSortOptions.filter({$0.isSelected == "1" }).map({ $0.SortColumnKey })
        self.params[SearchResultListKey.keySortColumn] = arSelectedSort[0]
        
        if(self.params[SearchResultListKey.keyCategoryIds]?.count == 0 && self.params[SearchResultListKey.keyAuthorIds]?.count == 0 && (self.params[SearchResultListKey.keyIsVideoIncluded]?.count == 0 || self.params[SearchResultListKey.keyIsVideoIncluded] == "0") && self.params[SearchResultListKey.keyStartDate]?.count == 0 && self.params[SearchResultListKey.keyEndDate]?.count == 0)
        { AppDelegate.sharedDelegate().SearchSortOptions[AppDelegate.sharedDelegate().SearchSortOptions.count - 1].isSelected = "0"
        }
        else
        {         AppDelegate.sharedDelegate().SearchSortOptions[AppDelegate.sharedDelegate().SearchSortOptions.count - 1].isSelected = "1"
        }
        self.tblSortOptions.reloadData()
        
        self.act_indicator.startAnimating()
        self.invalidateTimer()
        self.currentPage = 1
        self.TotalRecords = 0
        self.NewsList = []
        self.GetSearchResult(isLoadMore : false)
    }
    
    // MARK: - fetch Searched News
    func GetSearchResult(isLoadMore : Bool)
    {
        self.view.isUserInteractionEnabled = false
        var adv_ids = ""
        if(self.AdvIds.count > 0)
        {
            adv_ids = self.AdvIds.joined(separator: ",")
        }
        
        self.params[SearchResultListKey.keySearchText] = self.txtSearchbox.text!
        self.params[SearchResultListKey.keyPageNumber] = "\(currentPage)"
        self.params[SearchResultListKey.keyPageSize] = SearchResultListKey.keyPageSizeNumber
        self.params[SearchResultListKey.keyAdvertisemntIds] = adv_ids
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.get_search_result_api, parameters: self.params) { (response) in
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    let arResult : [ClsNews] = response.result[MainResponseListingConstant.keyNewsDetailsListing].arrayValue.compactMap(ClsNews.init)
                    self.NewsList.append(contentsOf: arResult)
                    self.TotalRecords = response.result[MainResponseCodeConstant.keyTotalRecords].intValue
                    self.tblNews.reloadData()
                    if(self.currentPage == 1 && arResult.count > 0)
                    {
                        // self.tblNews.setContentOffset(CGPoint(x: 0, y: 0), animated: false)
                        self.tblNews.scrollToRow(at: IndexPath(row: 0, section: 0), at: UITableView.ScrollPosition.top, animated: true)
                        
                        self.timer = Timer.scheduledTimer(timeInterval: 4.0,
                                                          target: self,
                                                          selector: #selector(self.ChangeAds(timer:)),
                                                          userInfo: nil,
                                                          repeats: true)
                        self.CurrentUserZoneBannerAdvsCount = 0
                    }
                    
                    let arAds =  response.result[MainResponseListingConstant.keyAdvertisementIDs].arrayValue
                    if(arAds.count > 0)
                    {
                        self.AdvIds = arAds.map({$0.string!})
                    }
                    
                    self.BannerAdvsArray = response.result[MainResponseListingConstant.keyAdvertisementListing][AdvertisementType.BannerAdv].arrayValue.compactMap(ClsNews.init)
                    
                    if(self.BannerAdvsArray.count > 0)
                    {
                        self.UserZoneBannerAdvsArray = self.BannerAdvsArray.filter({ $0.isUserZoneAdv == 1})
                    }
                    
                    if(self.TotalRecords == 0)
                    {
                        self.view.makeToast(response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                    }
                }
                else
                {
                    self.showErrorAlert(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                }
            }
            else
            {
                if(response.error!.localizedDescription == ErrorMsg.keyTurnOnAppCellularData)
                {
                    self.showAppCellularDataAlert(message: response.error!.localizedDescription)
                }
                else
                {
                    self.showErrorAlert(message: response.error!.localizedDescription)
                }
            }
            
            self.act_indicator.stopAnimating()
            
            if(isLoadMore)
            {
                self.tblNews.finishInfiniteScroll()
            }
            
            if(self.isRefreshing)
            {
                self.view.isUserInteractionEnabled = true
                self.tabBarController?.tabBar.isUserInteractionEnabled = true
                self.tblNews.cr.endHeaderRefresh()
                self.isRefreshing = false
            }
               
            self.view.isUserInteractionEnabled = true
        }
    }
    
    @objc func ChangeAds(timer: Timer!) {
        // let info = timer.userInfo as Any
        //print("method called")
        
        if(self.BannerAdvsArray.count > 0 && self.currentSelection == SearchType.keyNews)
        {
            var IndexPathArray : [IndexPath] = []
            let rowArray = self.NewsList.enumerated().filter({$1.AdvertisementType == AdvertisementType.BannerAdv}).map({ $0.offset })
            var k = 0
            
            if(self.UserZoneBannerAdvsArray.count == 0)
            {
                self.NewsList.filter({$0.AdvertisementType == AdvertisementType.BannerAdv}).forEach({
                    
                    let index = Int(arc4random_uniform(UInt32(self.BannerAdvsArray.count)))
                    $0.AdvertisementId = self.BannerAdvsArray[index].AdvertisementId
                    $0.AdvertisementURL = self.BannerAdvsArray[index].AdvertisementURL
                    $0.AdvertisementLink = self.BannerAdvsArray[index].AdvertisementLink
                    
                    IndexPathArray.append(IndexPath(row: rowArray[k], section: 0))
                    k = k + 1
                })
            }
            else
            {
                self.CurrentUserZoneBannerAdvsCount += 1
                if((self.BannerAdvsArray.filter({ $0.isUserZoneAdv == 0}).count == 0) && (self.CurrentUserZoneBannerAdvsCount == self.UserZoneBannerAdvsArray.count))
                {
                    self.CurrentUserZoneBannerAdvsCount = 0
                }
                
                if(self.CurrentUserZoneBannerAdvsCount < self.UserZoneBannerAdvsArray.count)
                {
                    self.NewsList.filter({$0.AdvertisementType == AdvertisementType.BannerAdv}).forEach({
                        
                        $0.AdvertisementId = self.UserZoneBannerAdvsArray[self.CurrentUserZoneBannerAdvsCount].AdvertisementId
                        $0.AdvertisementURL = self.UserZoneBannerAdvsArray[self.CurrentUserZoneBannerAdvsCount].AdvertisementURL
                        $0.AdvertisementLink = self.UserZoneBannerAdvsArray[self.CurrentUserZoneBannerAdvsCount].AdvertisementLink
                        
                        IndexPathArray.append(IndexPath(row: rowArray[k], section: 0))
                        k = k + 1
                    })
                }
                else
                {
                    self.NewsList.filter({$0.AdvertisementType == AdvertisementType.BannerAdv}).forEach({
                        
                        let onlyNormalAdvsArray = self.BannerAdvsArray.filter({ $0.isUserZoneAdv == 0})
                        
                        let index = Int(arc4random_uniform(UInt32(onlyNormalAdvsArray.count)))
                        $0.AdvertisementId = onlyNormalAdvsArray[index].AdvertisementId
                        $0.AdvertisementURL = onlyNormalAdvsArray[index].AdvertisementURL
                        $0.AdvertisementLink = onlyNormalAdvsArray[index].AdvertisementLink
                        
                        IndexPathArray.append(IndexPath(row: rowArray[k], section: 0))
                        k = k + 1
                    })
                    
                    self.CurrentUserZoneBannerAdvsCount = -1
                }
            }
            
            if(rowArray.count > 0)
            {
                self.tblNews.reloadRows(at: IndexPathArray, with: .none)
            }
        }
    }
    
    @objc func RedirectToAdv(_ sender: UIButton)
    {
        let urlString = self.NewsList[sender.tag].AdvertisementLink
        
        if let url = URL(string: urlString!.ChangeSpacetoPer20()), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
    
    @IBAction func btnCustomizeClicked(_ sender: Any)
    {
        self.vw_bg.frame = CGRect(x: 0, y: 0, width: self.view.frame.size.width, height: self.view.frame.size.height)
        self.view.addSubview(self.vw_bg)
        let height = (AppDelegate.sharedDelegate().SearchSortOptions.count * Int(SortRowHeight))
        let y = (self.tblNews.frame.origin.y - 40) + 7
        self.tblSortOptions.frame = CGRect(x: 7, y: Int(y), width: Int(self.tblNews.frame.size.width - 14), height: height)
        self.view.addSubview(self.tblSortOptions)
    }
    
    
    @IBAction func DismissSortView(_ sender: UITapGestureRecognizer)    
    {
        self.tblSortOptions.removeFromSuperview()
        self.vw_bg.removeFromSuperview()
    }
    
    @IBAction func btnArticles_Clicked(_ sender: Any) {
        //self.btn_container.subviews.forEach({ ($0 as! UIButton).backgroundColor =  UIColor.white })
        self.btn_container.subviews.forEach({ ($0 as! UIButton).setTitleColor(UIColor.ColorCodes.homeUnselectedCategory, for: .normal) })
      //  self.btnArticles.backgroundColor = UIColor.ColorCodes.navigationbar
        self.btnArticles.setTitleColor(UIColor.ColorCodes.homeSelectedCategory, for: .normal)
        self.cns_vw_cust_hgt.constant = 40
        self.btnCustomize.isHidden = false
        self.currentSelection = SearchType.keyNews
        
        if(self.txtSearchbox.isFirstResponder)
        {
            self.txtSearchbox.resignFirstResponder()
        }
         self.act_indicator.startAnimating()
         self.SetUpSearchData()
        self.tblNews.reloadData()
//         self.invalidateTimer()
//         self.currentPage = 1
//         self.TotalRecords = 0
//         self.NewsList = []
//         self.GetSearchResult(isLoadMore: false)
    }
    
    @IBAction func btnDirectory_Clicked(_ sender: Any) {
       // self.btn_container.subviews.forEach({ $0.backgroundColor =  UIColor.white })
        self.btn_container.subviews.forEach({ ($0 as! UIButton).setTitleColor(UIColor.ColorCodes.homeUnselectedCategory, for: .normal) })
       // self.btnDirectory.backgroundColor = UIColor.ColorCodes.navigationbar
        self.btnDirectory.setTitleColor(UIColor.ColorCodes.homeSelectedCategory, for: .normal)
        self.cns_vw_cust_hgt.constant = 0
        self.btnCustomize.isHidden = true
        self.currentSelection =  SearchType.keyDirectory
        self.act_indicator.startAnimating()
        self.invalidateTimer()
        self.AllcurrentPage = 1
        self.AllTotalRecords = 0
        self.arDirectory = []
        if(self.txtSearchbox.isFirstResponder)
        {
            self.txtSearchbox.resignFirstResponder()
        }
        self.tblNews.reloadData()
        self.GetAllSearchResult()
    }
    
    @IBAction func btnEvent_Clicked(_ sender: Any) {
       // self.btn_container.subviews.forEach({ $0.backgroundColor =  UIColor.white })
        self.btn_container.subviews.forEach({ ($0 as! UIButton).setTitleColor(UIColor.ColorCodes.homeUnselectedCategory, for: .normal) })
       // self.btnEvents.backgroundColor = UIColor.ColorCodes.navigationbar
        self.btnEvents.setTitleColor(UIColor.ColorCodes.homeSelectedCategory, for: .normal)
        self.cns_vw_cust_hgt.constant = 0
        self.btnCustomize.isHidden = true
        self.currentSelection = SearchType.keyEvent
        self.act_indicator.startAnimating()
        self.invalidateTimer()
        self.AllcurrentPage = 1
        self.AllTotalRecords = 0
        self.arEvents = []
        if(self.txtSearchbox.isFirstResponder)
        {
            self.txtSearchbox.resignFirstResponder()
        }
        self.tblNews.reloadData()
        self.GetAllSearchResult()
    }
    
    @IBAction func btnCoupon_Clicked(_ sender: Any) {
       // self.btn_container.subviews.forEach({ $0.backgroundColor =  UIColor.white })
        self.btn_container.subviews.forEach({ ($0 as! UIButton).setTitleColor(UIColor.ColorCodes.homeUnselectedCategory, for: .normal) })
        //self.btnCoupons.backgroundColor = UIColor.ColorCodes.navigationbar
        self.btnCoupons.setTitleColor(UIColor.ColorCodes.homeSelectedCategory, for: .normal)
        self.cns_vw_cust_hgt.constant = 0
        self.btnCustomize.isHidden = true
        self.currentSelection =  SearchType.keyCoupon
        self.act_indicator.startAnimating()
        self.invalidateTimer()
        self.AllcurrentPage = 1
        self.AllTotalRecords = 0
        self.arCoupons = []
        if(self.txtSearchbox.isFirstResponder)
        {
            self.txtSearchbox.resignFirstResponder()
        }
        self.tblNews.reloadData()
        self.GetAllSearchResult()
    }
    
    
    // MARK: - fetch All Search Data
    func GetAllSearchResult(isLoadMore : Bool = false)
    {
        self.view.isUserInteractionEnabled = false
                
        self.params[SearchResultListKey.keySearchText] = self.txtSearchbox.text!
        self.params[SearchResultListKey.keyPageNumber] = "\(self.AllcurrentPage)"
        self.params[SearchResultListKey.keyPageSize] = SearchResultListKey.keyPageSizeNumber
        self.params[SearchResultListKey.keyType] = self.currentSelection
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.search_all_data_api, parameters: self.params) { (response) in
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    
                    var cnt = 0
                    switch self.currentSelection {
                    case  SearchType.keyCoupon:
                        self.arCoupons.append(contentsOf: response.result[MainResponseListingConstant.keySearchData].arrayValue.compactMap(ClsCoupon.init))
                        cnt  = self.arCoupons.count
                    case SearchType.keyEvent:
                        self.arEvents.append(contentsOf: response.result[MainResponseListingConstant.keySearchData].arrayValue.compactMap(clsDateEvent.init))
                        cnt  = self.arEvents.count
                    case  SearchType.keyDirectory:
                        self.arDirectory.append(contentsOf: response.result[MainResponseListingConstant.keySearchData].arrayValue.compactMap(clsBusiness.init))
                        cnt  = self.arDirectory.count
                    default:
                        print("it is for news")
                    }
                    
                    self.AllTotalRecords = response.result[MainResponseCodeConstant.keyTotalRecords].intValue
                    self.tblNews.reloadData()
                    
                    if(self.AllcurrentPage == 1 && cnt > 0)
                    {
                       // self.tblNews.setContentOffset(CGPoint(x: 0, y: 0), animated: false)
                     //    DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(300)) {
                        self.tblNews.scrollToRow(at: IndexPath(row: 0, section: 0), at: UITableView.ScrollPosition.top, animated: true)
                      //  }
                    }
                    
                    if(self.AllTotalRecords == 0)
                    {
                        self.view.makeToast(response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                    }
                }
                else
                {
                    self.showErrorAlert(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                }
            }
            else
            {
                if(response.error!.localizedDescription == ErrorMsg.keyTurnOnAppCellularData)
                {
                    self.showAppCellularDataAlert(message: response.error!.localizedDescription)
                }
                else
                {
                    self.showErrorAlert(message: response.error!.localizedDescription)
                }
            }
            
            self.act_indicator.stopAnimating()
            
            if(isLoadMore)
            {
                self.tblNews.finishInfiniteScroll()
            }
            
            if(self.isRefreshing)
            {
                self.view.isUserInteractionEnabled = true
                self.tabBarController?.tabBar.isUserInteractionEnabled = true
                self.tblNews.cr.endHeaderRefresh()
                self.isRefreshing = false
            }
            
            self.view.isUserInteractionEnabled = true
        }
    }
    
    
    @objc func btnCall_Clicked(sender: UIButton)
    {
        let phoneNumber = self.arDirectory[sender.tag].Phone
        if let url = URL(string: "tel://\(phoneNumber!)"), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
     
    @objc func btnGetDirections_Clicked(sender: UIButton)
    {
    
    //        let source = MKMapItem(placemark: MKPlacemark(coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lng)))
    //        source.name = "Source"
        let address = self.arDirectory[sender.tag].Address
        let businessName = self.arDirectory[sender.tag].Name
               
       let geoCoder = CLGeocoder()
       var companyLocation = CLLocation(latitude: 0, longitude: 0)
        geoCoder.geocodeAddressString(address!) { (placemarks, error) in
          guard
              let placemarks = placemarks,
              let location = placemarks.first?.location
              else {
                  // handle no location found
                  return
            }
          
            // Use your location
            companyLocation = CLLocation(latitude: location.coordinate.latitude, longitude: location.coordinate.longitude)
        
                
            let destination = MKMapItem(placemark: MKPlacemark(coordinate: companyLocation.coordinate))
            destination.name = businessName

            MKMapItem.openMaps(with: [destination], launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving])
        }
        
    }
        
    @objc func btnWebsite_Clicked(sender: UIButton)
    {
        let website = self.arDirectory[sender.tag].Website
                
        if let url = URL(string: website!.ChangeSpacetoPer20()), UIApplication.shared.canOpenURL(url) {
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
        //            let vc = SFSafariViewController(url: url)
        //            present(vc, animated: true)
                }
    }
    
    @objc func btnURL_Clicked(sender: UIButton)
    {
        let section = sender.tag/1000
        let row = sender.tag%1000
        if(self.arEvents[section].EData[row].BookingLink.count > 0)
        {
            if let url = URL(string: self.arEvents[section].EData[row].BookingLink.ChangeSpacetoPer20()), UIApplication.shared.canOpenURL(url) {
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
        //            let vc = SFSafariViewController(url: url)
        //            present(vc, animated: true)
                }
        }
    }
}
