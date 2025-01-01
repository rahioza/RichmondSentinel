//
//  OurTeamContentViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-08.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class OurTeamContentViewController: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    @IBOutlet weak var clOurTeam : UICollectionView!
    @IBOutlet weak var cl_height : NSLayoutConstraint!
    @IBOutlet weak var imgAdv: UIImageView!
    var MemberArray : [ClsTeamMember] = []
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    
//    var layout: UICollectionViewFlowLayout = {
//        let layout = UICollectionViewFlowLayout()
//        let width = (UIScreen.main.bounds.size.width - 10 )/2
//        layout.estimatedItemSize = CGSize(width: width, height: 10)
//        return layout
//    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
          self.clOurTeam.register(UINib.init(nibName: "OurTeamClCell", bundle: nil), forCellWithReuseIdentifier: "OurTeamClCell")
         // self.clOurTeam.collectionViewLayout = layout
        
        self.clOurTeam.addObserver(self, forKeyPath: "contentSize", options: NSKeyValueObservingOptions.old, context: nil)
    
       self.imgAdv.isHidden = true
       self.act_indicator.startAnimating()
       self.getContent()
        
        // Do any additional setup after loading the view.
    }
    
  
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        self.cl_height.constant = self.clOurTeam.contentSize.height
    }
    

    
    
 
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.MemberArray.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "OurTeamClCell", for: indexPath) as! OurTeamClCell
        
        let objMember = self.MemberArray[indexPath.row]
        
        cell.lblName.text = objMember.Name
        cell.lblDesignation.text = objMember.Designation
        cell.lblDescription.text = objMember.Description.trimmingCharacters(in: .whitespaces)
        cell.imgMember.sd_setImage(with: URL(string: LoadImagesBaseUrls.keyMemberImageUrl + objMember.ProfileImage.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets
    {
            return UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {

        let wd = (UIScreen.main.bounds.size.width - 30)/2
        return CGSize(width: wd, height: 255 + ((wd - 60) * 79 / 65))
        
//
//        //sizingcell.frame.size.width = (collectionView.frame.width - 10)/2
//        //sizingcell.renderCell(data: data)
//
//        // Get cell size
//        sizingcell.setNeedsLayout()
//        sizingcell.layoutIfNeeded()
//        let resizing = sizingcell.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize)
//
//
//       // let resizing = sizingcell.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize, withHorizontalFittingPriority: UILayoutPriority.required, verticalFittingPriority: UILayoutPriority.fittingSizeLevel)
//        return resizing
    }
    
    
    func getContent()
    {
        let params : [String : Any] = [StaticContentRequestTypeKeys.keyRequestParam : StaticContentRequestTypeKeys.keyOurTeam]
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.get_static_content_api, parameters: params) { (response) in
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    if(response.result[StaticContentResponseKeys.keyMainResponse].exists())
                    {
                        self.MemberArray = response.result[StaticContentResponseKeys.keyMainResponse].arrayValue.compactMap(ClsTeamMember.init)
                        self.clOurTeam.reloadData()
                        self.imgAdv.isHidden = false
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

}
