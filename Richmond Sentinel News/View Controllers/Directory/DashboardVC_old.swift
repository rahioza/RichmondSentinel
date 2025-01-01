//
//  DashboardVC.swift
//  StepsApp
//
//  Created by Intelli on 2021-02-25.
//  Copyright © 2021 Intelli. All rights reserved.
//

import UIKit
import Charts
import MBCircularProgressBar

class DashboardVC_old: UIViewController, UITableViewDelegate, UITableViewDataSource, ChartViewDelegate
{

    @IBOutlet weak var vw_navigation: UIView!
    @IBOutlet weak var tblScores: UITableView!
    @IBOutlet weak var lbl_totalStepsCount: UILabel!
    @IBOutlet weak var lbl_todayStepsCount: UILabel!
    @IBOutlet weak var lbl_userRank: UILabel!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet weak var img_userImage: UIImageView!
    @IBOutlet weak var lbl_userName: UILabel!
    @IBOutlet weak var btn_LeaderBoard: UIButton!
    @IBOutlet weak var btn_Statistic: UIButton!
    @IBOutlet weak var vw_leaderBoard: UIView!
    @IBOutlet weak var vw_statistic: UIView!
    @IBOutlet weak var lblStatisticDateTitle: UILabel!
    @IBOutlet weak var btn_Next_Stat: UIButton!
    @IBOutlet weak var btn_Prev_stat: UIButton!
    @IBOutlet weak var btn_segment : UISegmentedControl!
    @IBOutlet weak var barChartView: BarChartView!
    @IBOutlet weak var lblStats: UILabel!
    @IBOutlet weak var vw_transScore: UIView!
    @IBOutlet weak var vw_innerScore: UIView!
    @IBOutlet weak var img_platform: UIImageView!
    @IBOutlet weak var img_cup_gold: UIImageView!
    @IBOutlet weak var img_cup_silver: UIImageView!
    @IBOutlet weak var img_cup_bronze: UIImageView!
    @IBOutlet weak var silver_bottom: NSLayoutConstraint!
    @IBOutlet weak var bronze_bottom: NSLayoutConstraint!
    @IBOutlet weak var silver_right: NSLayoutConstraint!
    @IBOutlet weak var bronze_left: NSLayoutConstraint!
    @IBOutlet weak var gold_top: NSLayoutConstraint!
    
    @IBOutlet weak var img_user1: UIImageView!
    @IBOutlet weak var img_user2: UIImageView!
    @IBOutlet weak var img_user3: UIImageView!
    @IBOutlet weak var lbl_user1: UILabel!
    @IBOutlet weak var lbl_user2: UILabel!
    @IBOutlet weak var lbl_user3: UILabel!
    @IBOutlet weak var vw_yourProgress: UIView!
    @IBOutlet weak var yourProgress_height: NSLayoutConstraint!
    @IBOutlet weak var yourProgress_top: NSLayoutConstraint!
    @IBOutlet weak var yourProgress_Bottom: NSLayoutConstraint!
    @IBOutlet weak var img_userImage_height: NSLayoutConstraint!
    @IBOutlet weak var img_userSteps_height: NSLayoutConstraint!
    @IBOutlet weak var vw_Progress: MBCircularProgressBarView!
    
    @IBOutlet weak var FlagTop: NSLayoutConstraint!
    @IBOutlet weak var FlagLeading: NSLayoutConstraint!
    @IBOutlet weak var FlagTrailing: NSLayoutConstraint!
    @IBOutlet weak var InnerViewTopPadding: NSLayoutConstraint!
    @IBOutlet weak var InnerViewLeftPadding: NSLayoutConstraint!
    @IBOutlet weak var InnerViewRightPadding: NSLayoutConstraint!
    @IBOutlet weak var ProgressViewTopPadding: NSLayoutConstraint!
    @IBOutlet weak var ProgressViewLeftPadding: NSLayoutConstraint!
    @IBOutlet weak var ProgressViewRightPadding: NSLayoutConstraint!
    @IBOutlet weak var StepsIconTopPadding: NSLayoutConstraint!
    @IBOutlet weak var PlatformLeading: NSLayoutConstraint!
    @IBOutlet weak var PlatformTrailing: NSLayoutConstraint!
    @IBOutlet weak var ImgWinnerHeight: NSLayoutConstraint!
    @IBOutlet weak var TblLeading: NSLayoutConstraint!
    @IBOutlet weak var TblTrailing: NSLayoutConstraint!
    @IBOutlet weak var scoreViewTopPadding: NSLayoutConstraint!
    @IBOutlet weak var scoreTopPadding: NSLayoutConstraint!
    @IBOutlet weak var scoreBottomPadding: NSLayoutConstraint!
    @IBOutlet weak var StepsIconBottomPadding: NSLayoutConstraint!
    @IBOutlet weak var imgUser_left: NSLayoutConstraint!
    @IBOutlet weak var lblRank_left: NSLayoutConstraint!
    
    @IBOutlet weak var lbl_user1Bottom: NSLayoutConstraint!
    @IBOutlet weak var lbl_user2Bottom: NSLayoutConstraint!
    @IBOutlet weak var lbl_user3Bottom: NSLayoutConstraint!
    
    @IBOutlet weak var img_walking_left: NSLayoutConstraint!
    @IBOutlet weak var vw_statesOuter1: UIView!
    @IBOutlet weak var vw_statesInner1: UIView!
    @IBOutlet weak var vw_statesOuter2: UIView!
    @IBOutlet weak var vw_statesInner2: UIView!
    @IBOutlet weak var vw_statesOuter3: UIView!
    @IBOutlet weak var vw_statesInner3: UIView!
    
    
    var chartLabels: [String]!
    
