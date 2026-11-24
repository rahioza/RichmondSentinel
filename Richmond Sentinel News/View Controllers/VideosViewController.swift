//
//  VideosViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-01-30.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import SDWebImage
import AVFoundation
import AVKit
//import youtube_ios_player_helper_swift
import CRRefresh
import IQKeyboardManagerSwift

class VideosViewController: UIViewController, UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate,YTPlayerViewDelegate, UIScrollViewDelegate {

    @IBOutlet weak var vw_navigation: UIView!
    @IBOutlet weak var txtSearchbox: UITextField!
    @IBOutlet weak var tblNews: UITableView!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    
    var NewsList = [ClsNews]()
    var currentPage = 1
    var TotalRecords = 0
    var visibleIndex = 0
    var AdvIds = [String]()
    var SquareAdvsArray : [ClsNews] = []
    var UserZoneSquareAdvsArray : [ClsNews] = []
    var CurrentUserZoneSquareAdvsCount = 0
    var timer: Timer?
    var alreadyAddedRows : [Int] = []
    var isFirstLoaded = false
    var currentPlayingIndex : Int = 0
    var alreadyLoadedIndexs = [Int]()
    var isRefreshing = false
    
    override func viewDidLoad()
    {
        super.viewDidLoad()
        
        self.txtSearchbox.setUpTopSearchBoxAttributes()
        self.txtSearchbox.iq.addRightButton(
            target: self,
            configuration: IQBarButtonItemConfiguration(title: "Cancel", action: #selector(self.dismissKeyboard))
        )
        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        //self.view.backgroundColor = UIColor.ColorCodes.navigationbar

        self.tblNews.register(UINib.init(nibName: "VideoNewsTblCell", bundle: nil), forCellReuseIdentifier: "VideoNewsTblCell")
        self.tblNews.register(UINib.init(nibName: "SquareAdvtTblCell", bundle: nil), forCellReuseIdentifier: "SquareAdvtTblCell")
        self.tblNews.register(UINib.init(nibName: "SquarePadAdvtTblCell", bundle: nil), forCellReuseIdentifier: "SquarePadAdvtTblCell")
        
        NotificationCenter.default.addObserver(self, selector: #selector(BookmarkStatusUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyUpdateBookmarkStatusNotification), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(appMovedToBackground), name: UIApplication.willResignActiveNotification, object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(appMovedToForeground), name: UIApplication.didBecomeActiveNotification, object: nil)
        
        self.tblNews.isHidden = true
        self.act_indicator.startAnimating()
        
        self.getVideosList(isLoadMore: false)
        self.SetUpPagination()
        self.SetUpRefresh()
        // Do any additional setup after loading the view.
    }
    
    func SetUpRefresh()
    {
        self.tblNews.cr.addHeadRefresh {
            
            self.currentPlayingIndex = 0
            //visibleIndex = 0
            //isFirstLoaded = false
            self.alreadyAddedRows = []
            self.alreadyLoadedIndexs = []
            
            self.currentPage = 1
            self.TotalRecords = 0
            self.AdvIds = []
            self.NewsList = []
            self.SquareAdvsArray = []
            self.UserZoneSquareAdvsArray = []
            self.CurrentUserZoneSquareAdvsCount = 0
            self.EndTimer()
            self.stopTheVideo()
            self.isRefreshing = true
            self.getVideosList(isLoadMore: false)
            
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
    
    func SetUpPagination()
    {
        self.tblNews.PaginationSetUp()
        
        // Add infinite scroll handler
        self.tblNews.addInfiniteScroll { [weak self] (tableView) -> Void in
            self!.currentPage = (self?.currentPage)! + 1
            self!.getVideosList(isLoadMore: true)
        }
        
        self.tblNews.setShouldShowInfiniteScrollHandler { [weak self] (tableView) -> Bool in
            // Only show up to 5 pages then prevent the infinite scroll
            return ((self?.NewsList.count)! - ((self?.AdvIds.count)!) < (self?.TotalRecords)!);
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
         self.tabBarController?.tabBar.isHidden = false
        if(self.timer != nil)
        {
            self.timer = Timer.scheduledTimer(timeInterval: 4.0,
                                              target: self,
                                              selector: #selector(self.ChangeAds(timer:)),
                                              userInfo: nil,
                                              repeats: true)
            self.CurrentUserZoneSquareAdvsCount = 0
        }
        //self.perform(#selector(playTheVideo), with: nil, afterDelay: 3)
        if(isFirstLoaded)
        {
            self.ChangeVideoPlayPause()
            
        }
        else
        {
            isFirstLoaded = true
        }
        
        self.playTheVideo()
    }
    
    @objc func playTheVideo()
    {
        if(self.NewsList.count > 0  && self.currentPlayingIndex < self.NewsList.count)
        {
            let idPath = IndexPath(row: self.currentPlayingIndex, section: 0)
            if let videoCell = self.tblNews.cellForRow(at: idPath) as? VideoNewsTblCell
            {
                 self.playVideoOnTheCell(cell: videoCell, indexPath: idPath)
            }
            
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        self.EndTimer()
        self.stopTheVideo()
    }
    
    func stopTheVideo()
    {
        if(self.NewsList.count > 0  && self.currentPlayingIndex < self.NewsList.count)
        {
            let idPath = IndexPath(row: self.currentPlayingIndex, section: 0)
            if let videoCell = self.tblNews.cellForRow(at: idPath) as? VideoNewsTblCell
            {
                self.stopPlayBack(cell : videoCell, indexPath : idPath)
            }
        }
    }
    
    func playerViewDidBecomeReady(_ playerView: YTPlayerView) {
        // NotificationCenter.default.post(name: NSNotification.Name(rawValue: "Playback started"), object: self, userInfo: nil)
       
        let navVC = self.tabBarController?.selectedViewController as! UINavigationController
        self.alreadyLoadedIndexs.append(playerView.tag)
        if(playerView.tag == self.currentPlayingIndex && navVC.viewControllers.last == self)
        {
            playerView.playVideo()
            if(AppDelegate.sharedDelegate().isvideoListingSoundOn == true)
            {
                playerView.unMute()
            }
            else
            {
                playerView.mute()
            }
        }
    }
    
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {}
        else
        {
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
    }
    
    @objc func RedirectToAdv(_ sender: UIButton)
    {
        let urlString = self.NewsList[sender.tag].AdvertisementLink
        
        if let url = URL(string: urlString!.ChangeSpacetoPer20()), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
    
    // MARK: - Table Methods
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 500
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.NewsList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let objNews = self.NewsList[indexPath.row]
        
        if(objNews.IsAdvertisement == 1 && objNews.AdvertisementType == AdvertisementType.SquareAdv)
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
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "VideoNewsTblCell", for: indexPath) as! VideoNewsTblCell
        cell.selectionStyle = .none
        cell.tag = indexPath.row
        cell.btnVideoView.tag = indexPath.row
        
        //cell.AddChildVCDelegate = (self as! AddChildVCProtocol) //  (self as! AddChildVCProtocol)
        self.addChild(cell.avpController)
        cell.YouTubePlayerView.tag = indexPath.row
        cell.imgNews.isHidden = false
        cell.videoView.isHidden = true
        cell.YouTubePlayerView.isHidden = true
        cell.video_length.text = (objNews.VideoLength.count > 0) ? "\(objNews.VideoLength!)  " : "0:00  "
        
        if(objNews.VideoThumbnailURL.count > 0)
        {
            cell.imgNews.sd_setImage(with: URL(string: LoadImagesBaseUrls.keyArticleImageUrl + objNews.VideoThumbnailURL.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
        }
        
        if(AppDelegate.sharedDelegate().isvideoListingSoundOn)
        {
            cell.btnSoundOnOff.isSelected = true
        }
        else
        {
            cell.btnSoundOnOff.isSelected = false
        }
        
        if(objNews.VideoType == "youtube")
        {
            //cell.YouTubePlayerView.isHidden = false
            //cell.videoView.isHidden = true
            cell.youTubeId = objNews.YouTubeId
            cell.videoPlayerItem = nil
            
            let playerVars:[String: Any] = [
                "controls" : "0",
                //"showinfo" : "0",
                "autoplay": "0",
                "rel": "0",
                "modestbranding": "0",
                "iv_load_policy" : "3",
                "fs": "0",
                "playsinline" : "1",
                "enablejsapi": "1",
                "origin": "https://" + (Bundle.main.bundleIdentifier ?? "app").lowercased()
            ]
            _ = cell.YouTubePlayerView.load(videoId: objNews.YouTubeId, playerVars: playerVars)
            cell.YouTubePlayerView.delegate = self as YTPlayerViewDelegate
//            let player = cell.YouTubePlayerView.value(forKey: "player") as! AVPlayer
//            player.isMuted = true
//            if(indexPath.row == visibleIndex)
//            {
//                cell.YouTubePlayerView.playVideo()
//            }
//            else
//            {
//                if(cell.YouTubePlayerView.playerState == .playing)
//                {
//                    cell.YouTubePlayerView.pauseVideo()
//                }
//            }
        }
        else
        {
            //cell.YouTubePlayerView.isHidden = true
            //cell.videoView.isHidden = false
            cell.youTubeId = ""
            if(objNews.NewsVideoFile.count > 0)
            {
                cell.videoPlayerItem = AVPlayerItem.init(url: URL.init(string: objNews.NewsVideoFile.ChangeSpacetoPer20())!)
            }
//            let url = URL(string:objNews.NewsVideoFile)
//            cell.player = AVPlayer(url: url!)
//            cell.avpController.player = cell.player
//
//            if(!alreadyAddedRows.contains(indexPath.row))
//            {
//                cell.avpController.view.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width, height: cell.videoView.frame.size.height)
//                self.addChild(cell.avpController)
//                cell.videoView.addSubview(cell.avpController.view)
//            }
//
//            if(indexPath.row == visibleIndex)
//            {
//                cell.player.play()
//            }
//            else
//            {
//                if(cell.player.timeControlStatus == .playing)
//                {
//                    cell.player.pause()
//                }
//            }
        }
        
        
        cell.lblNewsTitle.text = objNews.NewsHeading
        cell.lblAuthorName.text = objNews.AuthorName
//        if(objNews.AuthorName.count == 0)
//        {
//            cell.imgAuthorWidth.constant = 0
//            cell.lblAuthorLeadingToImage.constant = 0
//            cell.lblDateLeadingToAuthor.constant = 0
//        }
//        else
//        {
//            cell.imgAuthorWidth.constant = 30
//            cell.lblAuthorLeadingToImage.constant = 11
//            cell.lblDateLeadingToAuthor.constant = 7
//        }
        cell.lblNewsSummary.text = objNews.NewsSummary
        cell.lnlNewsDate.text = objNews.NewsPublishDate
        cell.imgAuthor.sd_setImage(with: URL(string: objNews.AuthorImage.ChangeSpacetoPer20()), placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
        cell.imgAuthor.layer.borderColor = UIColor.lightGray.cgColor
        cell.lblPhotoSource.text = objNews.VideoCredit
        
        cell.photoSourceHeight.constant = 0
        
        cell.btnBookMark.tag = indexPath.row
        cell.btnBookMark.isSelected = (objNews.NewsIsBookmarked == 1) ? true : false
        
        cell.btnSoundOnOff.tag = indexPath.row
        cell.btnShare.tag = indexPath.row
        cell.btnShare.addTarget(self, action: #selector(ShareToSocialMedias), for: .touchUpInside)
        cell.btnBookMark.addTarget(self, action: #selector(UpdateArticleBookmark), for: .touchUpInside)
        cell.btnVideoView.addTarget(self, action: #selector(RedirectToDetails), for: .touchUpInside)
        cell.btnSoundOnOff.addTarget(self, action: #selector(MakeSoundOnOff), for: .touchUpInside)
        
        if(indexPath.row + 1 < self.NewsList.count && self.NewsList[indexPath.row + 1].IsAdvertisement == 1)
        {
            cell.vw_seperator.isHidden = false
        }
        else
        {
            cell.vw_seperator.isHidden = true
        }
        
        if(!alreadyAddedRows.contains(indexPath.row))
        {
            alreadyAddedRows.append(indexPath.row)
        }
        return cell
    }
    
    func addThisViewControllerAsChild(playerViewController: AVPlayerViewController) {
        self.addChild(playerViewController);
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        if(self.NewsList[indexPath.row].IsAdvertisement == 1)
        {
        }
        else
        {
            let NewsDetailVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "VideoDetailsViewController") as! VideoDetailsViewController
            NewsDetailVC.HeaderTitle = "VIDEOS"
            NewsDetailVC.NewsId = self.NewsList[indexPath.row].NewsId
            self.tabBarController?.tabBar.isHidden = true
            self.navigationController?.pushViewController(NewsDetailVC, animated: false)
        }
    }
    
    @objc func startYtubeVideo(cell : VideoNewsTblCell)
    {
        if(alreadyLoadedIndexs.contains(cell.tag))
        {
            cell.startYouTubePlayback()
        }
        else
        {
            self.perform(#selector(startYtubeVideo), with: cell, afterDelay: 1)
        }
    }
    
    func playVideoOnTheCell(cell : VideoNewsTblCell, indexPath : IndexPath){
        if(self.NewsList[indexPath.row].VideoType == "youtube")
        {
            cell.imgNews.isHidden = true
            cell.videoView.isHidden = true
            cell.YouTubePlayerView.isHidden = false
            cell.startYouTubePlayback()
            //self.startYtubeVideo(cell : cell)
        }
        else
        {
            cell.startPlayback()
            cell.imgNews.isHidden = true
            cell.videoView.isHidden = false
            cell.YouTubePlayerView.isHidden = true
        }
        self.currentPlayingIndex = indexPath.row
    }
    
    func stopPlayBack(cell : VideoNewsTblCell, indexPath : IndexPath)
    {
        if(self.NewsList[indexPath.row].VideoType == "youtube")
        {
            cell.stopYouTubePlayback()
            cell.imgNews.isHidden = false
            cell.videoView.isHidden = true
            cell.YouTubePlayerView.isHidden = true
        }
        else
        {
            cell.stopPlayback()
            cell.imgNews.isHidden = false
            cell.videoView.isHidden = true
            cell.YouTubePlayerView.isHidden = true
        }
    }
    
    func tableView(_ tableView: UITableView, didEndDisplaying cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        print("end = \(indexPath)")

        if(self.NewsList.count > 0)
        {
            let objNews = self.NewsList[indexPath.row]

            if(objNews.IsAdvertisement != 1) // && objNews.VideoType != "youtube")
            {
                if let videoCell = cell as? VideoNewsTblCell {
                    if(objNews.VideoType == "youtube")
                    {
                        videoCell.stopYouTubePlayback()
                    }
                    else
                    {
                        videoCell.stopPlayback()
                    }
                }
            }
        }
    }
    
//    func scrollViewDidScroll(_ scrollView: UIScrollView) {
//        let indexPaths = self.tblNews.indexPathsForVisibleRows
//        var cells = [Any]()
//        for ip in indexPaths!{
//            if let videoCell = self.tblNews.cellForRow(at: ip) as? VideoNewsTblCell{
//                cells.append(videoCell)
//            }
//        }
    
//        let cellCount = cells.count
//        if cellCount == 0 {return}
//        if cellCount == 1{
//            if visibleIP != indexPaths?[0]{
//                visibleIP = indexPaths?[0]
//            }
//            if let videoCell = cells.last! as? VideoNewsTblCell{
//                self.playVideoOnTheCell(cell: videoCell, indexPath: (indexPaths?.last)!)
//            }
//        }
//        if cellCount >= 2 {
//            for i in 0..<cellCount{
//                let cellRect = self.tblNews.rectForRow(at: (indexPaths?[i])!)
//                let intersect = cellRect.intersection(self.tblNews.bounds)
//                let currentHeight = intersect.height
//                let cellHeight = (cells[i] as! VideoNewsTblCell).frame.size.height
//
//                if currentHeight > (cellHeight * 0.95){
//                    if visibleIP != indexPaths?[i]{
//                        visibleIP = indexPaths?[i]
//                        if let videoCell = cells[i] as? VideoNewsTblCell{
//
//                            if i == 1
//                            {
//                                self.playVideoOnTheCell(cell: videoCell, indexPath: (indexPaths?[i])!)
//                            }
//                            else
//                            {
//                                self.stopPlayBack(cell: videoCell, indexPath: (indexPaths?[i])!)
//                            }
//                        }
//                    }
//                }
//                else{
//                    if aboutToBecomeInvisibleCell != indexPaths?[i].row{
//                        aboutToBecomeInvisibleCell = (indexPaths?[i].row)!
//                        if let videoCell = cells[i] as? VideoNewsTblCell{
//                            self.stopPlayBack(cell: videoCell, indexPath: (indexPaths?[i])!)
//                        }
//                    }
//                }
//            }
//        }
//    }
    
    
    func ChangeVideoPlayPause()
    {
        var AlreadyPlaying = false
        for item in self.tblNews.indexPathsForVisibleRows!{
            if self.tblNews.bounds.contains(self.tblNews.rectForRow(at: item))
            {
                if let fullyVisibleCell = self.tblNews.cellForRow(at: item) as? VideoNewsTblCell
                {
                    if(!AlreadyPlaying)
                    {
                        AlreadyPlaying = true
                        self.playVideoOnTheCell(cell: fullyVisibleCell, indexPath: item)
                    }
                    else
                    {
                        self.stopPlayBack(cell: fullyVisibleCell, indexPath: item)
                    }
                }
            }
            else
            {
                if let notVisibleCell = self.tblNews.cellForRow(at: item) as? VideoNewsTblCell
                {
                    self.stopPlayBack(cell: notVisibleCell, indexPath: item)
                }
            }
        }
        if(!AlreadyPlaying)
        {
            for item in self.tblNews.indexPathsForVisibleRows!
            {
                if let videoCell = self.tblNews.cellForRow(at: item) as? VideoNewsTblCell
                {
                    self.playVideoOnTheCell(cell: videoCell, indexPath: item)
                    break;
                }
            }
        }
    }
    
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
       // if !scrollView.isDecelerating && !scrollView.isDragging {
                self.ChangeVideoPlayPause()
          //  self.checkAndSetPlayPause()
        //}
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        if !decelerate {
            self.ChangeVideoPlayPause()
            //self.checkAndSetPlayPause()
        }
    }

    //func scrollViewDidScroll(_ scrollView: UIScrollView) {
    func checkAndSetPlayPause()
    {
        let visiblecells = self.tblNews.visibleCells

        for i in 0..<visiblecells.count
        {
            let ipath = self.tblNews.indexPath(for: visiblecells[i])
            let cellRect = self.tblNews.rectForRow(at: ipath!)
            let completelyVisible = self.tblNews.bounds.contains(cellRect)
            if(completelyVisible)
            {
                //print("visble row at \(i) is \(ipath?.row)")
                visibleIndex = ipath!.row
                break;
            }
        }
        self.tblNews.reloadData()
    }

    @objc func dismissKeyboard()
    {
        self.txtSearchbox.text = ""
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
            let searchvc = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "SearchViewController") as! SearchViewController
            searchvc.SearchedText = self.txtSearchbox.text!
            self.txtSearchbox.text = ""
            self.tabBarController?.tabBar.isHidden = true
            self.navigationController?.pushViewController(searchvc, animated: false)
        }
    }
    
    @IBAction func btnSearch_Clicked(_ sender: Any)
    {
        self.MoveToSearchPage()
    }
    
    @IBAction func btnBookmark_Clicked(_ sender: Any)
    {
        let bookmarkvc = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "BookmarkedListViewController") as! BookmarkedListViewController
        self.tabBarController?.tabBar.isHidden = true
        self.navigationController?.pushViewController(bookmarkvc, animated: false)
    }
    

    @objc func BookmarkStatusUpdated(notification : NSNotification)
    {
        if(self.NewsList.map({ $0.NewsId}).contains(notification.userInfo!["ArticleId"]! as? Int))
        {
            let indx = self.NewsList.map({ $0.NewsId}).firstIndex(of: notification.userInfo!["ArticleId"]! as? Int)
            
            let CurrentCell = self.tblNews.cellForRow(at: IndexPath(row: indx!, section: 0)) as? VideoNewsTblCell
            
            if(CurrentCell != nil)
            {
                if(notification.userInfo!["Status"]! as? Int == 0)
                {
                    CurrentCell!.btnBookMark.isSelected = false
                    self.NewsList[indx!].NewsIsBookmarked = 0
                }
                else
                {
                    CurrentCell!.btnBookMark.isSelected = true
                    self.NewsList[indx!].NewsIsBookmarked = 1
                }
            }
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
                    let CurrentCell = self.tblNews.cellForRow(at: IndexPath(row: sender.tag, section: 0)) as! VideoNewsTblCell
                    
                    if(isBookmarked)
                    {
                        CurrentCell.btnBookMark.isSelected = false
                        self.NewsList[sender.tag].NewsIsBookmarked = 0
                    }
                    else
                    {
                        CurrentCell.btnBookMark.isSelected = true
                        self.NewsList[sender.tag].NewsIsBookmarked = 1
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
    
    @objc func MakeSoundOnOff(_ sender: UIButton)
    {
        AppDelegate.sharedDelegate().isvideoListingSoundOn = !AppDelegate.sharedDelegate().isvideoListingSoundOn
        
        
//        if let videoCell = self.tblNews.cellForRow(at: IndexPath(row: sender.tag, section: 0)) as? VideoNewsTblCell
//        {
        
            for item in self.tblNews.indexPathsForVisibleRows!
            {
                if let Vcell = self.tblNews.cellForRow(at: item) as? VideoNewsTblCell
                {
                    if(self.NewsList[item.row].VideoType == "youtube")
                    {
                        if(AppDelegate.sharedDelegate().isvideoListingSoundOn)
                        {
                            Vcell.UnMuteYouTubePlayer()
                        }
                        else
                        {
                            Vcell.MuteYouTubePlayer()
                        }
                    }
                    else
                    {
                        if(AppDelegate.sharedDelegate().isvideoListingSoundOn)
                        {
                            Vcell.UnMuteAvPlayer()
                        }
                        else
                        {
                            Vcell.MuteAvPlayer()
                        }
                    }
                    Vcell.btnSoundOnOff.isSelected = !Vcell.btnSoundOnOff.isSelected
                }
            }
  //      }
    }
    
    @objc func RedirectToDetails(_ sender: UIButton)
    {
        let NewsDetailVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "VideoDetailsViewController") as! VideoDetailsViewController
        NewsDetailVC.HeaderTitle = "VIDEOS"
        NewsDetailVC.NewsId = self.NewsList[sender.tag].NewsId
        self.tabBarController?.tabBar.isHidden = true
        self.navigationController?.pushViewController(NewsDetailVC, animated: false)
    }
    
    
    func getVideosList(isLoadMore : Bool)
    {
        var adv_ids = ""
        if(self.AdvIds.count > 0)
        {
            adv_ids = self.AdvIds.joined(separator: ",")
        }
        
        self.view.isUserInteractionEnabled = false
        self.tabBarController?.tabBar.isUserInteractionEnabled = false
        
        let param : [String : Any] = [GetVideosKey.keyPageNumber : "\(currentPage)", GetVideosKey.keyPageSize : GetVideosKey.keyPageSizeNumber, GetVideosKey.keyAdvertisemntIds : "\(adv_ids)"]
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.get_videos_list_api, parameters: param) { (response) in
            
            if(self.isRefreshing)
            {
                self.tblNews.reloadData()
            }
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    self.tblNews.isHidden = false
                    let currentCallResult = response.result[MainResponseListingConstant.keyVideoListing].arrayValue
                    self.NewsList.append(contentsOf : currentCallResult.compactMap(ClsNews.init))
                    
                    //print("listing for video url is \(self.NewsList.map({ $0.VideoThumbnailURL }))")
                    
//                    if(self.currentPage == 1 && self.NewsList.count > 0)
//                    {
//                        self.timer = Timer.scheduledTimer(timeInterval: 4.0,
//                                                          target: self,
//                                                          selector: #selector(self.ChangeAds(timer:)),
//                                                          userInfo: nil,
//                                                          repeats: true)
//
//                    }
                    
                    let arAds =  response.result[MainResponseListingConstant.keyAdvertisementIDs].arrayValue
                    if(arAds.count > 0)
                    {
                        self.AdvIds = arAds.map({$0.string!})
                    }
                    
                    self.SquareAdvsArray = response.result[MainResponseListingConstant.keyAdvertisementListing][AdvertisementType.SquareAdv].arrayValue.compactMap(ClsNews.init)
                    
                    if(self.SquareAdvsArray.count > 0)
                    {
                        self.UserZoneSquareAdvsArray = self.SquareAdvsArray.filter({ $0.isUserZoneAdv == 1})
                    }
                    
                    self.TotalRecords = response.result[MainResponseCodeConstant.keyTotalRecords].intValue

                    var IndexPathArray : [IndexPath] = []
                    let startIndex = (self.NewsList.count - currentCallResult.count)
                    
                    for k in startIndex ..< (startIndex + currentCallResult.count)
                    {
                        IndexPathArray.append(IndexPath(row: k, section: 0))
                    }
                    
//                    self.tblNews.reloadData()
                    
                    self.tblNews.beginUpdates()
                    self.tblNews.insertRows(at: IndexPathArray, with: .none)
                    self.tblNews.endUpdates()
                    
                    if(self.currentPage == 1 && self.NewsList.count > 0)
                    {
                        let idPath = IndexPath(row: 0, section: 0)
                        self.playVideoOnTheCell(cell: self.tblNews.cellForRow(at: idPath) as! VideoNewsTblCell, indexPath: idPath)
                        
                        self.timer = Timer.scheduledTimer(timeInterval: 4.0,                                                              target: self,
                                                          selector: #selector(self.ChangeAds(timer:)),
                                                          userInfo: nil,
                                                                                  repeats: true)
                        self.CurrentUserZoneSquareAdvsCount = 0
                    }
                    
                    if(self.currentPage != 1)
                    {
                        self.ChangeVideoPlayPause()
                    }
                    
//                    if(self.TotalRecords == 0)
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
                self.tblNews.cr.endHeaderRefresh()
                self.isRefreshing = false
            }
            
            self.view.isUserInteractionEnabled = true
            self.tabBarController?.tabBar.isUserInteractionEnabled = true
        }
    }

}
