//
//  DirectoryListingViewController.swift
//  Richmond Sentinel News
//
//  Created by Intelli on 2020-10-22.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit
import MapKit

class DirectoryListingViewController: UIViewController, UITextFieldDelegate, UITableViewDelegate,UITableViewDataSource
{
    @IBOutlet weak var txtSearchStore: UITextField!
    @IBOutlet weak var vw_navigation: UIView!
    @IBOutlet weak var txtSearchbox: UITextField!
    @IBOutlet weak var btnSearch: UIButton!
    @IBOutlet weak var tblHeaderView : UIView!
        
    @IBOutlet weak var LeadingToSuperview: NSLayoutConstraint!
    @IBOutlet weak var LeadingToBack: NSLayoutConstraint!
    @IBOutlet weak var btn_back: UIButton!
    
    @IBOutlet weak var btnFeatured: UIButton!
    @IBOutlet weak var btnCategory: UIButton!
    @IBOutlet weak var btnAtoZ: UIButton!
    @IBOutlet weak var stk_btnContainer: UIStackView!
    @IBOutlet weak var tblListing: UITableView!
    @IBOutlet weak var cns_btmSpcHeaderSeparator: NSLayoutConstraint!
    @IBOutlet weak var cns_separator_right: NSLayoutConstraint!
    @IBOutlet weak var cns_txtSearch_height: NSLayoutConstraint!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    
    let geoCoder = CLGeocoder()
    var currLoc = CLLocation(latitude: AppDelegate.sharedDelegate().userLatitude.toDouble(), longitude: AppDelegate.sharedDelegate().userLongitude.toDouble())
    var SelectedTab = 0
    var arFeatured : [clsBusiness] = []
        //["Featured1","Featured2","Featured3","Featured4","Featured5"]
    var arCategory : [clsDirectoryListing] = [] //[("Category1",0),("Category2",0),("Category3",0),("Category4",0),("Category5",0),("Category6",0),("Category7",0),("Category8",0),("Category9",0),("Category10",0),("Category11",0),("Category12",0)]
    var arAToZ : [clsDirectoryListing] = []
        //[("A",0), ("B",0), ("C",0), ("D",0), ("E",0), ("F",0), ("G",0), ("H",0), ("I",0), ("J",0), ("K",0), ("L",0), ("M",0), ("N",0), ("O",0), ("P",0), ("Q",0), ("R",0), ("S",0), ("T",0), ("U",0), ("V",0), ("W",0), ("X",0), ("Y",0), ("Z",0)]
    
    var arAToZIndexes : [String] = [] //["A","B","C","D","E","F","G","H","I","J","K","L","M","N","O","P","Q","R","S","T","U","V","W","X","Y","Z"]
    
