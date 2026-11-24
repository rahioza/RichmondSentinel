//
//  CouponDetailsViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-07.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import MapKit
import AACarousel
import Kingfisher
import IQKeyboardManagerSwift

class CouponDetailsViewController: UIViewController, UITextFieldDelegate, UITableViewDataSource, UITableViewDelegate, AACarouselDelegate {

    @IBOutlet weak var lblHeaderTitle: UILabel!
    @IBOutlet weak var vw_navigation: UIView!
    @IBOutlet weak var txtSearchbox: UITextField!
    @IBOutlet weak var btnSearch: UIButton!
    @IBOutlet weak var lblcouponTitle: UILabel!
    @IBOutlet weak var lblCouponSubTitle: UILabel!
    @IBOutlet weak var lblCouponPriceText: UILabel!
    @IBOutlet weak var tblHours : UITableView!
    @IBOutlet weak var mapView : MKMapView!
    
    @IBOutlet weak var lblAddress: UILabel!
    @IBOutlet weak var lblPhoneNumber: UILabel!
    @IBOutlet weak var lblFinePrints: UILabel!
    @IBOutlet weak var lblOfferDetails: UILabel!
    @IBOutlet weak var imgCoupon: UIImageView!
    @IBOutlet weak var lblOpenClose: UILabel!
    @IBOutlet weak var sclScrollView: UIScrollView!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet weak var lblCompanyName: UILabel!
    @IBOutlet weak var lblCompanyDescription: UILabel!
    @IBOutlet weak var carouselView: AACarousel!
    @IBOutlet weak var lblSubTitle_Height: NSLayoutConstraint!
    @IBOutlet weak var lblCouponPrice_Height: NSLayoutConstraint!
    
    var objCouponDetail  = ClsCoupon.init()
    var CouponCategory = ""
    var CouponId = 0
    let regionRadius: CLLocationDistance = 1000
    var companyLocation = CLLocation(latitude: 0, longitude: 0)
    var titleArray = [String]()
    var pathArray = [String]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.carouselView.delegate = self
       // self.carouselView.bottomViewHeight = 30
        self.sclScrollView.isHidden = true
        self.act_indicator.startAnimating()
        self.setHeaderTitle()
        self.getCouponDetails()
        self.txtSearchbox.setUpTopSearchBoxAttributes()
        self.txtSearchbox.iq.addRightButton(
            target: self,
            configuration: IQBarButtonItemConfiguration(title: "Cancel", action: #selector(self.dismissKeyboard))
        )
        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        //self.view.backgroundColor = UIColor.ColorCodes.navigationbar
       // self.setUpCouponDetails()
        self.tblHours.register(UINib.init(nibName: "HoursListTblCell", bundle: nil), forCellReuseIdentifier: "HoursListTblCell")
        
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
            self.lblSubTitle_Height.constant = 21
            self.lblCouponPrice_Height.constant = 21
        }
        else
        {
            self.lblSubTitle_Height.constant = 15
            self.lblCouponPrice_Height.constant = 15
        }
        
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
    
    func setUpCouponSlider()
    {
        if(self.pathArray.count > 0)
        {
            self.pathArray.forEach({ _ in self.titleArray.append("") })
            self.carouselView.setCarouselData(paths: self.pathArray,  describedTitle: self.titleArray, isAutoScroll: true, timer: 3.0, defaultImage: "defaultImage")
            //optional method
            self.carouselView.setCarouselOpaque(layer: false, describedTitle: false, pageIndicator: false)
            self.carouselView.setCarouselLayout(displayStyle: 0, pageIndicatorPositon: 2, pageIndicatorColor: UIColor.ColorCodes.SliderSelectedpageIndicator, describedTitleColor: UIColor.ColorCodes.SliderNewsTitle, layerColor: UIColor.clear)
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
            let idx = HeaderTitle.firstIndex(of: ">")!
            
            attrText.addAttribute(NSAttributedString.Key.font, value: CustomFont.getHelveticaRegularWithSize(size: fontSize), range: NSRange(location: HeaderTitle.distance(from: HeaderTitle.startIndex, to: idx) + 1, length: HeaderTitle.count - HeaderTitle.distance(from: HeaderTitle.startIndex, to: idx) - 1))
        }
        
        self.lblHeaderTitle.attributedText = attrText
    }
    
    func setUpCouponDetails() {
        
        if(self.objCouponDetail.CouponId != nil)
        {
            self.lblcouponTitle.text = self.objCouponDetail.CouponHeading.uppercased()
            self.lblCouponSubTitle.text = self.objCouponDetail.CouponName
            
            let txt = "\(self.objCouponDetail.OriginalPrice) \(self.objCouponDetail.DiscountPrice) (\(self.objCouponDetail.OfferDetails))"
            let attributeString: NSMutableAttributedString =  NSMutableAttributedString(string: txt)
            attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 2, range: NSMakeRange(0, self.objCouponDetail.OriginalPrice.count))
             attributeString.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.ColorCodes.OpenLabelColor, range: NSMakeRange(self.objCouponDetail.OriginalPrice.count, txt.count - (self.objCouponDetail.OriginalPrice.count)))
            self.lblCouponPriceText.attributedText = attributeString
            
            //(\(self.objCouponDetail.OffText))"

            let tz = NSTimeZone.default
            let now = NSCalendar.current.dateComponents(in: tz, from: NSDate() as Date)
            
            let compareValue = (now.weekday == 1) ? 8 : now.weekday!
            if(now.weekday != 2)
            {
                var TempArray = [ClsDayAndTime]()
                for i in 0..<(compareValue - 2)
                {
                    TempArray.append(self.objCouponDetail.DateAndTime[i])
                }
                self.objCouponDetail.DateAndTime.removeSubrange(0..<(compareValue - 2))
                self.objCouponDetail.DateAndTime.append(contentsOf: TempArray)
            }
            
