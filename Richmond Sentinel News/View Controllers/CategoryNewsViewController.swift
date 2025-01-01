//
//  CategoryNewsViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-01-24.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import AACarousel
import CRRefresh

class CategoryNewsViewController: UIViewController,AACarouselDelegate, UITableViewDelegate, UITableViewDataSource  {
    
    @IBOutlet weak var tblNews: UITableView!
    @IBOutlet weak var carouselView: AACarousel!
    @IBOutlet weak var tblHeaderView : UIView!
    @IBOutlet weak var vw_separator: UILabel!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet weak var lblSliderArticleTitle: UILabel!
    
    var titleArray = [String]()
    var pathArray = [String]()
    var NewsList : [ClsNews] = []
    var NewsCategory : String = ""
    var currentPage = 1
    var TotalRecords = 0
    var categoryId = 0
    var SliderNewsList = [ClsNews]()
    var noOfAddsAdded = 0
    var AdvIds = [String]()
    var BannerAdvsArray : [ClsNews] = []
    var UserZoneBannerAdvsArray : [ClsNews] = []
    var CurrentUserZoneBannerAdvsCount = 0
    var timer: Timer?
    var isRefreshing = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.tblNews.register(UINib.init(nibName: "NewsListTblCell", bundle: nil), forCellReuseIdentifier: "NewsListTblCell")
        self.tblNews.register(UINib.init(nibName: "BannerAdvtTblCell", bundle: nil), forCellReuseIdentifier: "BannerAdvtTblCell")
        self.carouselView.delegate = self
        //self.carouselView.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width, height: (UIScreen.main.bounds.size.width/2))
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
        
        self.setTableHeader()
        
//        let heightconst = self.carouselView.heightAnchor.constraint(equalTo: self.carouselView.widthAnchor, multiplier: 0.5, constant:80)
//        heightconst.isActive = true
//        self.carouselView.addConstraint(heightconst)
        
        self.vw_separator.backgroundColor = UIColor.ColorCodes.NewsSeperator
        
        self.tblNews.isHidden = true
        self.act_indicator.startAnimating()
        self.getCategoryNews(isLoadMore: false)
        self.SetUpPagination()
        self.SetUpRefresh()
        
