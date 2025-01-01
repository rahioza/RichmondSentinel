//
//  StoreDetailsViewController.swift
//  Richmond Sentinel News
//
//  Created by Intelli on 2020-11-18.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit
import MapKit
import Kingfisher
import AACarousel

class StoreDetailsViewController: UIViewController, UITextFieldDelegate, UITableViewDataSource, UITableViewDelegate, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, AACarouselDelegate {
    
    @IBOutlet weak var vw_navigation: UIView!
    @IBOutlet weak var txtSearchbox: UITextField!
    @IBOutlet weak var btnSearch: UIButton!

    @IBOutlet weak var tblHours : UITableView!
    @IBOutlet weak var mapView : MKMapView!

    @IBOutlet weak var lbldistance: UILabel!
    @IBOutlet weak var lblBusinessName: UILabel!
    @IBOutlet weak var lblCategories: UILabel!
    @IBOutlet weak var lblWebsite: UILabel!
    @IBOutlet weak var lblAddress: UILabel!
    @IBOutlet weak var lblPhoneNumber: UILabel!
    @IBOutlet weak var lblCompanyDetails: UILabel!
    @IBOutlet weak var lblOpenClose: UILabel!
    @IBOutlet weak var sclScrollView: UIScrollView!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet weak var clRelatedStories: UICollectionView!
    @IBOutlet weak var clEvents: UICollectionView!
    @IBOutlet weak var clCoupons: UICollectionView!
    @IBOutlet weak var cl_events_height : NSLayoutConstraint!
    @IBOutlet weak var cl_coupons_height : NSLayoutConstraint!
    @IBOutlet weak var lbl_events_title : UILabel!
    @IBOutlet weak var lbl_coupons_title : UILabel!
    @IBOutlet weak var lbl_related_stories_title : UILabel!
    @IBOutlet weak var cl_related_articles_height : NSLayoutConstraint!
    @IBOutlet weak var lbl_related_articles_top : NSLayoutConstraint!
    @IBOutlet weak var lbl_events_top : NSLayoutConstraint!
    @IBOutlet weak var lbl_coupon_top : NSLayoutConstraint!
    @IBOutlet weak var img_logo: UIImageView!
    @IBOutlet weak var tblHoursHeight : NSLayoutConstraint!
    @IBOutlet weak var sliderWidth : NSLayoutConstraint!
    @IBOutlet weak var carouselView: AACarousel!
    @IBOutlet weak var lblEmail: UILabel!
    @IBOutlet weak var cns_featured_width : NSLayoutConstraint!
    @IBOutlet weak var cns_featured_right : NSLayoutConstraint!
    @IBOutlet weak var cns_btn_call_height : NSLayoutConstraint!
    @IBOutlet weak var vw_call : UIView!
    @IBOutlet weak var cns_btn_email_height : NSLayoutConstraint!
    @IBOutlet weak var vw_email : UIView!
    @IBOutlet weak var cns_btn_website_height : NSLayoutConstraint!
    @IBOutlet weak var vw_website : UIView!
       
    var businessId : Int = 0
    var objBusinessDetail  = clsBusiness.init()
    var CouponId = 0
    let regionRadius: CLLocationDistance = 1000
    var companyLocation = CLLocation(latitude: 0, longitude: 0)
    var arEventsList : [clsEvent] = []
    var arRelatedStories : [ClsNews] = []
    var arCoupons : [ClsCoupon] = []
    var CollectionCellSize = CGSize(width: 0, height: 0)
    var CouponCellSize = CGSize(width: 0, height: 0)
    var EventCellSize = CGSize(width: 0, height: 0)
    var objNews = ClsNews()
    var titleArray = [String]()
    var pathArray = [String]()
    let bound = UIScreen.main.bounds
    var cnst = 192
    
