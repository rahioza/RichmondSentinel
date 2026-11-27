//
//  NewsDetailsViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-05.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import AVFoundation
import AVKit
import AACarousel
import WebKit
import IQKeyboardManagerSwift

class NewsDetailsViewController: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource, UITextFieldDelegate, UICollectionViewDelegateFlowLayout, AACarouselDelegate,WKNavigationDelegate, WKUIDelegate {
   
    @IBOutlet weak var clLatestVideos: UICollectionView!
    @IBOutlet weak var clMoreStories: UICollectionView!
    @IBOutlet weak var cl_more_stories_height : NSLayoutConstraint!
    @IBOutlet weak var lbl_more_stories_height : NSLayoutConstraint!
    @IBOutlet weak var cl_latest_videos_height : NSLayoutConstraint!
    @IBOutlet weak var imgBottom: UIButton!
    @IBOutlet weak var imgSquare: UIButton!
    @IBOutlet weak var imgMiddle: UIButton!
    @IBOutlet weak var hgt_imgMiddle: NSLayoutConstraint!
    @IBOutlet weak var hgt_imgBottom: NSLayoutConstraint!
    @IBOutlet weak var lblDescription: UILabel!
    @IBOutlet weak var txtDescription: UITextView!
    @IBOutlet weak var txtDesc_height : NSLayoutConstraint!
    @IBOutlet weak var lblSummary: UILabel!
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
    @IBOutlet weak var sclScrollView: UIScrollView!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet weak var txt_desc : UITextView!
    @IBOutlet weak var lblUpdatedDate: UILabel!
    @IBOutlet weak var videoView: UIView!
    @IBOutlet weak var lblAuthorNameTop: NSLayoutConstraint!
    @IBOutlet weak var carouselView: AACarousel!
    @IBOutlet weak var lblCaption_height : NSLayoutConstraint!
    @IBOutlet weak var lblCredit_height : NSLayoutConstraint!
    @IBOutlet weak var vw_webContainer : UIView!
    @IBOutlet weak var vw_webContainer_height : NSLayoutConstraint!
    @IBOutlet weak var lblDate_width : NSLayoutConstraint!
    @IBOutlet weak var lblUpdatedDate_height : NSLayoutConstraint!
    @IBOutlet weak var iphone_ratio: NSLayoutConstraint!
    @IBOutlet weak var ipad_ratio: NSLayoutConstraint!
    
    var HeaderTitle = ""
    var MoreStoriesList : [ClsNews] = []
    var LatestVideosList : [ClsNews] = []
    var NewsId  = 0
    var objNews = ClsNews()
    var player : AVPlayer!
    let avpController = AVPlayerViewController()
    var CollectionCellSize = CGSize(width: 0, height: 0)
    var BannerAdvsArray : [ClsNews] = []
    var SquareAdvsArray : [ClsNews] = []
    var UserZoneBannerAdvsArray : [ClsNews] = []
    var UserZoneSquareAdvsArray : [ClsNews] = []
    var CurrentUserZoneBannerAdvsCount = 0
    var CurrentUserZoneSquareAdvsCount = 0
    var timer: Timer?
    var index_middle : Int = 0
    var index_bottom : Int = 0
    var index_square : Int = 0
    var ArticleSliderArray : [ClsArticleSlider] = []
    var webView = WKWebView()
    var observing = false
    var MyObservationContext = 0
    var StringTobeLoadedInHtml : String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.carouselView.delegate = self
        //self.carouselView.bottomViewHeight = 100
        //self.carouselView.bottomViewHeight = 30
        self.txtSearchbox.setUpTopSearchBoxAttributes()
        self.txtSearchbox.iq.addRightButton(
            target: self,
            configuration: IQBarButtonItemConfiguration(title: "Cancel", action: #selector(self.dismissKeyboard))
        )
        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        //self.view.backgroundColor = UIColor.ColorCodes.navigationbar
        
        self.clMoreStories.register(UINib.init(nibName: "MoreListClCell", bundle: nil), forCellWithReuseIdentifier: "MoreListClCell")
        
        self.clLatestVideos.register(UINib.init(nibName: "MoreListClCell", bundle: nil), forCellWithReuseIdentifier: "MoreListClCell")
        

        var fontSize : CGFloat = 17.0
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
            self.lblDate_width.constant = 125
            self.lblUpdatedDate_height.constant = 18
            fontSize = 22.0
            self.iphone_ratio.isActive = false
            self.ipad_ratio.isActive = true
        }
        else
        {
            self.lblDate_width.constant = 95
            self.lblUpdatedDate_height.constant = 13
            self.iphone_ratio.isActive = true
            self.ipad_ratio.isActive = false
        }
        
//        self.imgSquare.layoutIfNeeded()
        
        let preferences = WKPreferences()
        preferences.minimumFontSize = 24.0
        