        // Do any additional setup after loading the view.
    }
    
    func setTableHeader()
    {
        var frm = self.tblHeaderView.frame
        frm.size.height = self.carouselView.frame.size.height + 67
        self.tblHeaderView.frame = frm
        self.tblNews.tableHeaderView = self.tblHeaderView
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
            self.UserZoneBannerAdvsArray = []
            self.CurrentUserZoneBannerAdvsCount = 0
            self.EndTimer()
            self.isRefreshing = true
            self.view.isUserInteractionEnabled = false
            self.tabBarController?.tabBar.isUserInteractionEnabled = false
            self.getCategoryNews(isLoadMore: false)
        }
    }
    
    func EndTimer()
    {
        if(self.timer != nil)
        {
            self.timer?.invalidate()
        }
    }
    
    override func viewDidLayoutSubviews() {
        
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
        
        self.tblHeaderView.setNeedsLayout()
        self.tblHeaderView.layoutIfNeeded()
        
        self.setTableHeader()
        
        let os = ProcessInfo().operatingSystemVersion
        if os.majorVersion <= 10 && self.tblNews.frame.origin.y == 0
        {
            self.tblNews.contentInset = UIEdgeInsets(top: 40 ,left: 0,bottom: 98,right: 0);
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
        self.EndTimer()
    }
    
    func SetUpPagination()
    {
        self.tblNews.PaginationSetUp()
        
        // Add infinite scroll handler
        self.tblNews.addInfiniteScroll { [weak self] (tableView) -> Void in
            self!.currentPage = (self?.currentPage)! + 1
            self!.getCategoryNews(isLoadMore: true)
        }
        
        self.tblNews.setShouldShowInfiniteScrollHandler { [weak self] (tableView) -> Bool in
            // Only show up to 5 pages then prevent the infinite scroll
            return ((self?.NewsList.count)! - ((self?.AdvIds.count)!) < (self?.TotalRecords)!); // + self!.noOfAddsAdded);
        }
    }
    
  
    // MARK: - carouselView methods
    
    //require method
    func downloadImages(_ url: String, _ index:Int)
    {
        let imageView = UIImageView()
    
        imageView.kf.setImage(with: URL(string: url.ChangeSpacetoPer20())!, placeholder: UIImage.init(named: "defaultImage"), options: [.transition(.fade(1))]) { result in
            switch result {
            case .success(let value):
                self.carouselView.images[index] = value.image
            case .failure(let error):
                print("Error: \(error)")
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
        NewsDetailVC.HeaderTitle = self.NewsCategory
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
    
     // MARK: - call service
    func getCategoryNews(isLoadMore : Bool)
    {
        var adv_ids = ""
        if(self.AdvIds.count > 0)
        {
            adv_ids = self.AdvIds.joined(separator: ",")
        }

        CommonUtility.shared.getCategoryWiseNews(category_id: self.categoryId, pageNumber: self.currentPage, adv_ids: adv_ids)
        {
            (response) in
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    if(self.currentPage == 1)
                    {
                        self.SliderNewsList = response.result[MainResponseListingConstant.keySliderNewsListing].arrayValue.compactMap(ClsNews.init)
                        self.setUpSliderNews()
                    }
                    
                    let arResult : [ClsNews] = response.result[MainResponseListingConstant.keyNewsDetailsListing].arrayValue.compactMap(ClsNews.init)
                   // let originalcount = arResult.count
//                    if(arResult.count == Int(GetCategoryWiseNewsKey.keyPageSizeNumber))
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
                    }
                    
                    //self.noOfAddsAdded = self.noOfAddsAdded + (arResult.count - originalcount)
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
    
    @objc func ChangeAds(timer: Timer!) {
        // let info = timer.userInfo as Any
       // print("method called")
        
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
    
     // MARK: - tableView methods
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 200.0
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
//        if(((indexPath.row + 1) % 5) == 0)
//        {
//            return 90.0
//        }
        return  UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.NewsList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let objNews = self.NewsList[indexPath.row]
        if(objNews.IsAdvertisement == 1 && objNews.AdvertisementType == AdvertisementType.BannerAdv)
        //if(((indexPath.row + 1) % 5) == 0)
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
                cell.imgNews!.sd_setImage(with: URL(string: LoadImagesBaseUrls.keyArticleImageUrl + objNews.LandscapeImage.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
            }
            else
            {
                //cell.video_length.isHidden = false
                //cell.video_length.text = (objNews.VideoLength.count > 0) ? "\(objNews.VideoLength!)  " : "0:00  "
                if(objNews.VideoThumbnailURL.count > 0)
                {
                    cell.imgNews!.sd_setImage(with: URL(string: LoadImagesBaseUrls.keyArticleImageUrl + objNews.VideoThumbnailURL.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
                }
            }
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        if(self.NewsList[indexPath.row].IsAdvertisement == 1)
        {
        }
        else
        {
            
            let NewsDetailVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "NewsDetailsViewController") as! NewsDetailsViewController
            NewsDetailVC.HeaderTitle = self.NewsCategory
            NewsDetailVC.NewsId = self.NewsList[indexPath.row].NewsId
            self.tabBarController?.tabBar.isHidden = true
            self.navigationController?.pushViewController(NewsDetailVC, animated: false)
            
//            if(self.NewsList[indexPath.row].ArticleType.count > 0){}
//            else {
//                let NewsDetailVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "VideoDetailsViewController") as! VideoDetailsViewController
//                NewsDetailVC.HeaderTitle = self.NewsCategory
//                NewsDetailVC.NewsId = self.NewsList[indexPath.row].NewsId
//                self.tabBarController?.tabBar.isHidden = true
//                self.navigationController?.pushViewController(NewsDetailVC, animated: false)
//            }
        }
    }
}