    var arUsers : [ClsUser] = []
    var userRank : Int = 1
    var currentSelection = "D"
    var selectedDate = Date()
    let fmt = NumberFormatter()
    var arDates : [Date] = []
    var arStates : [Double] = []
    var noOfRecords = 10
    var isShowCells : [Int] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        appDelegate.blockRotation = true
        self.getListing()
        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        self.tblScores.register(UINib(nibName: "LeaderBoardTblCell", bundle: nil), forCellReuseIdentifier: "LeaderBoardTblCell")
        self.tblScores.backgroundColor = UIColor.clear
        
        self.btn_segment.tintColor = UIColor.white
        if #available(iOS 13.0, *) {
           
            //self.btn_segment.backgroundColor = UIColor.white
            
            self.btn_segment.backgroundColor = UIColor.clear
            self.btn_segment.layer.borderColor = UIColor.white.cgColor
            self.btn_segment.layer.borderWidth = 1
            self.btn_segment.selectedSegmentTintColor = UIColor.white
            self.btn_segment.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: UIColor.ColorCodes.StepsCountViewFontColor], for: .normal)
            self.btn_segment.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: UIColor.white], for: .selected)
                       
//            let tintColorImage = self.image(with: UIColor.ColorCodes.homeSelectedCategory)
//             //   UIImage(color: UIColor.ColorCodes.homeSelectedCategory)
//           //  Must set the background image for normal to something (even clear) else the rest won't work
//            //self.btn_segment.setBackgroundImage(self.image(with:.red), for: .normal, barMetrics: .default)
//            self.btn_segment.setBackgroundImage(tintColorImage, for: .selected, barMetrics: .default)
//            self.btn_segment.setBackgroundImage(self.image(with: UIColor.ColorCodes.homeSelectedCategory.withAlphaComponent(0.2)), for: .highlighted, barMetrics: .default)
//            self.btn_segment.setBackgroundImage(tintColorImage, for: [.highlighted, .selected], barMetrics: .default)
//            self.btn_segment.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: UIColor.ColorCodes.homeSelectedCategory], for: .normal)
//            self.btn_segment.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: UIColor.white], for: .selected)
//            self.btn_segment.setDividerImage(tintColorImage, forLeftSegmentState: .normal, rightSegmentState: .normal, barMetrics: .default)
//            self.btn_segment.selectedSegmentTintColor = UIColor.ColorCodes.homeSelectedCategory
//            self.btn_segment.layer.borderWidth = 1
//            self.btn_segment.layer.borderColor = UIColor.ColorCodes.homeSelectedCategory.cgColor
            
        } else {
            // Fallback on earlier versions
        }
        self.lblStatisticDateTitle.text = self.selectedDate.toString(dateFormat: "dd-MMM-yyyy")
        self.SetStepsCount()
        //let fromDate = Date(timeIntervalSinceNow: -86400 * 7)
                
        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
              self.FlagTop.constant  = 25
              self.FlagLeading.constant = 175
              self.FlagTrailing.constant = 175
              self.InnerViewTopPadding.constant = 30
              self.InnerViewLeftPadding.constant = 30
              self.InnerViewRightPadding.constant = -30
              self.ProgressViewTopPadding.constant = 18
              self.ProgressViewLeftPadding.constant = 18
              self.ProgressViewRightPadding.constant = 18
              self.StepsIconTopPadding.constant = 75
              self.PlatformLeading.constant = 202
              self.PlatformTrailing.constant = 202
              self.ImgWinnerHeight.constant = 60
              self.TblLeading.constant = 85
              self.TblTrailing.constant = 85
              self.scoreViewTopPadding.constant = 41
              self.scoreTopPadding.constant = 15
              self.scoreBottomPadding.constant = 35
              self.StepsIconBottomPadding.constant = 25
              self.yourProgress_Bottom.constant = 14
              self.img_userImage_height.constant = 55
              self.img_userSteps_height.constant = 41
              self.imgUser_left.constant = 18
              self.lblRank_left.constant = 30
        }
        else if #available(iOS 11.0, *) {
            let window = UIApplication.shared.keyWindow
            if(window?.safeAreaInsets.bottom == 0)
            {
                self.FlagTop.constant  = 16
                self.FlagLeading.constant = 55
                self.FlagTrailing.constant = 55
                self.PlatformLeading.constant = 62
                self.PlatformTrailing.constant = 62
                self.yourProgress_Bottom.constant = 7
                self.ImgWinnerHeight.constant = 38
            }
        }
        
        self.img_walking_left.constant = -(34 * self.view.frame.size.width / 320)
        self.gold_top.constant = 9.5 + self.ImgWinnerHeight.constant + self.lbl_user1.frame.size.height