        // Create a configuration for the preferences
        let configuration = WKWebViewConfiguration()
        configuration.preferences = preferences
        //UIScreen.main.bounds.size.width - 30
        webView = WKWebView(frame:  CGRect(x: 0, y: 0, width: self.vw_webContainer.frame.size.width, height: self.vw_webContainer.frame.size.height), configuration: WKWebViewConfiguration())
        
//        let bound = UIScreen.main.bounds
//
//        if(bound.size.width > bound.size.height)
//        {
//            if #available(iOS 11.0, *) {
//                  let window = UIApplication.shared.keyWindow
//                webView = WKWebView(frame:  CGRect(x: 0, y: 0, width: (window?.safeAreaLayoutGuide.layoutFrame.size.width)! - 30, height: self.vw_webContainer.frame.size.height), configuration: WKWebViewConfiguration())
//            }
//        }
        
        webView.navigationDelegate = self
        webView.scrollView.isScrollEnabled = false
        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.autoresizingMask = [.flexibleWidth]
        //.flexibleHeight
        self.vw_webContainer.addSubview(webView)
        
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
        self.sclScrollView.isHidden = true
        self.act_indicator.startAnimating()
        
        let bound = UIScreen.main.bounds
        if(bound.size.width > bound.size.height)
        {
            let wd = (UIScreen.main.bounds.size.height * 79 / 108)
            self.CollectionCellSize = CGSize(width: wd, height: (wd/2) + 65)
        }
        else
        {
            let wd = (UIScreen.main.bounds.size.width * 79 / 108)
            self.CollectionCellSize = CGSize(width: wd, height: (wd/2) + 65)
        }
        self.cl_more_stories_height.constant = 0
        self.lbl_more_stories_height.constant = 0
        
        //self.SetUpNewsData()
        self.CallNewsDetails()
        
        self.imgSquare.imageView?.contentMode = .scaleAspectFill
        self.imgMiddle.imageView?.contentMode = .scaleAspectFill
        self.imgBottom.imageView?.contentMode = .scaleAspectFill
        