    override func viewDidLoad() {
        super.viewDidLoad()
               
        self.tblListing.isHidden = true
        self.getListing()
        self.tblListing.sectionIndexColor = UIColor.ColorCodes.homeSelectedCategory
        
        NotificationCenter.default.addObserver(self, selector: #selector(LocationUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyLocationUpdated), object: nil)

        self.tblListing.register(UINib.init(nibName: "DirectoryListTblCell", bundle: nil), forCellReuseIdentifier: "DirectoryListTblCell")
        self.tblListing.register(UINib.init(nibName: "DirectoryTblHeaderViewCell", bundle: nil), forCellReuseIdentifier: "DirectoryTblHeaderViewCell")
      //  self.cns_view_height.constant = self.view.frame.size.height - (self.vw_navigation.frame.origin.y + self.vw_navigation.frame.size.height)
        //self.vw_navigation.isHidden = false
        
        self.btn_back.isHidden = true
        self.LeadingToBack.isActive = false
        self.LeadingToSuperview.isActive = true
        self.LeadingToSuperview.constant = 12
        
        self.txtSearchStore.layer.cornerRadius = 6
        self.txtSearchStore.layer.borderWidth = 1
        self.txtSearchStore.layer.borderColor = UIColor.ColorCodes.NewsSeperator.cgColor
        
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
            self.cns_txtSearch_height.constant = 44
        }
        else
        {
            self.cns_txtSearch_height.constant = 34
        }
                
        self.txtSearchStore.addRightButtonOnKeyboardWithText("Cancel", target: self, action: #selector(self.dismissKeyboard), titleText: "")
        self.txtSearchbox.setUpTopSearchBoxAttributes()
        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        //self.view.backgroundColor = UIColor.ColorCodes.navigationbar
        
        var frm = self.tblHeaderView.frame
        frm.size.height = self.stk_btnContainer.frame.size.height + self.stk_btnContainer.frame.origin.y + self.cns_btmSpcHeaderSeparator.constant + 1 + ((AppDelegate.sharedDelegate().CurrentDevice == "ipad") ? 14 : 0)
        self.tblHeaderView.frame = frm
        self.tblListing.tableHeaderView = self.tblHeaderView
    }
    
    @objc func LocationUpdated()
    {
        currLoc = CLLocation(latitude: AppDelegate.sharedDelegate().userLatitude.toDouble(), longitude: AppDelegate.sharedDelegate().userLongitude.toDouble())
        self.getListing()
    }
    
    
    func setTableHeader()
    {
        var frm = self.tblHeaderView.frame
        frm.size.height = self.stk_btnContainer.frame.size.height + self.stk_btnContainer.frame.origin.y + self.cns_btmSpcHeaderSeparator.constant + 1
        self.tblHeaderView.frame = frm
        self.tblListing.tableHeaderView = self.tblHeaderView
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool
    {
        textField.resignFirstResponder()
        return true
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField)
    {
        self.redirectForSearch()
    }
    
    func redirectForSearch()
    {
        self.txtSearchStore.resignFirstResponder()
        let searchvc = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "SearchStoreViewController") as! SearchStoreViewController
        searchvc.SearchedText = self.txtSearchbox.text!
        self.tabBarController?.tabBar.isHidden = true
        self.navigationController?.pushViewController(searchvc, animated: false)
    }
   
    @objc func dismissKeyboard()
    {
        self.txtSearchStore.text = ""
        self.txtSearchStore.resignFirstResponder()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.tabBarController?.tabBar.isHidden = false
    }
    
    
    @IBAction func btnBack_Clicked(_ sender: Any) {
        self.navigationController?.popViewController(animated: false)
    }
    
    @IBAction func btnHome_Clicked(_ sender: Any) {
        AppDelegate.sharedDelegate().loadTabView()
    }
    
    @IBAction func btnSearch_Clicked(_ sender: Any) {
         self.redirectForSearch()
    }
    
    @IBAction func btnEvents_Clicked(_ sender: Any)
    {
        
    }
    
    @IBAction func btnCategory_Clicked(_ sender: Any)
    {
        self.SelectedTab = 1
        self.btnCategory.setTitleColor(UIColor.ColorCodes.homeSelectedCategory, for: .normal)
        self.btnFeatured.setTitleColor(UIColor.ColorCodes.homeUnselectedCategory, for: .normal)
        self.btnAtoZ.setTitleColor(UIColor.ColorCodes.homeUnselectedCategory, for: .normal)
        self.cns_btmSpcHeaderSeparator.constant = 0
        self.cns_separator_right.constant = 0
        self.setTableHeader()
        self.tblListing.reloadData()
    }
    
    @IBAction func btnFeatured_Clicked(_ sender: Any)
    {
        self.SelectedTab = 0
        self.btnFeatured.setTitleColor(UIColor.ColorCodes.homeSelectedCategory, for: .normal)
        self.btnCategory.setTitleColor(UIColor.ColorCodes.homeUnselectedCategory, for: .normal)
        self.btnAtoZ.setTitleColor(UIColor.ColorCodes.homeUnselectedCategory, for: .normal)
        self.cns_btmSpcHeaderSeparator.constant = 10
        self.cns_separator_right.constant = 0
        self.setTableHeader()
        self.tblListing.reloadData()
    }
    
    @IBAction func btnAtoZ_Clicked(_ sender: Any)
    {
        self.SelectedTab = 2
        self.btnAtoZ.setTitleColor(UIColor.ColorCodes.homeSelectedCategory, for: .normal)
        self.btnFeatured.setTitleColor(UIColor.ColorCodes.homeUnselectedCategory, for: .normal)
        self.btnCategory.setTitleColor(UIColor.ColorCodes.homeUnselectedCategory, for: .normal)
        self.cns_btmSpcHeaderSeparator.constant = -1
        self.cns_separator_right.constant = 20
        self.setTableHeader()
        self.tblListing.reloadData()
       
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        switch self.SelectedTab {
        case 0:
            return 1
        case 1:
            return self.arCategory.count
        case 2:
            return self.arAToZ.count
        default:
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch self.SelectedTab {
        case 0:
            return self.arFeatured.count
        case 1:
            return (self.arCategory[section].isExpanded == 0) ? 0 : self.arCategory[section].Childs.count
                //((section%4 == 0 ? 0 : (section + 1)))
        case 2:
            return self.arAToZ[section].Childs.count
            //return (self.arAToZ[section].1 == 0) ? 0 : ((section%2 == 1 ? 2 : 3))
            //return ((section%2 == 1 ? 2 : 3))
        default:
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat
    {
       switch self.SelectedTab {
         case 0:
            return 0.0
         case 1:
            return 50.0
         case 2:
            return 44.0
         default:
            return 0.0
         }
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        
        switch self.SelectedTab
        {
           case 0:
               return nil
           case 1:
                let header = tableView.dequeueReusableCell(withIdentifier: "DirectoryTblHeaderViewCell") as! DirectoryTblHeaderViewCell
                header.btnSectionHeader.setTitle("\(self.arCategory[section].Name!) (\(self.arCategory[section].Childs.count))",
                                       for: .normal)
                if(self.arCategory[section].isExpanded == 0)
                {
                    header.btnSectionHeader.setTitleColor(UIColor.ColorCodes.homeUnselectedCategory, for: .normal)
                    header.btnArrow.transform = header.btnArrow.transform.rotated(by: CGFloat(0.0))
                    header.btnArrow.isHidden = (self.arCategory[section].Childs.count == 0) ? true : false
                }
                else
                {
                    header.btnSectionHeader.setTitleColor(UIColor.ColorCodes.homeSelectedCategory, for: .normal)
                    header.btnArrow.transform = header.btnArrow.transform.rotated(by: .pi/2)
                }
         
                header.btnSectionHeader.tag = section
                header.btnSectionHeader.addTarget(self,
                                        action: #selector(toggleCollapseCategory(sender:)),
                                        for: .touchUpInside)
                header.btnArrow.tag = section
                header.btnArrow.addTarget(self,
                                        action: #selector(toggleCollapseCategory(sender:)),
                                        for: .touchUpInside)
                header.vw_separator.isHidden = (section == 0) ? true : false
                return header.contentView
           
           case 2:
               let header = tableView.dequeueReusableCell(withIdentifier: "DirectoryTblHeaderViewCell") as! DirectoryTblHeaderViewCell
               header.btnSectionHeader.setTitle("\(self.arAToZ[section].Name!) (\(self.arAToZ[section].Childs.count))",
                                       for: .normal)
               header.btnArrow.isHidden = true
               header.btnSectionHeader.backgroundColor = UIColor.ColorCodes.NewsSeperator
               //header.btnSectionHeader.setTitleColor(UIColor.white, for: .normal)
               
//                if(self.arAToZ[section].1 == 0)
//                {
//                    header.btnSectionHeader.setTitleColor(UIColor.ColorCodes.homeUnselectedCategory, for: .normal)
//                    header.btnArrow.transform = header.btnArrow.transform.rotated(by: CGFloat(0.0))
//                }
//                else
//                {
//                    header.btnSectionHeader.setTitleColor(UIColor.ColorCodes.homeSelectedCategory, for: .normal)
//                    header.btnArrow.transform = header.btnArrow.transform.rotated(by: .pi/2)
//                }
                header.cns_separator_right.constant = 20
                header.cns_btnTitle_right.constant = 20
//                header.btnSectionHeader.tag = section
//                header.btnSectionHeader.addTarget(self,
//                                        action: #selector(toggleCollapseAToZ(sender:)),
//                                        for: .touchUpInside)
//                header.btnArrow.tag = section
//                header.btnArrow.addTarget(self,
//                                       action: #selector(toggleCollapseAToZ(sender:)),
//                                       for: .touchUpInside)
                header.vw_separator.isHidden = (section == 0) ? true : false
                return header.contentView
           default:
               return nil
        }
    }
    
    @objc func toggleCollapseCategory(sender: UIButton)
    {
        let section = sender.tag
        if(self.arCategory[section].Childs.count > 0)
        {
            // Toggle collapse
            self.arCategory[section].isExpanded = (self.arCategory[section].isExpanded == 0) ? 1 : 0
            // Reload section
            self.tblListing.reloadSections([section], with: .automatic)
        }
    }
    
    @objc func toggleCollapseAToZ(sender: UIButton)
    {
//        let section = sender.tag
//
//        // Toggle collapse
//        self.arAToZ[section].1 = (self.arAToZ[section].1 == 0) ? 1 : 0
//
//        // Reload section
//        self.tblListing.reloadSections([section], with: .automatic)
    }
    
    func sectionIndexTitles(for tableView: UITableView) -> [String]?
    {
        if(self.SelectedTab == 2)
        {
            return self.arAToZIndexes
        }
        return []
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let cell = tableView.dequeueReusableCell(withIdentifier: "DirectoryListTblCell", for: indexPath) as! DirectoryListTblCell
        cell.selectionStyle = .none
        
        cell.btn_Call.tag = (indexPath.section * 1000) + indexPath.row
        cell.btn_Call.addTarget(self, action: #selector(btnCall_Clicked(sender:)), for: .touchUpInside)
        
        cell.btn_Direction.tag = (indexPath.section * 1000) + indexPath.row
        cell.btn_Direction.addTarget(self, action: #selector(btnGetDirections_Clicked(sender:)), for: .touchUpInside)
        
        cell.btn_Website.tag = (indexPath.section * 1000) + indexPath.row
        cell.btn_Website.addTarget(self, action: #selector(btnWebsite_Clicked(sender:)), for: .touchUpInside)
        var website = ""
        var phone = ""
        var logo = ""
        var objBusiness = clsBusiness()
        switch self.SelectedTab
        {
              case 0:
                objBusiness = self.arFeatured[indexPath.row]
                cell.lblBusinessTitle?.text = self.arFeatured[indexPath.row].Name
                cell.lblBusinessAddress.text = self.arFeatured[indexPath.row].Address
                cell.cns_ImageTop.constant = (indexPath.row == 0) ? 19 : 0
                website = self.arFeatured[indexPath.row].Website
                phone = self.arFeatured[indexPath.row].Phone
                logo = self.arFeatured[indexPath.row].Logo
              case 1:
                objBusiness = self.arCategory[indexPath.section].Childs[indexPath.row]
                cell.lblBusinessTitle?.text = self.arCategory[indexPath.section].Childs[indexPath.row].Name
                cell.lblBusinessAddress.text = self.arCategory[indexPath.section].Childs[indexPath.row].Address
                    //self.arCategory[indexPath.row]
                cell.cns_ImageTop.constant = (indexPath.row == 0) ? 13 : 0
                website = self.arCategory[indexPath.section].Childs[indexPath.row].Website
                phone = self.arCategory[indexPath.section].Childs[indexPath.row].Phone
                logo = self.arCategory[indexPath.section].Childs[indexPath.row].Logo
              case 2:
                objBusiness = self.arAToZ[indexPath.section].Childs[indexPath.row]
                cell.lblBusinessTitle?.text = self.arAToZ[indexPath.section].Childs[indexPath.row].Name
                cell.lblBusinessAddress.text = self.arAToZ[indexPath.section].Childs[indexPath.row].Address
                cell.cns_ImageTop.constant = (indexPath.row == 0) ? 29 : 0
                website = self.arAToZ[indexPath.section].Childs[indexPath.row].Website
                phone = self.arAToZ[indexPath.section].Childs[indexPath.row].Phone
                logo = self.arAToZ[indexPath.section].Childs[indexPath.row].Logo
              default:
                cell.lblBusinessTitle?.text = ""
        }
       
        if(objBusiness.distance > 0.0 && objBusiness.distance < 5000.0)
        {
            cell.lblDistance.text = "\(objBusiness.distance) km"
        }
        else
        {
            cell.lblDistance.text = ""
        }
        
        // self.searchAddress(cell.lblBusinessAddress.text!, objBus: objBusiness)
       
        cell.btn_Website.isHidden = (website == "") ? true : false
        if(phone == "")
        {
            cell.cns_btnCallWidth.constant = 0
            cell.cns_btnDirectionLeft.constant = 0
        }
        else
        {
            cell.cns_btnCallWidth.constant = 20
            cell.cns_btnDirectionLeft.constant = 15
        }
        
        if(logo.count > 0)
        {
            cell.imgNews!.sd_setImage(with: URL(string: logo.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
        }
        
        return cell
    }
    
    func searchAddress(_ address: String, objBus : clsBusiness)
    {
//       geoCoder.geocodeAddressString(address) { (placemarks, error) in
//             guard
//                 let placemarks = placemarks,
//                 let location = placemarks.first?.location
//                 else {
//                     // handle no location found
//                     return
//               }
//            let busLoc = CLLocation(latitude: location.coordinate.latitude, longitude: location.coordinate.longitude)
//                let busLoc = CLLocation(latitude: objBus.StoreLatitude, longitude: objBus.StoreLongitude)
//                //let dst = busLoc.distance(from: self.currLoc)/1609.344
//                let dst = Measurement(value: busLoc.distance(from: self.currLoc), unit: UnitLength.meters).converted(to: UnitLength.kilometers).value
//
//                objBus.distance = dst.roundToDecimal(2)
//                objBus.distanceFetched = true
//                self.tblListing.reloadData()
       // }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        var businessId = 0
        switch self.SelectedTab
        {
             case 0:
               businessId = self.arFeatured[indexPath.row].Id
             case 1:
               businessId = self.arCategory[indexPath.section].Childs[indexPath.row].Id
             case 2:
               businessId = self.arAToZ[indexPath.section].Childs[indexPath.row].Id
             default:
                businessId = 0
        }
        
        let storeDetailsVC = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "StoreDetailsViewController") as! StoreDetailsViewController
           storeDetailsVC.businessId = businessId
           self.tabBarController?.tabBar.isHidden = true
           self.navigationController?.pushViewController(storeDetailsVC, animated: false)
    }
    
    @objc func btnCall_Clicked(sender: UIButton)
    {
        let row = sender.tag%1000
        let section = sender.tag/1000
        var phoneNumber = ""
        switch self.SelectedTab
        {
             case 0:
               phoneNumber = self.arFeatured[row].Phone
             case 1:
               phoneNumber = self.arCategory[section].Childs[row].Phone
             case 2:
               phoneNumber = self.arAToZ[section].Childs[row].Phone
             default:
                phoneNumber = ""
        }
        if let url = URL(string: "tel://\(phoneNumber)"), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
     
    @objc func btnGetDirections_Clicked(sender: UIButton)
    {
    
    //        let source = MKMapItem(placemark: MKPlacemark(coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lng)))
    //        source.name = "Source"
        
       let row = sender.tag%1000
       let section = sender.tag/1000
       var address = ""
       var businessName = ""
       switch self.SelectedTab
       {
            case 0:
              address = self.arFeatured[row].Address
              businessName = self.arFeatured[row].Name
            case 1:
              address = self.arCategory[section].Childs[row].Address
              businessName = self.arCategory[section].Childs[row].Name
            case 2:
              address = self.arAToZ[section].Childs[row].Address
              businessName = self.arAToZ[section].Childs[row].Name
            default:
               address = ""
               businessName = ""
       }
        
       
       var companyLocation = CLLocation(latitude: 0, longitude: 0)
       geoCoder.geocodeAddressString(address) { (placemarks, error) in
          guard
              let placemarks = placemarks,
              let location = placemarks.first?.location
              else {
                  // handle no location found
                  return
            }
          
            // Use your location
            companyLocation = CLLocation(latitude: location.coordinate.latitude, longitude: location.coordinate.longitude)
        
                
            let destination = MKMapItem(placemark: MKPlacemark(coordinate: companyLocation.coordinate))
            destination.name = businessName

            MKMapItem.openMaps(with: [destination], launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving])
        }
        
    }
        
    @objc func btnWebsite_Clicked(sender: UIButton)
    {
        let row = sender.tag%1000
        let section = sender.tag/1000
        var website = ""
        switch self.SelectedTab
        {
             case 0:
               website = self.arFeatured[row].Website
             case 1:
               website = self.arCategory[section].Childs[row].Website
             case 2:
               website = self.arAToZ[section].Childs[row].Website
             default:
               website = ""
        }
        
        if let url = URL(string: website.ChangeSpacetoPer20()), UIApplication.shared.canOpenURL(url) {
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
        //            let vc = SFSafariViewController(url: url)
        //            present(vc, animated: true)
                }
    }
    
    // MARK: - call service
    func getListing()
    {
        self.act_indicator.startAnimating()
        self.view.isUserInteractionEnabled = false
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.get_directory_list_api, parameters: nil)
        {
                (response) in
            
            self.tblListing.isHidden = false
            self.act_indicator.stopAnimating()
            self.view.isUserInteractionEnabled = true
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    self.arFeatured = response.result[MainResponseListingConstant.keyFeaturedDirectoryListing].arrayValue.compactMap(clsBusiness.init)
                    self.arCategory = response.result[MainResponseListingConstant.keyCategoryDirectoryListing].arrayValue.compactMap(clsDirectoryListing.init)
                    self.arAToZ = response.result[MainResponseListingConstant.keyAlphabeticalDirectoryListing].arrayValue.compactMap(clsDirectoryListing.init)
                    
                    self.arAToZIndexes = self.arAToZ.map({ $0.Name })
                    
                    print("featured is ..\(self.arFeatured)")
                    print("category is ..\(self.arCategory)")
                    print("alphabetical is ..\(self.arAToZ)")
                    self.tblListing.reloadData()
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