            self.lblOpenClose.text = "Closed"
            self.lblOpenClose.textColor = UIColor.ColorCodes.CloseLabelColor
            let currentData = self.objCouponDetail.DateAndTime[0].Timing.split(separator: "-")
            //currentData = "10:00AM - 04:00PM".split(separator: "-")
            if(self.objCouponDetail.DateAndTime[0].Timing.count > 0 && currentData.count > 0)
            {
                let calendar = Calendar.current
                let CDate = Date()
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
                    self.lblOpenClose.text = "Open"
                    self.lblOpenClose.textColor = UIColor.ColorCodes.OpenLabelColor
                }
            }
            
            self.tblHours.reloadData()
            
            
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
            
            var combinedData = htmlstyle + self.objCouponDetail.Highlights
            var data = combinedData.data(using: String.Encoding.unicode, allowLossyConversion: true)! // mind "!"
            var attrStr = try? NSMutableAttributedString( // do catch
                data: data,
                options: [NSAttributedString.DocumentReadingOptionKey.documentType: NSAttributedString.DocumentType.html],
                documentAttributes: nil)
            attrStr!.addAttributes(attributes, range: NSMakeRange(0, attrStr!.length))
            self.lblOfferDetails.attributedText = attrStr
           // self.lblOfferDetails.text = self.objCouponDetail.Highlights
            
            combinedData = htmlstyle + self.objCouponDetail.FinePrints
            data = combinedData.data(using: String.Encoding.unicode, allowLossyConversion: true)! // mind "!"
            attrStr = try? NSMutableAttributedString( // do catch
                data: data,
                options: [NSAttributedString.DocumentReadingOptionKey.documentType: NSAttributedString.DocumentType.html],
                documentAttributes: nil)
            attrStr!.addAttributes(attributes, range: NSMakeRange(0, attrStr!.length))
            self.lblFinePrints.attributedText = attrStr
            //self.lblFinePrints.text = self.objCouponDetail.FinePrints
            
            combinedData = htmlstyle + self.objCouponDetail.CouponDetails
            data = combinedData.data(using: String.Encoding.unicode, allowLossyConversion: true)! // mind "!"
            attrStr = try? NSMutableAttributedString( // do catch
                data: data,
                options: [NSAttributedString.DocumentReadingOptionKey.documentType: NSAttributedString.DocumentType.html],
                documentAttributes: nil)
            attrStr!.addAttributes(attributes, range: NSMakeRange(0, attrStr!.length))
            self.lblCompanyDescription.attributedText = attrStr
            
            self.lblPhoneNumber.text = self.objCouponDetail.CompanyPhone
            self.lblAddress.text = self.objCouponDetail.CompanyAddress
            self.lblCompanyName.text = "ABOUT \(self.objCouponDetail.CompanyName.uppercased())"
            //self.imgCoupon.sd_setImage(with: URL(string: LoadImagesBaseUrls.keyCouponImageUrl + self.objCouponDetail.BannerImage.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
            
            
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
                
                let currentLoc = mapAnnotation.init(title: self.objCouponDetail.CompanyName, coordinate:  self.companyLocation.coordinate)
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
    
    @IBAction func btnCall_Clicked(_ sender: Any)
    {
        if let url = URL(string: "tel://\(self.objCouponDetail.CompanyPhone)"), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
 
    @IBAction func btnGetDirections_Clicked(_ sender: Any)
    {
//        let source = MKMapItem(placemark: MKPlacemark(coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lng)))
//        source.name = "Source"
        
        let destination = MKMapItem(placemark: MKPlacemark(coordinate: self.companyLocation.coordinate))
        destination.name = self.objCouponDetail.CompanyName
        
        MKMapItem.openMaps(with: [destination], launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving])
    }
    
     // MARK: - tableView methods
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 25.0
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if(self.objCouponDetail.DateAndTime != nil)
        {
            return self.objCouponDetail.DateAndTime.count
        }
        return 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "HoursListTblCell", for: indexPath) as! HoursListTblCell
        cell.selectionStyle = .none
        cell.lblDay?.text = self.objCouponDetail.DateAndTime[indexPath.row].Day
        cell.lblTime.text = (self.objCouponDetail.DateAndTime[indexPath.row].Timing.count > 0) ? self.objCouponDetail.DateAndTime[indexPath.row].Timing : "CLOSED"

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
    func getCouponDetails()
    {
        let params : [String : Any] = [GetCouponDetailsKey.keyCouponId : self.CouponId]
        NetworkUtilities.shared.makeGETRequest1(with: API.baseURL + API.get_coupon_details_api + "/\(self.CouponId)" , parameters: params)
        {
            (response) in
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    self.objCouponDetail = ClsCoupon.init(fromJson: response.result[MainResponseListingConstant.keyCouponListing])!
                    self.setUpCouponDetails()
                    self.pathArray = self.objCouponDetail.ArBannerImages
//                    for _ in 0...2
//                    {
//                        self.pathArray.append(LoadImagesBaseUrls.keyCouponImageUrl + self.objCouponDetail.BannerImage)
//                    }
                    self.setUpCouponSlider()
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

}


class mapAnnotation: NSObject, MKAnnotation {
    let title: String?
    let coordinate: CLLocationCoordinate2D
    
    init(title: String, coordinate: CLLocationCoordinate2D) {
        self.title = title
        self.coordinate = coordinate
        super.init()
    }
}