        // Do any additional setup after loading the view.
    }
    
    override func viewDidLayoutSubviews()
    {
        let bound = UIScreen.main.bounds
        
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad" || bound.size.width > bound.size.height)
        {
            self.iphone_ratio.isActive = false
            self.ipad_ratio.isActive = true
        }
        else
        {
            self.iphone_ratio.isActive = true
            self.ipad_ratio.isActive = false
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
        if(self.objNews.NewsId != nil && self.objNews.ArticleType == TypeConstants.keyArticleTypeVideo && player != nil)
        {
            player.play()
        }
    }
    
    func stopTheVideo()
    {
        if(self.objNews.NewsId != nil && self.objNews.ArticleType == TypeConstants.keyArticleTypeVideo && player != nil )//&& player.timeControlStatus == .playing)
        {
            player.pause()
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
        if(self.timer != nil)
        {
            self.timer?.invalidate()
        }
        self.stopTheVideo()
    }
    
    // MARK: - carouselView methods
    
    //require method
    func downloadImages(_ url: String, _ index:Int) {
        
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
        print("current index is \(index)")
      
        if(self.ArticleSliderArray[index].MediaType == TypeConstants.keyImageType)
        {
            self.carouselView.VideoIndicatorView.isHidden = true
        }
        else
        {
            self.carouselView.VideoIndicatorView.isHidden = false
        }
        
        self.lblImageCaption.text = self.ArticleSliderArray[index].Caption
        self.lblImageCredit.text = self.ArticleSliderArray[index].Credit
        //self.carouselView.SubLabel.text = self.ArticleSliderArray[index].Credit
    }
    
    //optional method (interaction for touch image)
    func didSelectCarouselView(_ view:AACarousel ,_ index:Int) {
        
        if(self.ArticleSliderArray[index].MediaType == TypeConstants.keyImageType)
        {
        }
        else
        {
            let videoURL = URL(string: self.ArticleSliderArray[index].VideoURL.ChangeSpacetoPer20())
            let player = AVPlayer(url: videoURL!)
            let playerViewController = AVPlayerViewController()
            playerViewController.player = player
            self.present(playerViewController, animated: true) {
                playerViewController.player!.play()
            }
        }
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
    
    func FirstImageSet()
    {
        if(self.ArticleSliderArray[0].MediaType == TypeConstants.keyImageType)
        {
            self.carouselView.VideoIndicatorView.isHidden = true
        }
        else
        {
            self.carouselView.VideoIndicatorView.isHidden = false
        }
        //self.carouselView.SubLabel.text = self.ArticleSliderArray[0].Credit
        self.lblImageCaption.text = self.ArticleSliderArray[0].Caption
        self.lblImageCredit.text = self.ArticleSliderArray[0].Credit
    }
    
    func startAutoScroll() {
        //optional method
        carouselView.startScrollImageView()
    }
    
    func stopAutoScroll() {
        //optional method
        carouselView.stopScrollImageView()
    }
    
    func setUpArticleSlider()
    {
        //self.ArticleSliderArray.map({ $0.Caption })
        self.carouselView.setCarouselData(paths: self.ArticleSliderArray.map({ $0.URL}),  describedTitle: [], isAutoScroll: true, timer: 3.0, defaultImage: "defaultImage")
        //optional method
        self.carouselView.setCarouselOpaque(layer: false, describedTitle: false, pageIndicator: false)
        self.carouselView.setCarouselLayout(displayStyle: 0, pageIndicatorPositon: 2, pageIndicatorColor: UIColor.ColorCodes.SliderSelectedpageIndicator, describedTitleColor: UIColor.ColorCodes.SliderNewsTitle, layerColor: UIColor.clear)
    }
    
    deinit {
        stopObservingHeight()
    }
    
    func startObservingHeight() {
        let options = NSKeyValueObservingOptions([.new])
        webView.scrollView.addObserver(self, forKeyPath: "contentSize", options: options, context: &MyObservationContext)
        observing = true;
    }
    
    func stopObservingHeight() {
        if observing {
            webView.scrollView.removeObserver(self, forKeyPath: "contentSize", context: &MyObservationContext)
            observing = false
        }
    }
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        guard let keyPath = keyPath,
            let context = context else {
                super.observeValue(forKeyPath: nil, of: object, change: change, context: nil)
                return
        }
        switch (keyPath, context) {
        case("contentSize", &MyObservationContext):

            
//            let bound = UIScreen.main.bounds
//            webView.frame.size.width = bound.size.width - 30
//
//            if(bound.size.width > bound.size.height)
//            {
//                if #available(iOS 11.0, *) {
//                    let window = UIApplication.shared.keyWindow
//                    webView.frame.size.width = (window?.safeAreaLayoutGuide.layoutFrame.size.width)! - 30
//                }
//            }
//            print("In observation..........")
            webView.frame.size.height = webView.scrollView.contentSize.height
            vw_webContainer_height.constant = webView.scrollView.contentSize.height
            //webView.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width - 30, height: webView.scrollView.contentSize.height)
        default:
            super.observeValue(forKeyPath: keyPath, of: object, change: change, context: context)
        }
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
       
        //webView.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width - 30, height: webView.scrollView.contentSize.height)
//        let bound = UIScreen.main.bounds
//        webView.frame.size.width = bound.size.width - 30
//
//        if(bound.size.width > bound.size.height)
//        {
//            if #available(iOS 11.0, *) {
//                let window = UIApplication.shared.keyWindow
//                webView.frame.size.width = (window?.safeAreaLayoutGuide.layoutFrame.size.width)! - 30
//            }
//        }
        
//        webView.frame.size.height = webView.scrollView.contentSize.height
//        vw_webContainer_height.constant = webView.scrollView.contentSize.height
//        if (!observing) {
//            startObservingHeight()
//        }
        
        
        if webView.isLoading == false {
            webView.evaluateJavaScript("document.body.scrollHeight", completionHandler: { [weak self] (result, error) in
               //  DispatchQueue.main.async {
                    if let height = result as? CGFloat {
                        self!.webView.frame.size.height = height
                        self!.vw_webContainer_height.constant = height //self!.webView.scrollView.contentSize.height
                       // self?.sclScrollView.layoutIfNeeded()
                        //self?.sclScrollView.layoutSubviews()
                 //   }0
                }
            })
        }
    }
    
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
      //dispatch_async(dispatch_get_main_queue()) {
         DispatchQueue.main.async {
            self.webView.frame.size.height =  20
            self.vw_webContainer_height.constant = 20
            self.webView.loadHTMLString(self.StringTobeLoadedInHtml, baseURL: nil)
        }
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {}
        else
        {
            if(UIDevice.current.orientation.isLandscape)
            {
                self.iphone_ratio.isActive = false
                self.ipad_ratio.isActive = true
                if(index_square < self.SquareAdvsArray.count && self.SquareAdvsArray[index_square].TabAdvertisementURL.count > 0)
                {
                    self.imgSquare.sd_setImage(with:  URL(string: self.SquareAdvsArray[index_square].TabAdvertisementURL.ChangeSpacetoPer20()), for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
                }
            }
            else
            {
                self.iphone_ratio.isActive = true
                self.ipad_ratio.isActive = false
                if(index_square < self.SquareAdvsArray.count && self.SquareAdvsArray[index_square].AdvertisementURL.count > 0)
                {
                    self.imgSquare.sd_setImage(with:  URL(string: self.SquareAdvsArray[index_square].AdvertisementURL.ChangeSpacetoPer20()), for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
                }
            }
        }
    }

    func SetUpNewsData()
    {
        if(self.objNews.NewsId != nil)
        {
//            if(self.objNews.ArticleType == TypeConstants.keyArticleTypeImage)
//            {
//                self.imgNews.isHidden = false
//                self.imgNews.sd_setImage(with: URL(string: LoadImagesBaseUrls.keyArticleImageUrl + self.objNews.LandscapeImage)!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
//            }
//            else
//            {
//                self.videoView.isHidden = false
//                let url = URL(string:self.objNews.NewsVideoFile)
//                player = AVPlayer(url: url!)
//                avpController.player = player
//                player.play()
//                avpController.view.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width, height: self.videoView.frame.size.height)
//                self.addChild(avpController)
//                self.videoView.addSubview(avpController.view)
//            }
            
            self.imgAuthor.sd_setImage(with: URL(string: self.objNews.AuthorImage.ChangeSpacetoPer20()), placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
            self.imgAuthor.layer.borderColor = UIColor.lightGray.cgColor
            
            if(self.objNews.NewsSummary.count > 0 && self.objNews.NewsSummary != "-")
            {
                 self.lblSummary.text = self.objNews.NewsSummary
            }
            else
            {
                self.lblSummary.text = ""
            }
            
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
            
            if(self.SquareAdvsArray.count > 0)
            {
                self.index_square = 0
                
                let bound = UIScreen.main.bounds
                
                if(AppDelegate.sharedDelegate().CurrentDevice == "ipad" || bound.size.width > bound.size.height)
                {
                    if(self.SquareAdvsArray[index_square].TabAdvertisementURL.count > 0)
                    {
                        self.imgSquare.sd_setImage(with:  URL(string: self.SquareAdvsArray[index_square].TabAdvertisementURL.ChangeSpacetoPer20()), for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
                    }
                }
                else if(self.SquareAdvsArray[index_square].AdvertisementURL.count > 0)
                {
                    self.imgSquare.sd_setImage(with:  URL(string: self.SquareAdvsArray[index_square].AdvertisementURL.ChangeSpacetoPer20()), for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
                }
            }
            
            if(self.BannerAdvsArray.count > 1)
            {
                self.index_middle = 0
                self.imgMiddle.sd_setImage(with:  URL(string: self.BannerAdvsArray[0].AdvertisementURL.ChangeSpacetoPer20()), for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
                
                self.index_bottom = 1
                self.imgBottom.sd_setImage(with:  URL(string: self.BannerAdvsArray[1].AdvertisementURL.ChangeSpacetoPer20()), for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
            }
            
            self.timer = Timer.scheduledTimer(timeInterval: 4.0,
                                              target: self,
                                              selector: #selector(self.ChangeAds(timer:)),
                                              userInfo: nil,
                                              repeats: true)
            
            self.btnBookmark.isSelected = (self.objNews.NewsIsBookmarked == 1) ? true : false
            
            var htmlfontSize = "14px"
            var contentfontSize : CGFloat = 14.0
            if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
            {
                htmlfontSize = "20px"
                contentfontSize = 19.0
            }
            
            let paragraph = NSMutableParagraphStyle()
            paragraph.alignment = .justified
            paragraph.lineSpacing = 1
            paragraph.paragraphSpacing = 6.0
            paragraph.paragraphSpacingBefore = 6.0
            let attributes = [NSAttributedString.Key.foregroundColor: UIColor.ColorCodes.DataMainTitleColor,NSAttributedString.Key.font: CustomFont.getHelveticaRegularWithSize(size: contentfontSize), NSAttributedString.Key.paragraphStyle : paragraph]
            
            //display: block;width:100% !important;height:100% !important;
            //max-width:100% !important;
            //border: 0;height: 100% !important;left: 0;position: absolute; top: 0; width:100%;
            
            //position: absolute; width:100%; height:auto !important; min-height:100% !important; max-height:100% !important;
           // let htmlstyle = "<style type='text/css'>p{color:#333333;text-align:justify;font: 35px Helvetica !important;}iframe,blockquote{width:100% !important; height: 100% !important}img{display: block;width:100% !important;height:100% !important;}a{color:#1d68a7;}</style>"
            //@font-face{font-family: 'Helvetica';}
            let htmlstyle = "<meta name='viewport' content='width=device-width; initial-scale=1.0; maximum-scale=1.0;'><style type='text/css'>div{-webkit-text-size-adjust: 100%;}div{color:#333333;text-align:justify;font: \(htmlfontSize) Helvetica !important;}iframe,blockquote{font: \(htmlfontSize) Helvetica !important;}a{color:#1d68a7;}</style>"
            //
            //img{display: block;width:100% !important;height:100% !important;}
            //iframe{font: 35px Helvetica !important;}
//width:100% !important;
            let combinedData = self.objNews.NewsDescription + htmlstyle
                //"<iframe class='instagram-media instagram-media-rendered' id='instagram-embed-0' src='https://www.instagram.com/p/Bztw4mLhR_0/embed/captioned/?cr=1&amp;v=12&amp;wp=540&amp;rd=http%3A%2F%2Frichmondsentinel.localhost&amp;rp=%2Fedit-article%2F1467#%7B%22ci%22%3A0%2C%22os%22%3A508.74499999918044%7D' allowtransparency='true' allowfullscreen='true' frameborder='0' height='826' data-instgrm-payload-id='instagram-media-payload-0' scrolling='no' style='background: white; max-width: 540px; width: calc(100% - 2px); border-radius: 3px; border: 1px solid rgb(219, 219, 219); box-shadow: none; display: block; margin: 0px 0px 12px; min-width: 326px; padding: 0px;'></iframe> <script async='' src='//www.instagram.com/embed.js'></script>" + htmlstyle

                //.replacingOccurrences(of: "\n", with: "<br/>").trimmingCharacters(in: .newlines)
               // .replacingOccurrences(of: "\n", with: "<br/>")
            let data = combinedData.data(using: String.Encoding.unicode, allowLossyConversion: true)! // mind "!"
            let attrStr = try? NSMutableAttributedString( // do catch
                data: data,
                options: [NSAttributedString.DocumentReadingOptionKey.documentType: NSAttributedString.DocumentType.html],
                documentAttributes: nil)
            attrStr!.addAttributes(attributes, range: NSMakeRange(0, attrStr!.length))
            //self.lblDescription.attributedText = attrStr
            
             //self.txtDescription.attributedText = attrStr
            //
            //webView.loadHTMLString("<p class=\"MsoNormal\"><span lang=\"EN-US\">We all have our favourite\r\nrestaurants. They’re familiar, and we’ve gotten into the habit of sticking to\r\nthem.&nbsp;</span><span>But what about when you feel like\r\nswitching it up?&nbsp;</span><span>Here at the Richmond Sentinel, we\r\naim to help you out by giving you one less thing to worry about.&nbsp;</span><span>With so many local restaurants\r\nthat remain untapped treasures, it’s easy to try something new and delicious\r\nright here in Richmond.&nbsp;</span><span>This segment will present a\r\nrestaurant special for each day of the week for fresh ideas to mix up your\r\ndining routine.</span></p><p class=\"MsoNormal\"><font face=\"Calibri\">Monday - Legends Pub &amp; Restaurant: $11.75 pasta &amp; $14.50 baked pasta</font></p><p class=\"MsoNormal\"><font face=\"Calibri\">Tuesday - Boston Pizza: $8.99 create-your-own pasta &amp; $12.99 gourmet pasta&nbsp;</font></p><p class=\"MsoNormal\"><font face=\"Calibri\">Wednesday - Flying Beaver: 60¢ wings after 4:30 p.m.</font></p><p class=\"MsoNormal\"><font face=\"Calibri\">Thursday - Nandos (Central at Garden City location): $23.40 4-piece legs &amp; 2 sides</font></p><p class=\"MsoNormal\"><font face=\"Calibri\">Friday - The Grille @ Country Meadows: $15 ½ rack BBQ ribs + fries + coleslaw&nbsp;</font></p><p class=\"MsoNormal\"><font face=\"Calibri\">Saturday - The Canadian Brewhouse: $18.99 12 oz. rib eye + shrimp&nbsp;</font></p><p class=\"MsoNormal\"></p><p class=\"MsoNormal\"><font face=\"Calibri\">Sunday - Fogg N’ Suds: $7 wings with a purchase of a beverage</font></p><p class=\"MsoNormal\"><br></p> <script async=\"\" src=\"//www.instagram.com/embed.js\"></script>\r\n\r\n<iframe class=\"instagram-media instagram-media-rendered\" id=\"instagram-embed-0\" src=\"https://www.instagram.com/p/Bztw4mLhR_0/embed/captioned/?cr=1&amp;v=12&amp;wp=540&amp;rd=https%3A%2F%2Fwww.richmondsentinel.ca&amp;rp=%2Fedit-article%2F1715#%7B%22ci%22%3A0%2C%22os%22%3A1267.264999973122%7D\" allowtransparency=\"true\" allowfullscreen=\"true\" frameborder=\"0\" data-instgrm-payload-id=\"instagram-media-payload-0\" scrolling=\"no\"></iframe> <script async=\"\" src=\"//www.instagram.com/embed.js\"></script>" + htmlstyle, baseURL: nil)
            

            //            guard let encodedData = self.objNews.NewsDescription.data(using: .utf8) else {
            //                return
            //            }
            
//            let options_t: [NSAttributedString.DocumentReadingOptionKey: Any] = [
//                .documentType: NSAttributedString.DocumentType.html,
//                .characterEncoding: String.Encoding.utf8.rawValue
//            ]
//
//            guard let attributedString = try? NSAttributedString(data: data_t, options: options_t, documentAttributes: nil) else {
//                return
//            }
            
//            let decodedString = attributedString.string
            
            StringTobeLoadedInHtml = "<div>" + self.objNews.NewsDescription + "</div>" + htmlstyle
            self.webView.loadHTMLString(StringTobeLoadedInHtml, baseURL: nil)
            
            //self.lblDescription.text = self.objNews.NewsDescription
            
            self.lblTitle.text = self.objNews.NewsHeading
            self.lblAuthor.text = self.objNews.AuthorName
            self.lblDate.text = self.objNews.NewsPublishDate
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
            
            self.sclScrollView.isHidden = false
        }
        
    }
    
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        // let shouldLoad = shouldStartLoad(with: navigationAction.request) // check the url if necessary
        
        if navigationAction.navigationType == .linkActivated  {
            if let url = navigationAction.request.url,
                 UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
            } else {
                decisionHandler(.allow)
            }
        } else {
            decisionHandler(.allow)
        }
        
//        if navigationAction.targetFrame == nil {
//            // WKWebView ignores links that open in new window
//            webView.load(navigationAction.request)
//        }
//
//        // always pass a policy to the decisionHandler
//        decisionHandler(.allow )
    }
    
    @objc func ChangeAds(timer: Timer!) {
        // let info = timer.userInfo as Any
       // print("news details method called")
        let bound = UIScreen.main.bounds
        if(self.SquareAdvsArray.count > 0)
        {
            if(self.UserZoneSquareAdvsArray.count == 0)
            {
                self.index_square = Int(arc4random_uniform(UInt32(self.SquareAdvsArray.count)))
               
                if(AppDelegate.sharedDelegate().CurrentDevice == "ipad" || bound.size.width > bound.size.height)
                {
                    if(self.SquareAdvsArray[index_square].TabAdvertisementURL.count > 0)
                    {
                        self.imgSquare.sd_setImage(with:  URL(string: self.SquareAdvsArray[index_square].TabAdvertisementURL.ChangeSpacetoPer20()), for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
                    }
                }
                else if(self.SquareAdvsArray[index_square].AdvertisementURL.count > 0)
                {
                    self.imgSquare.sd_setImage(with:  URL(string: self.SquareAdvsArray[index_square].AdvertisementURL.ChangeSpacetoPer20()), for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
                }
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
                    if(AppDelegate.sharedDelegate().CurrentDevice == "ipad" || bound.size.width > bound.size.height)
                    {                    if(self.UserZoneSquareAdvsArray[self.CurrentUserZoneSquareAdvsCount].TabAdvertisementURL.count > 0)
                        {
                            self.imgSquare.sd_setImage(with:  URL(string: self.UserZoneSquareAdvsArray[self.CurrentUserZoneSquareAdvsCount].TabAdvertisementURL.ChangeSpacetoPer20()), for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
                        }
                    }
                    else if(self.UserZoneSquareAdvsArray[self.CurrentUserZoneSquareAdvsCount].AdvertisementURL.count > 0)
                    {
                        self.imgSquare.sd_setImage(with:  URL(string: self.UserZoneSquareAdvsArray[self.CurrentUserZoneSquareAdvsCount].AdvertisementURL.ChangeSpacetoPer20()), for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
                    }
                    
                    self.index_square = self.SquareAdvsArray.firstIndex(where: { $0.AdvertisementId ==  self.UserZoneSquareAdvsArray[self.CurrentUserZoneSquareAdvsCount].AdvertisementId})!
                    
                }
                else
                {
                    let onlyNormalAdvsArray = self.SquareAdvsArray.filter({ $0.isUserZoneAdv == 0})
                    
                    let index = Int(arc4random_uniform(UInt32(onlyNormalAdvsArray.count)))
                    if(AppDelegate.sharedDelegate().CurrentDevice == "ipad" || bound.size.width > bound.size.height)
                    {
                        if(onlyNormalAdvsArray[index].TabAdvertisementURL.count > 0)
                        {
                            self.imgSquare.sd_setImage(with:  URL(string: onlyNormalAdvsArray[index].TabAdvertisementURL.ChangeSpacetoPer20()), for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
                        }
                    }
                    else if(onlyNormalAdvsArray[index].AdvertisementURL.count > 0)
                    {
                        self.imgSquare.sd_setImage(with:  URL(string: onlyNormalAdvsArray[index].AdvertisementURL.ChangeSpacetoPer20()), for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
                    }
                    
                    self.index_square = self.SquareAdvsArray.firstIndex(where: { $0.AdvertisementId ==  onlyNormalAdvsArray[index].AdvertisementId})!
                    
                    self.CurrentUserZoneSquareAdvsCount = -1
                }
            }
        }
        
        if(self.BannerAdvsArray.count > 0)
        {
            if(self.UserZoneBannerAdvsArray.count == 0)
            {
                self.index_middle = Int(arc4random_uniform(UInt32(self.BannerAdvsArray.count)))
                self.imgMiddle.sd_setImage(with:  URL(string: self.BannerAdvsArray[index_middle].AdvertisementURL.ChangeSpacetoPer20()), for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
                
                if(self.BannerAdvsArray.count > 1)
                {
                    self.index_bottom = Int(arc4random_uniform(UInt32(self.BannerAdvsArray.count)))
                    self.imgBottom.sd_setImage(with:  URL(string: self.BannerAdvsArray[index_bottom].AdvertisementURL.ChangeSpacetoPer20()), for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
                }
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
                    self.imgMiddle.sd_setImage(with:  URL(string: self.UserZoneBannerAdvsArray[self.CurrentUserZoneBannerAdvsCount].AdvertisementURL.ChangeSpacetoPer20()), for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
                    self.index_middle = self.BannerAdvsArray.firstIndex(where: { $0.AdvertisementId ==  self.UserZoneBannerAdvsArray[self.CurrentUserZoneBannerAdvsCount].AdvertisementId})!
                    
                    self.imgBottom.sd_setImage(with:  URL(string: self.UserZoneBannerAdvsArray[self.CurrentUserZoneBannerAdvsCount].AdvertisementURL.ChangeSpacetoPer20()), for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
                    self.index_bottom = self.BannerAdvsArray.firstIndex(where: { $0.AdvertisementId ==  self.UserZoneBannerAdvsArray[self.CurrentUserZoneBannerAdvsCount].AdvertisementId})!
                    
                }
                else
                {
                    let onlyNormalAdvsArray = self.BannerAdvsArray.filter({ $0.isUserZoneAdv == 0})
                    
                    let index = Int(arc4random_uniform(UInt32(onlyNormalAdvsArray.count)))
                    self.imgMiddle.sd_setImage(with:  URL(string: onlyNormalAdvsArray[index].AdvertisementURL.ChangeSpacetoPer20()), for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
                    
                    self.index_middle = self.BannerAdvsArray.firstIndex(where: { $0.AdvertisementId ==  onlyNormalAdvsArray[index].AdvertisementId})!
                    
                    
                    let index_btm = Int(arc4random_uniform(UInt32(onlyNormalAdvsArray.count)))
                    self.imgBottom.sd_setImage(with:  URL(string: onlyNormalAdvsArray[index_btm].AdvertisementURL.ChangeSpacetoPer20()), for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
                    
                    self.index_bottom = self.BannerAdvsArray.firstIndex(where: { $0.AdvertisementId ==  onlyNormalAdvsArray[index_btm].AdvertisementId})!
                    
                    self.CurrentUserZoneBannerAdvsCount = -1
                }
            }
        }
    }
    
    
    // MARK: - fetch featured News
    func CallNewsDetails()
    {
        //, parameters: param
        //API.get_news_details_api
        //let param : [String : Any] = [GetNewsDetailsKey.keyNewsId : self.NewsId]
        NetworkUtilities.shared.makeGETRequest1(with: API.baseURL + API.get_news_details_api + "/\(self.NewsId)") { (response) in
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    self.objNews = ClsNews.init(fromJson: response.result[MainResponseListingConstant.keyNewsDetailsListing])!
                    self.BannerAdvsArray = response.result[MainResponseListingConstant.keyAdvertisementListing][AdvertisementType.BannerAdv].arrayValue.compactMap(ClsNews.init)
                    
                    self.SquareAdvsArray = response.result[MainResponseListingConstant.keyAdvertisementListing][AdvertisementType.SquareAdv].arrayValue.compactMap(ClsNews.init)
                    
                    if(self.BannerAdvsArray.count > 0)
                    {
                        self.UserZoneBannerAdvsArray = self.BannerAdvsArray.filter({ $0.isUserZoneAdv == 1})
                        self.hgt_imgMiddle.constant = (self.imgMiddle.frame.size.width * 69.0)/(320.0)
                        self.hgt_imgBottom.constant = (self.imgMiddle.frame.size.width * 69.0)/(320.0)
                    }
                    else
                    {
                        self.hgt_imgMiddle.constant = 0
                        self.hgt_imgBottom.constant = 0
                    }
                                        
                    if(self.SquareAdvsArray.count > 0)
                    {
                        self.UserZoneSquareAdvsArray = self.SquareAdvsArray.filter({ $0.isUserZoneAdv == 1})
                    }
                    
                    self.SetUpNewsData()
                    if(self.objNews.SliderImages.count > 0)
                    {
                        self.ArticleSliderArray =  self.objNews.SliderImages.compactMap(ClsArticleSlider.init)
                        self.setUpArticleSlider()
                    }
                    
                    if(self.ArticleSliderArray.count > self.objNews.LongestCreditIndex && self.ArticleSliderArray.count > self.objNews.LongestCaptionIndex)
                    {
                        self.lblCredit_height.constant = self.height(withConstrainedWidth: UIScreen.main.bounds.size.width - 30, font: self.lblImageCredit.font, strText: self.ArticleSliderArray[self.objNews.LongestCreditIndex].Credit!)
                        self.lblCaption_height.constant = self.height(withConstrainedWidth: UIScreen.main.bounds.size.width - 30, font: self.lblImageCaption.font, strText: self.ArticleSliderArray[self.objNews.LongestCaptionIndex].Caption)
                    }
                    
                    self.MoreStoriesList = response.result[MainResponseListingConstant.keyMoreStoriesListing].arrayValue.compactMap(ClsNews.init)
                    if(self.MoreStoriesList.count > 0)
                    {
                        self.lbl_more_stories_height.constant = 15
                        self.cl_more_stories_height.constant = self.CollectionCellSize.height
                        self.cl_latest_videos_height.constant = self.CollectionCellSize.height
                        self.clMoreStories.reloadData()
                    }
                    
                    self.LatestVideosList = response.result[MainResponseListingConstant.keyLatestVideosListing].arrayValue.compactMap(ClsNews.init)
                    self.clLatestVideos.reloadData()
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
        }
    }
    
    func height(withConstrainedWidth width: CGFloat, font: UIFont, strText : String) -> CGFloat {
        let constraintRect = CGSize(width: width, height: .greatestFiniteMagnitude)
        let boundingBox = strText.boundingRect(with: constraintRect, options: .usesLineFragmentOrigin, attributes: [NSAttributedString.Key.font: font], context: nil)
        
        return ceil(boundingBox.height)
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
    
    @IBAction func RedirectToAdv(_ sender: Any)
    {
        var urlString = ""
        if((sender as! UIButton).tag == 0)
        {
             urlString = self.BannerAdvsArray[index_middle].AdvertisementLink
        }
        else if((sender as! UIButton).tag == 1)
        {
             urlString = self.SquareAdvsArray[index_square].AdvertisementLink
        }
        else if((sender as! UIButton).tag == 2)
        {
             urlString = self.BannerAdvsArray[index_bottom].AdvertisementLink
        }
        
        if let url = URL(string: urlString.ChangeSpacetoPer20()), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
    
    // MARK: Collection methods
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int
    {
        if(collectionView == self.clMoreStories)
        {
            return MoreStoriesList.count
        }
        else
        {
            return LatestVideosList.count
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell
    {
        
         let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MoreListClCell", for: indexPath) as! MoreListClCell
        
        var objNews = ClsNews()
        if(collectionView == self.clMoreStories)
        {
            objNews = self.MoreStoriesList[indexPath.row]
            
            if(objNews.ArticleType == TypeConstants.keyArticleTypeImage)
            {
                cell.imgNews.sd_setImage(with: URL(string: LoadImagesBaseUrls.keyArticleImageUrl + objNews.LandscapeImage.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
                cell.video_length.isHidden = true
            }
            else
            {
                cell.video_length.isHidden = true
                //cell.video_length.text = (objNews.VideoLength.count > 0) ? "\(objNews.VideoLength!)  " : "0:00  "
                if(objNews.VideoThumbnailURL.count > 0)
                {
                    cell.imgNews.sd_setImage(with: URL(string: LoadImagesBaseUrls.keyArticleImageUrl + objNews.VideoThumbnailURL.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
                }
            }
        }
        else
        {
            objNews = self.LatestVideosList[indexPath.row]
            if(objNews.VideoThumbnailURL.count > 0)
            {
                cell.imgNews.sd_setImage(with: URL(string: LoadImagesBaseUrls.keyArticleImageUrl + objNews.VideoThumbnailURL.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
            }
            cell.video_length.text = (objNews.VideoLength.count > 0) ? "\(objNews.VideoLength!)  " : "0:00  "
            cell.video_length.isHidden = false
        }
        
        cell.lblTitle.text = objNews.NewsHeading
//        if(objNews.AuthorName.count > 0)
//        {
//            cell.lblSubTitle.text = "By \(objNews.AuthorName!)"
//            cell.lblDateLeading.constant = 10
//        }
//        else
//        {
            cell.lblSubTitle.text = ""
            cell.lblDateLeading.constant = 0
//        }
        cell.lblDate.text = objNews.NewsPublishDate
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath)
    {
        if(collectionView == self.clMoreStories)
        {
            let NewsDetailVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "NewsDetailsViewController") as! NewsDetailsViewController
            NewsDetailVC.HeaderTitle = "MORE STORIES"
            NewsDetailVC.NewsId = self.MoreStoriesList[indexPath.row].NewsId
            self.navigationController?.pushViewController(NewsDetailVC, animated: false)
        }
        else if(collectionView == self.clLatestVideos)
        {
            let NewsDetailVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "VideoDetailsViewController") as! VideoDetailsViewController
            NewsDetailVC.HeaderTitle = "LATEST VIDEOS"
            NewsDetailVC.NewsId = self.LatestVideosList[indexPath.row].NewsId
            self.navigationController?.pushViewController(NewsDetailVC, animated: false)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return self.CollectionCellSize
    }
    
    
    @IBAction func btnHome_Clicked(_ sender: Any) {
        AppDelegate.sharedDelegate().loadTabView()
    }
    
    @IBAction func ShareToSocialMedias(_ sender: Any)
    {
        let shareURL = (self.objNews.ArticleShareURL.count > 0) ? self.objNews.ArticleShareURL : "https://google.com"
        //            let text = "This is the text...."
        //            let image = UIImage(named: "Product")
        let myWebsite = NSURL(string: shareURL!.ChangeSpacetoPer20())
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
    
}
