//
//  TopStoriesViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-01-24.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import AACarousel
import SDWebImage
import Kingfisher
import Toast_Swift
import CRRefresh
//import Crashlytics

class TopStoriesViewController: UIViewController,AACarouselDelegate, UITableViewDelegate, UITableViewDataSource {

        var titleArray = [String]()
        var pathArray = [String]()
        var NewsList = [ClsNews]()
        var SliderNewsList = [ClsNews]()
        var HeaderTitle = ""
        var currentPage = 1
        var TotalRecords = 0
        var noOfAddsAdded = 0
        var AdvIds = [String]()
        var BannerAdvsArray : [ClsNews] = []
        var SquareAdvsArray : [ClsNews] = []
        var UserZoneBannerAdvsArray : [ClsNews] = []
        var UserZoneSquareAdvsArray : [ClsNews] = []
        var CurrentUserZoneBannerAdvsCount = 0
        var CurrentUserZoneSquareAdvsCount = 0
        var timer: Timer?
        var isRefreshing = false
    
    @IBOutlet weak var tblNews: UITableView!
    @IBOutlet weak var carouselView: AACarousel!
    @IBOutlet weak var tblHeaderView : UIView!
    @IBOutlet weak var vw_separator: UILabel!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet weak var lblSliderArticleTitle: UILabel!
    @IBOutlet weak var carsouleHeight : NSLayoutConstraint!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        //Crashlytics.sharedInstance().crash()

        self.tblNews.register(UINib.init(nibName: "HomeNewsTblCell", bundle: nil), forCellReuseIdentifier: "HomeNewsTblCell")
        self.tblNews.register(UINib.init(nibName: "SquareAdvtTblCell", bundle: nil), forCellReuseIdentifier: "SquareAdvtTblCell")
        self.tblNews.register(UINib.init(nibName: "BannerAdvtTblCell", bundle: nil), forCellReuseIdentifier: "BannerAdvtTblCell")
        self.tblNews.register(UINib.init(nibName: "SquarePadAdvtTblCell", bundle: nil), forCellReuseIdentifier: "SquarePadAdvtTblCell")
        
        
        self.carouselView.delegate = self
        
        let bound = UIScreen.main.bounds
        var wd = bound.size.width
        
        if(bound.size.width > bound.size.height)
        {
            if #available(iOS 11.0, *) {
                let window = UIApplication.shared.keyWindow
                wd = (window?.safeAreaLayoutGuide.layoutFrame.size.width)!
            }
        }
        
        self.carouselView.frame.size.height = (wd/2)
        //self.carsouleHeight.constant = (wd/2)
        self.setTableHeader()
        self.vw_separator.backgroundColor = UIColor.ColorCodes.NewsSeperator
        
