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
import IQKeyboardManagerSwift

class SearchViewController: UIViewController, UITextFieldDelegate , UITableViewDelegate, UITableViewDataSource, UIGestureRecognizerDelegate {
    
    @IBOutlet weak var tblNews: UITableView!
    @IBOutlet weak var txtSearchbox: UITextField!
    @IBOutlet weak var vw_navigation: UIView!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet var tblSortOptions: UITableView!
    @IBOutlet var vw_bg: UIView!
    @IBOutlet weak var lblSearchResult_width : NSLayoutConstraint!
    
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
    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.tblSortOptions.layer.borderWidth = 1
        self.tblSortOptions.layer.borderColor = UIColor.ColorCodes.MorePageSubCategoryColor.cgColor
        self.tblSortOptions.register(UINib.init(nibName: "SortOptionTblCell", bundle: nil), forCellReuseIdentifier: "SortOptionTblCell")
        self.tblNews.register(UINib.init(nibName: "NewsListTblCell", bundle: nil), forCellReuseIdentifier: "NewsListTblCell")
        self.tblNews.register(UINib.init(nibName: "BannerAdvtTblCell", bundle: nil), forCellReuseIdentifier: "BannerAdvtTblCell")
        
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
            self.lblSearchResult_width.constant = 153
        }
        else
        {
            self.lblSearchResult_width.constant = 123
        }
       
        self.txtSearchbox.setUpTopSearchBoxAttributes()
        self.txtSearchbox.iq.addRightButton(
            target: self,
            configuration: IQBarButtonItemConfiguration(title: "Cancel", action: #selector(self.dismissKeyboard))
        )
        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        //self.view.backgroundColor = UIColor.ColorCodes.navigationbar
        self.txtSearchbox.text = self.SearchedText
        //self.SetUpSortTableLayout()
        self.act_indicator.startAnimating()
        self.SetUpSearchData()
        
        NotificationCenter.default.addObserver(self, selector: #selector(FilterApplied), name: NSNotification.Name(rawValue: NotificationNamesConstant.keySearchFilterAppliedNotification), object: nil)

        self.SetUpPagination()
        self.SetUpRefresh()
    }
    
    func SetUpRefresh()
    {
        self.tblNews.cr.addHeadRefresh {
            self.isRefreshing = true
            self.view.isUserInteractionEnabled = false
            self.tabBarController?.tabBar.isUserInteractionEnabled = false
            self.SetUpSearchData()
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
            self!.currentPage = (self?.currentPage)! + 1
            self!.GetSearchResult(isLoadMore: true)
        }
        
        self.tblNews.setShouldShowInfiniteScrollHandler { [weak self] (tableView) -> Bool in
            // Only show up to 5 pages then prevent the infinite scroll
            return ((self?.NewsList.count)! - ((self?.AdvIds.count)!) < (self?.TotalRecords)!);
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
                self.SetUpSearchData()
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
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if(tableView == self.tblSortOptions)
        {
              return AppDelegate.sharedDelegate().SearchSortOptions.count
        }
        return self.NewsList.count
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
        else if(self.NewsList[indexPath.row].IsAdvertisement == 1)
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
        var adv_ids = ""
        if(self.AdvIds.count > 0)
        {
            adv_ids = self.AdvIds.joined(separator: ",")
        }
        
        self.params[SearchResultListKey.keySearchText] = self.SearchedText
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
}
