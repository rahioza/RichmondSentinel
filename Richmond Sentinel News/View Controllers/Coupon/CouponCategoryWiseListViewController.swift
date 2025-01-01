//
//  CouponCategoryWiseListViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-04.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import CRRefresh

class CouponCategoryWiseListViewController: UIViewController, UITableViewDelegate, UITableViewDataSource
{
    
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet weak var tblCoupons: UITableView!
    var CouponList : [ClsCoupon] = []
    var CouponCategory : String = ""
    var CategoryId = 0
    var currentPage = 1
    var TotalRecords = 0
    var isRefreshing = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.tblCoupons.isHidden = true
        self.act_indicator.startAnimating()
        self.getCategoryCoupons(isLoadMore: false)
        self.SetUpPagination()
        self.tblCoupons.register(UINib.init(nibName: "CouponListTblCell", bundle: nil), forCellReuseIdentifier: "CouponListTblCell")
        // Do any additional setup after loading the view.
        self.SetUpRefresh()
    }
    
    func SetUpRefresh()
    {
        self.tblCoupons.cr.addHeadRefresh {
            
            self.currentPage = 1
            self.TotalRecords = 0
            self.CouponList = []
            self.isRefreshing = true
            self.view.isUserInteractionEnabled = false
            self.tabBarController?.tabBar.isUserInteractionEnabled = false
            self.getCategoryCoupons(isLoadMore: false)
        }
    }
    
    func SetUpPagination()
    {
        self.tblCoupons.PaginationSetUp()
        
        // Add infinite scroll handler
        self.tblCoupons.addInfiniteScroll { [weak self] (tableView) -> Void in
            self!.currentPage = (self?.currentPage)! + 1
            self!.getCategoryCoupons(isLoadMore: true)
        }
        
        self.tblCoupons.setShouldShowInfiniteScrollHandler { [weak self] (tableView) -> Bool in
            // Only show up to 5 pages then prevent the infinite scroll
            return ((self?.CouponList.count)! < (self?.TotalRecords)!);
        }
    }
    
    // MARK: - tableView methods
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.CouponList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CouponListTblCell", for: indexPath) as! CouponListTblCell
        cell.selectionStyle = .none
        
        let objCoupon = self.CouponList[indexPath.row]
        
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

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let CouponDetailVC = StoryBoardConstant.COUPON_STORYBOARD.instantiateViewController(withIdentifier: "CouponDetailsViewController") as! CouponDetailsViewController
        //CouponDetailVC.objCouponDetail = self.CouponList[indexPath.row]
        CouponDetailVC.CouponId = self.CouponList[indexPath.row].CouponId
        CouponDetailVC.CouponCategory = self.CouponCategory
        self.tabBarController?.tabBar.isHidden = true
        self.navigationController?.pushViewController(CouponDetailVC, animated: false)
    }

    // MARK: - call service
    func getCategoryCoupons(isLoadMore : Bool) 
    {
        let params : [String : Any] = [GetCouponListByCategoryKey.keyCategoryId : self.CategoryId, GetCouponListByCategoryKey.keyPageNumber : self.currentPage, GetCouponListByCategoryKey.keyPageSize : GetCouponListByCategoryKey.keyPageSizeNumber]
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.get_coupon_list_by_category_api, parameters: params)
        {
            (response) in
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    self.tblCoupons.isHidden = false
                    let arResult : [ClsCoupon] = response.result[MainResponseListingConstant.keyCouponListing].arrayValue.compactMap(ClsCoupon.init)
                    self.CouponList.append(contentsOf: arResult)
                    self.TotalRecords = response.result[MainResponseCodeConstant.keyTotalRecords].intValue
                    self.tblCoupons.reloadData()
                    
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
                self.tblCoupons.finishInfiniteScroll()
            }
            
            if(self.isRefreshing)
            {
                self.view.isUserInteractionEnabled = true
                self.tabBarController?.tabBar.isUserInteractionEnabled = true
                self.tblCoupons.cr.endHeaderRefresh()
                self.isRefreshing = false
            }
        }
    }
    
}