//        self.lbl_user1Bottom.constant = -self.gold_top.constant
//        self.lbl_user2Bottom.constant = -self.gold_top.constant
//        self.lbl_user3Bottom.constant = -self.gold_top.constant
                
        self.btn_segment.setTitleTextAttributes([NSAttributedString.Key.font: CustomFont.getHelveticaRegularWithSize(size: ((UIDevice.current.userInterfaceIdiom == .pad) ? 19 : 14))], for: .normal) //19
        
        NotificationCenter.default.addObserver(self, selector: #selector(StepsCountUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyStepsCountUpdated), object: nil)
        
        barChartView.delegate = self
        barChartView.noDataText = "Steps data not available."
        barChartView.drawBarShadowEnabled = false
        barChartView.drawValueAboveBarEnabled = false
        barChartView.pinchZoomEnabled = false
        self.setDateTitle()
//        let xAxis = barChartView.xAxis
//        xAxis.labelPosition = .bottom
//        xAxis.labelFont = .systemFont(ofSize: 20)
//        xAxis.granularity = 1
//        xAxis.labelCount = 7
        //xAxis.valueFormatter = DayAxisValueFormatter(chart: barChartView)
        
        // Do any additional setup after loading the view.
    }
    
    func setChart(dataPoints: [String], values: [Double]) {
        //barChartView.noDataText = "You need to provide data for the chart."
        
        var dataEntries: [BarChartDataEntry] = []
        
        for i in 0..<dataPoints.count {
            let dataEntry = BarChartDataEntry(x: Double(i), y: values[i])
                //BarChartDataEntry(value: values[i], xIndex: i)
            dataEntries.append(dataEntry)
        }
        
        let chartDataSet = BarChartDataSet(entries: dataEntries, label: "Steps")
        chartDataSet.drawValuesEnabled = false
        chartDataSet.highlightEnabled = false
        let chartData = BarChartData(dataSet: chartDataSet)
            //BarChartData(xVals: months, dataSet: chartDataSet)
        chartData.barWidth = 0.4
        barChartView.data = chartData

        barChartView.legend.enabled = false
    
               
        self.barChartView.leftAxis.resetCustomAxisMax()
        self.barChartView.leftAxis.resetCustomAxisMin()
               
        if(self.arStates.filter({ $0 == 0.0}).count == self.arStates.count)
        {
            barChartView.leftAxis.axisMaximum = 50
            barChartView.leftAxis.axisMinimum = 2
            self.lblStats.text = "No Data"
         
        }
        else
        {
             // DispatchQueue.main.async {
//                self.barChartView.leftAxis.resetCustomAxisMax()
//                self.barChartView.leftAxis.resetCustomAxisMin()
           // }
        }
        
        
        self.barChartView.leftAxis.resetCustomAxisMax()
        self.barChartView.leftAxis.resetCustomAxisMin()
        
//        let set = barChartView as! BarLineChartViewBase
//        set.pinchZoomEnabled = false
        
        barChartView.rightAxis.enabled = false
       // barChartView.descriptionText = ""
        
        chartDataSet.colors = [UIColor.ColorCodes.StepsCountViewBgColor]
        //[UIColor(red: 230/255, green: 126/255, blue: 34/255, alpha: 1)]
//        chartDataSet.colors = ChartColorTemplates.colorful()
        
        //["1-30 days", "31-60 days", "61+ days"]
        barChartView.xAxis.valueFormatter = IndexAxisValueFormatter(values: self.chartLabels)
        barChartView.xAxis.granularity = 1.0
        barChartView.xAxis.granularityEnabled = true
        barChartView.xAxis.labelPosition = .bottom
        barChartView.xAxis.drawGridLinesEnabled = false
        barChartView.leftAxis.axisMinimum = 0.0
        barChartView.xAxis.labelFont = CustomFont.getHelveticaBoldWithSize(size: ((UIDevice.current.userInterfaceIdiom == .pad) ? 17 : 12)) //17
        barChartView.leftAxis.labelFont = CustomFont.getHelveticaBoldWithSize(size: ((UIDevice.current.userInterfaceIdiom == .pad) ? 17 : 12))
        barChartView.xAxis.labelTextColor = UIColor.ColorCodes.homeUnselectedCategory
        barChartView.leftAxis.labelTextColor = UIColor.ColorCodes.homeUnselectedCategory
        
//        barChartView.backgroundColor = UIColor(red: 189/255, green: 195/255, blue: 199/255, alpha: 1)
        
 //       barChartView.animate(xAxisDuration: 2.0, yAxisDuration: 2.0)
 //       barChartView.animate(xAxisDuration: 2.0, yAxisDuration: 2.0, easingOption: .EaseInBounce)
        
//        let ll = ChartLimitLine(limit: 10.0, label: "Target")
//        barChartView.rightAxis.addLimitLine(ll)
        
        self.view.isUserInteractionEnabled = true
        self.act_indicator.stopAnimating()
        
    }
    
    func chartValueSelected(chartView: ChartViewBase, entry: ChartDataEntry, dataSetIndex: Int, highlight: Highlight) {
      //  print("\(entry.value) in \(months[entry.xIndex])")
    }
    
    @IBAction func saveChart(sender: UIBarButtonItem) {
        //barChartView.saveToCameraRoll()
    }
    
    override func viewDidLayoutSubviews() {
                
        self.img_userImage.layer.cornerRadius = self.img_userImage.frame.size.height/2
        self.vw_transScore.layer.cornerRadius = self.vw_transScore.frame.size.width/2
        self.vw_innerScore.layer.cornerRadius = self.vw_innerScore.frame.size.width/2
        
        self.vw_statesOuter1.layer.cornerRadius = self.vw_statesOuter1.frame.size.width/2
        self.vw_statesInner1.layer.cornerRadius = self.vw_statesInner1.frame.size.width/2
        self.vw_statesOuter2.layer.cornerRadius = self.vw_statesOuter2.frame.size.width/2
        self.vw_statesInner2.layer.cornerRadius = self.vw_statesInner2.frame.size.width/2
        self.vw_statesOuter3.layer.cornerRadius = self.vw_statesOuter3.frame.size.width/2
        self.vw_statesInner3.layer.cornerRadius = self.vw_statesInner3.frame.size.width/2
        
        self.silver_bottom.constant = self.img_platform.frame.size.height * 91 / 269
        self.bronze_bottom.constant = self.img_platform.frame.size.height * 64 / 269
        
        self.silver_right.constant = (self.img_cup_gold.frame.size.width - self.img_cup_silver.frame.size.width)/2
        self.bronze_left.constant = (self.img_cup_gold.frame.size.width - self.img_cup_bronze.frame.size.width)/2
        
        self.img_user1.layer.cornerRadius = self.img_user1.frame.size.width/2
        self.img_user2.layer.cornerRadius = self.img_user1.frame.size.width/2
        self.img_user3.layer.cornerRadius = self.img_user1.frame.size.width/2
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if(AppDelegate.sharedDelegate().UserPic.contains("uploads"))
        {
            self.img_userImage.sd_setImage(with: URL(string: AppDelegate.sharedDelegate().UserPic.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
        }
        else
        {
            self.img_userImage.image = UIImage(named: "icon_profile_without_plus")
        }
        
       // self.img_userImage.layer.cornerRadius = self.img_userImage.frame.size.height/2
        
        self.tblScores.reloadData()
        let value = UIInterfaceOrientation.portrait.rawValue
        UIDevice.current.setValue(value, forKey: "orientation")
        //CommonUtility.shared.lockOrientation(.portrait)
        // Or to rotate and lock
        // AppUtility.lockOrientation(.portrait, andRotateTo: .portrait)
        
    }
//
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        appDelegate.blockRotation = false
        // Don't forget to reset when view is being removed
        //CommonUtility.shared.lockOrientation(.all)
    }
    
    @objc func StepsCountUpdated(notification : NSNotification)
    {
        self.SetStepsCount()
    }
    
    func SetStepsCount()
    {
        //Uncomment block rotation in view appear and appdelegate
        //uncomment live step updation and color
        //uncomment super script
        if(Int(self.vw_Progress.maxValue) != 0)
        {
            self.vw_Progress.value = CGFloat(Int(AppDelegate.sharedDelegate().todayAllCount)!)
        }
        self.lbl_todayStepsCount.text = AppDelegate.sharedDelegate().todayAllCount
        let totalStpCnt = CommonUtility.shared.getStepsCount()
        //fmt.numberStyle = .decimal
        self.lbl_totalStepsCount.text = totalStpCnt
        //fmt.string(from: NSNumber(value: (Int(totalStpCnt)!)))
        if(self.arUsers.count > 0 && self.userRank > 0)
        {
            if(self.userRank > 3 && self.userRank < 11)
            {
                self.arUsers[self.userRank - 1].TotalSteps = totalStpCnt
                self.tblScores.reloadRows(at: [IndexPath(row: (self.userRank - 1 - 3), section: 0)], with: .none)
            }
            if(self.userRank != 1 && self.userRank < 12)
            {
                if(Int(totalStpCnt)! > Int(self.arUsers[self.userRank - 2].TotalSteps)!)
                {
                    self.getListing()
                }
            }
        }
        
    }
    //64 --- 2nd
    //91 --- 3rd
    @IBAction func btnBack_Clicked(_ sender: Any) {
        self.navigationController?.popToRootViewController(animated: false)
    }
    
    @IBAction func btnHome_Clicked(_ sender: Any) {
        AppDelegate.sharedDelegate().loadTabView()
    }
    
    @IBAction func btnMore_Clicked(_ sender: Any) {
        
        let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)

        let cmAction  = UIAlertAction(title: "Edit Profile", style: .default , handler:{ (UIAlertAction)in

            let vc = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "EditProfileVC") as! EditProfileVC
            self.tabBarController?.tabBar.isHidden = true
            self.navigationController?.pushViewController(vc, animated: false)
        })
        
        alert.addAction(cmAction)
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler:{ (UIAlertAction)in
            print("User click Dismiss button")
        }))
        
        DispatchQueue.main.async
        {
            if ( UIDevice.current.model.range(of: "iPad") != nil)
            {
                alert.popoverPresentationController?.sourceView = self.view
                alert.popoverPresentationController?.sourceRect = self.view.bounds
                self.present(alert, animated: true, completion: nil)
            }
            else
            {
                self.present(alert, animated: true, completion: nil)
            }
        }
        
       
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int
    {
        return (self.arUsers.count > 3) ? self.arUsers.count - 3 : 0
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return (UIDevice.current.userInterfaceIdiom == .pad) ? 74.0 : 50.0
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        if(self.isShowCells[indexPath.row + 3] == 0)
        {
            cell.isHidden = true
        }
        else
        {
            cell.isHidden = false
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let cell = tableView.dequeueReusableCell(withIdentifier: "LeaderBoardTblCell", for: indexPath) as! LeaderBoardTblCell
        cell.selectionStyle = .none
        
        cell.lblPaddingTop.constant = (indexPath.row == 0) ? 9 : 2
        cell.lblPaddingBottom.constant = (indexPath.row == self.arUsers.count - 3 - 1) ? 9 : 2
        if(indexPath.row + 3 == self.userRank - 1)
        {
            cell.vw_container.backgroundColor = UIColor.ColorCodes.StepsCountViewBgColor
            cell.lblName.textColor = UIColor.white
            cell.lblSteps.textColor = UIColor.white
            cell.lblNumber.textColor = UIColor.white
            cell.imgSteps.image = UIImage(named: "icon_total_steps_white")
        }
        else
        {
            cell.vw_container.backgroundColor = UIColor.white
            cell.lblName.textColor = UIColor.ColorCodes.DataMainTitleColor
            cell.lblSteps.textColor = UIColor.ColorCodes.DataMainTitleColor
            cell.lblNumber.textColor = UIColor.ColorCodes.StepsCountViewFontColor
            cell.imgSteps.image = UIImage(named: "icon_total_steps")
        }
        
        cell.lblName.text = self.arUsers[indexPath.row + 3].UserName
        fmt.numberStyle = .decimal
        if(self.arUsers[indexPath.row + 3].TotalSteps.count > 0)
        {
            cell.lblSteps.text = fmt.string(from: NSNumber(value: (Int(self.arUsers[indexPath.row + 3].TotalSteps)!)))
        }
        else
        {
            cell.lblSteps.text = "0"
        }
        
        cell.lblNumber.text = self.arUsers[indexPath.row + 3].UserRank
        cell.imgPic.sd_setImage(with: URL(string: self.arUsers[indexPath.row + 3].UserProfilePic.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
        return cell
    }
    
    // MARK: - call service
    func getListing()
    {
         self.act_indicator.startAnimating()
         self.view.isUserInteractionEnabled = false
         NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.users_steps_listing_api, parameters: nil)
         {
              (response) in

             self.act_indicator.stopAnimating()
             self.view.isUserInteractionEnabled = true

             if (response.error == nil)
             {
                 if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                 {
                    //self.lbl_userRank.text = response.result[MainResponseListingConstant.keyUserRank].stringValue
                    let ordinalFormatter = NumberFormatter()
                    ordinalFormatter.numberStyle = .ordinal
                    
                    self.vw_Progress.maxValue = CGFloat(response.result[MainResponseListingConstant.keyUserMaxSteps].intValue)
                    if(Int(self.vw_Progress.maxValue) == 0)
                    {
                        self.vw_Progress.maxValue = 100
                    }
                    UIView.animate(withDuration: 0.5, delay: 0.1, options: [], animations: {
                        self.vw_Progress.value = CGFloat(Int(AppDelegate.sharedDelegate().todayAllCount)!)
                    }, completion: nil)
                    
                    self.userRank = response.result[MainResponseListingConstant.keyUserRank].intValue
                    let strRank = ordinalFormatter.string(from: NSNumber(value: self.userRank))

                    let font:UIFont? = UIFont(name: "Helvetica-Bold", size:((UIDevice.current.userInterfaceIdiom == .pad) ? 23 : 18))
                    let fontSuper:UIFont? = UIFont(name: "Helvetica", size:((UIDevice.current.userInterfaceIdiom == .pad) ? 18 : 13))
                    let attString:NSMutableAttributedString = NSMutableAttributedString(string: strRank!, attributes: [.font:font!])
                    attString.setAttributes([.font:fontSuper!,.baselineOffset:5], range: NSRange(location:strRank!.count-2,length:2))
                    self.lbl_userRank.attributedText = attString
                    
                    var delay = 0.0
                    var tableAnimationTime = 0.9 // 0.9
                    let GAPBetweenAnimation = 0.4 // 0.4
                    if(self.isShowCells.count > 0)
                    {
                        tableAnimationTime = 0.0
                    }
                    else
                    {
                        self.lbl_user1Bottom.constant = -(self.img_cup_gold.frame.size.height/2) - (self.lbl_user1.frame.size.height)
                        self.lbl_user2Bottom.constant = -(self.img_cup_silver.frame.size.height/2) - (self.lbl_user1.frame.size.height)
                        self.lbl_user3Bottom.constant = -(self.img_cup_bronze.frame.size.height/2) - (self.lbl_user1.frame.size.height) //+ self.ImgWinnerHeight.constant/2
                        self.view.layoutIfNeeded()
                    }
                    self.arUsers = response.result[MainResponseListingConstant.keyAllUsersListing].arrayValue.compactMap(ClsUser.init)
                    self.isShowCells.removeAll()
                    
                    self.arUsers.forEach({ _ in self.isShowCells.append(0)})

                    if(self.arUsers.count > 3)
                    {
                        self.tblScores.isHidden = true
                        self.tblScores.layer.cornerRadius = 15.0
                        self.tblScores.layer.borderWidth = 5.0
                        self.tblScores.layer.borderColor = UIColor.ColorCodes.StepsCounttblBorderColor.cgColor
                        self.tblScores.reloadData()
                        
                        self.tblScores.scrollToRow(at: IndexPath(row: self.arUsers.count - 4, section: 0), at: .bottom, animated: false)
                         self.tblScores.isHidden = false
                        
                        //                        UIView.animate(withDuration: 2.0, delay: 0.2, options: [], animations: {
                        //
                        //                            self.tblScores.scrollToRow(at: IndexPath(row: 0, section: 0), at: .top, animated: false)
                        //                              //self.view.layoutIfNeeded()
                        //                          }, completion: { _ in
                        //
                        //                          })
 
                        for i in (3...self.arUsers.count - 1).reversed()
                        {
                            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                                self.isShowCells[i] = 1
                                if(!(self.tblScores.bounds.contains(self.tblScores.rectForRow(at: IndexPath(row: i-3, section: 0)) )))
//                                if(!(self.tblScores.indexPathsForVisibleRows?.contains(IndexPath(row: i-3, section: 0)))!)
                                {
                                   self.tblScores.scrollToRow(at: IndexPath(row: i-3, section: 0), at: .bottom, animated: false)
                                }
                                self.tblScores.reloadRows(at: [IndexPath(row: i-3, section: 0)], with: .none)
                                if(i == 3)
                                {
                                    DispatchQueue.main.asyncAfter(deadline: .now() + (tableAnimationTime + GAPBetweenAnimation)) {
                                        self.img_user3.isHidden = false
                                    }
                                }
                            }
                            delay = delay + tableAnimationTime
                        }
                        
                        delay = delay + GAPBetweenAnimation
                        
//                        UIView.transition(
//                        with: self.tblScores,
//                        duration: 0.40,
//                        options: .transitionCurlDown,
//                        animations: {
//                        })
//                        self.tblScores.reloadSections([0], with: .bottom)
                    }
                    
                    
                    if(self.arUsers.count > 0)
                    {
                        var startTime = delay
                        let animationTime = 1.0
                        if(self.arUsers.count > 2)
                        {
                                
                                self.img_user3.sd_setImage(with: URL(string: self.arUsers[2].UserProfilePic.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
                                self.lbl_user3.text = self.arUsers[2].UserName
                              
                               
                                UIView.animate(withDuration: animationTime, delay: startTime, options: [], animations: {
                                    if(startTime == 0.0)
                                    {
                                       self.img_user3.isHidden = false
                                    }
                                    self.lbl_user3Bottom.constant = 4.5
                                    self.view.layoutIfNeeded()
                                }, completion: { _ in
                                    self.lbl_user3.isHidden = false
                                    self.img_user2.isHidden = false
                                })
                                startTime = startTime + animationTime
                        }
                        
                        if(self.arUsers.count > 1)
                        {
                               self.img_user2.sd_setImage(with: URL(string: self.arUsers[1].UserProfilePic.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
                               self.lbl_user2.text = self.arUsers[1].UserName
                                                              
                               UIView.animate(withDuration: animationTime, delay: startTime, options: [], animations: {
                                   if(startTime == 0.0)
                                   {
                                      self.img_user2.isHidden = false
                                   }
                                   self.lbl_user2Bottom.constant = 4.5
                                   self.view.layoutIfNeeded()
                               }, completion: { _ in
                                   self.lbl_user2.isHidden = false
                                   self.img_user1.isHidden = false
                               })
                               startTime = startTime + animationTime
                        }
                        
                        self.img_user1.sd_setImage(with: URL(string: self.arUsers[0].UserProfilePic.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
                        self.lbl_user1.text = self.arUsers[0].UserName
                                                
                        UIView.animate(withDuration: animationTime, delay: startTime, options: [], animations: {
                            if(startTime == 0.0)
                            {
                               self.img_user1.isHidden = false
                            }
                            self.lbl_user1Bottom.constant = 4.5
                            self.view.layoutIfNeeded()
                        }, completion: { _ in
                            self.lbl_user1.isHidden = false
                        })
                    }
                    
                    if(self.userRank < 11) //8
                    {
                        self.vw_yourProgress.isHidden = true
                        self.yourProgress_height.constant = 0
                        self.yourProgress_top.constant = 0
                    }
                    else
                    {
                        self.vw_yourProgress.isHidden = false
                        self.yourProgress_height.constant = (UIDevice.current.userInterfaceIdiom == .pad) ? 69 : 45//65
                        self.yourProgress_top.constant = 8
                        self.lbl_userName.text =  "Your Progress"//self.arUsers[10].UserName
                        self.vw_yourProgress.layer.cornerRadius = 10.0
                        self.vw_yourProgress.layer.borderWidth = 3.0
                        self.vw_yourProgress.layer.borderColor = UIColor.white.cgColor
                    }
                    
                     //print("all is ..\(self.arUsers)")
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
    
    
    func getStatistics()
    {
         var duration = ""
         if(self.btn_segment.selectedSegmentIndex == 0)
         {
            duration = "day"
         }
         else if(self.btn_segment.selectedSegmentIndex == 1)
         {
            duration = "week"
         }
         else if(self.btn_segment.selectedSegmentIndex == 2)
         {
            duration = "month"
         }
        
        let params = [GetStatisticsParam.keyDuration : duration, GetStatisticsParam.keyStartDate : self.selectedDate.toString(dateFormat: "yyyy-MM-dd")]
        
         self.act_indicator.startAnimating()
         self.view.isUserInteractionEnabled = false
         NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.steps_Statictics_api, parameters: params)
         {
              (response) in

             self.act_indicator.stopAnimating()
             self.view.isUserInteractionEnabled = true

             if (response.error == nil)
             {
                 if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                 {
                    
                    let ardt1 = response.result[MainResponseListingConstant.keyStatisticData].arrayValue.map({ $0["date"] })
                    print(ardt1)
//                     self.arUsers = response.result[MainResponseListingConstant.keyAllUsersListing].arrayValue.compactMap(ClsUser.init)
//                     self.tblScores.reloadData()
                     //print("all is ..\(self.arUsers)")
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
    
    @IBAction func btnTabChanged_Clicked(_ sender: Any)
    {
        let btn = sender as! UIButton
        if(btn.tag == 0)
        {
            self.btn_Statistic.isSelected = false
            self.btn_LeaderBoard.isSelected = true
            self.vw_statistic.isHidden = true
            self.vw_leaderBoard.isHidden = false
            self.getListing()
        }
        else
        {
            self.btn_Statistic.isSelected = true
            self.btn_LeaderBoard.isSelected = false
            self.vw_statistic.isHidden = false
            self.vw_leaderBoard.isHidden = true
            self.setDateTitle()
        }
    }
    
    @IBAction func StatisticCriteriaChanged(_ sender: Any)
    {
        self.setDateTitle()
    }
    
    func setDateTitleOld()
    {
        var StDate = Date()
        var EndDate = Date()
        switch self.btn_segment.selectedSegmentIndex
        {
           case 0:
               StDate = self.selectedDate
               EndDate = self.selectedDate
               self.lblStatisticDateTitle.text = self.selectedDate.toString(dateFormat: "dd-MMM-yyyy")
               self.chartLabels = ["12-6 AM", "6 AM-12 PM", "12-6 PM", "6 PM-12 AM"]
           case 1:
               StDate = self.selectedDate.startOfWeek!
               EndDate = self.selectedDate.endOfWeek!
               var startDay = StDate.toString(dateFormat: "d")
               var endDay = EndDate.toString(dateFormat: "d")
               if(Int(startDay)! > Int(endDay)!)
               {
                   startDay = StDate.toString(dateFormat: "d MMM")
                   endDay = EndDate.toString(dateFormat: "d MMM")
                   self.lblStatisticDateTitle.text = "\(startDay) - \(endDay) \(self.selectedDate.toString(dateFormat: "yyyy"))"
               }
               else
               {
                   self.lblStatisticDateTitle.text = "\(startDay) - \(endDay) \(self.selectedDate.toString(dateFormat: "MMM yyyy"))"
               }
               
               self.chartLabels = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
           case 2:
               StDate = self.selectedDate.startOfMonth!
               EndDate = self.selectedDate.endOfMonth!
               self.lblStatisticDateTitle.text = self.selectedDate.toString(dateFormat: "MMM yyyy")
           case 3:
               self.lblStatisticDateTitle.text = self.selectedDate.toString(dateFormat: "yyyy")
           default:
               break
        }
        
        
        
        if(self.btn_segment.selectedSegmentIndex == 1 || self.btn_segment.selectedSegmentIndex == 2)
        {
            self.arDates.removeAll()
            self.arStates.removeAll()
            var total = 0.0
            if(self.btn_segment.selectedSegmentIndex == 2){self.chartLabels.removeAll()}
            let diff = EndDate.interval(ofComponent: .day, fromDate: StDate)
            for i in 0...diff
            {
                if(i == 0)
                {
                    self.arDates.append(StDate)
                }
                else
                {
                    self.arDates.append(Calendar.current.date(byAdding: .day, value: i, to: StDate)!)
                }
                if(self.btn_segment.selectedSegmentIndex == 2)
                {
                    self.chartLabels.append(self.arDates[i].toString(dateFormat: "d"))
                }
                
//                let startOfTday = Calendar.current.startOfDay(for: self.arDates[i])
//                let endDate = self.arDates[i]
                let stepValue = i * 10
                print("Table row count is \(stepValue) and e date is \(self.arDates[i].toString(dateFormat: "dd-MMM-yyyy"))")
                self.arStates.append(Double(stepValue))
                total = total + Double(stepValue)
                
               // if(self.arStates.count == self.arDates.count)
            }
            
            //DispatchQueue.main.async {

                self.lblStats.text = "Avg : \(Int(total/Double(self.arStates.count))) Steps"
                self.setChart(dataPoints: self.chartLabels, values: self.arStates)
            //}
        }
        else if(self.btn_segment.selectedSegmentIndex == 0)
        {
            self.arDates.removeAll()
            self.arStates.removeAll()
            var total = 0.0
//            var anchorComponents = Calendar.current.dateComponents([.hour, .day, .month, .year], from: NSDate() as Date)
//            anchorComponents.hour = 0
//            let anchorDate = Calendar.current.date(from: anchorComponents)
            let startOfTday = Calendar.current.startOfDay(for: StDate)
//            let eDate = Calendar.current.date(byAdding: DateComponents(day: 1), to: startOfTday)!
//            let endDate = Calendar.current.startOfDay(for: eDate)
//            let query = HKStatisticsCollectionQuery.init(quantityType: self.stepsQuantityType,
//                                                                      quantitySamplePredicate: nil,
//                                                                      options: .cumulativeSum,
//                                                                      anchorDate: anchorDate!,
//                                                                      intervalComponents: DateComponents(hour: 6))
                                
            let hrFormat = ["12:00 AM", "6:00 AM", "12:00 PM", "6:00 PM"]
            let dateFormater = DateFormatter()
            dateFormater.dateFormat = "dd-MMM-yyyy h:mm a"
            for i in 1...4
            {
                let stepValue = i * 10
                let dt = "\(startOfTday.toString(dateFormat: "dd-MMM-yyyy")) \(hrFormat[i-1])"
                print("hour count is \(stepValue) and e date is \(dt) and original date is \(dateFormater.date(from: dt)!)")
                
                self.arDates.append(dateFormater.date(from: dt)!)
                //dateFormater.date(from: dt)!)
               self.arStates.append(Double(stepValue))
               total = total + Double(stepValue)
            }
            
            self.lblStats.text = "Total : \(Int(total)) Steps"
            self.setChart(dataPoints: self.chartLabels, values: self.arStates)
                       
        }
        
    }
    
    func setDateTitle()
    {
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        var StDate = Date()
        var EndDate = Date()
        var duration = ""
        switch self.btn_segment.selectedSegmentIndex
        {
           case 0:
               StDate = self.selectedDate
               EndDate = self.selectedDate
               self.lblStatisticDateTitle.text = self.selectedDate.toString(dateFormat: "dd-MMM-yyyy")
               //self.chartLabels = ["12-6 AM", "6 AM-12 PM", "12-6 PM", "6 PM-12 AM"]
               duration = "day"
           case 1:
               StDate = self.selectedDate.startOfWeek!
               EndDate = self.selectedDate.endOfWeek!
               duration = "week"
               var startDay = StDate.toString(dateFormat: "d")
               var endDay = EndDate.toString(dateFormat: "d")
               if(Int(startDay)! > Int(endDay)!)
               {
                   startDay = StDate.toString(dateFormat: "d MMM")
                   endDay = EndDate.toString(dateFormat: "d MMM")
                   self.lblStatisticDateTitle.text = "\(startDay) - \(endDay) \(self.selectedDate.toString(dateFormat: "yyyy"))"
               }
               else
               {
                   self.lblStatisticDateTitle.text = "\(startDay) - \(endDay) \(StDate.toString(dateFormat: "MMM yyyy"))"
               }
               
               //self.chartLabels = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
           case 2:
               StDate = self.selectedDate.startOfMonth!
               EndDate = self.selectedDate.endOfMonth!
               self.lblStatisticDateTitle.text = self.selectedDate.toString(dateFormat: "MMM yyyy")
               duration = "month"
           case 3:
               self.lblStatisticDateTitle.text = self.selectedDate.toString(dateFormat: "yyyy")
           default:
               break
        }
        
        
        var params = [GetStatisticsParam.keyDuration : duration, GetStatisticsParam.keyStartDate : StDate.toString(dateFormat: "yyyy-MM-dd")]
        if(self.btn_segment.selectedSegmentIndex == 1 || self.btn_segment.selectedSegmentIndex == 2)
        {
            params[GetStatisticsParam.keyEndDate] = EndDate.toString(dateFormat: "yyyy-MM-dd")
        }
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.steps_Statictics_api, parameters: params)
        {
              (response) in

             self.act_indicator.stopAnimating()
             self.view.isUserInteractionEnabled = true

             if (response.error == nil)
             {
                 if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                 {

                    if(self.btn_segment.selectedSegmentIndex == 1 || self.btn_segment.selectedSegmentIndex == 2)
                    {
                        //components(separatedBy: "-")[2]
                        self.chartLabels =  response.result[MainResponseListingConstant.keyStatisticData].arrayValue.map({ $0["date"].stringValue.components(separatedBy: "-")[2]})
                    }
                    else
                    {
                         self.chartLabels =  response.result[MainResponseListingConstant.keyStatisticData].arrayValue.map({ $0["date"].stringValue})
                    }
                        
                    self.arStates =  response.result[MainResponseListingConstant.keyStatisticData].arrayValue.map({ $0["total_steps"].doubleValue })
                        print(self.chartLabels!)
                    let total = self.arStates.reduce(0.0,+)
                        
                   // DispatchQueue.main.async {
                        if(self.btn_segment.selectedSegmentIndex == 0)
                        {
                            self.lblStats.text = "Total : \(Int(total)) Steps"
                        }
                        else
                        {
                            self.lblStats.text = "Avg : \(Int(total/Double(self.arStates.count))) Steps"
                        }
                        self.setChart(dataPoints: self.chartLabels, values: self.arStates)
                   // }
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
    
    
    @IBAction func btnPrev_Clicked(_ sender: Any)
    {
        switch self.btn_segment.selectedSegmentIndex
        {
            case 0:
              self.selectedDate = Calendar.current.date(byAdding: .day, value: -1, to: self.selectedDate)!
            case 1:
              self.selectedDate = Calendar.current.date(byAdding: .day, value: -7, to: self.selectedDate)!
            case 2:
              self.selectedDate = Calendar.current.date(byAdding: .month, value: -1, to: self.selectedDate)!
            case 3:
              self.selectedDate = Calendar.current.date(byAdding: .year, value: -1, to: self.selectedDate)!
            default:
              break
        }
         self.setDateTitle()
    }
    
    @IBAction func btnNext_Clicked(_ sender: Any)
    {
        switch self.btn_segment.selectedSegmentIndex
        {
           case 0:
              self.selectedDate = Calendar.current.date(byAdding: .day, value: 1, to: self.selectedDate)!
           case 1:
              self.selectedDate = Calendar.current.date(byAdding: .day, value: 7, to: self.selectedDate)!
           case 2:
              self.selectedDate = Calendar.current.date(byAdding: .month, value: 1, to: self.selectedDate)!
           case 3:
              self.selectedDate = Calendar.current.date(byAdding: .year, value: 1, to: self.selectedDate)!
           default:
               break
        }
         self.setDateTitle()
    }
    
    
    func image(with color: UIColor?) -> UIImage? {
        let rect = CGRect(x: 0.0, y: 0.0, width: 1.0, height: 1.0)
        UIGraphicsBeginImageContext(rect.size)
        let context = UIGraphicsGetCurrentContext()
        if let cg = color?.cgColor {
            context?.setFillColor(cg)
        }
        context?.fill(rect)
        let theImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return theImage
    }

}
