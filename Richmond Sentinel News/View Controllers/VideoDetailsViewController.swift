//
//  VideoDetailsViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-04-19.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import AVFoundation
import AVKit
//import youtube_ios_player_helper_swift
import CRRefresh
import IQKeyboardManagerSwift

class VideoDetailsViewController: UIViewController, UITextFieldDelegate, UITableViewDelegate, UITableViewDataSource, YTPlayerViewDelegate
{

    @IBOutlet weak var lblDate: UILabel!
    @IBOutlet weak var lblAuthor: UILabel!
    @IBOutlet weak var imgAuthor: UIImageView!
    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var lblImageCaption: UILabel!
    @IBOutlet weak var lblImageCredit: UILabel!
    @IBOutlet weak var imgNews: UIImageView!
    @IBOutlet weak var lblHeaderTitle: UILabel!
    @IBOutlet weak var vw_navigation: UIView!
    @IBOutlet weak var txtSearchbox: UITextField!
    @IBOutlet weak var btnSearch: UIButton!
    @IBOutlet weak var btnBookmark: UIButton!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet weak var txt_desc : UITextView!
    @IBOutlet weak var lblUpdatedDate: UILabel!
    @IBOutlet weak var tblVideosList: UITableView!
    @IBOutlet weak var videoView: UIView!
    @IBOutlet weak var btnPlayVideo: UIButton!
    @IBOutlet weak var YouTubePlayerView: YTPlayerView!
    @IBOutlet weak var tblHeaderView : UIView!
    @IBOutlet weak var imgAuthourWidth : NSLayoutConstraint!
    @IBOutlet weak var lblAuthourLeading : NSLayoutConstraint!
    @IBOutlet weak var lblDateLeading : NSLayoutConstraint!
    @IBOutlet weak var lblUpdatedDateLeading : NSLayoutConstraint!
    @IBOutlet weak var imgNewsAspectRatio : NSLayoutConstraint!
    @IBOutlet weak var imgVideoAspectRatio : NSLayoutConstraint!
    @IBOutlet weak var lblAuthorNameTop : NSLayoutConstraint!
    @IBOutlet weak var lblDate_width : NSLayoutConstraint!
    @IBOutlet weak var lblUpdatedDate_height : NSLayoutConstraint!
    
    var HeaderTitle = ""
    var MoreVideosList : [ClsNews] = []
    var objNews = ClsNews()
    var player : AVPlayer!
    let avpController = AVPlayerViewController()
    var currentPage = 1
    var TotalRecords = 0
    var AdvIds = [String]()
    var BannerAdvsArray : [ClsNews] = []
    var UserZoneBannerAdvsArray : [ClsNews] = []
    var CurrentUserZoneBannerAdvsCount = 0
    var timer : Timer?
    var isRefreshing = false
    var NewsId  = 0
    var TitleExtraPadding = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.tblVideosList.register(UINib.init(nibName: "NewsListTblCell", bundle: nil), forCellReuseIdentifier: "NewsListTblCell")
        self.tblVideosList.register(UINib.init(nibName: "BannerAdvtTblCell", bundle: nil), forCellReuseIdentifier: "BannerAdvtTblCell")
        //self.tblVideosList.tableHeaderView = self.tblHeaderView
        
