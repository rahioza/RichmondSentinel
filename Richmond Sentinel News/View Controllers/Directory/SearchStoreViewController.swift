//
//  SearchViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-06.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import TabPageViewController
import CRRefresh

class SearchStoreViewController: UIViewController, UITextFieldDelegate , UITableViewDelegate, UITableViewDataSource, UIGestureRecognizerDelegate {
    
    @IBOutlet weak var tblResult: UITableView!
    @IBOutlet weak var txtSearchbox: UITextField!
    @IBOutlet weak var txtSearchStore: UITextField!
    @IBOutlet weak var vw_navigation: UIView!
    @IBOutlet weak var cns_txtSearch_height: NSLayoutConstraint!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    
    var arAllStoreList : [clsBusiness] = []
    var arSearchedStoreList : [clsBusiness] = []
    var SearchedText = ""
    var cell_height = 50.0
    var arDefaultResult : [clsBusiness] = []
    var currentString = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.getListing()
        self.tblResult.register(UINib.init(nibName: "SearchStoreListTblCell", bundle: nil), forCellReuseIdentifier: "SearchStoreListTblCell")
            
        self.txtSearchStore.layer.cornerRadius = 6
        self.txtSearchStore.layer.borderWidth = 1
        self.txtSearchStore.layer.borderColor = UIColor.ColorCodes.NewsSeperator.cgColor
        
        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        //self.view.backgroundColor = UIColor.ColorCodes.navigationbar
        self.txtSearchbox.text = self.SearchedText
        self.txtSearchStore.addRightButtonOnKeyboardWithText("Cancel", target: self, action: #selector(self.dismissKeyboard), titleText: "")
        //self.SetUpSortTableLayout()
      //  self.act_indicator.startAnimating()
        
//        for i in 1...100
//        {
//            self.arAllStoreList.append("\(i)")
//        }
        
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
            self.cns_txtSearch_height.constant = 44
            self.cell_height = 70.0
        }
        else
        {
            self.cns_txtSearch_height.constant = 34
        }
        
