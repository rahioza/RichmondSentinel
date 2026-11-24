//
//  BookmarkedListViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-06.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import TabPageViewController
import SwiftyJSON
import CRRefresh
import IQKeyboardManagerSwift

class BookmarkedListViewController: UIViewController, UITextFieldDelegate, UITableViewDelegate, UITableViewDataSource  {

    @IBOutlet weak var txtSearchbox: UITextField!
    @IBOutlet weak var vw_navigation: UIView!
    @IBOutlet weak var lblHeaderTitle: UILabel!
    @IBOutlet weak var btnSearch: UIButton!
    @IBOutlet weak var tblNews: UITableView!
    @IBOutlet weak var tblSortOptions: UITableView!
    @IBOutlet weak var vw_bg: UIView!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    
    var NewsList : [ClsNews] = []
    var currentPage = 1
    var TotalRecords = 0
    var params = [String : String]()
    var AdvIds = [String]()
    var BannerAdvsArray : [ClsNews] = []
    var UserZoneBannerAdvsArray : [ClsNews] = []
    var CurrentUserZoneBannerAdvsCount = 0
    var timer: Timer?
    var isRefreshing = false
    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.txtSearchbox.setUpTopSearchBoxAttributes()
        self.txtSearchbox.iq.addRightButton(
            target: self,
            configuration: IQBarButtonItemConfiguration(title: "Cancel", action: #selector(self.dismissKeyboard))
        )
        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        //self.view.backgroundColor = UIColor.ColorCodes.navigationbar
       
        self.tblSortOptions.layer.borderWidth = 1
        self.tblSortOptions.layer.borderColor = UIColor.ColorCodes.MorePageSubCategoryColor.cgColor
        self.tblSortOptions.register(UINib.init(nibName: "SortOptionTblCell", bundle: nil), forCellReuseIdentifier: "SortOptionTblCell")
        self.tblNews.register(UINib.init(nibName: "NewsListTblCell", bundle: nil), forCellReuseIdentifier: "NewsListTblCell")
        self.tblNews.register(UINib.init(nibName: "BannerAdvtTblCell", bundle: nil), forCellReuseIdentifier: "BannerAdvtTblCell")
        
        NotificationCenter.default.addObserver(self, selector: #selector(ReadStatusUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyUpdateReadStatusNotification), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(FilterApplied), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyBookmarkFilterAppliedNotification), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(BookmarkStatusUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyUpdateBookmarkStatusNotification), object: nil)
        
        self.setUpSearchParameters()
        self.act_indicator.startAnimating()
        self.GetArticleBookmark(isLoadMore: false)
        self.SetUpPagination()
        self.SetUpRefresh()
    }
    
    func setUpSearchParameters()
    {
        AppDelegate.sharedDelegate().BookmarkSortOptions.forEach({ $0.isSelected = "0"})
        AppDelegate.sharedDelegate().BookmarkSortOptions[0].isSelected = "1"
        
        AppDelegate.sharedDelegate().isDateFilterApplied_for_bookmark = false
        AppDelegate.sharedDelegate().isVideos_selected_for_bookmark = false
        AppDelegate.sharedDelegate().StartDateRange_for_bookmark = nil
        AppDelegate.sharedDelegate().EndDateRange_for_bookmark = nil
        AppDelegate.sharedDelegate().arr_selected_author_for_bookmark = []
        AppDelegate.sharedDelegate().arr_selected_category_for_bookmark = []
        
        self.params[GetBookmarkListKey.keyCategoryIds] = ""
        self.params[GetBookmarkListKey.keyAuthorIds] = ""
        self.params[GetBookmarkListKey.keyStartDate] = ""
        self.params[GetBookmarkListKey.keyEndDate] = ""
        self.params[SearchResultListKey.keyIsVideoIncluded] = ""
        self.params[GetBookmarkListKey.keySortColumn] = AppDelegate.sharedDelegate().BookmarkSortOptions[0].SortColumnKey
    }
    
    func SetUpRefresh()
    {
        self.tblNews.cr.addHeadRefresh {
            self.currentPage = 1
            self.TotalRecords = 0
            self.AdvIds = []
            self.NewsList = []
            self.BannerAdvsArray = []
            self.UserZoneBannerAdvsArray = []
            self.CurrentUserZoneBannerAdvsCount = 0
            self.invalidateTimer()
            self.isRefreshing = true
            self.view.isUserInteractionEnabled = false
            self.tabBarController?.tabBar.isUserInteractionEnabled = false
            self.setUpSearchParameters()
            self.tblSortOptions.reloadData()
            self.GetArticleBookmark(isLoadMore: false)
        }
    }
    
    func jsonToString(json: Any){
        do {
          
            let data1 =  try JSONSerialization.data(withJSONObject: json, options: JSONSerialization.WritingOptions.prettyPrinted) // first of all convert json to the data
            let convertedString = String(data: data1, encoding: String.Encoding.utf8) // the data will be converted to the string
            print("converted string is \(convertedString ?? "defaultvalue")")
        } catch let myJSONError {
            print(myJSONError)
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
    
    override func viewWillDisappear(_ animated: Bool)
    {
        self.invalidateTimer()
    }
    
    func invalidateTimer()
    {
        if(self.timer != nil)
        {
            self.timer?.invalidate()
        }
    }
    
    func SetUpPagination()
    {
        self.tblNews.PaginationSetUp()
        
        // Add infinite scroll handler
        self.tblNews.addInfiniteScroll { [weak self] (tableView) -> Void in
            self!.currentPage = (self?.currentPage)! + 1
            self!.GetArticleBookmark(isLoadMore: true)
        }
        
        self.tblNews.setShouldShowInfiniteScrollHandler { [weak self] (tableView) -> Bool in
            // Only show up to 5 pages then prevent the infinite scroll
            return ((self?.NewsList.count)! - ((self?.AdvIds.count)!) < (self?.TotalRecords)!);
        }
    }
    
    @objc func dismissKeyboard()
    {
        self.txtSearchbox.text = ""
        self.txtSearchbox.resignFirstResponder()
        self.lblHeaderTitle.isHidden = false
        self.txtSearchbox.isHidden = true
        self.btnSearch.tag = 0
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
            self.lblHeaderTitle.isHidden = false
            self.txtSearchbox.isHidden = true
            self.btnSearch.tag = 0
            self.txtSearchbox.resignFirstResponder()
            let searchvc = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "SearchViewController") as! SearchViewController
            searchvc.SearchedText = self.txtSearchbox.text!
            self.txtSearchbox.text = ""
            self.navigationController?.pushViewController(searchvc, animated: false)
        }
    }
    
    @IBAction func btnSearch_Clicked(_ sender: Any)
    {
        if(self.btnSearch.tag == 0)
        {
            self.lblHeaderTitle.isHidden = true
            self.txtSearchbox.isHidden = false
            self.txtSearchbox.becomeFirstResponder()
            self.btnSearch.tag = 1
        }
        else
        {
            self.MoveToSearchPage()
        }
    }
    
    @IBAction func btnBack_Clicked(_ sender: Any) {
        self.navigationController?.popViewController(animated: false)
    }
    
    @IBAction func btnHome_Clicked(_ sender: Any) {
       AppDelegate.sharedDelegate().loadTabView()
    }
    
    
    // MARK: - tableView methods
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        if(tableView == self.tblSortOptions)
        {
            return SortRowHeight
        }
        return 200.0
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if(tableView == self.tblSortOptions)
        {
            return SortRowHeight
        }
        //return  ((((tableView.frame.size.width * 3)/10) * 35)/48) + 10
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if(tableView == self.tblSortOptions)
        {
            return AppDelegate.sharedDelegate().BookmarkSortOptions.count
        }
        return self.NewsList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if(tableView == self.tblSortOptions)
        {
            let cell = tableView.dequeueReusableCell(withIdentifier: "SortOptionTblCell", for: indexPath) as! SortOptionTblCell
            
            cell.selectionStyle = .none
            
            let currentOpt = AppDelegate.sharedDelegate().BookmarkSortOptions[indexPath.row]
            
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
            
            cell.lblNewsTitle?.text = objNews.NewsHeading
            cell.lblNewsDate?.text = objNews.NewsPublishDate
            
            
            if(objNews.ArticleType == TypeConstants.keyArticleTypeImage)
            {
                //cell.video_length.isHidden = true
                cell.imgNews.sd_setImage(with: URL(string: LoadImagesBaseUrls.keyArticleImageUrl + objNews.LandscapeImage.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
            }
            else
            {
                //cell.video_length.isHidden = false
                //cell.video_length.text = (objNews.VideoLength.count > 0) ? "\(objNews.VideoLength!)  " : "0:00  "
                if(objNews.VideoThumbnailURL.count > 0)
                {
                    cell.imgNews.sd_setImage(with: URL(string: LoadImagesBaseUrls.keyArticleImageUrl + objNews.VideoThumbnailURL.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
                }
            }
            
            cell.btn_Delete.isHidden = false
            cell.btn_Delete.tag = indexPath.row
            cell.btn_Delete.addTarget(self, action: #selector(UpdateArticleBookmark), for: .touchUpInside)
            cell.btn_ReadUnread.isHidden = false
            cell.btn_ReadUnread.isSelected = (self.NewsList[indexPath.row].NewsIsRead == 1) ? true : false
            cell.btn_ReadUnread.tag = indexPath.row
            cell.btn_ReadUnread.addTarget(self, action: #selector(UpdateArticleReadStatus), for: .touchUpInside)
            
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        if(tableView == self.tblSortOptions)
        {
            if(indexPath.row == AppDelegate.sharedDelegate().BookmarkSortOptions.count - 1)
            {
                let OptionVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "SearchFilterViewController") as! SearchFilterViewController
                OptionVC.FilteringFor = "BookMark"
                self.navigationController?.pushViewController(OptionVC, animated: false)
            }
            else
            {
                AppDelegate.sharedDelegate().BookmarkSortOptions.forEach({
                    if($0.OptionTitle == SortOptionsKey.keyAdvanceFilters){}
                    else{
                        $0.isSelected = "0"}
                    })
                
                AppDelegate.sharedDelegate().BookmarkSortOptions[indexPath.row].isSelected = "1"
                self.params[GetBookmarkListKey.keySortColumn] = AppDelegate.sharedDelegate().BookmarkSortOptions[indexPath.row].SortColumnKey
                self.tblSortOptions.reloadData()
                self.act_indicator.startAnimating()
                self.invalidateTimer()
                self.currentPage = 1
                self.TotalRecords = 0
                self.NewsList = []
                self.GetArticleBookmark(isLoadMore: false)
            }
            
            self.tblSortOptions.removeFromSuperview()
            self.vw_bg.removeFromSuperview()
        }
        else if(self.NewsList[indexPath.row].IsAdvertisement == 1)
        {
        }
        else
        {
            if(self.NewsList[indexPath.row].ArticleType.count > 0)
                //== TypeConstants.keyArticleTypeImage)
            {
                let NewsDetailVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "NewsDetailsViewController") as! NewsDetailsViewController
                NewsDetailVC.NewsId = self.NewsList[indexPath.row].NewsId
                NewsDetailVC.HeaderTitle = "BOOKMARKED RESULT"
                self.tabBarController?.tabBar.isHidden = true
                self.navigationController?.pushViewController(NewsDetailVC, animated: false)
            }
            else
            {
                let NewsDetailVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "VideoDetailsViewController") as! VideoDetailsViewController
                NewsDetailVC.HeaderTitle = "BOOKMARKED RESULT"
                NewsDetailVC.NewsId = self.NewsList[indexPath.row].NewsId
                self.tabBarController?.tabBar.isHidden = true
                self.navigationController?.pushViewController(NewsDetailVC, animated: false)
            }
        }
    }
    
    @objc func UpdateArticleBookmark(_ sender: UIButton)
    {
        CommonUtility.shared.setUserBookmarkStatus(news_id: self.NewsList[sender.tag].NewsId, article_status: 0)
        {
            (response) in
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyUpdateBookmarkStatusNotification), object: nil, userInfo: ["ArticleId":  self.NewsList[sender.tag].NewsId!, "Status" : 0])
                self.view.makeToast(response.result[MainResponseCodeConstant.keyResponseText].stringValue)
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
        }
    }
    
    @objc func BookmarkStatusUpdated(notification : NSNotification)
    {
        if(self.NewsList.map({ $0.NewsId}).contains(notification.userInfo!["ArticleId"]! as? Int))
        {
            let indx = self.NewsList.map({ $0.NewsId}).firstIndex(of: notification.userInfo!["ArticleId"]! as? Int)
            
            self.NewsList.remove(at: indx!)
            self.TotalRecords = self.TotalRecords - 1
            self.tblNews.reloadData()
        }
    }
    
    @objc func UpdateArticleReadStatus(_ sender : UIButton)
    {
        let IsRead = (self.NewsList[sender.tag].NewsIsRead == 1)
        CommonUtility.shared.setUserNewsReadStatus(news_id: self.NewsList[sender.tag].NewsId, read_status: IsRead ? 0 : 1)
        {
            (response) in
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    let CurrentCell = self.tblNews.cellForRow(at: IndexPath(row: sender.tag, section: 0)) as! NewsListTblCell
                    
                    if(IsRead)
                    {
                        CurrentCell.btn_ReadUnread.isSelected = false
                        self.NewsList[sender.tag].NewsIsRead = 0
                    }
                    else
                    {
                        CurrentCell.btn_ReadUnread.isSelected = true
                        self.NewsList[sender.tag].NewsIsRead = 1
                    }
                self.view.makeToast(response.result[MainResponseCodeConstant.keyResponseText].stringValue)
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
        }
    }
    
    @objc func ReadStatusUpdated(notification : NSNotification)
    {
        if(self.NewsList.map({ $0.NewsId}).contains(notification.userInfo!["ArticleId"]! as? Int))
        {
            let indx = self.NewsList.map({ $0.NewsId}).firstIndex(of: notification.userInfo!["ArticleId"]! as? Int)
            
            let CurrentCell = self.tblNews.cellForRow(at: IndexPath(row: indx!, section: 0)) as! NewsListTblCell
            
            if(notification.userInfo!["Status"]! as? Int == 0)
            {
                CurrentCell.btn_ReadUnread.isSelected = false
                self.NewsList[indx!].NewsIsRead = 0
            }
            else
            {
                CurrentCell.btn_ReadUnread.isSelected = true
                self.NewsList[indx!].NewsIsRead = 1
            }
        }
    }
    
    @objc func FilterApplied(notification : NSNotification)
    {
        self.params = notification.userInfo as! [String : String]
        
        let arSelectedSort = AppDelegate.sharedDelegate().BookmarkSortOptions.filter({$0.isSelected == "1" }).map({ $0.SortColumnKey })
        self.params[GetBookmarkListKey.keySortColumn] = arSelectedSort[0]
        
        if(self.params[GetBookmarkListKey.keyCategoryIds]?.count == 0 && self.params[GetBookmarkListKey.keyAuthorIds]?.count == 0 && (self.params[GetBookmarkListKey.keyIsVideoIncluded]?.count == 0 || self.params[GetBookmarkListKey.keyIsVideoIncluded] == "0") && self.params[GetBookmarkListKey.keyStartDate]?.count == 0 && self.params[GetBookmarkListKey.keyEndDate]?.count == 0)
        { AppDelegate.sharedDelegate().BookmarkSortOptions[AppDelegate.sharedDelegate().BookmarkSortOptions.count - 1].isSelected = "0"
        }
        else
        {         AppDelegate.sharedDelegate().BookmarkSortOptions[AppDelegate.sharedDelegate().BookmarkSortOptions.count - 1].isSelected = "1"
        }
        self.tblSortOptions.reloadData()
        
        self.act_indicator.startAnimating()
        self.invalidateTimer()
        self.currentPage = 1
        self.TotalRecords = 0
        self.NewsList = []
        self.GetArticleBookmark(isLoadMore : false)
    }
    
    
    // MARK: - fetch Bookmarked News
    func GetArticleBookmark(isLoadMore : Bool)
    {
        var adv_ids = ""
        if(self.AdvIds.count > 0)
        {
            adv_ids = self.AdvIds.joined(separator: ",")
        }
        
        self.params[GetBookmarkListKey.keyPageNumber] = "\(currentPage)"
        self.params[GetBookmarkListKey.keyPageSize] = GetBookmarkListKey.keyPageSizeNumber
        self.params[GetBookmarkListKey.keyAdvertisemntIds] = adv_ids
        
        //let param : [String : Any] = [GetBookmarkListKey.keyPageNumber : "\(currentPage)", GetBookmarkListKey.keyPageSize : GetBookmarkListKey.keyPageSizeNumber]
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.get_user_bookmark_api, parameters: self.params) { (response) in
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    let arResult : [ClsNews] = response.result[MainResponseListingConstant.keyNewsBookmarksListing].arrayValue.compactMap(ClsNews.init)
                    self.NewsList.append(contentsOf: arResult)
                    self.TotalRecords = response.result[MainResponseCodeConstant.keyTotalRecords].intValue
                    self.tblNews.reloadData()
                    if(self.currentPage == 1 && arResult.count > 0)
                    {
                       // self.tblNews.setContentOffset(CGPoint(x: 0, y: 0), animated: false)
                        self.tblNews.scrollToRow(at: IndexPath(row: 0, section: 0), at: UITableView.ScrollPosition.top, animated: false)
                        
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
        }
    }
    
    @objc func ChangeAds(timer: Timer!) {
        // let info = timer.userInfo as Any
        print("method called")
        
        if(self.BannerAdvsArray.count > 0)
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
        let height = (AppDelegate.sharedDelegate().BookmarkSortOptions.count * Int(SortRowHeight))
        let y = (self.tblNews.frame.origin.y - 40) + 7
        self.tblSortOptions.frame = CGRect(x: 7, y: Int(y), width: Int(self.tblNews.frame.size.width - 14), height: height)
        self.view.addSubview(self.tblSortOptions)
    }
    
    @IBAction func DismissSortView(_ sender: UITapGestureRecognizer)
    {
        self.tblSortOptions.removeFromSuperview()
        self.vw_bg.removeFromSuperview()
    }

}