        var fontSize : CGFloat = 17.0
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
            self.lblDate_width.constant = 125
            self.lblUpdatedDate_height.constant = 18
            fontSize = 22.0
        }
        else
        {
            self.lblDate_width.constant = 95
            self.lblUpdatedDate_height.constant = 13
        }
        
        self.txtSearchbox.setUpTopSearchBoxAttributes()
        self.txtSearchbox.iq.addRightButton(
            target: self,
            configuration: IQBarButtonItemConfiguration(title: "Cancel", action: #selector(self.dismissKeyboard))
        )
        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        //self.view.backgroundColor = UIColor.ColorCodes.navigationbar
        
        NotificationCenter.default.addObserver(self, selector: #selector(BookmarkStatusUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyUpdateBookmarkStatusNotification), object: nil)
        
//        NotificationCenter.default.addObserver(self, selector: #selector(appMovedToBackground), name: UIApplication.willResignActiveNotification, object: nil)
//        
//        NotificationCenter.default.addObserver(self, selector: #selector(appMovedToForeground), name: UIApplication.didBecomeActiveNotification, object: nil)
        
        let attrText = NSMutableAttributedString(string: self.HeaderTitle.uppercased(), attributes: [NSAttributedString.Key.font :CustomFont.getHelveticaBoldWithSize(size: fontSize)])
        
        if(self.HeaderTitle.contains(">"))
        {
            attrText.addAttribute(NSAttributedString.Key.font, value: CustomFont.getHelveticaRegularWithSize(size: fontSize), range: NSRange(location: (self.HeaderTitle.firstIndex(of: ">")?.utf16Offset(in:">"))! + 1, length: self.HeaderTitle.count - (self.HeaderTitle.firstIndex(of: ">")?.utf16Offset(in:">"))! - 1))
        }
        
        self.lblHeaderTitle.attributedText = attrText
        self.tblVideosList.isHidden = true
        self.act_indicator.startAnimating()
        
        let os = ProcessInfo().operatingSystemVersion
        if os.majorVersion <= 10
        {
            self.TitleExtraPadding = 25
        }

        //self.SetUpNewsData()
        self.getMoreVideos(isLoadMore: false)
        self.SetUpPagination()
       // self.SetUpRefresh()
        // Do any additional setup after loading the view.
    }
    
    func SetUpRefresh()
    {
        self.tblVideosList.cr.addHeadRefresh {
           
            self.currentPage = 1
            self.TotalRecords = 0
            self.AdvIds = []
            self.MoreVideosList = []
            self.BannerAdvsArray = []
            self.EndTimer()
            self.isRefreshing = true
            self.view.isUserInteractionEnabled = false
            self.tabBarController?.tabBar.isUserInteractionEnabled = false
            self.getMoreVideos(isLoadMore: false)
        }
    }
    
    func EndTimer()
    {
        if(self.timer != nil)
        {
            self.timer?.invalidate()
        }
    }
    
    @objc func appMovedToBackground()
    {
        if let navVC = self.tabBarController?.selectedViewController as? UINavigationController
        {
            if(navVC.viewControllers.last == self)
            {
                self.stopTheVideo()
            }
        }
    }
    
    @objc func appMovedToForeground()
    {
        if let navVC = self.tabBarController?.selectedViewController as? UINavigationController
        {
            if(navVC.viewControllers.last == self)
            {
                self.playTheVideo()
            }
        }
    }
    
    func playTheVideo()
    {
        if(self.objNews.VideoType == "video")
        {
            if(player != nil)
            {
                player.play()
            }
        }
        else
        {
            self.YouTubePlayerView.delegate = self
            self.YouTubePlayerView.playVideo()
        }
    }
    
    func stopTheVideo()
    {
        if(self.objNews.VideoType == "video")
        {
            if(player != nil)// && player.timeControlStatus == .playing)
            {
                player.pause()
            }
        }
        else
        {
            //if(self.YouTubePlayerView.playerState == .playing)
            //{
                self.YouTubePlayerView.pauseVideo()
                self.YouTubePlayerView.delegate = nil
            //}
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
       self.stopTheVideo()
    }
    
    func SetUpPagination()
    {
        self.tblVideosList.PaginationSetUp()
        
        // Add infinite scroll handler
        self.tblVideosList.addInfiniteScroll { [weak self] (tableView) -> Void in
            self!.currentPage = (self?.currentPage)! + 1
            self!.getMoreVideos(isLoadMore: true)
        }
        
        self.tblVideosList.setShouldShowInfiniteScrollHandler { [weak self] (tableView) -> Bool in
            // Only show up to 5 pages then prevent the infinite scroll
            return ((self?.MoreVideosList.count)! - ((self?.AdvIds.count)!) < (self?.TotalRecords)!); // + self!.noOfAddsAdded);
        }
    }
    
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
      
//            if UIDevice.current.orientation.isLandscape {
//                imgNewsAspectRatio.constant = UIScreen.main.bounds.size.width;
//            } else {
//                imgNewsAspectRatio.constant = UIScreen.main.bounds.size.width/2;
//            }
//        self.imgNews.setNeedsLayout()
//        self.imgNews.layoutIfNeeded()
//
//            self.videoView.setNeedsLayout()
//            self.videoView.layoutIfNeeded()
    }

    
    func SetUpNewsData()
    {
        
        
        if(self.objNews.NewsId != nil)
        {
            self.videoView.isHidden = true
            self.YouTubePlayerView.isHidden = true
            self.YouTubePlayerView.delegate = self
            
            if(self.objNews.VideoType == "youtube")
            {
                let playerVars:[String: Any] = [
                    "controls" : "1",
                    "showinfo" : "0",
                    "autoplay": "0",
                    "rel": "0",
                    "modestbranding": "0",
                    "iv_load_policy" : "3",
                    "fs": "0",
                    "playsinline" : "1"
                ]
                _ = self.YouTubePlayerView.load(videoId: self.objNews.YouTubeId, playerVars: playerVars)
            }
            else
            {
                if(self.objNews.NewsVideoFile.count > 0)
                {
                    let url = URL(string:self.objNews.NewsVideoFile.ChangeSpacetoPer20())
                    player = AVPlayer(url: url!)
                    avpController.player = player
                }
            }
            
            self.Play_Video_Clicked()
            
            if(self.objNews.VideoThumbnailURL.count > 0)
            {
                self.imgNews.sd_setImage(with: URL(string: LoadImagesBaseUrls.keyArticleImageUrl + self.objNews.VideoThumbnailURL.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
            }
            
            self.imgAuthor.sd_setImage(with: URL(string: self.objNews.AuthorImage.ChangeSpacetoPer20()), placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
            self.imgAuthor.layer.borderColor = UIColor.lightGray.cgColor
            
            if(self.objNews.NewsIsRead == 0)
            {
                CommonUtility.shared.setUserNewsReadStatus(news_id: self.objNews.NewsId, read_status: 1)
                {
                    (response) in
                    
                    if (response.error == nil)
                    {
                        if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                        {
                            self.objNews.NewsIsRead = 1
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyUpdateReadStatusNotification), object: nil, userInfo: ["ArticleId":  self.objNews.NewsId!, "Status" : 1])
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
            
            self.btnBookmark.isSelected = (self.objNews.NewsIsBookmarked == 1) ? true : false
            
            self.lblTitle.text = self.objNews.NewsHeading
           // self.lblImageCaption.text = self.objNews.ImageCaption
            self.lblImageCredit.text = self.objNews.VideoCredit
            self.lblAuthor.text = self.objNews.AuthorName
            self.lblDate.text = self.objNews.NewsPublishDate
            self.lblUpdatedDate.text = self.objNews.UpdatedDate
            if(self.objNews.UpdatedDate.count > 0)
            {
                self.lblAuthorNameTop.constant = 16
                self.lblUpdatedDate.text = self.objNews.UpdatedDate
            }
            else
            {
                self.lblAuthorNameTop.constant = 24
                self.lblUpdatedDate.text = ""
            }
            
            self.setHeaderHight()
            
            if(self.objNews.AuthorName.count == 0)
            {
                self.imgAuthor.isHidden = true
                self.imgAuthourWidth.constant = 0
                self.lblAuthourLeading.constant = 0
                self.lblDateLeading.constant = 0
                self.lblUpdatedDateLeading.constant = 0
            }
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let bound = UIScreen.main.bounds
        
        if (bound.size.width > bound.size.height) {
            //self.imgNews.heightAnchor.constraint(equalTo: self.imgNews.widthAnchor, multiplier: 1.0/1.0).isActive = true
            
            self.imgNewsAspectRatio.constant =  bound.size.height;
           // self.imgVideoAspectRatio.constant = UIScreen.main.bounds.size.height;
            self.view.backgroundColor = UIColor.black
        } else {
            self.imgNewsAspectRatio.constant = bound.size.width/2;
           // self.imgVideoAspectRatio.constant = UIScreen.main.bounds.size.width/2;
            self.view.backgroundColor = UIColor.white
            //self.imgNews.heightAnchor.constraint(equalTo: self.imgNews.widthAnchor, multiplier: 2.0/1.0).isActive = true
        }
        //self.setHeaderHight()
    }
    
    func setHeaderHight()
    {
        
        self.tblVideosList.tableHeaderView = nil

        let header = self.tblHeaderView
        var frame: CGRect? = header?.frame
        frame?.size.width = self.tblVideosList.frame.size.width
        header?.frame = frame ?? CGRect.zero

        header?.setNeedsLayout()
        header?.layoutIfNeeded()

        let height: CGFloat? = header?.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize).height
        //let an_height = header?.systemLayoutSizeFitting(CGSize(width: self.tblVideosList.bounds.width, height: 0)).height

        var headerFrame: CGRect? = header?.frame
        headerFrame?.size.height = height! + CGFloat(self.TitleExtraPadding) //?? 0.0

        header?.frame = headerFrame ?? CGRect.zero

        self.tblVideosList.tableHeaderView = header

        
//        if let headerView = self.tblVideosList.tableHeaderView {
//
//            let height = headerView.systemLayoutSizeFitting(CGSize(width: self.tblVideosList.bounds.width, height: 0)).height
//            var headerFrame = headerView.frame
//
//            //Comparison necessary to avoid infinite loop
//            if height != headerFrame.size.height {
//                headerFrame.size.height = height
//                headerView.frame = headerFrame
//                self.tblVideosList.tableHeaderView = headerView
//            }
//        }
    }

    func playerViewDidBecomeReady(_ playerView: YTPlayerView) {
       // NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Playback started"), object: self, userInfo: nil)
        playerView.playVideo()
    }
    
    // MARK: - call service
    func getMoreVideos(isLoadMore : Bool)
    {
        var adv_ids = ""
        if(self.AdvIds.count > 0)
        {
            adv_ids = self.AdvIds.joined(separator: ",")
        }
        
        let param : [String : Any] = [GetVideoDetailsKey.keyVideoId : "\(self.NewsId)", GetVideoDetailsKey.keyPageNumber : "\(currentPage)", GetVideoDetailsKey.keyPageSize : GetVideoDetailsKey.keyPageSizeNumber, GetVideoDetailsKey.keyAdvertisemntIds : "\(adv_ids)"]
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.get_video_details_api, parameters: param)
        {
            (response) in
        
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    self.objNews = ClsNews.init(fromJson: response.result[MainResponseListingConstant.keyVideoDetails])!
                    if(self.currentPage == 1)
                    {
                        self.SetUpNewsData()
                        self.tblVideosList.isHidden = false
                    }
                    
                    let arResult : [ClsNews] = response.result[MainResponseListingConstant.keyVideoListing].arrayValue.compactMap(ClsNews.init)

                    self.MoreVideosList.append(contentsOf: arResult)
                    
                    if(self.currentPage == 1 && self.MoreVideosList.count > 0)
                    {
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
                    
                    self.TotalRecords = response.result[MainResponseCodeConstant.keyTotalRecords].intValue
                    self.tblVideosList.reloadData()
                    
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
                self.tblVideosList.finishInfiniteScroll()
            }
            
            if(self.isRefreshing)
            {
                self.view.isUserInteractionEnabled = true
                self.tabBarController?.tabBar.isUserInteractionEnabled = true
                self.tblVideosList.cr.endHeaderRefresh()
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
            let rowArray = self.MoreVideosList.enumerated().filter({$1.AdvertisementType == AdvertisementType.BannerAdv}).map({ $0.offset })
            var k = 0
            
            if(self.UserZoneBannerAdvsArray.count == 0)
            {
                self.MoreVideosList.filter({$0.AdvertisementType == AdvertisementType.BannerAdv}).forEach({
                    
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
                    self.MoreVideosList.filter({$0.AdvertisementType == AdvertisementType.BannerAdv}).forEach({
                        
                        $0.AdvertisementId = self.UserZoneBannerAdvsArray[self.CurrentUserZoneBannerAdvsCount].AdvertisementId
                        $0.AdvertisementURL = self.UserZoneBannerAdvsArray[self.CurrentUserZoneBannerAdvsCount].AdvertisementURL
                        $0.AdvertisementLink = self.UserZoneBannerAdvsArray[self.CurrentUserZoneBannerAdvsCount].AdvertisementLink
                        
                        IndexPathArray.append(IndexPath(row: rowArray[k], section: 0))
                        k = k + 1
                    })
                }
                else
                {
                    self.MoreVideosList.filter({$0.AdvertisementType == AdvertisementType.BannerAdv}).forEach({
                        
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
                self.tblVideosList.reloadRows(at: IndexPathArray, with: .none)
            }
        }
    }
    
    @objc func RedirectToAdv(_ sender: UIButton)
    {
        let urlString = self.MoreVideosList[sender.tag].AdvertisementLink
        
        if let url = URL(string: urlString!.ChangeSpacetoPer20()), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
    
    // MARK: - tableView methods
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 200.0
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return  UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.MoreVideosList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let objNews = self.MoreVideosList[indexPath.row]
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
            cell.video_length.isHidden = false
            cell.video_length.text = (objNews.VideoLength.count > 0) ? "\(objNews.VideoLength!)  " : "0:00  "
            cell.lblNewsTitle?.text = objNews.NewsHeading
            cell.lblNewsDate?.text = objNews.NewsPublishDate
            if(objNews.VideoThumbnailURL.count > 0)
            {
                cell.imgNews!.sd_setImage(with: URL(string: LoadImagesBaseUrls.keyArticleImageUrl + objNews.VideoThumbnailURL.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
            }
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        if(self.MoreVideosList[indexPath.row].IsAdvertisement == 1)
        {
        }
        else
        {
            let NewsDetailVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "VideoDetailsViewController") as! VideoDetailsViewController
            NewsDetailVC.HeaderTitle = "VIDEOS"
            NewsDetailVC.NewsId = self.MoreVideosList[indexPath.row].NewsId
            self.tabBarController?.tabBar.isHidden = true
            self.navigationController?.pushViewController(NewsDetailVC, animated: false)
        }
    }
    
    @IBAction func btnBack_Clicked(_ sender: Any) {
        self.navigationController?.popViewController(animated: false)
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
    
    @IBAction func btnBookmark_Clicked(_ sender: Any)
    {
        let bookmarkvc = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "BookmarkedListViewController") as! BookmarkedListViewController
        self.navigationController?.pushViewController(bookmarkvc, animated: false)
    }
  
    @IBAction func btnHome_Clicked(_ sender: Any) {
        AppDelegate.sharedDelegate().loadTabView()
    }
    
    @IBAction func ShareToSocialMedias(_ sender: Any)
    {
        let shareURL = (self.objNews.ArticleShareURL.count > 0) ? self.objNews.ArticleShareURL : "https://google.com"
        //            let text = "This is the text...."
        //            let image = UIImage(named: "Product")
        let myWebsite = NSURL(string:shareURL!.ChangeSpacetoPer20())
        let shareAll = [myWebsite]
        let activityViewController = UIActivityViewController(activityItems: shareAll as [Any], applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = self.view
        self.present(activityViewController, animated: true, completion: nil)
    }
    
    @objc func BookmarkStatusUpdated(notification : NSNotification)
    {
        if(notification.userInfo!["ArticleId"]! as? Int == self.objNews.NewsId)
        {
            if(notification.userInfo!["Status"]! as? Int == 0)
            {
                self.btnBookmark.isSelected = false
                self.objNews.NewsIsBookmarked = 0
            }
            else
            {
                self.btnBookmark.isSelected = true
                self.objNews.NewsIsBookmarked = 1
            }
        }
    }
    
    @IBAction func UpdateArticleBookmark(_ sender: UIButton)
    {
        let isBookmarked =  (self.objNews.NewsIsBookmarked == 1)
        CommonUtility.shared.setUserBookmarkStatus(news_id: self.objNews.NewsId, article_status: (isBookmarked) ? 0 : 1)
        {
            (response) in
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    if(isBookmarked)
                    {
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyUpdateBookmarkStatusNotification), object: nil, userInfo: ["ArticleId":  self.objNews.NewsId!, "Status" : 0])
                    }
                    else
                    {
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyUpdateBookmarkStatusNotification), object: nil, userInfo: ["ArticleId":  self.objNews.NewsId!, "Status" : 1])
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
    
    
    func Play_Video_Clicked()
    {
        
        if(self.objNews.VideoType == "video")
        {
            self.videoView.isHidden = false
            
            //        avpController.view.frame.size.height = self.videoView.frame.size.height
            //        avpController.view.frame.size.width = self.videoView.frame.size.width
            //        self.videoView.addSubview(avpController.view)
            
            if((player) != nil)
            {
                player.play()
            }
            
            var wd = UIScreen.main.bounds.size.width
            if #available(iOS 11.0, *) {
                let window = UIApplication.shared.keyWindow
                wd = (window?.safeAreaLayoutGuide.layoutFrame.size.width)!
            }
            
            avpController.view.frame = CGRect(x: 0, y: 0, width: wd, height: self.videoView.frame.size.height)
            self.addChild(avpController)
            self.videoView.addSubview(avpController.view)
            
            //        self.present(avpController, animated: true) {
            //            avpController.player!.play()
            //        }
        }
        else
        {
            //self.YouTubePlayerView.playVideo()
            self.YouTubePlayerView.isHidden = false
        }
        
        //self.imgNews.isHidden = true
        //self.btnPlayVideo.isHidden = true
        
    }

}
