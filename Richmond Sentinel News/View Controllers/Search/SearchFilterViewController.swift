//
//  SearchFilterViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-21.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class SearchFilterViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {


    @IBOutlet weak var tblArticleCategories: UITableView!
    @IBOutlet weak var tblAuthors: UITableView!
    @IBOutlet weak var vw_navigation: UIView!
    @IBOutlet weak var tblArtCat_height: NSLayoutConstraint!
    @IBOutlet weak var tblAuth_height: NSLayoutConstraint!
    @IBOutlet weak var btnArticle : UIButton!
    @IBOutlet weak var btnVideo : UIButton!
    @IBOutlet weak var btnAuthor : UIButton!
    @IBOutlet weak var btnDateRange : UIButton!
    @IBOutlet weak var lblDateRange : UILabel!
    @IBOutlet weak var lblDateRange_width: NSLayoutConstraint!
    
    var FilteringFor = ""
    var arr_categories = [ClsCategory]()
    var arr_selected_author = [Int]()
    var arr_selected_category = [Int]()

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.tblAuthors.register(UINib.init(nibName: "FilterOptionTblCell", bundle: nil), forCellReuseIdentifier: "FilterOptionTblCell")
        self.tblArticleCategories.register(UINib.init(nibName: "FilterOptionTblCell", bundle: nil), forCellReuseIdentifier: "FilterOptionTblCell")
        
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
            self.lblDateRange_width.constant = 124
        }
        else
        {
            self.lblDateRange_width.constant = 954
        }
        
        NotificationCenter.default.addObserver(self, selector: #selector(DateRangeSelected), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyDateRangeSelectedNotification), object: nil)
        
        self.arr_categories = AppDelegate.sharedDelegate().MoreCategoryArray.filter({ $0.IsActualCategory == "1"})
        
        self.tblArtCat_height.constant = CGFloat(self.arr_categories.count * 44)
        self.tblAuth_height.constant = CGFloat(AppDelegate.sharedDelegate().AuthorArray.count * 44)
        
        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        //self.view.backgroundColor = UIColor.ColorCodes.navigationbar
        
        if(self.FilteringFor == "BookMark")
        {
            if(AppDelegate.sharedDelegate().isDateFilterApplied_for_bookmark)
            {
                 self.btnDateRange.isSelected = true
                 self.setDateRangeLabel_for_bookmark()
            }
            
            self.arr_selected_author = AppDelegate.sharedDelegate().arr_selected_author_for_bookmark
            self.arr_selected_category = AppDelegate.sharedDelegate().arr_selected_category_for_bookmark
            
            if(AppDelegate.sharedDelegate().isVideos_selected_for_bookmark)
            {
                self.btnVideo.isSelected = true
            }
            
        }
        else if(self.FilteringFor == "Search")
        {
            if(AppDelegate.sharedDelegate().isDateFilterApplied_for_search)
            {
                self.btnDateRange.isSelected = true
                self.setDateRangeLabel_for_search()
            }
            
            self.arr_selected_author = AppDelegate.sharedDelegate().arr_selected_author_for_search
            self.arr_selected_category = AppDelegate.sharedDelegate().arr_selected_category_for_search
            
            if(AppDelegate.sharedDelegate().isVideos_selected_for_search)
            {
                self.btnVideo.isSelected = true
            }
        }
        
        if(self.arr_selected_author.count > 0)
        {
            self.btnAuthor.isSelected = true
        }
        if(self.arr_selected_category.count > 0)
        {
            self.btnArticle.isSelected = true
        }
        // Do any additional setup after loading the view.
    }
    

    @IBAction func btnBack_Clicked(_ sender: Any) {
        self.navigationController?.popViewController(animated: false)
    }
    
    @IBAction func btnHome_Clicked(_ sender: Any) {
        AppDelegate.sharedDelegate().loadTabView()
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 44.0
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        if(tableView == self.tblAuthors)
        {
            return AppDelegate.sharedDelegate().AuthorArray.count
        }
        else
        {
            return self.arr_categories.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "FilterOptionTblCell", for: indexPath) as! FilterOptionTblCell
        
        cell.selectionStyle = .none
      
        if(tableView == self.tblAuthors)
        {
            let author = AppDelegate.sharedDelegate().AuthorArray[indexPath.row]
            cell.lblSortOption.text = author.Name
            cell.btnCheckMark.tag = author.Id
            cell.btnCheckMark.addTarget(self, action: #selector(AuthorSelected), for: .touchUpInside)
            if(self.arr_selected_author.contains(author.Id))
            {
                cell.btnCheckMark.isSelected = true
            }
            else
            {
                cell.btnCheckMark.isSelected = false
            }
        }
        else
        {
            let cat = self.arr_categories[indexPath.row]
            cell.lblSortOption.text = cat.CategoryName
            cell.btnCheckMark.tag = cat.CategoryId
            cell.btnCheckMark.addTarget(self, action: #selector(CategorySelected), for: .touchUpInside)
            if(self.arr_selected_category.contains(cat.CategoryId))
            {
                cell.btnCheckMark.isSelected = true
            }
            else
            {
                cell.btnCheckMark.isSelected = false
            }
            
            if(cat.Level == "0")
            {
                cell.left_margin.constant = 48
            }
            else
            {
                cell.left_margin.constant = 84
            }
        }
      
        return cell
    }
        
    @objc func AuthorSelected(btn : UIButton)
    {
        btn.isSelected = !btn.isSelected
        if(btn.isSelected)
        {
            self.arr_selected_author.append(btn.tag)
            self.btnAuthor.isSelected = true
        }
        else if(self.arr_selected_author.contains(btn.tag))
        {
            self.arr_selected_author.remove(at: self.arr_selected_author.firstIndex(of: btn.tag)!)
        }
        if(self.arr_selected_author.count == 0)
        {
            self.btnAuthor.isSelected = false
        }
    }
    
    @objc func CategorySelected(btn : UIButton)
    {
        btn.isSelected = !btn.isSelected
        if(btn.isSelected)
        {
            self.arr_selected_category.append(btn.tag)
        }
        else if(self.arr_selected_category.contains(btn.tag))
        {
            self.arr_selected_category.remove(at: self.arr_selected_category.firstIndex(of: btn.tag)!)
        }
        
        let matchedObjs = self.arr_categories.filter({$0.CategoryId == btn.tag})
        let objCat = matchedObjs[0]
        if(objCat.ParentId == 0)
        {
            let objChildIDs = self.arr_categories.filter({$0.ParentId == btn.tag}).map({ $0.CategoryId})
            
            if(btn.isSelected)
            {
                objChildIDs.forEach{
                    if(!self.arr_selected_category.contains($0!)){ self.arr_selected_category.append($0!)}
                }
            }
            else
            {
                objChildIDs.forEach{
                    if(self.arr_selected_category.contains($0!)){ self.arr_selected_category.remove(at: self.arr_selected_category.firstIndex(of: $0!)!)}
                }
            }
            self.tblArticleCategories.reloadData()
        }
        else
        {
            let parents = self.arr_categories.filter({$0.CategoryId == objCat.ParentId}).map({ $0.CategoryId})
            let parent = parents[0]
            
            if(btn.isSelected)
            {
                if(!self.arr_selected_category.contains(parent!))
                {
                    self.arr_selected_category.append(parent!)
                    self.tblArticleCategories.reloadData()
                }
            }
            else
            {
                let objChildIDs = self.arr_categories.filter({$0.ParentId == objCat.ParentId}).map({ $0.CategoryId})
                
                var allnotSelected = true
                for catID in objChildIDs
                {
                    if(self.arr_selected_category.contains(catID!))
                    {
                        allnotSelected = false
                        break
                    }
                }
                
                if(allnotSelected && self.arr_selected_category.contains(parent!))
                {
                     self.arr_selected_category.remove(at: self.arr_selected_category.firstIndex(of: parent!)!)
                     self.tblArticleCategories.reloadData()
                }
            }
        
        }
        
        if(self.arr_selected_category.count == 0)
        {
            self.btnArticle.isSelected = false
        }
        else
        {
          self.btnArticle.isSelected = true
        }
    }
    
    @IBAction func btn_Article_Clicked(_ sender: Any)
    {
        let btn = sender as! UIButton
        btn.isSelected = !btn.isSelected
        
        if(btn.isSelected)
        {
            self.arr_selected_category = self.arr_categories.map({ $0.CategoryId})
        }
        else
        {
            self.arr_selected_category.removeAll()
        }
        self.tblArticleCategories.reloadData()
    }
    
    @IBAction func btn_Videos_Clicked(_ sender: Any)
    {
        let btn = sender as! UIButton
        btn.isSelected = !btn.isSelected
    }
    
    @IBAction func btn_Authors_Clicked(_ sender: Any)
    {
        let btn = sender as! UIButton
        btn.isSelected = !btn.isSelected
        
        if(btn.isSelected)
        {
            self.arr_selected_author = AppDelegate.sharedDelegate().AuthorArray.map({ $0.Id})
        }
        else
        {
            self.arr_selected_author.removeAll()
        }
        self.tblAuthors.reloadData()
    }
    
    @IBAction func btn_Date_Range_Clicked(_ sender: Any)
    {
        let btn = sender as! UIButton
        //btn.isSelected = !btn.isSelected
        if(btn.isSelected)
        {
            btn.isSelected = false
        }
        else
        {
            //let ViewControllerClass = LoadViewExampleViewController.self
            let CalendarVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "CalendarViewController") as! CalendarViewController
            CalendarVC.FilteringFor = self.FilteringFor
            self.navigationController?.pushViewController(CalendarVC, animated: true)
        }
    }
    
    @IBAction func Date_Label_Clicked(_ sender: Any)
    {
        let CalendarVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "CalendarViewController") as! CalendarViewController
        CalendarVC.FilteringFor = self.FilteringFor
        self.navigationController?.pushViewController(CalendarVC, animated: true)
    }
    
    
    @IBAction func btn_Apply_Clicked(_ sender: Any)
    {
        var filteringOption = [String : String]()
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        if(self.FilteringFor == "BookMark")
        {
            AppDelegate.sharedDelegate().arr_selected_category_for_bookmark = self.arr_selected_category
            AppDelegate.sharedDelegate().arr_selected_author_for_bookmark = self.arr_selected_author
            
            if(self.btnArticle.isSelected)
            {
                let strArray = self.arr_selected_category.map({ "\($0)"})
                filteringOption[GetBookmarkListKey.keyCategoryIds] = strArray.joined(separator:",")
            }
            else
            {
                filteringOption[GetBookmarkListKey.keyCategoryIds] = ""
            }
            
            if(self.btnAuthor.isSelected)
            {
                let strArray = self.arr_selected_author.map({ "\($0)"})
                filteringOption[GetBookmarkListKey.keyAuthorIds] = strArray.joined(separator:",")
            }
            else
            {
                filteringOption[GetBookmarkListKey.keyAuthorIds] = ""
            }
            
            if(self.btnDateRange.isSelected)
            {
                AppDelegate.sharedDelegate().isDateFilterApplied_for_bookmark = true
                filteringOption[GetBookmarkListKey.keyStartDate] = "\(dateFormatter.string(from: AppDelegate.sharedDelegate().StartDateRange_for_bookmark!))"
                filteringOption[GetBookmarkListKey.keyEndDate] = "\(dateFormatter.string(from: AppDelegate.sharedDelegate().EndDateRange_for_bookmark!))"
            }
            else
            {
                AppDelegate.sharedDelegate().isDateFilterApplied_for_bookmark = false
                filteringOption[GetBookmarkListKey.keyStartDate] = ""
                filteringOption[GetBookmarkListKey.keyEndDate] = ""
            }
            
            if(self.btnVideo.isSelected)
            {
                AppDelegate.sharedDelegate().isVideos_selected_for_bookmark = true
                filteringOption[GetBookmarkListKey.keyIsVideoIncluded] = "1"
            }
            else
            {
                AppDelegate.sharedDelegate().isVideos_selected_for_bookmark = false
                filteringOption[GetBookmarkListKey.keyIsVideoIncluded] = "0"
            }
            
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyBookmarkFilterAppliedNotification), object: nil, userInfo: filteringOption)
        }
        else if(self.FilteringFor == "Search")
        {
            AppDelegate.sharedDelegate().arr_selected_category_for_search = self.arr_selected_category
            AppDelegate.sharedDelegate().arr_selected_author_for_search = self.arr_selected_author
            
            if(self.btnArticle.isSelected)
            {
                let strArray = self.arr_selected_category.map({ "\($0)"})
                filteringOption[SearchResultListKey.keyCategoryIds] = strArray.joined(separator:",")
            }
            else
            {
                filteringOption[SearchResultListKey.keyCategoryIds] = ""
            }
            
            if(self.btnAuthor.isSelected)
            {
                let strArray = self.arr_selected_author.map({ "\($0)"})
                filteringOption[SearchResultListKey.keyAuthorIds] = strArray.joined(separator:",")
            }
            else
            {
                filteringOption[SearchResultListKey.keyAuthorIds] = ""
            }
            
            if(self.btnDateRange.isSelected)
            {
                AppDelegate.sharedDelegate().isDateFilterApplied_for_search = true
                filteringOption[SearchResultListKey.keyStartDate] = "\(dateFormatter.string(from: AppDelegate.sharedDelegate().StartDateRange_for_search!))"
                filteringOption[SearchResultListKey.keyEndDate] = "\(dateFormatter.string(from: AppDelegate.sharedDelegate().EndDateRange_for_search!))"
            }
            else
            {
                AppDelegate.sharedDelegate().isDateFilterApplied_for_search = false
                filteringOption[SearchResultListKey.keyStartDate] = ""
                filteringOption[SearchResultListKey.keyEndDate] = ""
            }
            
            if(self.btnVideo.isSelected)
            {
                AppDelegate.sharedDelegate().isVideos_selected_for_search = true
                filteringOption[SearchResultListKey.keyIsVideoIncluded] = "1"
            }
            else
            {
                AppDelegate.sharedDelegate().isVideos_selected_for_search = false
                filteringOption[SearchResultListKey.keyIsVideoIncluded] = "0"
            }
            
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keySearchFilterAppliedNotification), object: nil, userInfo: filteringOption)
        }
        
        self.navigationController?.popViewController(animated: false)
    }
    
    @objc func DateRangeSelected(notification : NSNotification)
    {
       if(self.FilteringFor == "BookMark")
       {
            self.setDateRangeLabel_for_bookmark()
       }
       else if(self.FilteringFor == "Search")
       {
            self.setDateRangeLabel_for_search()
       }
       self.btnDateRange.isSelected = true
    }
    
    func setDateRangeLabel_for_bookmark()
    {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMM d, yyyy"
        self.lblDateRange.text = dateFormatter.string(from: AppDelegate.sharedDelegate().StartDateRange_for_bookmark!) + " - " + dateFormatter.string(from: AppDelegate.sharedDelegate().EndDateRange_for_bookmark!)
    }
    
    func setDateRangeLabel_for_search()
    {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMM d, yyyy"
        self.lblDateRange.text = dateFormatter.string(from: AppDelegate.sharedDelegate().StartDateRange_for_search!) + " - " + dateFormatter.string(from: AppDelegate.sharedDelegate().EndDateRange_for_search!)
    }
   
}