    override func viewDidLoad()
    {
        super.viewDidLoad()
        self.carouselView.delegate = self
        
        self.img_logo.layer.borderWidth = 1
        self.img_logo.layer.borderColor = UIColor.ColorCodes.NewsSeperator.cgColor
        self.img_logo.layer.cornerRadius = 7
        self.sclScrollView.isHidden = true
        self.act_indicator.startAnimating()
        self.txtSearchbox.setUpTopSearchBoxAttributes()
        self.txtSearchbox.addRightButtonOnKeyboardWithText("Cancel", target: self, action: #selector(self.dismissKeyboard), titleText: "")
        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        //self.view.backgroundColor = UIColor.ColorCodes.navigationbar
       // self.setUpCouponDetails()
        self.tblHours.register(UINib.init(nibName: "HoursListTblCell", bundle: nil), forCellReuseIdentifier: "HoursListTblCell")
        
        self.clEvents.register(UINib.init(nibName: "EventListClCell", bundle: nil), forCellWithReuseIdentifier: "EventListClCell")
        
        self.clRelatedStories.register(UINib.init(nibName: "MoreListClCell", bundle: nil), forCellWithReuseIdentifier: "MoreListClCell")
        
        self.clCoupons.register(UINib.init(nibName: "CouponListClCell", bundle: nil), forCellWithReuseIdentifier: "CouponListClCell")
      
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
            self.cnst = 210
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
        self.EventCellSize = CGSize(width: wd, height: (wd/2) + 65)
        
        self.cl_events_height.constant = 0
        self.cl_coupons_height.constant = 0
        self.cl_related_articles_height.constant = 0
        self.getBusinessDetails()
            
        // Do any additional setup after loading the view.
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
    }
    
    //optional method (interaction for touch image)
    func didSelectCarouselView(_ view:AACarousel ,_ index:Int) {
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
    
    func FirstImageSet(){}
    
    func startAutoScroll() {
        //optional method
        carouselView.startScrollImageView()
    }
    
    func stopAutoScroll() {
        //optional method
        carouselView.stopScrollImageView()
    }
    
    override func viewDidLayoutSubviews() {
        if(self.sliderWidth.constant > 0)
        {
            self.sliderWidth.constant = UIScreen.main.bounds.size.width
        }
    }
    
    func setUpStorePhotoSlider()
    {
        if(self.pathArray.count > 0)
        {
            self.sliderWidth.constant = UIScreen.main.bounds.size.width
            self.pathArray.forEach({ _ in self.titleArray.append("") })
            self.carouselView.setCarouselData(paths: self.pathArray,  describedTitle: self.titleArray, isAutoScroll: true, timer: 3.0, defaultImage: "defaultImage")
            //optional method
            self.carouselView.setCarouselOpaque(layer: false, describedTitle: false, pageIndicator: false)
            self.carouselView.setCarouselLayout(displayStyle: 0, pageIndicatorPositon: 2, pageIndicatorColor: UIColor.ColorCodes.SliderSelectedpageIndicator, describedTitleColor: UIColor.ColorCodes.SliderNewsTitle, layerColor: UIColor.clear)
        }
        else
        {
            self.sliderWidth.constant = 0
        }
    }

    func setUpBusinessDetails()
    {
        if(self.objBusinessDetail.Id != nil)
        {
                      
            let tz = NSTimeZone.default
            let now = NSCalendar.current.dateComponents(in: tz, from: NSDate() as Date)

            let compareValue = (now.weekday == 1) ? 8 : now.weekday!
            if(now.weekday != 2)
            {
                var TempArray = [ClsDayAndTime]()
                for i in 0..<(compareValue - 2)
                {
                    TempArray.append(self.objBusinessDetail.DateAndTime[i])
                }
                self.objBusinessDetail.DateAndTime.removeSubrange(0..<(compareValue - 2))
                self.objBusinessDetail.DateAndTime.append(contentsOf: TempArray)
            }

            self.lblOpenClose.text = "Closed"
            self.lblOpenClose.textColor = UIColor.ColorCodes.SliderNewsTitle
           // let currentData = Timing.split(separator: "-")
            //currentData = "10:00AM - 04:00PM".split(separator: "-")
            if(self.objBusinessDetail.DateAndTime[0].TimeSlot.count > 0)
            {
                let calendar = Calendar.current
                let CDate = Date()
                var found = false
                for j in 0..<self.objBusinessDetail.DateAndTime[0].TimeSlot.count
                {
                    let currentData = self.objBusinessDetail.DateAndTime[0].TimeSlot[j].split(separator: "-")
                    if(currentData.count > 1)
                    {
                        var minuteText = currentData[0].split(separator: ":")[1] as NSString
                        var hourText = currentData[0].split(separator: ":")[0] as NSString
                        var hr = Int(hourText as String)!
                        if(minuteText.substring(with: NSRange(location: 3, length: 2)).uppercased() == "PM")
                        {
                            hr = hr + 12
                        }
                        let start_time = calendar.date(
                            bySettingHour: hr,
                            minute: Int(minuteText.substring(with: NSRange(location: 0, length: 2)))!,
                            second: 0,
                            of: CDate)!

                        minuteText = currentData[1].split(separator: ":")[1] as NSString
                        hourText = currentData[1].split(separator: ":")[0] as NSString
                        hr = Int(hourText.substring(with: NSRange(location: 1, length: 2)))!
                        if(minuteText.substring(with: NSRange(location: 3, length: 2)).uppercased() == "PM")
                        {
                            hr = hr + 12
                        }
                        let end_time = calendar.date(
                            bySettingHour: hr,
                            minute: Int(minuteText.substring(with: NSRange(location: 0, length: 2)))!,
                            second: 0,
                            of: CDate)!

                        if CDate >= start_time &&
                            CDate <= end_time
                        {
                            print("The time is between 8:00 and 16:30")
                            found = true
                            break;
                        }
                    }
                }
                
                if(found == true)
                {
                    self.lblOpenClose.text = "Open"
                    self.lblOpenClose.textColor = UIColor.ColorCodes.OpenLabelColor
                }
            }

            self.tblHours.reloadData()
            DispatchQueue.main.async
                {
                self.tblHoursHeight.constant = self.tblHours.contentSize.height
            }
           if(self.objBusinessDetail.Logo.count > 0)
           {
               img_logo!.sd_setImage(with: URL(string: self.objBusinessDetail.Logo.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
           }
            
            self.cns_featured_width.constant = 0//(self.objBusinessDetail.IsFeatured == 1) ? 20 : 0
            self.cns_featured_right.constant = 0//(self.objBusinessDetail.IsFeatured == 1) ? 10 : 0
            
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
            
            let combinedData = htmlstyle + self.objBusinessDetail.About
            let data = combinedData.data(using: String.Encoding.unicode, allowLossyConversion: true)! // mind "!"
            let attrStr = try? NSMutableAttributedString( // do catch
                data: data,
                options: [NSAttributedString.DocumentReadingOptionKey.documentType: NSAttributedString.DocumentType.html],
                documentAttributes: nil)
            attrStr!.addAttributes(attributes, range: NSMakeRange(0, attrStr!.length))
            self.lblCompanyDetails.attributedText = attrStr
           // self.lblOfferDetails.text = self.objCouponDetail.Highlights
                   
            self.lblBusinessName.text = self.objBusinessDetail.Name
            self.lblCategories.text = self.objBusinessDetail.Categories
            self.lblWebsite.text = self.objBusinessDetail.Website
            self.lblEmail.text = self.objBusinessDetail.Email
            self.lblPhoneNumber.text = self.objBusinessDetail.Phone
            self.lblAddress.text = self.objBusinessDetail.Address
            
            if(self.objBusinessDetail.distance > 0.0 && self.objBusinessDetail.distance < 5000.0)
            {
                self.lbldistance.text = "\(self.objBusinessDetail.distance) km"
            }
            else
            {
                self.lbldistance.text = ""
            }
            
            if(self.objBusinessDetail.Phone.count == 0)
            {
                self.cns_btn_call_height.constant = 0
                self.vw_call.isHidden = true
            }
            
            if(self.objBusinessDetail.Email.count == 0)
            {
                self.cns_btn_email_height.constant = 0
                self.vw_email.isHidden = true
            }
            
            if(self.objBusinessDetail.Website.count == 0)
            {
                self.cns_btn_website_height.constant = 0
                self.vw_website.isHidden = true
            }
            
            let geoCoder = CLGeocoder()
            geoCoder.geocodeAddressString(self.lblAddress.text!) { (placemarks, error) in
                guard
                    let placemarks = placemarks,
                    let location = placemarks.first?.location
                    else {
                        // handle no location found
                        return
                }
                
                // Use your location
                self.companyLocation = CLLocation(latitude: location.coordinate.latitude, longitude: location.coordinate.longitude)
                self.centerMapOnLocation()
                self.mapView.showsUserLocation = true
                
                let currentLoc = mpAnnotation.init(title: self.objBusinessDetail.Name, coordinate:  self.companyLocation.coordinate)
                self.mapView.addAnnotation(currentLoc)
            }
            
            self.sclScrollView.isHidden = false
        }
    }
    
    func centerMapOnLocation()
    {
        let coordinateRegion = MKCoordinateRegion(center: self.companyLocation.coordinate,
                                                  latitudinalMeters: regionRadius, longitudinalMeters: regionRadius)
        self.mapView.setRegion(coordinateRegion, animated: true)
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
        self.txtSearchbox.isHidden = true
        self.btnSearch.tag = 0
    }
    
    @IBAction func btnCall_Clicked(_ sender: Any)
    {
        if let url = URL(string: "tel://\(self.objBusinessDetail.Phone!)"), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
    
    @IBAction func btnWebsite_Clicked(_ sender: Any)
    {
        if let url = URL(string: self.objBusinessDetail.Website.ChangeSpacetoPer20()), UIApplication.shared.canOpenURL(url) {
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
        //            let vc = SFSafariViewController(url: url)
        //            present(vc, animated: true)
                }
    }
 
    @IBAction func btnGetDirections_Clicked(_ sender: Any)
    {
//        let source = MKMapItem(placemark: MKPlacemark(coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lng)))
//        source.name = "Source"
        
        let destination = MKMapItem(placemark: MKPlacemark(coordinate: self.companyLocation.coordinate))
        destination.name = self.objBusinessDetail.Name
        
        MKMapItem.openMaps(with: [destination], launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving])
    }
    
     // MARK: - tableView methods
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if(self.objBusinessDetail.DateAndTime != nil)
        {
            return self.objBusinessDetail.DateAndTime.count
        }
        return 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "HoursListTblCell", for: indexPath) as! HoursListTblCell
        cell.selectionStyle = .none
        cell.lblDay?.text = self.objBusinessDetail.DateAndTime[indexPath.row].Day
        if(self.objBusinessDetail.DateAndTime[indexPath.row].TimeSlot.count > 0)
        {
            var strTiming = ""
            for i in 0..<self.objBusinessDetail.DateAndTime[indexPath.row].TimeSlot.count
            {
                if(i == 0)
                {
                    strTiming = self.objBusinessDetail.DateAndTime[indexPath.row].TimeSlot[0]
                }
                else
                {
                    strTiming += "\n\(self.objBusinessDetail.DateAndTime[indexPath.row].TimeSlot[i])"
                }
            }
            cell.lblTime.text = strTiming
        }
        else
        {
           cell.lblTime.text = "CLOSED"
        }

        if(indexPath.row == 0)
        {
                cell.lblDay.textColor = UIColor.ColorCodes.DataMainTitleColor
                cell.lblTime.textColor = UIColor.ColorCodes.DataMainTitleColor
        }
        else
        {
            cell.lblDay.textColor = UIColor.ColorCodes.MorePageSubCategoryColor
            cell.lblTime.textColor = UIColor.ColorCodes.MorePageSubCategoryColor
        }
        
        return cell
    }
    
    // MARK: - call service
    func getBusinessDetails()
    {
        let params : [String : Any] = [GetBusinessDetailsKey.keyBusinessId : self.businessId]
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.get_business_details_api, parameters: params) //+ "/\(self.CouponId)"
        {
            (response) in
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    self.objBusinessDetail = clsBusiness.init(fromJson: response.result[MainResponseListingConstant.keyBusinessDetails])!
                    self.setUpBusinessDetails()
                    self.pathArray = self.objBusinessDetail.ArPhotos
                    self.setUpStorePhotoSlider()
                    
                    var wd = CGFloat(0)
                    if(self.bound.size.width > self.bound.size.height)
                    {
                        wd = self.bound.size.width - 30 //(self.bound.size.height * 79 / 108)
                    }
                    else
                    {
                        wd = self.bound.size.width - 30 //(self.bound.size.width * 79 / 108)
                    }
                    
                  //  self.arCoupons = response.result[MainResponseListingConstant.keyCouponsListing].arrayValue.compactMap(ClsCoupon.init)
                                      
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
                    
                    // remove from view did load static value.
                    self.arEventsList = response.result[MainResponseListingConstant.keyEventsListing].arrayValue.compactMap(clsEvent.init)
                    if(self.arEventsList.count > 0)
                    {
                        if(self.arEventsList.count == 1)
                        {
                            self.EventCellSize = CGSize(width: wd, height: (wd/2) + 65)
                        }
                        self.cl_events_height.constant = self.EventCellSize.height + 5
                        self.lbl_events_top.constant = 15
                        self.clEvents.reloadData()
                    }
                    else
                    {
                        self.lbl_events_title.text = ""
                        self.lbl_events_top.constant = -31
                    }

                    self.arRelatedStories = response.result[MainResponseListingConstant.keyRelatedStories].arrayValue.compactMap(ClsNews.init)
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
    
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int
    {
        if(collectionView == self.clCoupons)
        {
            return arCoupons.count
        }
        else if(collectionView == self.clEvents)
        {
            return arEventsList.count
        }
        else
        {
            return arRelatedStories.count
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell
    {
        
      //  var objNews = ClsNews()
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
        else if(collectionView == self.clEvents)
        {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "EventListClCell", for: indexPath) as! EventListClCell
            
            let objEvent = self.arEventsList[indexPath.row]
            cell.lblTitle.text = objEvent.Name
            let cst = objEvent.Cost
            cell.lblPrice.text = (cst!.count > 0) ? " $ \(cst!)  " : " \(objEvent.Price!)  "
            cell.lblDate.text = objEvent.EventDateTime

            if(objEvent.BannerImage.count > 0)
            {
                cell.imgBanner.sd_setImage(with: URL(string: objEvent.BannerImage.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
            }
            
            if(objEvent.BookingLink.count > 0)
            {
                 cell.btnMoreInfo.isHidden = false
                 cell.btnMoreInfo.setTitle("  \(objEvent.LinkText!)  ", for: .normal)
            }
            else
            {
                 cell.btnMoreInfo.isHidden = true
            }
            
            cell.btnMoreInfo.tag = indexPath.row
            cell.btnMoreInfo.addTarget(self, action: #selector(btnURL_Clicked(sender:)), for: .touchUpInside)
            
            return cell
        }
        else
        {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MoreListClCell", for: indexPath) as! MoreListClCell
            cell.video_length.isHidden = true
            objNews = self.arRelatedStories[indexPath.row]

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
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
         if(collectionView == self.clCoupons)
         {
            return self.CouponCellSize
         }
         else if(collectionView == self.clEvents)
         {
            return CGSize(width: self.EventCellSize.width, height: self.EventCellSize.height + 5)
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
        else if(collectionView == self.clEvents)
        {
            let eventDetailsVC = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "EventDetailsViewController") as! EventDetailsViewController
                  eventDetailsVC.EventId = self.arEventsList[indexPath.row].Id
            self.tabBarController?.tabBar.isHidden = true
            self.navigationController?.pushViewController(eventDetailsVC, animated: false)
        }
        else if(collectionView == self.clRelatedStories)
        {
            let NewsDetailVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "NewsDetailsViewController") as! NewsDetailsViewController
            NewsDetailVC.HeaderTitle = "RELATED STORIES"
            NewsDetailVC.NewsId = self.arRelatedStories[indexPath.row].NewsId
            self.navigationController?.pushViewController(NewsDetailVC, animated: false)
        }
    }
    
    @objc func btnURL_Clicked(sender: UIButton)
    {
        if(self.arEventsList[sender.tag].BookingLink.count > 0)
        {
            if let url = URL(string: self.arEventsList[sender.tag].BookingLink.ChangeSpacetoPer20()), UIApplication.shared.canOpenURL(url) {
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
        //            let vc = SFSafariViewController(url: url)
        //            present(vc, animated: true)
                }
        }
    }

}


class mpAnnotation: NSObject, MKAnnotation {
    let title: String?
    let coordinate: CLLocationCoordinate2D
    
    init(title: String, coordinate: CLLocationCoordinate2D) {
        self.title = title
        self.coordinate = coordinate
        super.init()
    }
}
