//
//  EventDetailsViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-07.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class EventDetailsViewController: UIViewController, UITextFieldDelegate, UIScrollViewDelegate, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout
{
    @IBOutlet weak var lblHeaderTitle: UILabel!
    @IBOutlet weak var vw_navigation: UIView!
    @IBOutlet weak var txtSearchbox: UITextField!
    @IBOutlet weak var btnSearch: UIButton!
    @IBOutlet weak var lblEventTitle: UILabel!
    @IBOutlet weak var lblEventDate: UILabel!
    @IBOutlet weak var lblCategoryName: UILabel!
    
    @IBOutlet weak var lblVenuePhoneNumber: UILabel!
    @IBOutlet weak var lblVenueName: UILabel!
    @IBOutlet weak var lblVenueAddress: UILabel!
    @IBOutlet weak var lblOrganizerName: UILabel!
    @IBOutlet weak var lblOrganizerPhoneNumber: UILabel!
    @IBOutlet weak var lblOrganizerEmail: UILabel!
    @IBOutlet weak var lblOrganizerWebsite: UILabel!
    @IBOutlet weak var imgBanner: UIImageView!
    @IBOutlet weak var imgAdv: UIButton!
    @IBOutlet weak var sclScrollView: UIScrollView!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet weak var lblEventDescription: UILabel!
    @IBOutlet weak var lblEventFee: UILabel!
    @IBOutlet weak var btnTicketURL: UIButton!
    @IBOutlet weak var cns_TicketURLHeight: NSLayoutConstraint!
    @IBOutlet weak var vw_container: UIView!
    @IBOutlet weak var cns_TicketURLBottom: NSLayoutConstraint!
    @IBOutlet weak var cns_btmToSuperview: NSLayoutConstraint!
    @IBOutlet weak var lblEventTime: UILabel!
    @IBOutlet weak var clCoupons: UICollectionView!
    @IBOutlet weak var lblBusinessName: UILabel!
    @IBOutlet weak var lblCategories: UILabel!
    @IBOutlet weak var img_logo: UIImageView!
    @IBOutlet weak var clRelatedStories: UICollectionView!
    @IBOutlet weak var cl_related_articles_height : NSLayoutConstraint!
    @IBOutlet weak var cl_coupons_height : NSLayoutConstraint!
    @IBOutlet weak var lbl_coupons_title : UILabel!
    @IBOutlet weak var lbl_related_stories_title : UILabel!
    @IBOutlet weak var lbl_related_articles_top : NSLayoutConstraint!
    @IBOutlet weak var lbl_coupon_top : NSLayoutConstraint!

    var objEventDetail  = clsEvent.init()
    var CouponCategory = ""
    var EventId = 0
    var BannerAdvsArray : [ClsNews] = []
    var UserZoneBannerAdvsArray : [ClsNews] = []
    var CurrentUserZoneBannerAdvsCount = 0
    var timer: Timer?
    var index_middle : Int = 0
    var arCoupons : [ClsCoupon] = []
    var CouponCellSize = CGSize(width: 0, height: 0)
    var CollectionCellSize = CGSize(width: 0, height: 0)
    var arRelatedStories : [ClsNews] = []
    let bound = UIScreen.main.bounds
    var cnst = 192
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.img_logo.layer.borderWidth = 1
        self.img_logo.layer.borderColor = UIColor.ColorCodes.NewsSeperator.cgColor
        self.img_logo.layer.cornerRadius = 7
        
        self.sclScrollView.isHidden = true
        self.act_indicator.startAnimating()
//        self.setHeaderTitle()
        self.getEventDetails()
        self.txtSearchbox.setUpTopSearchBoxAttributes()
        self.txtSearchbox.addRightButtonOnKeyboardWithText("Cancel", target: self, action: #selector(self.dismissKeyboard), titleText: "")
        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        //self.view.backgroundColor = UIColor.ColorCodes.navigationbar
       // self.setUpEventDetails()
        
        //self.vw_container.layer.cornerRadius = 10
        
        self.clCoupons.register(UINib.init(nibName: "CouponListClCell", bundle: nil), forCellWithReuseIdentifier: "CouponListClCell")
        self.clRelatedStories.register(UINib.init(nibName: "MoreListClCell", bundle: nil), forCellWithReuseIdentifier: "MoreListClCell")
        
       
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
            self.btnTicketURL.layer.cornerRadius =  5
            self.cns_TicketURLHeight.constant = 40
            self.cnst = 210
        }
        else
        {
            self.btnTicketURL.layer.cornerRadius = 5
            self.cns_TicketURLHeight.constant = 32
        }
        
        var wd = CGFloat(0)
        if(self.bound.size.width > self.bound.size.height)
        {
            wd = (self.bound.size.height * 79 / 108)
          
        }
        else
        {
            wd = (self.bound.size.width * 79 / 108)
        }
        
        self.CollectionCellSize = CGSize(width: wd, height: (wd/2) + 65)
        self.CouponCellSize = CGSize(width: wd, height: wd + CGFloat(self.cnst))
        
        self.cl_coupons_height.constant = 0
        self.cl_related_articles_height.constant = 0
        
        // Do any additional setup after loading the view.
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
        if(self.timer != nil)
        {
            self.timer?.invalidate()
        }
    }
    
    func setHeaderTitle()
    {
        var fontSize : CGFloat = 17.0
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
            fontSize = 22.0
        }
        
        let HeaderTitle = "COUPON ZONE > \(self.CouponCategory.uppercased())"
        let attrText = NSMutableAttributedString(string: HeaderTitle, attributes: [NSAttributedString.Key.font :CustomFont.getHelveticaBoldWithSize(size: fontSize)])
        
        if(HeaderTitle.contains(">"))
        {
            attrText.addAttribute(NSAttributedString.Key.font, value: CustomFont.getHelveticaRegularWithSize(size: fontSize), range: NSRange(location: (HeaderTitle.firstIndex(of: ">")?.utf16Offset(in:">"))! + 1, length: HeaderTitle.count - (HeaderTitle.firstIndex(of: ">")?.utf16Offset(in:">"))! - 1))
        }
        
        self.lblHeaderTitle.attributedText = attrText
    }
    
    func setUpEventDetails() {
        
        if(self.objEventDetail.Id != nil)
        {
            self.lblEventTitle.text = self.objEventDetail.Name.uppercased()
            self.lblEventDate.text = self.objEventDetail.EventDateTime
            self.lblEventTime.text = self.objEventDetail.EventTime
            self.lblCategoryName.text = self.objEventDetail.CategoryName
//            self.lblBusinessName.text = self.objEventDetail.BusinessName
//            self.lblCategories.text = self.objEventDetail.BusinessCategory
//
//            if(self.objEventDetail.BusinessURL.count > 0)
//            {
//                self.img_logo!.sd_setImage(with: URL(string: self.objEventDetail.BusinessURL.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
//            }
//            else
//            {
//                self.img_logo.isHidden = true
//            }
            
            let htmlstyle = ""
            //<style type='text/css'>p{text-align:justify} span{text-align:justify}</style>"
             //, NSAttributedString.Key.paragraphStyle : paragraph
            
            var attrFontSize : CGFloat = 14.0
            if(UIDevice.current.userInterfaceIdiom  == .pad)
            {
                attrFontSize = 19.0
            }
            
            let paragraph = NSMutableParagraphStyle()
            paragraph.alignment = .justified
            paragraph.lineSpacing = 1
            paragraph.paragraphSpacing = 6.0
            paragraph.paragraphSpacingBefore = 6.0
            let attributes = [NSAttributedString.Key.foregroundColor: UIColor.ColorCodes.MorePageCategoryColor,NSAttributedString.Key.font: CustomFont.getHelveticaRegularWithSize(size: attrFontSize), NSAttributedString.Key.paragraphStyle : paragraph]
            
            let combinedData = htmlstyle + self.objEventDetail.Description
            let data = combinedData.data(using: String.Encoding.unicode, allowLossyConversion: true)! // mind "!"
            let attrStr = try? NSMutableAttributedString( // do catch
                data: data,
                options: [NSAttributedString.DocumentReadingOptionKey.documentType: NSAttributedString.DocumentType.html],
                documentAttributes: nil)
            attrStr!.addAttributes(attributes, range: NSMakeRange(0, attrStr!.length))
            self.lblEventDescription.attributedText = attrStr
           // self.lblOfferDetails.text = self.objEventDetail.Highlights
            
            self.lblVenueName.text = self.objEventDetail.Venue
            self.lblVenueAddress.text = self.objEventDetail.VenueAddress
            self.lblVenuePhoneNumber.text = self.objEventDetail.VenuePhone
            self.lblOrganizerName.text = self.objEventDetail.OrganizerName
            self.lblOrganizerEmail.text = self.objEventDetail.OrganizerEmail
            self.lblOrganizerPhoneNumber.text = self.objEventDetail.OrganizerPhone
            self.lblOrganizerWebsite.text = self.objEventDetail.OrganizerWebsite
            
            let cst = self.objEventDetail.Cost
            self.lblEventFee.text = (cst!.count > 0) ? "$ \(cst!)" : self.objEventDetail.Price
            if(self.objEventDetail.BookingLink.count == 0)
            {
                self.cns_TicketURLHeight.constant = 0
                self.cns_TicketURLBottom.constant = 5
                self.btnTicketURL.isHidden = true
            }
            else
            {
                self.btnTicketURL.setTitle("\(self.objEventDetail.LinkText!)", for: .normal)
            }
            
            if(self.objEventDetail.BannerImage.count > 0)
            {
                self.imgBanner.sd_setImage(with: URL(string: self.objEventDetail.BannerImage.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
            }
            
            if(self.BannerAdvsArray.count > 0)
            {
                   self.index_middle = 0
                   self.imgAdv.sd_setImage(with:  URL(string: self.BannerAdvsArray[0].AdvertisementURL.ChangeSpacetoPer20()), for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
            }
           
           self.timer = Timer.scheduledTimer(timeInterval: 4.0,
                                             target: self,
                                             selector: #selector(self.ChangeAds(timer:)),
                                             userInfo: nil,
                                             repeats: true)
            
                      
            self.sclScrollView.isHidden = false
            self.vw_container.isHidden = false
            
            DispatchQueue.main.async
            {
                self.cns_btmToSuperview.constant = self.vw_container.frame.size.height
            }
        }
    }
    
    @IBAction func RedirectToAdv(_ sender: Any)
    {
        if let url = URL(string: self.BannerAdvsArray[index_middle].AdvertisementLink.ChangeSpacetoPer20()), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
    
    @IBAction func btnBack_Clicked(_ sender: Any)
    {
        self.navigationController?.popViewController(animated: false)
    }
    
    @IBAction func btnHome_Clicked(_ sender: Any) {
        AppDelegate.sharedDelegate().loadTabView()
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
    
    @IBAction func ShareToSocialMedias(_ sender: Any)
    {
        let shareURL = (self.objEventDetail.ShareLink.count > 0) ? self.objEventDetail.ShareLink : "https://google.com"
        let myWebsite = NSURL(string: shareURL!.ChangeSpacetoPer20())
        let shareAll = [myWebsite]
        let activityViewController = UIActivityViewController(activityItems: shareAll as [Any], applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = self.view
        self.present(activityViewController, animated: true, completion: nil)
    }
    
    @IBAction func btnURL_Clicked(_ sender: Any)
    {
        if(self.objEventDetail.BookingLink.count > 0)
        {
            if let url = URL(string: self.objEventDetail.BookingLink.ChangeSpacetoPer20()), UIApplication.shared.canOpenURL(url) {
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
                }
        }
    }
    
    @IBAction func btnCall_Clicked(_ sender: Any)
    {
//        if let url = URL(string: "tel://\(self.objEventDetail.CompanyPhone)"), UIApplication.shared.canOpenURL(url) {
//            UIApplication.shared.open(url, options: [:], completionHandler: nil)
//        }
    }
 
    @IBAction func btnGetDirections_Clicked(_ sender: Any)
    {
//        let source = MKMapItem(placemark: MKPlacemark(coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lng)))
//        source.name = "Source"
    }
    
    @objc func ChangeAds(timer: Timer!)
    {
        // let info = timer.userInfo as Any
       // print("news details method called")
      
        if(self.BannerAdvsArray.count > 0)
        {
            if(self.UserZoneBannerAdvsArray.count == 0)
            {
                self.index_middle = Int(arc4random_uniform(UInt32(self.BannerAdvsArray.count)))
                self.imgAdv.sd_setImage(with:  URL(string: self.BannerAdvsArray[index_middle].AdvertisementURL.ChangeSpacetoPer20()), for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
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
                    self.imgAdv.sd_setImage(with:  URL(string: self.UserZoneBannerAdvsArray[self.CurrentUserZoneBannerAdvsCount].AdvertisementURL.ChangeSpacetoPer20()), for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
                    self.index_middle = self.BannerAdvsArray.firstIndex(where: { $0.AdvertisementId ==  self.UserZoneBannerAdvsArray[self.CurrentUserZoneBannerAdvsCount].AdvertisementId})!
                    
                }
                else
                {
                    let onlyNormalAdvsArray = self.BannerAdvsArray.filter({ $0.isUserZoneAdv == 0})
                    
                    let index = Int(arc4random_uniform(UInt32(onlyNormalAdvsArray.count)))
                    self.imgAdv.sd_setImage(with:  URL(string: onlyNormalAdvsArray[index].AdvertisementURL.ChangeSpacetoPer20()), for: .normal, placeholderImage: nil, options: .refreshCached, completed: nil)
                    
                    self.index_middle = self.BannerAdvsArray.firstIndex(where: { $0.AdvertisementId ==  onlyNormalAdvsArray[index].AdvertisementId})!
                    self.CurrentUserZoneBannerAdvsCount = -1
                }
            }
        }
    }
    
    // MARK: - call service
    func getEventDetails()
    {
        let params : [String : Any] = [GetEventDetailsKey.keyEventId : self.EventId]
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.get_event_details, parameters: params)
        {
            (response) in
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                   self.objEventDetail = clsEvent.init(fromJson: response.result[MainResponseListingConstant.keyEventDetails])!
                    
                   self.BannerAdvsArray = response.result[MainResponseListingConstant.keyAdvertisementListing][AdvertisementType.BannerAdv].arrayValue.compactMap(ClsNews.init)

                   if(self.BannerAdvsArray.count > 0)
                   {
                        self.UserZoneBannerAdvsArray = self.BannerAdvsArray.filter({ $0.isUserZoneAdv == 1})
                   }
                    
                   self.setUpEventDetails()
                   
                   var wd = CGFloat(0)
                   if(self.bound.size.width > self.bound.size.height)
                   {
                       wd = self.bound.size.width - 30 //(self.bound.size.height * 79 / 108)
                   }
                   else
                   {
                       wd = self.bound.size.width - 30 //(self.bound.size.width * 79 / 108)
                   }
                    
                  // self.arCoupons = response.result[MainResponseListingConstant.keyCouponsListing].arrayValue.compactMap(ClsCoupon.init)
                    
                    if(self.arCoupons.count > 0)
                    {
                        if(self.arCoupons.count == 1)
                        {
                            self.CouponCellSize = CGSize(width: wd, height: wd + CGFloat(self.cnst))
                        }
                        self.lbl_coupon_top.constant = 15
                        self.cl_coupons_height.constant = self.CouponCellSize.height
                        self.clCoupons.reloadData()
                    }
                    else
                    {
                        self.lbl_coupons_title.text = ""
                        self.lbl_coupon_top.constant = -31
                    }

                    
                   self.arRelatedStories = response.result[MainResponseListingConstant.keyLatestArticlesListing].arrayValue.compactMap(ClsNews.init)
                
                   if(self.arRelatedStories.count > 0)
                   {
                       if(self.arRelatedStories.count == 1)
                       {
                           self.CollectionCellSize = CGSize(width: wd, height: (wd/2) + 65)
                       }
                    
                       self.cl_related_articles_height.constant = self.CollectionCellSize.height
                       self.lbl_related_articles_top.constant = 15
                       self.clRelatedStories.reloadData()
                   }
                   else
                   {
                       self.lbl_related_stories_title.text = ""
                       self.lbl_related_articles_top.constant = -31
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
        }
    }
    
//    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
//        self.vw_container.isHidden = false
//    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize
    {
       if(collectionView == self.clCoupons)
       {
          return self.CouponCellSize
       }
       else
       {
          return self.CollectionCellSize
       }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath)
    {
        if(collectionView == self.clCoupons)
        {
            let CouponDetailVC = StoryBoardConstant.COUPON_STORYBOARD.instantiateViewController(withIdentifier: "CouponDetailsViewController") as! CouponDetailsViewController
            //CouponDetailVC.objCouponDetail = self.CouponList[indexPath.row]
            CouponDetailVC.CouponId = self.arCoupons[indexPath.row].CouponId
            CouponDetailVC.CouponCategory = ""
            self.tabBarController?.tabBar.isHidden = true
            self.navigationController?.pushViewController(CouponDetailVC, animated: false)
        }
        else if(collectionView == self.clRelatedStories)
        {
            let NewsDetailVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "NewsDetailsViewController") as! NewsDetailsViewController
            NewsDetailVC.HeaderTitle = "TOP STORIES"
            NewsDetailVC.NewsId = self.arRelatedStories[indexPath.row].NewsId
            self.navigationController?.pushViewController(NewsDetailVC, animated: false)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell
    {
        if(collectionView == self.clCoupons)
        {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CouponListClCell", for: indexPath) as! CouponListClCell
            
            let objCoupon = self.arCoupons[indexPath.row]
                   
            cell.lblCoupontitle?.text = objCoupon.CouponHeading.uppercased()
            cell.lblCouponSubtitle?.text = objCoupon.CouponName
           
            let attributeString: NSMutableAttributedString =  NSMutableAttributedString(string:  objCoupon.OriginalPrice)
            attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 2, range: NSMakeRange(0, attributeString.length))
            cell.lblOriginalPrice?.attributedText = attributeString
            cell.lblListedPrice?.text = objCoupon.DiscountPrice
           
            cell.btnOffText.setTitle(objCoupon.OfferDetails, for: .normal)
           
            cell.imgCoupon.sd_setImage(with: URL(string: LoadImagesBaseUrls.keyCouponImageUrl + objCoupon.ThumbnailImage.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
                              
             return cell
        }
        else
        {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MoreListClCell", for: indexPath) as! MoreListClCell
            cell.video_length.isHidden = true
            let objNews = self.arRelatedStories[indexPath.row]

            if(objNews.ArticleType == TypeConstants.keyArticleTypeImage)
            {
                cell.imgNews.sd_setImage(with: URL(string: LoadImagesBaseUrls.keyArticleImageUrl + objNews.LandscapeImage.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
            }
            else
            {
                //cell.video_length.text = (objNews.VideoLength.count > 0) ? "\(objNews.VideoLength!)  " : "0:00  "
                if(objNews.VideoThumbnailURL.count > 0)
                {
                    cell.imgNews.sd_setImage(with: URL(string: LoadImagesBaseUrls.keyArticleImageUrl + objNews.VideoThumbnailURL.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
                }
            }
            
            cell.lblTitle.text = objNews.NewsHeading
            cell.lblSubTitle.text = ""
            cell.lblDateLeading.constant = 0
            cell.lblDate.text = objNews.NewsPublishDate
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int
    {
        if(collectionView == self.clCoupons)
        {
            return arCoupons.count
        }
        else
        {
            return arRelatedStories.count
        }
    }
}