        // Create a padding view for padding on left
        self.txtSearchStore.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: self.txtSearchStore.frame.height))
        self.txtSearchStore.leftViewMode = .always
        self.txtSearchStore.rightView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: self.txtSearchStore.frame.height))
        self.txtSearchStore.rightViewMode = .always
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
    }
    
    override func viewWillDisappear(_ animated: Bool) {
      
    }
 
    
    @objc func dismissKeyboard()
    {
        self.txtSearchStore.text = ""
        self.txtSearchStore.resignFirstResponder()
        self.arSearchedStoreList.removeAll()
        self.currentString = ""
        self.tblResult.reloadData()
    }
    

    func textFieldShouldReturn(_ textField: UITextField) -> Bool
    {
        self.txtSearchStore.resignFirstResponder()
        return true
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool
    {
        let  char = string.cString(using: String.Encoding.utf8)!
        let isBackSpace = strcmp(char, "\\b")

        if (isBackSpace == -92)
        {
            if(self.txtSearchStore.text!.count > 0)
            {
                let end = self.txtSearchStore.text!.index(self.txtSearchStore.text!.endIndex, offsetBy: -1)
                let substring = self.txtSearchStore.text![..<end]
                self.currentString = String(substring)
                print("Backspace was pressed")
                self.arSearchedStoreList = self.arAllStoreList.filter({ $0.Name.lowercased().contains(substring.lowercased())})
                self.tblResult.reloadData()
            }
        }
        else
        {
            self.arSearchedStoreList = self.arAllStoreList.filter({ $0.Name.lowercased().contains((self.txtSearchStore.text! + string).lowercased())})
            if(self.currentString == "" && self.arSearchedStoreList.count > 0)
            {
                AppDelegate.sharedDelegate().ArLastSearchedBusiness.insert(contentsOf: self.arSearchedStoreList.map({ $0.Id}), at: 0)
                AppDelegate.sharedDelegate().ArLastSearchedBusiness = AppDelegate.sharedDelegate().ArLastSearchedBusiness.removeDuplicates()
                self.arDefaultResult.insert(contentsOf: self.arSearchedStoreList , at: 0)
                self.arDefaultResult = self.arDefaultResult.filterDuplicates { $0.Id == $1.Id }
                
                if(AppDelegate.sharedDelegate().ArLastSearchedBusiness.count > 10)
                {
                    AppDelegate.sharedDelegate().ArLastSearchedBusiness = Array(AppDelegate.sharedDelegate().ArLastSearchedBusiness.prefix(10))
                   self.arDefaultResult = Array(self.arDefaultResult.prefix(10))
                }
                
                CommonUtility.shared.setLatestSearch(Lsrc: AppDelegate.sharedDelegate().ArLastSearchedBusiness)
            }
            else if(self.currentString.count > 0 && self.arSearchedStoreList.count > 0)
            {
                for i in 0..<self.arSearchedStoreList.count
                {
                    if(AppDelegate.sharedDelegate().ArLastSearchedBusiness.contains(self.arSearchedStoreList[i].Id))
                    {
                        let id = self.arSearchedStoreList[i].Id!
                        AppDelegate.sharedDelegate().ArLastSearchedBusiness.remove(at: AppDelegate.sharedDelegate().ArLastSearchedBusiness.firstIndex(of: id)!)
                        AppDelegate.sharedDelegate().ArLastSearchedBusiness.insert(id, at: 0)
                    }
                    
                    if(self.arDefaultResult.contains(self.arSearchedStoreList[i]))
                    {
                        let obj = self.arSearchedStoreList[i]
                        self.arDefaultResult.remove(at: self.arDefaultResult.firstIndex(of: obj)!)
                        self.arDefaultResult.insert(obj, at: 0)
                    }
                }
                
                if(AppDelegate.sharedDelegate().ArLastSearchedBusiness.count > 10)
                {
                    AppDelegate.sharedDelegate().ArLastSearchedBusiness = Array(AppDelegate.sharedDelegate().ArLastSearchedBusiness.prefix(10))
                   self.arDefaultResult = Array(self.arDefaultResult.prefix(10))
                }
                
                 CommonUtility.shared.setLatestSearch(Lsrc: AppDelegate.sharedDelegate().ArLastSearchedBusiness )
            }
            self.currentString = self.txtSearchStore.text! + string
            self.tblResult.reloadData()
        }
        return true
    }
    
    
    @IBAction func btnBack_Clicked(_ sender: Any) {
        self.navigationController?.popViewController(animated: false)
    }
    
    @IBAction func btnHome_Clicked(_ sender: Any) {
       AppDelegate.sharedDelegate().loadTabView()
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat
    {
        return CGFloat(self.cell_height)
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if(self.currentString.count > 0)
        {
            return self.arSearchedStoreList.count
        }
        else
        {
            return self.arDefaultResult.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let cell = tableView.dequeueReusableCell(withIdentifier: "SearchStoreListTblCell", for: indexPath) as! SearchStoreListTblCell
                   cell.selectionStyle = .none
        if(self.currentString.count > 0)
        {
            cell.lblBusinessTitle.text = self.arSearchedStoreList[indexPath.row].Name
            cell.lblBusinessAddress.text = self.arSearchedStoreList[indexPath.row].Address
            if(self.arSearchedStoreList[indexPath.row].Logo.count > 0)
            {
                cell.imgNews!.sd_setImage(with: URL(string: self.arSearchedStoreList[indexPath.row].Logo.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
            }
        }
        else
        {
            cell.lblBusinessTitle.text = self.arDefaultResult[indexPath.row].Name
            cell.lblBusinessAddress.text = self.arDefaultResult[indexPath.row].Address
            if(self.arDefaultResult[indexPath.row].Logo.count > 0)
            {
                cell.imgNews!.sd_setImage(with: URL(string: self.arDefaultResult[indexPath.row].Logo.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
            }
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        let storeDetailsVC = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "StoreDetailsViewController") as! StoreDetailsViewController
        if(self.currentString.count > 0)
        {
            storeDetailsVC.businessId = self.arSearchedStoreList[indexPath.row].Id
        }
        else
        {
            storeDetailsVC.businessId = self.arDefaultResult[indexPath.row].Id
        }
        self.tabBarController?.tabBar.isHidden = true
        self.navigationController?.pushViewController(storeDetailsVC, animated: false)
    }
    
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView)
    {
        self.view.endEditing(true)
    }
    
    // MARK: - call service
    func getListing()
    {
           self.act_indicator.startAnimating()
           self.view.isUserInteractionEnabled = false
           NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.get_directory_search_list_api, parameters: nil)
           {
                (response) in
                          
               self.act_indicator.stopAnimating()
               self.view.isUserInteractionEnabled = true
               
               if (response.error == nil)
               {
                   if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                   {
                        self.arAllStoreList = response.result[MainResponseListingConstant.keyBusinessSearchResult].arrayValue.compactMap(clsBusiness.init)
                        AppDelegate.sharedDelegate().ArLastSearchedBusiness = CommonUtility.shared.getLatestSearch()
                        if(AppDelegate.sharedDelegate().ArLastSearchedBusiness.count == 0)
                        {
                            if(self.arAllStoreList.count > 10)
                            {
                                self.arDefaultResult = Array(self.arAllStoreList.prefix(10))
                            }
                            else
                            {
                                self.arDefaultResult = self.arAllStoreList
                            }
                            AppDelegate.sharedDelegate().ArLastSearchedBusiness.insert(contentsOf: self.arDefaultResult.map({ $0.Id}), at: 0)
                            
                        }
                        else
                        {
                            for i in 0..<AppDelegate.sharedDelegate().ArLastSearchedBusiness.count
                            {
                                let indexArray = self.arAllStoreList.enumerated().filter({ $0.element.Id == AppDelegate.sharedDelegate().ArLastSearchedBusiness[i] }).map({ $0.offset })
                                //let indx = indexArray[0]
                                self.arDefaultResult.append(self.arAllStoreList[indexArray[0]])
                            }
                            //let indexArray = self.arAllStoreList.enumerated().filter({ AppDelegate.sharedDelegate().ArLastSearchedBusiness.contains($0.element.Id)}).map({ $0.offset })
                            
                            //self.arDefaultResult = indexArray.map { self.arAllStoreList[$0] }
                        }
                       self.tblResult.reloadData()
                       print("all is ..\(self.arAllStoreList)")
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