//        let os = ProcessInfo().operatingSystemVersion
//        if os.majorVersion <= 10
//        {
//            self.tblNews.contentInset = UIEdgeInsets(top: 40 ,left: 0,bottom: 0,right: 0);
//        }
        
        NotificationCenter.default.addObserver(self, selector: #selector(BookmarkStatusUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyUpdateBookmarkStatusNotification), object: nil)

        self.tblNews.isHidden = true
        self.act_indicator.startAnimating()
        self.CallgetFeaturedNews(isLoadMore: false)
        self.SetUpPagination()
        self.SetUpRefresh()
        
        // Do any additional setup after loading the view.
    }
    
    func setTableHeader()
    {
        var frm = self.tblHeaderView.frame
        frm.size.height = self.carouselView.frame.size.height + 55
        self.tblHeaderView.frame = frm
        self.tblNews.tableHeaderView = self.tblHeaderView
    }
    
    override func viewDidLayoutSubviews() {
        
       //
        let bound = UIScreen.main.bounds
        var wd = bound.size.width
        
        if(bound.size.width > bound.size.height)
        {
            if #available(iOS 11.0, *) {
                let window = UIApplication.shared.keyWindow
                wd = (window?.safeAreaLayoutGuide.layoutFrame.size.width)!
            }
        }
        
        self.carouselView.frame.size.height = (wd/2)
        //self.carsouleHeight.constant = (wd/2)
        self.tblHeaderView.setNeedsLayout()
        self.tblHeaderView.layoutIfNeeded()
        
        self.setTableHeader()
        
        let os = ProcessInfo().operatingSystemVersion
        if os.majorVersion <= 10
        {
            self.tblNews.contentInset = UIEdgeInsets(top: 40 ,left: 0,bottom: 0,right: 0);
        }
    }
    
    func SetUpRefresh()
    {
        self.tblNews.cr.addHeadRefresh {
            
            self.carouselView.stopScrollImageView()
            self.currentPage = 1
            self.TotalRecords = 0
            self.noOfAddsAdded = 0
            self.AdvIds = []
            self.titleArray = []
            self.pathArray = []
            self.NewsList = []
            self.SliderNewsList = []
            self.BannerAdvsArray = []
            self.SquareAdvsArray = []
            self.UserZoneBannerAdvsArray = []
            self.UserZoneSquareAdvsArray = []
            self.CurrentUserZoneBannerAdvsCount = 0
            self.CurrentUserZoneSquareAdvsCount = 0
            self.EndTimer()
            self.isRefreshing = true
            self.view.isUserInteractionEnabled = false
            self.tabBarController?.tabBar.isUserInteractionEnabled = false
            self.CallgetFeaturedNews(isLoadMore: false)
        }
    }
    
    func EndTimer()
    {
        if(self.timer != nil)
        {
            self.timer?.invalidate()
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
            self.CurrentUserZoneSquareAdvsCount = 0
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
       self.EndTimer()
    }
    
    func SetUpPagination()
    {
        self.tblNews.PaginationSetUp()
        
        // Add infinite scroll handler
        self.tblNews.addInfiniteScroll { [weak self] (tableView) -> Void in
            self!.currentPage = (self?.currentPage)! + 1
            self!.CallgetFeaturedNews(isLoadMore: true)
        }
        
        self.tblNews.setShouldShowInfiniteScrollHandler { [weak self] (tableView) -> Bool in
            // Only show up to 5 pages then prevent the infinite scroll
            return ((self?.NewsList.count)! - ((self?.AdvIds.count)!) < (self?.TotalRecords)!); // + self!.noOfAddsAdded);
        }
    }
    
    // MARK: - carouselView methods
    
    //require method
    func downloadImages(_ url: String, _ index:Int) {
        
        let imageView = UIImageView()
        
        if(URL(string: url.ChangeSpacetoPer20()) != nil)
        {
            imageView.kf.setImage(with: URL(string: url.ChangeSpacetoPer20())!, placeholder: UIImage.init(named: "defaultImage"), options: [.transition(.fade(1))]) { result in
                switch result {
                case .success(let value):
                    self.carouselView.images[index] = value.image
                case .failure(let error):
                    print("Error: \(error)")
                }
            }
        }
    }
    
    func ScrolledToIndex(_ index:Int)
    {
        if(self.titleArray.count > index)
        {
            self.lblSliderArticleTitle.text = self.titleArray[index]
        }
    }
    
    //optional method (interaction for touch image)
    func didSelectCarouselView(_ view:AACarousel ,_ index:Int) {
        
        let NewsDetailVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "NewsDetailsViewController") as! NewsDetailsViewController
        NewsDetailVC.HeaderTitle = self.HeaderTitle
        NewsDetailVC.NewsId = self.SliderNewsList[index].NewsId
        self.tabBarController?.tabBar.isHidden = true
        self.navigationController?.pushViewController(NewsDetailVC, animated: false)
        //startAutoScroll()
        //stopAutoScroll()
    }
    
    //optional method (show first image faster during downloading of all images)
    func callBackFirstDisplayView(_ imageView: UIImageView, _ url: [String], _ index: Int) {
        
        imageView.kf.setImage(with: URL(string: url[index].ChangeSpacetoPer20()), placeholder: UIImage.init(named: "defaultImage"), options: [.transition(.fade(1))]) { result in
            switch result {
            case .success(let value):
                self.carouselView.images[index] = value.image
                //print("Image: \(value.image). Got from: \(value.cacheType)")
            case .failure(let error):
                print("Error: \(error)")
            }
        }
    }
    
    func FirstImageSet(){
        self.lblSliderArticleTitle.text = (self.titleArray.count == 0) ? "" : self.titleArray[0] }
    
    func startAutoScroll() {
        //optional method
        carouselView.startScrollImageView()
    }
    
    func stopAutoScroll() {
        //optional method
        carouselView.stopScrollImageView()
    }
    
    @objc func reloadTableData()
    {
        self.tblNews.reloadData()
    }
    
    // MARK: - fetch featured News
    func CallgetFeaturedNews(isLoadMore : Bool)
    {
        var adv_ids = ""
        if(self.AdvIds.count > 0)
        {
            adv_ids = self.AdvIds.joined(separator: ",")
        }
        let param : [String : Any] = [GetFeaturedNewsKey.keyPageNumber : "\(currentPage)", GetFeaturedNewsKey.keyPageSize : GetFeaturedNewsKey.keyPageSizeNumber, GetFeaturedNewsKey.keyAdvertisemntIds : "\(adv_ids)"]
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.get_featured_news_api, parameters: param) { (response) in
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    if(self.currentPage == 1)
                    {
                        self.SliderNewsList = response.result[MainResponseListingConstant.keySliderNewsListing].arrayValue.compactMap(ClsNews.init)
                        self.setUpSliderNews()
                    }
                    
                    let arResult : [ClsNews] = response.result[MainResponseListingConstant.keyFeaturedNewsListing].arrayValue.compactMap(ClsNews.init)
                    //let originalcount = arResult.count
//                    if(arResult.count == Int(GetFeaturedNewsKey.keyPageSizeNumber))
//                    {
//                        arResult.append(ClsNews.init())
//                    }
//                    if(arResult.count > 3)
//                    {
//                        arResult.insert(ClsNews.init(), at: 4)
//                    }
                    self.NewsList.append(contentsOf: arResult)
                    
                    if(self.currentPage == 1 && self.NewsList.count > 0)
                    {
                        self.timer = Timer.scheduledTimer(timeInterval: 4.0,
                                                     target: self,
                                                     selector: #selector(self.ChangeAds(timer:)),
                                                     userInfo: nil,
                                                     repeats: true)
                        self.CurrentUserZoneBannerAdvsCount = 0
                        self.CurrentUserZoneSquareAdvsCount = 0
                    }
                    
                    //self.noOfAddsAdded = self.noOfAddsAdded + (arResult.count - originalcount)
                    let arAds =  response.result[MainResponseListingConstant.keyAdvertisementIDs].arrayValue
                    if(arAds.count > 0)
                    {
                        self.AdvIds = arAds.map({$0.string!})
                    }
                    
                    self.BannerAdvsArray = response.result[MainResponseListingConstant.keyAdvertisementListing][AdvertisementType.BannerAdv].arrayValue.compactMap(ClsNews.init)
                    
                    self.SquareAdvsArray = response.result[MainResponseListingConstant.keyAdvertisementListing][AdvertisementType.SquareAdv].arrayValue.compactMap(ClsNews.init)
                    
                    if(self.BannerAdvsArray.count > 0)
                    {
                        self.UserZoneBannerAdvsArray = self.BannerAdvsArray.filter({ $0.isUserZoneAdv == 1})
                    }
                    
                    if(self.SquareAdvsArray.count > 0)
                    {
                        self.UserZoneSquareAdvsArray = self.SquareAdvsArray.filter({ $0.isUserZoneAdv == 1})
                    }
                    
                    self.TotalRecords = response.result[MainResponseCodeConstant.keyTotalRecords].intValue
                    self.tblNews.reloadData()
                    
//                    if(self.SliderNewsList.count == 0 && self.TotalRecords == 0)
//                    {
//                        self.view.makeToast(response.result[MainResponseCodeConstant.keyResponseText].stringValue)
//                    }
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
    
    func setUpSliderNews()
    {
        if(self.SliderNewsList.count > 0)
        {
            self.tblNews.isHidden = false
            self.pathArray = self.SliderNewsList.map({
                ($0.ArticleType == TypeConstants.keyArticleTypeImage) ? LoadImagesBaseUrls.keyArticleImageUrl + $0.LandscapeImage : ( ($0.VideoThumbnailURL.count > 0) ? LoadImagesBaseUrls.keyArticleImageUrl + $0.VideoThumbnailURL : "")
            })
            
            self.titleArray = self.SliderNewsList.map({ $0.NewsHeading })
            self.carouselView.setCarouselData(paths: self.pathArray,  describedTitle: self.titleArray, isAutoScroll: true, timer: 3.0, defaultImage: "defaultImage")
            //optional method
            self.carouselView.setCarouselOpaque(layer: false, describedTitle: false, pageIndicator: false)
            self.carouselView.setCarouselLayout(displayStyle: 0, pageIndicatorPositon: 2, pageIndicatorColor: UIColor.ColorCodes.SliderSelectedpageIndicator, describedTitleColor: UIColor.ColorCodes.SliderNewsTitle, layerColor: UIColor.clear)
        }
    }
    
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {}
        else
        {
            //self.carouselView.frame.size.height = (self.carouselView.frame.size.width/2)
            //self.carouselView.frame.size.height = (UIScreen.main.bounds.size.width/2)
   
            self.orntChanged()
        }
    }
    
    func orntChanged()
    {
        if(self.SquareAdvsArray.count > 0)
        {
            var IndexPathArray : [IndexPath] = []
            let rowArray = self.NewsList.enumerated().filter({$1.AdvertisementType == AdvertisementType.SquareAdv}).map({ $0.offset })
            
            if(rowArray.count > 0)
            {
                for i in 0..<rowArray.count
                {
                    IndexPathArray.append(IndexPath(row: rowArray[i], section: 0))
                }
                
                self.tblNews.reloadRows(at: IndexPathArray, with: .none)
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
                    $0.TabAdvertisementURL = self.BannerAdvsArray[index].TabAdvertisementURL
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
                        $0.TabAdvertisementURL = self.UserZoneBannerAdvsArray[self.CurrentUserZoneBannerAdvsCount].TabAdvertisementURL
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
                        $0.TabAdvertisementURL = onlyNormalAdvsArray[index].TabAdvertisementURL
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
        
        if(self.SquareAdvsArray.count > 0)
        {
            var IndexPathArray : [IndexPath] = []
            let rowArray = self.NewsList.enumerated().filter({$1.AdvertisementType == AdvertisementType.SquareAdv}).map({ $0.offset })
            var k = 0
            
            if(self.UserZoneSquareAdvsArray.count == 0)
            {
                self.NewsList.filter({$0.AdvertisementType == AdvertisementType.SquareAdv}).forEach({
                    
                    let index = Int(arc4random_uniform(UInt32(self.SquareAdvsArray.count)))
                    $0.AdvertisementId = self.SquareAdvsArray[index].AdvertisementId
                    $0.AdvertisementURL = self.SquareAdvsArray[index].AdvertisementURL
                    $0.TabAdvertisementURL = self.SquareAdvsArray[index].TabAdvertisementURL
                    $0.AdvertisementLink = self.SquareAdvsArray[index].AdvertisementLink
                    
                    IndexPathArray.append(IndexPath(row: rowArray[k], section: 0))
                    k = k + 1
                })
            }
            else
            {
                self.CurrentUserZoneSquareAdvsCount += 1
                if((self.SquareAdvsArray.filter({ $0.isUserZoneAdv == 0}).count == 0) && (self.CurrentUserZoneSquareAdvsCount == self.UserZoneSquareAdvsArray.count))
                {
                    self.CurrentUserZoneSquareAdvsCount = 0
                }
                
                if(self.CurrentUserZoneSquareAdvsCount < self.UserZoneSquareAdvsArray.count)
                {
                    self.NewsList.filter({$0.AdvertisementType == AdvertisementType.SquareAdv}).forEach({
                        
                        $0.AdvertisementId = self.UserZoneSquareAdvsArray[self.CurrentUserZoneSquareAdvsCount].AdvertisementId
                        $0.AdvertisementURL = self.UserZoneSquareAdvsArray[self.CurrentUserZoneSquareAdvsCount].AdvertisementURL
                        $0.TabAdvertisementURL = self.UserZoneSquareAdvsArray[self.CurrentUserZoneSquareAdvsCount].TabAdvertisementURL
                        $0.AdvertisementLink = self.UserZoneSquareAdvsArray[self.CurrentUserZoneSquareAdvsCount].AdvertisementLink
                        
                        IndexPathArray.append(IndexPath(row: rowArray[k], section: 0))
                        k = k + 1
                    })
                }
                else
                {
                    self.NewsList.filter({$0.AdvertisementType == AdvertisementType.SquareAdv}).forEach({
                        
                        let onlyNormalAdvsArray = self.SquareAdvsArray.filter({ $0.isUserZoneAdv == 0})
                        
                        let index = Int(arc4random_uniform(UInt32(onlyNormalAdvsArray.count)))
                        $0.AdvertisementId = onlyNormalAdvsArray[index].AdvertisementId
                        $0.AdvertisementURL = onlyNormalAdvsArray[index].AdvertisementURL
                        $0.TabAdvertisementURL = onlyNormalAdvsArray[index].TabAdvertisementURL
                        $0.AdvertisementLink = onlyNormalAdvsArray[index].AdvertisementLink
                        
                        IndexPathArray.append(IndexPath(row: rowArray[k], section: 0))
                        k = k + 1
                    })
                    
                    self.CurrentUserZoneSquareAdvsCount = -1
                }
            }
            
            if(rowArray.count > 0)
            {
                self.tblNews.reloadRows(at: IndexPathArray, with: .none)
            }
        }
        
//        self.tblNews.reloadData()
    }
   
    // MARK: - Table Methods
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {     
//        if(((indexPath.row + 1) % 10) == 0)
//        {
//            return 90.0
//        }
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 500
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.NewsList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let objNews = self.NewsList[indexPath.row]
        if(objNews.IsAdvertisement == 1 && objNews.AdvertisementType == AdvertisementType.BannerAdv)
        //if(((indexPath.row + 1) % 10) == 0)
        {
            let cell = tableView.dequeueReusableCell(withIdentifier: "BannerAdvtTblCell", for: indexPath) as! BannerAdvtTblCell
            cell.selectionStyle = .none
            cell.bottom_margin.constant = 19
            cell.top_margin.constant = 20
            cell.vw_separator.isHidden = false
            if(objNews.AdvertisementURL.count > 0)
            {
                cell.imgAdvt.sd_setBackgroundImage(with: URL(string: objNews.AdvertisementURL.ChangeSpacetoPer20())!, for: .normal, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
            }
            cell.imgAdvt.tag = indexPath.row
            cell.imgAdvt.addTarget(self, action: #selector(RedirectToAdv), for: .touchUpInside)
            cell.imgAdvt.subviews.first?.contentMode = .scaleAspectFill
            return cell
        }
        else if(objNews.IsAdvertisement == 1 && objNews.AdvertisementType == AdvertisementType.SquareAdv)
        //else if(((indexPath.row + 1) % 5) == 0)
        {
            // let bound = UIScreen.main.bounds

            if(AppDelegate.sharedDelegate().CurrentDevice == "ipad" || UIDevice.current.orientation.isLandscape)
            {
                let cell = tableView.dequeueReusableCell(withIdentifier: "SquarePadAdvtTblCell", for: indexPath) as! SquarePadAdvtTblCell
                
                cell.selectionStyle = .none
                //cell.imgAdvt.setImage(UIImage(named: "ASDKTube.gif"), for: .normal)
                if(objNews.TabAdvertisementURL.count > 0)
                {
                    cell.imgAdvt.sd_setBackgroundImage(with: URL(string: objNews.TabAdvertisementURL.ChangeSpacetoPer20())!, for: .normal, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
                }
                cell.imgAdvt.tag = indexPath.row
                cell.imgAdvt.addTarget(self, action: #selector(RedirectToAdv), for: .touchUpInside)
                cell.imgAdvt.subviews.first?.contentMode = .scaleAspectFill
                return cell
            }
            else
            {
                let cell = tableView.dequeueReusableCell(withIdentifier: "SquareAdvtTblCell", for: indexPath) as! SquareAdvtTblCell
                
                cell.selectionStyle = .none
                //cell.imgAdvt.setImage(UIImage(named: "ASDKTube.gif"), for: .normal)
                if(objNews.AdvertisementURL.count > 0)
                {
                    cell.imgAdvt.sd_setBackgroundImage(with: URL(string: objNews.AdvertisementURL.ChangeSpacetoPer20())!, for: .normal, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
                }
                cell.imgAdvt.tag = indexPath.row
                cell.imgAdvt.addTarget(self, action: #selector(RedirectToAdv), for: .touchUpInside)
                cell.imgAdvt.subviews.first?.contentMode = .scaleAspectFill
                return cell
            }
        }
        else
        {
            let cell = tableView.dequeueReusableCell(withIdentifier: "HomeNewsTblCell", for: indexPath) as! HomeNewsTblCell
                        
            cell.selectionStyle = .none
            cell.lblNewsTitle.text = objNews.NewsHeading
            cell.lblAuthorName.text = objNews.AuthorName
            cell.lblNewsSummary.text = objNews.NewsSummary
            cell.lnlNewsDate.text = objNews.NewsPublishDate
            
            if(objNews.ArticleType == TypeConstants.keyArticleTypeImage)
            {
                //cell.video_length.isHidden = true
                cell.imgNews!.sd_setImage(with: URL(string: LoadImagesBaseUrls.keyArticleImageUrl + objNews.LandscapeImage.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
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
           
            cell.imgAuthor.sd_setImage(with: URL(string: objNews.AuthorImage.ChangeSpacetoPer20()), placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
            cell.imgAuthor.layer.borderColor = UIColor.lightGray.cgColor
            cell.lblPhotoSource.text = objNews.ImageCredit
            cell.btnBookMark.tag = indexPath.row
            cell.btnBookMark.isSelected = (objNews.NewsIsBookmarked == 1) ? true : false
            
//            if(objNews.ImageCredit == "")
//            {
//                cell.photoSourceHeight.constant = 0
//            }
//            else
//            {
//                cell.photoSourceHeight.constant = 15
//            }
            
            cell.btnShare.tag = indexPath.row
            cell.btnShare.addTarget(self, action: #selector(ShareToSocialMedias), for: .touchUpInside)
            cell.btnBookMark.addTarget(self, action: #selector(UpdateArticleBookmark), for: .touchUpInside)
            
            return cell
        }
    }
    
    @objc func RedirectToAdv(_ sender: UIButton)
    {
        let urlString = self.NewsList[sender.tag].AdvertisementLink
        
        if let url = URL(string: urlString!.ChangeSpacetoPer20()), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
//            let vc = SFSafariViewController(url: url)
//            present(vc, animated: true)
        }
    }
    
    @objc func BookmarkStatusUpdated(notification : NSNotification)
    {
        //print("==== renoved article id is \(notification.userInfo!["ArticleId"] ?? " no id given")")
        if(self.NewsList.map({ $0.NewsId}).contains(notification.userInfo!["ArticleId"]! as? Int))
        {
            let indx = self.NewsList.map({ $0.NewsId}).firstIndex(of: notification.userInfo!["ArticleId"]! as? Int)
            
            if(notification.userInfo!["Status"]! as? Int == 0)
            {
                self.NewsList[indx!].NewsIsBookmarked = 0
            }
            else
            {
                self.NewsList[indx!].NewsIsBookmarked = 1
            }
            
            self.tblNews.reloadRows(at: [IndexPath(row: indx!, section: 0)], with: .none)
        }
    }
    
    @objc func UpdateArticleBookmark(_ sender: UIButton)
    {
        let isBookmarked =  (self.NewsList[sender.tag].NewsIsBookmarked == 1)
        CommonUtility.shared.setUserBookmarkStatus(news_id: self.NewsList[sender.tag].NewsId, article_status: (isBookmarked) ? 0 : 1)
        {
            (response) in
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                   // let CurrentCell = self.tblNews.cellForRow(at: IndexPath(row: sender.tag, section: 0)) as! HomeNewsTblCell
                
                    if(isBookmarked)
                    {
                       // CurrentCell.btnBookMark.isSelected = false
                        self.NewsList[sender.tag].NewsIsBookmarked = 0
                    }
                    else
                    {
                        //CurrentCell.btnBookMark.isSelected = true
                        self.NewsList[sender.tag].NewsIsBookmarked = 1
                    }
                    
                    self.tblNews.reloadRows(at: [IndexPath(row: sender.tag, section: 0)], with: .none)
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
    
    @objc func ShareToSocialMedias(_ sender: UIButton)
    {
      
        let shareURL = (self.NewsList[sender.tag].ArticleShareURL.count > 0) ? self.NewsList[sender.tag].ArticleShareURL : "https://google.com"
//            let text = "This is the text...."
//            let image = UIImage(named: "Product")
            let myWebsite = NSURL(string:shareURL!.ChangeSpacetoPer20())
            let shareAll = [myWebsite]
            let activityViewController = UIActivityViewController(activityItems: shareAll as [Any], applicationActivities: nil)
            activityViewController.popoverPresentationController?.sourceView = self.view
            self.present(activityViewController, animated: true, completion: nil)
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        if(self.NewsList[indexPath.row].IsAdvertisement == 1)
        {
        }
        else
        {
            let NewsDetailVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "NewsDetailsViewController") as! NewsDetailsViewController
            NewsDetailVC.HeaderTitle = self.HeaderTitle
            NewsDetailVC.NewsId = self.NewsList[indexPath.row].NewsId
            self.tabBarController?.tabBar.isHidden = true
            self.navigationController?.pushViewController(NewsDetailVC, animated: false)
//            if(self.NewsList[indexPath.row].ArticleType.count > 0 ){}
//            else
//            {
//                let NewsDetailVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "VideoDetailsViewController") as! VideoDetailsViewController
//                NewsDetailVC.HeaderTitle = "Videos"
//                NewsDetailVC.NewsId = self.NewsList[indexPath.row].NewsId
//                self.tabBarController?.tabBar.isHidden = true
//                self.navigationController?.pushViewController(NewsDetailVC, animated: false)
//            }
        }
    }
}
