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
import HealthKit

class DashboardVC: UIViewController, UITableViewDelegate, UITableViewDataSource, ChartViewDelegate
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
    @IBOutlet weak var barChartView: LineChartView!
    @IBOutlet weak var lblStats: UILabel!
    @IBOutlet weak var vw_transScore: UIView!
    @IBOutlet weak var vw_innerScore: UIView!
    @IBOutlet weak var img_platform: UIImageView!
    @IBOutlet weak var img_cup_gold: UIImageView!
    @IBOutlet weak var img_cup_silver: UIImageView!
    @IBOutlet weak var img_cup_bronze: UIImageView!
    @IBOutlet weak var gold_bottom: NSLayoutConstraint!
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
    
    @IBOutlet weak var vw_Segment_Stack: UIStackView!
    @IBOutlet weak var img_walking_left: NSLayoutConstraint!
    @IBOutlet weak var vw_statesOuter1: UIView!
    @IBOutlet weak var vw_statesInner1: UIView!
    @IBOutlet weak var vw_statesOuter2: UIView!
    @IBOutlet weak var vw_statesInner2: UIView!
    @IBOutlet weak var vw_statesOuter3: UIView!
    @IBOutlet weak var vw_statesInner3: UIView!
    @IBOutlet weak var img_walking_Width: NSLayoutConstraint!
    @IBOutlet weak var Bubble_stack_Width: NSLayoutConstraint!
    
    @IBOutlet weak var lbl_distance: UILabel!
    @IBOutlet weak var lbl_total_steps: UILabel!
    @IBOutlet weak var lbl_time: UILabel!
    
    @IBOutlet weak var Bubble1TopPadding: NSLayoutConstraint!
    @IBOutlet weak var Bubble1LeftPadding: NSLayoutConstraint!
    @IBOutlet weak var Bubble1RightPadding: NSLayoutConstraint!
    @IBOutlet weak var Bubble2TopPadding: NSLayoutConstraint!
    @IBOutlet weak var Bubble2LeftPadding: NSLayoutConstraint!
    @IBOutlet weak var Bubble2RightPadding: NSLayoutConstraint!
    @IBOutlet weak var Bubble3TopPadding: NSLayoutConstraint!
    @IBOutlet weak var Bubble3LeftPadding: NSLayoutConstraint!
    @IBOutlet weak var Bubble3RightPadding: NSLayoutConstraint!
    @IBOutlet weak var ChartTopPadding: NSLayoutConstraint!
    @IBOutlet weak var ChartBottomPadding: NSLayoutConstraint!
    @IBOutlet weak var TotalProgressBottomPadding: NSLayoutConstraint!
    @IBOutlet weak var BubbleRightPadding: NSLayoutConstraint!
    @IBOutlet weak var vw_permission_bg: UIView!
    @IBOutlet weak var vw_permission_popUp: UIView!
    @IBOutlet weak var btn_checkBox: UIButton!
    @IBOutlet weak var cns_lblDistanceHeight: NSLayoutConstraint!
    @IBOutlet weak var cns_lblTimeHeight: NSLayoutConstraint!
    @IBOutlet weak var cns_lblStepsHeight: NSLayoutConstraint!
    @IBOutlet weak var lbl_distanceWord: UILabel!
    
    var chartLabels: [String]!
    
    var arUsers : [ClsUser] = []
    var userRank : Int = 1
    var currentSelection = "D"
    var selectedDate = Date()
    let fmt = NumberFormatter()
    var arDates : [Date] = []
    var arStates : [Double] = []
    var selectedSegmentIndex = 0
    var usersLoaded = false
    var font : UIFont!
    var allAnimationDone = false
    var isStatisticLoaded = false
    var Maxsteps = 0
    var isNotchDevice = false
    let stepsQuantityType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
    var start_index = 0
    var scrollTimer : Timer?
    let GAPBetweenAnimation = 0.2 // 0.4
    var delay = 0.4
    var tableAnimationTime = 0.08 // 0.9
    var isiPhoneSE = false
    var totalStepsOfRange : Double = 0.0
    var currentMonthSteps : Double = 0.0
   
    override func viewDidLoad() {
        super.viewDidLoad()
        
        appDelegate.blockRotation = true
        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        self.tblScores.register(UINib(nibName: "LeaderBoardTblCell", bundle: nil), forCellReuseIdentifier: "LeaderBoardTblCell")
        self.tblScores.backgroundColor = UIColor.clear
        //self.barChartView.isHidden = true
        self.font = UIFont(name: "Helvetica-Bold", size:((UIDevice.current.userInterfaceIdiom == .pad) ? 30 : 23))
        self.btn_segment.tintColor = UIColor.white
        
        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
            self.btn_Statistic.isHidden = true
            self.vw_transScore.isHidden = true
            self.vw_innerScore.isHidden = true
        }
        
        if #available(iOS 13.0, *) {
           
            //self.btn_segment.backgroundColor = UIColor.white
            
            self.btn_segment.backgroundColor = UIColor.clear
            self.btn_segment.layer.borderColor = UIColor.white.cgColor
            self.btn_segment.layer.borderWidth = 1
            self.btn_segment.selectedSegmentTintColor = UIColor.white
            self.btn_segment.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: UIColor.ColorCodes.StepsCountViewFontColor], for: .normal)
            self.btn_segment.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: UIColor.white], for: .selected)
        
        } else {
            // Fallback on earlier versions
        }
        self.lblStatisticDateTitle.text = self.selectedDate.toString(dateFormat: "dd-MMM-yyyy").uppercased()
        //let fromDate = Date(timeIntervalSinceNow: -86400 * 7)
        
        self.img_walking_left.constant = -(34 * self.view.frame.size.width / 320)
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
              self.img_walking_Width.constant = (160 * self.view.frame.size.width / 320)
              self.Bubble_stack_Width.constant = (68.5 * self.view.frame.size.width / 320)
              self.img_walking_left.constant = -(27 * self.view.frame.size.width / 320)
              self.Bubble1TopPadding.constant = 20
              self.Bubble1LeftPadding.constant = 20
              self.Bubble1RightPadding.constant = 20
              self.Bubble2TopPadding.constant = 20
              self.Bubble2LeftPadding.constant = 20
              self.Bubble2RightPadding.constant = 20
              self.Bubble3TopPadding.constant = 20
              self.Bubble3LeftPadding.constant = 20
              self.Bubble3RightPadding.constant = 20
              self.ChartTopPadding.constant = 30
              self.ChartBottomPadding.constant = 33
              self.TotalProgressBottomPadding.constant = 18
              self.BubbleRightPadding.constant = 40
              self.isNotchDevice = true
            
            self.FlagLeading.constant = UIScreen.main.bounds.size.width/2
            self.FlagTrailing.constant = self.FlagLeading.constant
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
                self.img_walking_Width.constant = (198.5 * self.view.frame.size.width / 320)
                self.Bubble_stack_Width.constant = (80 * self.view.frame.size.width / 320)
                self.font = UIFont(name: "Helvetica-Bold", size:((UIDevice.current.userInterfaceIdiom == .pad) ? 30 : 20))
                
                print("DEVICE HEIGHT HERE ======= \(UIScreen.main.bounds.size.height)")
                
                if(UIScreen.main.bounds.size.height == 568)
                {
                    self.isiPhoneSE = true
                    self.StepsIconTopPadding.constant = 18
                    self.StepsIconBottomPadding.constant = 7
                    self.img_walking_Width.constant = (175 * self.view.frame.size.width / 320)
                    self.Bubble_stack_Width.constant = (71.5 * self.view.frame.size.width / 320)
                    self.InnerViewTopPadding.constant = 10
                    self.InnerViewLeftPadding.constant = 10
                    self.InnerViewRightPadding.constant = -10
                    self.ProgressViewTopPadding.constant = 4
                    self.ProgressViewLeftPadding.constant = 4
                    self.ProgressViewRightPadding.constant = 4
                    self.scoreBottomPadding.constant = 11
                    self.Bubble1TopPadding.constant = 8.5
                    self.Bubble1LeftPadding.constant = 8.5
                    self.Bubble1RightPadding.constant = 8.5
                    self.Bubble2TopPadding.constant = 8.5
                    self.Bubble2LeftPadding.constant = 8.5
                    self.Bubble2RightPadding.constant = 8.5
                    self.Bubble3TopPadding.constant = 8.5
                    self.Bubble3LeftPadding.constant = 8.5
                    self.Bubble3RightPadding.constant = 8.5
                    self.font = UIFont(name: "Helvetica-Bold", size:15)
                    self.ChartTopPadding.constant = 12
                    self.ChartBottomPadding.constant = 17
                    self.cns_lblDistanceHeight.constant = 13
                    self.cns_lblTimeHeight.constant = 13
                    self.cns_lblStepsHeight.constant = 13
                    self.lbl_distanceWord.font = UIFont(name: "Helvetica", size:9)
                }
                
            }
            else
            {
                self.isNotchDevice = true
                self.img_walking_Width.constant = (224 * self.view.frame.size.width / 320)
                self.Bubble_stack_Width.constant = (92 * self.view.frame.size.width / 320)
            }
        }
        
        self.SetStepsCount()
        self.setValueAccordingToRange()
        self.gold_top.constant = 9.5 + self.ImgWinnerHeight.constant + self.lbl_user1.frame.size.height
//        self.lbl_user1Bottom.constant = -self.gold_top.constant
//        self.lbl_user2Bottom.constant = -self.gold_top.constant
//        self.lbl_user3Bottom.constant = -self.gold_top.constant
                
        self.btn_segment.setTitleTextAttributes([NSAttributedString.Key.font: CustomFont.getHelveticaRegularWithSize(size: ((UIDevice.current.userInterfaceIdiom == .pad) ? 19 : 14))], for: .normal) //19
        
        NotificationCenter.default.addObserver(self, selector: #selector(StepsCountUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyStepsCountUpdated), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ChartDataUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyChartDataUpdated), object: nil)
        
        self.setListing()
        
        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
            self.startAnimation()
        }
        else if(AppDelegate.sharedDelegate().IsDoNotShowCheckPermissionPopUp == "NO")
        {
            self.fetchLast2yearsData()
        }
        else
        {
            self.startAnimation()
        }
        
        barChartView.delegate = self
        barChartView.noDataText = "Steps data not available."
//        barChartView.drawBarShadowEnabled = false
//        barChartView.drawValueAboveBarEnabled = false
        barChartView.dragEnabled = false
        barChartView.setScaleEnabled(false)
        barChartView.pinchZoomEnabled = false
        barChartView.chartDescription!.enabled = false
        
        if(UIDevice.current.userInterfaceIdiom == .phone)
        {
            self.setDateTitle(from : "view load")
        }

        
        // Do any additional setup after loading the view.
    }
    
    func fetchLast2yearsData()
    {

        let endDate = Date()
        let startDate = Calendar.current.date(byAdding: DateComponents(day: -365), to: endDate)!
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)
        
        let query = HKStatisticsQuery(quantityType: self.stepsQuantityType, quantitySamplePredicate: predicate, options: .cumulativeSum)
        { _, result, _ in
              
            guard let result = result, let sum = result.sumQuantity() else {
                print("no result")
                self.showAlertForPermission()
                return
            }
            if(sum.doubleValue(for: HKUnit.count()) > 0)
            {
                self.startAnimation()
            }
            else
            {
                self.showAlertForPermission()
            }
        }
        
        HKHealthStore().execute(query)
    }
    
    func showAlertForPermission()
    {
        DispatchQueue.main.async {
            self.vw_permission_bg.isHidden = false
            self.vw_permission_popUp.isHidden = false
        }
        //self.showErrorAlert(message: "Please confirm that Healthkit Steps permission is turned on for this app. open Health App and go to Sources -> Apps -> Richmond Sentinel News -> Steps.")
    }
    
    @IBAction func btnOkOnAlert_Clicked(_ sender: Any)
    {
        if(self.btn_checkBox.isSelected == true)
        {
            CommonUtility.shared.setIsDoNotShowCheckPermissionPopUp(str: "YES")
            AppDelegate.sharedDelegate().IsDoNotShowCheckPermissionPopUp = "YES"
        }
        self.vw_permission_bg.isHidden = true
        self.vw_permission_popUp.isHidden = true
        delay = 0.2
        self.startAnimation()
    }
    
    @IBAction func btn_checkBox_Clicked(_ sender: Any)
    {
        let btn = sender as! UIButton
        btn.isSelected = !btn.isSelected
    }
    
    func setChart(dataPoints: [String], values: [Double]) {
        //barChartView.noDataText = "You need to provide data for the chart."
        
        var dataEntries: [ChartDataEntry] = []
        
        for i in 0..<dataPoints.count {
            let dataEntry = ChartDataEntry(x: Double(i), y: values[i])
                //BarChartDataEntry(value: values[i], xIndex: i)
            dataEntries.append(dataEntry)
        }
        
        
       // barChartView.xAxis.spaceMin = 5.0
       // barChartView.xAxis.spaceMax = 25.0
        
        let chartDataSet = LineChartDataSet(entries: dataEntries, label: "")
        chartDataSet.drawValuesEnabled = false
        chartDataSet.highlightEnabled = false
        //chartDataSet.drawIconsEnabled = false
        //chartDataSet.drawCircleHoleEnabled = true
        chartDataSet.circleHoleRadius = 4
        chartDataSet.circleRadius = 6
        chartDataSet.setCircleColor(.clear)
        chartDataSet.circleHoleColor = UIColor.ColorCodes.StepsCounttblBorderColor
        chartDataSet.fillAlpha = 0.1
        //chartDataSet.fill = LinearGradientFill(CGColor: <#T##CGColor#>)
        chartDataSet.drawFilledEnabled = true

        
        
        let chartData = LineChartData(dataSet: chartDataSet)
            //BarChartData(xVals: months, dataSet: chartDataSet)
        //chartData.barWidth = 0.4
        barChartView.data = chartData

        barChartView.legend.enabled = false
        //barChartView.legend.form = .line
    
               
        self.barChartView.leftAxis.resetCustomAxisMax()
        self.barChartView.leftAxis.resetCustomAxisMin()
               
        if(self.arStates.filter({ $0 == 0.0}).count == self.arStates.count)
        {
            barChartView.leftAxis.axisMaximum = 50
            barChartView.leftAxis.axisMinimum = 2
            //self.lblStats.text = "No Data"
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
        
        chartDataSet.colors = [UIColor.ColorCodes.StepsCounttblBorderColor]
//        chartDataSet.colors = ChartColorTemplates.colorful()
        
        //["1-30 days", "31-60 days", "61+ days"]
        barChartView.xAxis.valueFormatter = IndexAxisValueFormatter(values: self.chartLabels)
        barChartView.xAxis.granularity = 1.0
        barChartView.xAxis.granularityEnabled = true
        barChartView.xAxis.labelPosition = .bottom
        barChartView.xAxis.drawGridLinesEnabled = false
        barChartView.xAxis.drawAxisLineEnabled = false
        barChartView.leftAxis.drawAxisLineEnabled = false
        barChartView.leftAxis.xOffset = 20.0
        barChartView.xAxis.avoidFirstLastClippingEnabled = true
        barChartView.xAxis.yOffset = 20.0
        //barChartView.leftAxis.yOffset = -15.0
        barChartView.leftAxis.axisMinimum = 0.0
        barChartView.xAxis.labelFont = CustomFont.getHelveticaRegularWithSize(size: ((UIDevice.current.userInterfaceIdiom == .pad) ? 20 : 15)) //17
        barChartView.leftAxis.labelFont = CustomFont.getHelveticaRegularWithSize(size: ((UIDevice.current.userInterfaceIdiom == .pad) ? 20 : 15))
        if(isiPhoneSE)
        {
            barChartView.xAxis.labelFont = CustomFont.getHelveticaRegularWithSize(size:13)
            barChartView.leftAxis.labelFont = CustomFont.getHelveticaRegularWithSize(size:13)
        }
        barChartView.xAxis.labelTextColor = UIColor.ColorCodes.leaderboard_yellow
        barChartView.leftAxis.labelTextColor = UIColor.ColorCodes.leaderboard_yellow
        barChartView.leftAxis.gridColor = UIColor.ColorCodes.leaderboard_yellow
        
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
        
        self.bronze_bottom.constant = self.img_platform.frame.size.height * 91 / 269
        self.silver_bottom.constant = self.img_platform.frame.size.height * 64 / 269
        self.gold_bottom.constant = 0
        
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
        DispatchQueue.main.async {
            if(self.btn_Statistic.isSelected == true)
            {
                self.setDateTitle(from : "steps count updated")
            }
//            else
//            {
//                self.setValueAccordingToRange()
//            }
        }
    }
    
    @objc func ChartDataUpdated(notification : NSNotification)
    {
        if(self.btn_Statistic.isSelected == true)
        {
            self.setDateTitle(from : "chart data updated")
        }
    }
    
    func formatNumber(_ n: Int) -> String
    {
        let num = abs(Double(n))
        let sign = (n < 0) ? "-" : ""

        switch num {
        case 1_000_000_000...:
            var formatted = num / 1_000_000_000
            formatted = formatted.reduceScale(to: 1)
            return "\(sign)\(formatted) B"

        case 1_000_000...:
            var formatted = num / 1_000_000
            formatted = formatted.reduceScale(to: 1)
            return "\(sign)\(formatted) M"

        case 1_000...:
            var formatted = num / 1_000
            formatted = formatted.reduceScale(to: 1)
            return "\(sign)\(formatted) K"

        case 0...:
            var formatted = num / 1_000
            formatted = formatted.reduceScale(to: 1)
            return "\(sign)\(formatted) K"
            //return "\(n)"

        default:
            return "\(sign)\(n)"
        }
    }
    
    func SetStepsCount()
    {
        //Uncomment block rotation in view appear and appdelegate
        //uncomment live step updation and color
        //uncomment super script
      
        //let fontSuper = self.font
        //:UIFont? = UIFont(name: "Helvetica", size:((UIDevice.current.userInterfaceIdiom == .pad) ? 16 : 10))

        if(self.allAnimationDone == true)
        {
            DispatchQueue.main.async {
                //        if(Int(self.vw_Progress.maxValue) != 0)
                //        {
                self.vw_Progress.value = CGFloat(Int(AppDelegate.sharedDelegate().todayAllCount)!)
                //        }
                self.lbl_todayStepsCount.text = AppDelegate.sharedDelegate().todayAllCount
            }
        }
        
        let totalStpCnt = CommonUtility.shared.getStepsCount()
        fmt.numberStyle = .decimal
        DispatchQueue.main.async {
            self.lbl_totalStepsCount.text = self.fmt.string(from: NSNumber(value: (Int(totalStpCnt)!)))
           // self.lbl_tempToalStepsCount.text = totalStpCnt
        }

        if(self.arUsers.count > 0 && self.userRank > 0)
        {
            if(self.userRank > 3 && self.userRank < 16)
            {
                self.arUsers[self.userRank - 1].TotalSteps = totalStpCnt
                DispatchQueue.main.async {
                    self.tblScores.reloadRows(at: [IndexPath(row: (self.userRank - 1 - 3), section: 0)], with: .none)
                }
            }
            if(self.userRank != 1 && self.userRank < 17)
            {
                if(self.arUsers.count > self.userRank - 2)
                {
                    if(Int(totalStpCnt)! > Int(self.arUsers[self.userRank - 2].TotalSteps)!)
                    {
                        self.getListing()
                    }
                }
            }
        }
        
    }
    
    func setValueAccordingToRange()
    {
        if(self.isStatisticLoaded == true)
        {
            //totalStpCnt = "34567"
            var formatedStr = self.formatNumber(Int(self.totalStepsOfRange))
            if(formatedStr == "0.0 K")
            {
                formatedStr = String(Int(self.totalStepsOfRange))
            }
            let attString:NSMutableAttributedString = NSMutableAttributedString(string: formatedStr, attributes: [.font:self.font!])
//            if(formatedStr.contains("."))
//            {
//                attString.setAttributes([.font:fontSuper!,.baselineOffset:0], range: NSRange(location:formatedStr.count-2,length:2))
//            }
                
            var TotalDistance = (self.totalStepsOfRange * 0.0008).reduceScale(to: 1)
            var distance = "\(TotalDistance) km"
            if(TotalDistance == 0.0)
            {
                TotalDistance = ((self.totalStepsOfRange * 0.0008) * 1000).reduceScale(to: 1)
                var actualDistance = "\(TotalDistance)"
                actualDistance = "\(actualDistance.prefix(actualDistance.count - 2))"
                distance = "\(actualDistance) m"
            }
            let attString1 = NSMutableAttributedString(string: distance, attributes: [.font:self.font!])
//            attString1.setAttributes([.font:fontSuper!,.baselineOffset:0], range: NSRange(location:distance.count-3,length:3))
            
            var TotalTime = ((self.totalStepsOfRange / 70)/60).reduceScale(to: 1)
            var time = "\(TotalTime) hr"
            if(TotalTime == 0.0)
            {
                TotalTime = (self.totalStepsOfRange / 70).reduceScale(to: 1)
                var actualTime = "\(TotalTime)"
                actualTime = "\(actualTime.prefix(actualTime.count - 2))"
                time = "\(actualTime) mn"
            }
            let attString2 = NSMutableAttributedString(string: time, attributes: [.font:self.font!])
//            attString2.setAttributes([.font:fontSuper!,.baselineOffset:0], range: NSRange(location:time.count-3,length:3))
            
            DispatchQueue.main.async {
                self.lbl_total_steps.attributedText = attString
                self.lbl_distance.attributedText = attString1
                self.lbl_time.attributedText = attString2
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
       
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let cell = tableView.dequeueReusableCell(withIdentifier: "LeaderBoardTblCell", for: indexPath) as! LeaderBoardTblCell
        cell.selectionStyle = .none        
       
        cell.lblPaddingTop.constant = (indexPath.row == 0) ? 0 : 2
        cell.lblPaddingBottom.constant = (indexPath.row == self.arUsers.count - 3 - 1) ? 9 : 2
        if(indexPath.row + 3 == self.userRank - 1)
        {
            cell.vw_container.backgroundColor = UIColor.ColorCodes.StepsCountViewBgColor
            cell.lblName.textColor = UIColor.white
            cell.lblSteps.textColor = UIColor.white
            cell.lblNumber.textColor = UIColor.white
            cell.imgSteps.image = UIImage(named: "icon_total_steps_white")
            cell.vw_container.layer.borderWidth = 2.0
            cell.vw_container.layer.borderColor = UIColor.white.cgColor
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
    
    
    func getListing()
    {
         print(".......Indicator from get listing....")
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
                  
                    self.Maxsteps = response.result[MainResponseListingConstant.keyUserMaxSteps].intValue
                    self.userRank = response.result[MainResponseListingConstant.keyUserRank].intValue
                    self.arUsers = response.result[MainResponseListingConstant.keyAllUsersListing].arrayValue.compactMap(ClsUser.init)
                    self.setListing()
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
    
    // MARK: - call service
    func setListing()
    {
        //self.lbl_userRank.text = response.result[MainResponseListingConstant.keyUserRank].stringValue
        self.vw_Progress.maxValue = CGFloat(self.Maxsteps)
        if(Int(self.vw_Progress.maxValue) == 0)
        {
            self.vw_Progress.maxValue = 100
        }
        
        let ordinalFormatter = NumberFormatter()
        ordinalFormatter.numberStyle = .ordinal
        let strRank = ordinalFormatter.string(from: NSNumber(value: self.userRank))

        let font:UIFont? = UIFont(name: "Helvetica-Bold", size:((UIDevice.current.userInterfaceIdiom == .pad) ? 22 : 17))
        let fontSuper:UIFont? = UIFont(name: "Helvetica",
            size:((UIDevice.current.userInterfaceIdiom == .pad) ? 18 : 13))
        let attString:NSMutableAttributedString = NSMutableAttributedString(string: strRank!, attributes: [.font:font!])
        attString.setAttributes([.font:fontSuper!,.baselineOffset:5], range: NSRange(location:strRank!.count-2,length:2))
        self.lbl_userRank.attributedText = attString
        self.showCups()
                
        if(self.userRank < 16) //8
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
      
        if(self.arUsers.count > 3)
        {
            tableAnimationTime = 0.08 * Double((self.arUsers.count - 3))
        }
        
        if(self.usersLoaded == true)
        {
            tableAnimationTime = 0.0
        }
        else
        {
            self.usersLoaded = true
            self.lbl_user1Bottom.constant = -(self.img_cup_gold.frame.size.height/2) - (self.lbl_user1.frame.size.height)
            self.lbl_user2Bottom.constant = -(self.img_cup_silver.frame.size.height/2) - (self.lbl_user1.frame.size.height)
            self.lbl_user3Bottom.constant = -(self.img_cup_bronze.frame.size.height/2) - (self.lbl_user1.frame.size.height)
        }
        
        if(self.arUsers.count > 3)
        {
            if(tableAnimationTime == 0.0)
            {
                self.tblScores.reloadData()
            }
            else
            {
                self.tblScores.isHidden = false
//                self.tblScores.layer.cornerRadius = 15.0
//                self.tblScores.layer.borderWidth = 5.0
//                self.tblScores.layer.borderColor = UIColor.ColorCodes.StepsCounttblBorderColor.cgColor
                self.tblScores.reloadData()

                DispatchQueue.main.async {
                    self.tblScores.scrollToRow(at: IndexPath(row: self.arUsers.count - 4, section: 0), at: .bottom, animated: false)
                }
            }
        }
    }
    
    func startAnimation()
    {
        if(self.arUsers.count > 3)
        {
            if(tableAnimationTime == 0.0)
            {
                DispatchQueue.main.asyncAfter(deadline: .now() +  self.GAPBetweenAnimation) {
                    self.loadWinnerAnimation(delay:0.0)
                }
            }
            else
            {
                
//                UIView.animate(withDuration: tableAnimationTime, delay: delay, options: [], animations: {
//                    //self.tblScores.scrollToRow(at: IndexPath(row: 0, section: 0), at: .bottom, animated: true)
//                    self.tblScores.setContentOffset(CGPoint(x: 0, y: 0), animated: false)
//                })
                
                DispatchQueue.main.asyncAfter(deadline: .now() +  delay)
                { [self] in
                   self.start_index = self.arUsers.count - 4
                   if(self.start_index > 0)
                   {
                       //self.tblScores.scrollToRow(at: IndexPath(row: 0, section: 0), at: .bottom, animated: true)
                       self.scrollTimer = Timer.scheduledTimer(timeInterval: 0.08, target: self, selector: #selector(self.scrollrows), userInfo: nil, repeats: true)
                   }
                   else
                   {
                       DispatchQueue.main.asyncAfter(deadline: .now() +  self.GAPBetweenAnimation) {
                           self.loadWinnerAnimation(delay:0.0)
                       }
                   }
                }
            }
        }
        else
        {
            DispatchQueue.main.async {
                self.loadWinnerAnimation(delay:self.GAPBetweenAnimation)
            }
        }
        
        if(tableAnimationTime > 0.0)
        {
            let totalAnimationTime = tableAnimationTime + self.GAPBetweenAnimation + 0.2
            print("total animation time is \(totalAnimationTime) and total steps is \(AppDelegate.sharedDelegate().todayAllCount)")
            //self.lbl_todayStepsCount.text = AppDelegate.sharedDelegate().todayAllCount
            if(Int(AppDelegate.sharedDelegate().todayAllCount)! > 0)
            {
                DispatchQueue.main.asyncAfter(deadline: .now() +  delay + 0.25)
                {
                    let divVal = Int(totalAnimationTime/0.1)
                    print("total devide value is \(divVal)")
                    let batchIncr = CGFloat(Int(AppDelegate.sharedDelegate().todayAllCount)!)/CGFloat(divVal)
                    print("increment in batch is \(batchIncr)")
                    var index = 0
                    Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true, block: { [weak self] timer in
                       if index < divVal {
                        self!.lbl_todayStepsCount.text =  "\(Int(batchIncr * CGFloat(index+1)))"
                           // DispatchQueue.main.async {
                                self!.vw_Progress.value = batchIncr * CGFloat(index+1)
                          //  }
                            print("value printed is \(self!.lbl_todayStepsCount.text)")
                           index += 1
                       } else {
                           timer.invalidate()
                       }
                   })
                }
            }
        }
    }
    
    @objc func scrollrows()
    {
        if (self.start_index > -1) {
            self.tblScores.scrollToRow(at: IndexPath(row: self.start_index, section: 0), at: .top, animated: true)
            print("the start index is \(self.start_index)")
            self.start_index-=1
        } else {
            self.scrollTimer!.invalidate()
            DispatchQueue.main.asyncAfter(deadline: .now() +  self.GAPBetweenAnimation) {
                self.loadWinnerAnimation(delay:0.0)
            }
        }
    }
    
    func showCups()
    {
        
       // UIView.animate(withDuration: 0.4, delay: 0.0, options: [], animations: {
            if(self.arUsers.count > 0)
            {
                self.img_cup_gold.isHidden = false
               // self.gold_bottom.constant = self.img_cup_gold.frame.size.height
                
                if(self.arUsers.count > 2){
                    self.img_cup_bronze.isHidden = false
                    //self.bronze_bottom.constant = (self.img_platform.frame.size.height * 91 / 269)
                }
                if(self.arUsers.count > 1){
                    self.img_cup_silver.isHidden = false
                    //self.silver_bottom.constant = (self.img_platform.frame.size.height * 64 / 269)
                }
                
                if(self.userRank == 1)
                {
                    self.img_user1.layer.borderWidth = 3.0
                    self.img_user1.layer.borderColor = UIColor.ColorCodes.leaderboard_winner_Border.cgColor
                }
                else
                {
                    self.img_user1.layer.borderWidth = 0
                }
                if(self.userRank == 2)
                {
                    self.img_user2.layer.borderWidth = 3.0
                    self.img_user2.layer.borderColor = UIColor.ColorCodes.leaderboard_winner_Border.cgColor
                }
                else
                {
                    self.img_user2.layer.borderWidth = 0
                }
                if (self.userRank == 3)
                {
                    self.img_user3.layer.borderWidth = 3.0
                    self.img_user3.layer.borderColor = UIColor.ColorCodes.leaderboard_winner_Border.cgColor
                }
                else
                {
                    self.img_user3.layer.borderWidth = 0
                }
            }
//        }, completion: { _ in
//        })
    }
    
    
    func loadWinnerAnimation(delay : TimeInterval)
    {
        if(self.arUsers.count > 0)
        {
            
            var startTime = delay
            let animationTime = 0.05
            if(self.arUsers.count > 2)
            {
                self.img_user3.isHidden = false
                self.lbl_user3.isHidden = false
//                self.img_cup_bronze.isHidden = false
//                UIView.animate(withDuration: animationTime, delay: startTime, options: [], animations: {
//                      self.bronze_bottom.constant = (self.img_platform.frame.size.height * 91 / 269)
//                       self.view.layoutIfNeeded()
//                   }, completion: { _ in
//                        self.img_user3.isHidden = false
//                   })
//                  startTime = startTime + animationTime
                
                 self.img_user3.sd_setImage(with: URL(string: self.arUsers[2].UserProfilePic.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
                let ar_name = self.arUsers[2].UserName?.split(separator: " ").map({ String($0)})
                self.lbl_user3.text = ar_name![0]

                UIView.animate(withDuration: animationTime, delay: startTime, options: [.curveEaseOut], animations: {
                        self.lbl_user3Bottom.constant = 4.5
                        self.view.layoutIfNeeded()
                    }, completion: { _ in
                       
                    })
                startTime = startTime + (animationTime) + 0.05
            }

            if(self.arUsers.count > 1)
            {
                if(startTime == delay)
                {
                     //self.img_cup_silver.isHidden = false
                    DispatchQueue.main.async {
                    self.img_user2.isHidden = false
                    self.lbl_user2.isHidden = false
                    }
                }
                else
                {
                    DispatchQueue.main.asyncAfter(deadline: .now() +  startTime) {
                        self.img_user2.isHidden = false
                        self.lbl_user2.isHidden = false
                       // self.img_cup_silver.isHidden = false
                    }
               }
                
//                UIView.animate(withDuration: animationTime, delay: startTime, options: [], animations: {
//                      self.silver_bottom.constant = (self.img_platform.frame.size.height * 64 / 269)
//                       self.view.layoutIfNeeded()
//                   }, completion: { _ in
//                        self.img_user2.isHidden = false
//                   })
//                  startTime = startTime + animationTime
                
                DispatchQueue.main.async {
                    self.img_user2.sd_setImage(with: URL(string: self.arUsers[1].UserProfilePic.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
                    let ar_name = self.arUsers[1].UserName?.split(separator: " ").map({ String($0)})
                    self.lbl_user2.text = ar_name![0]
                
                    UIView.animate(withDuration: animationTime, delay: startTime, options: [.curveLinear], animations: {
                       self.lbl_user2Bottom.constant = 4.5
                       self.view.layoutIfNeeded()
                   }, completion: { _ in
                       //self.img_cup_gold.isHidden = false
                      
                   })
                   startTime = startTime + (animationTime) + 0.05
                }
            }
            
            //self.gold_bottom.constant = self.img_cup_gold.frame.size.height
            
            if(startTime == delay)
            {
                //self.img_cup_gold.isHidden = false
                DispatchQueue.main.async {
                    self.img_user1.isHidden = false
                    self.lbl_user1.isHidden = false
                }
            }
            else
            {
               //startTime = (startTime/2)
                DispatchQueue.main.asyncAfter(deadline: .now() +  startTime) {
                    //self.img_cup_gold.isHidden = false
                    self.img_user1.isHidden = false
                    self.lbl_user1.isHidden = false
                }
            }
            
//            DispatchQueue.main.asyncAfter(deadline: .now() +  startTime + animationTime) {
//                self.img_user1.isHidden = false
//            }
//
//            UIView.animate(withDuration: animationTime, delay: startTime, options: [], animations: {
//                  self.gold_bottom.constant = 0
//                   self.view.layoutIfNeeded()
//               }, completion: { _ in
//                   // self.img_user1.isHidden = false
//               })
//            startTime = startTime + animationTime

            self.img_user1.sd_setImage(with: URL(string: self.arUsers[0].UserProfilePic.ChangeSpacetoPer20())!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
            let ar_name = self.arUsers[0].UserName?.split(separator: " ").map({ String($0)})
            self.lbl_user1.text = ar_name![0]

            UIView.animate(withDuration: animationTime, delay: startTime, options: [.curveEaseInOut], animations: {
                self.lbl_user1Bottom.constant = 4.5
                self.view.layoutIfNeeded()
            }, completion: { _ in
                self.allAnimationDone = true
                
            })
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
           // print("status is \(AppDelegate.sharedDelegate().FetchHealthAuthStatus())")

            self.btn_Statistic.isSelected = true
            self.btn_LeaderBoard.isSelected = false
            self.vw_statistic.isHidden = false
            self.vw_leaderBoard.isHidden = true
            self.setDateTitle(from : "tab changed")
//            if(self.barChartView.isHidden)
//            {
//                DispatchQueue.main.asyncAfter(deadline: .now() +  0.8) {
//                    self.barChartView.isHidden = false
//                }
//            }
        
            if(self.isStatisticLoaded == false)
            {
                let totalStpCnt =  self.totalStepsOfRange//CommonUtility.shared.getStepsCount()
                var TimeValFormatter = "hr"
                var TotalTime = (Double(totalStpCnt/70)/60).reduceScale(to: 1)
                if(TotalTime == 0.0)
                {
                    TotalTime = (totalStpCnt/70).reduceScale(to: 1)
                    TimeValFormatter = "mn"
                }
                var DistanceValFormatter = "km"
                var TotalDistance = (totalStpCnt * 0.0008).reduceScale(to: 1)
                if(TotalDistance == 0.0)
                {
                    TotalDistance = ((totalStpCnt * 0.0008) * 1000).reduceScale(to: 1)
                    DistanceValFormatter = "m"
                }
                
                //let fontSuper = self.font
                //:UIFont? = UIFont(name: "Helvetica", size:((UIDevice.current.userInterfaceIdiom == .pad) ? 16 : 10))
              
                var formatedStr = self.formatNumber(Int(totalStpCnt))
                var TotalSteps = "0.0"
                var StepsValFormatter = ""
                if(formatedStr == "0.0 K")
                {
                    formatedStr = String(Int(totalStpCnt))
                    TotalSteps = String(Int(totalStpCnt))
                }
                else
                {
                    TotalSteps = String(formatedStr.prefix(formatedStr.count - 2))
                    StepsValFormatter = String(formatedStr.suffix(2))
                }
                
                //.map({ String($0)})[0]
                //print("break down is \(formatedStr.prefix(formatedStr.count - 2).map({ String($0) }))")
                print("original steps is \(totalStpCnt) and formatted is \(formatedStr) and string to consider is \(TotalSteps)")
                let attString:NSMutableAttributedString = NSMutableAttributedString(string: formatedStr, attributes: [.font:self.font!])
                //attString.setAttributes([.font:fontSuper!,.baselineOffset:0], range: NSRange(location:formatedStr.count-2,length:2))
                    
                var actualDistance = "\(TotalDistance)"
                if(DistanceValFormatter == "m")
                {
                    actualDistance = "\(actualDistance.prefix(actualDistance.count - 2))"
                }
                let distance = "\(actualDistance) \(DistanceValFormatter)"
                let attString1 = NSMutableAttributedString(string: distance, attributes: [.font:self.font!])
                //attString1.setAttributes([.font:fontSuper!,.baselineOffset:0], range: NSRange(location:distance.count-3,length:3))
                
                var actualTime = "\(TotalTime)"
                if(TimeValFormatter == "mn")
                {
                    actualTime = "\(actualTime.prefix(actualTime.count - 2))"
                }
                let time = "\(actualTime) \(TimeValFormatter)"
                let attString2 = NSMutableAttributedString(string: time, attributes: [.font:self.font!])
                //attString2.setAttributes([.font:fontSuper!,.baselineOffset:0], range: NSRange(location:time.count-3,length:3))
                
                
                if(Int(totalStpCnt) > 0)
                {
                    let divVal = 10//Int(totalAnimationTime/0.1)
                    //print("total devide value is \(divVal)")
                    let batchIncrDistance = TotalDistance/Double(divVal)
                    let batchIncrTime = TotalTime/Double(divVal)
                    let batchIncrSteps = Double(TotalSteps)!/Double(divVal)
                    print("increment in batch is \(batchIncrSteps) and formatter is \(StepsValFormatter)")
                    var index = 0
                    Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true, block: { [weak self] timer in
                        if index < divVal
                        {
                            var actualDistance = "\((batchIncrDistance * Double(index+1)).reduceScale(to: 1))"
                            if(DistanceValFormatter == "m")
                            {
                                actualDistance = "\(actualDistance.prefix(actualDistance.count - 2))"
                            }
                            let distance = "\(actualDistance) \(DistanceValFormatter)"
                            attString1.mutableString.setString(distance)
                            //attString1.setAttributes([.font:fontSuper!,.baselineOffset:0], range: NSRange(location:distance.count-3,length:3))
                            self!.lbl_distance.attributedText = attString1
                            
                            var actualTime = "\((batchIncrTime * Double(index+1)).reduceScale(to: 1))"
                            if(TimeValFormatter == "mn")
                            {
                                actualTime = "\(actualTime.prefix(actualTime.count - 2))"
                            }
                            let time = "\(actualTime) \(TimeValFormatter)"
                            attString2.mutableString.setString(time)
                            //attString2.setAttributes([.font:fontSuper!,.baselineOffset:0], range: NSRange(location:time.count-3,length:3))
                            self!.lbl_time.attributedText = attString2
                            
                            
                            var steps = "\((batchIncrSteps * Double(index+1)).reduceScale(to: 1))\(StepsValFormatter)"
                            if(StepsValFormatter == "")
                            {
                                steps = "\(steps.prefix(steps.count - 2))"
                            }
                            print("index is \(index) and steps val is \(steps)")
                            attString.mutableString.setString(steps)
                            //attString.setAttributes([.font:fontSuper!,.baselineOffset:0], range: NSRange(location:steps.count-2,length:2))
                            self!.lbl_total_steps.attributedText = attString
                            
                            index += 1
                        } else {
                           timer.invalidate()
                        }
                   })
                }
                else
                {
                    DispatchQueue.main.async {
                        self.lbl_total_steps.attributedText = attString
                        self.lbl_distance.attributedText = attString1
                        self.lbl_time.attributedText = attString2
                    }
                }
            }
            self.isStatisticLoaded = true
        }
    }
    
    @IBAction func StatisticCriteriaChanged(_ sender: Any)
    {
        print("criteria changed")
        let btn = sender as! UIButton
        self.selectedSegmentIndex = btn.tag
        
        for vw in self.vw_Segment_Stack.subviews
        {
            let btn = vw as! UIButton
            btn.isSelected = false
        }
        btn.isSelected = true
        self.setDateTitle(from : "criteria changed")
    }
        
    func setDateTitle(from : String)
    {
        print(".......Indicator from setDateTitle from \(from) and selected index is \(self.selectedSegmentIndex)....")
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        var StDate = Date()
        var EndDate = Date()
        switch self.selectedSegmentIndex
        {
           case 0:
               StDate = self.selectedDate
               EndDate = self.selectedDate
               self.lblStatisticDateTitle.text = self.selectedDate.toString(dateFormat: "dd-MMM-yyyy")
               self.chartLabels = ["0-6", "6-12", "12-18", "18-0"]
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
                   self.lblStatisticDateTitle.text = "\(startDay) - \(endDay) \(StDate.toString(dateFormat: "MMM yyyy"))"
               }
               //self.chartLabels = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
           case 2:
               StDate = self.selectedDate.startOfMonth!
               EndDate = self.selectedDate.endOfMonth!
               self.lblStatisticDateTitle.text = self.selectedDate.toString(dateFormat: "MMM yyyy")
           case 3:
               StDate = self.selectedDate.startOfYear!
               EndDate = self.selectedDate.endOfYear!
              print("start date year is \(StDate.toString(dateFormat: "yyyy-MM-dd")) and end date year is \(EndDate.toString(dateFormat: "yyyy-MM-dd"))")
               self.chartLabels = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12"]
               self.lblStatisticDateTitle.text = self.selectedDate.toString(dateFormat: "yyyy")
           default:
               break
        }
        
        self.lblStatisticDateTitle.text = self.lblStatisticDateTitle.text?.uppercased()
        
        
        if(self.selectedSegmentIndex == 1 || self.selectedSegmentIndex == 2)
        {
            self.arDates.removeAll()
            self.arStates.removeAll()
            var total = 0.0
            self.chartLabels.removeAll()
            print("start date here is \(StDate.toString(dateFormat: "yyyy-MM-dd"))")
            let diff = EndDate.interval(ofComponent: .day, fromDate: StDate)
            var k = 0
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
                self.chartLabels.append(self.arDates[i].toString(dateFormat: "d"))
                self.arStates.append(0.0)
                
                let startOfTday = Calendar.current.startOfDay(for: self.arDates[i])
                let endDate = self.arDates[i]
                 
                // let predicate = HKQuery.predicateForSamples(withStart: startOfSevenDaysAgo, end: now, options: .strictStartDate)
                 
                let query = HKStatisticsCollectionQuery.init(quantityType: self.stepsQuantityType,
                                                           quantitySamplePredicate: nil,
                                                           options: .cumulativeSum,
                                                           anchorDate: startOfTday,
                                                           intervalComponents: DateComponents(day: 1))
                 
                query.initialResultsHandler = { query, results, error in
                   guard let statsCollection = results else {
                      // Perform proper error handling here...
                        DispatchQueue.main.async {
                            print(".......Indicator stopped with no data setDateTitle....")
                            self.act_indicator.stopAnimating()
                            self.view.isUserInteractionEnabled = true
                        }
                      return
                   }
                  
                   statsCollection.enumerateStatistics(from: startOfTday, to: endDate) { statistics, stop in
                    //print("source is \(statistics.sources)")
                        if let quantity = statistics.sumQuantity() {
                            let stepValue = quantity.doubleValue(for: HKUnit.count())
                            print("Table row count is \(stepValue) and e date is \(statistics.startDate.toString(dateFormat: "dd-MMM-yyyy"))")
                            
                                let day = statistics.startDate.toString(dateFormat: "d")
                                let fIndex = self.chartLabels.firstIndex(of: day)
                                self.arStates[fIndex!] = stepValue
                                total = total + stepValue
                            k = k + 1
                        }
                        else
                        {
                            k = k + 1
//                            print("0 steps for date \(statistics.startDate.toString(dateFormat: "dd-MMM-yyyy"))")
                        }
  

                        //if(self.arStates.count == self.arDates.count)
                        if(k == self.arStates.count)
                        {
                             DispatchQueue.main.async {
                               // self.tblStates.reloadData()
                              // self.lblStats.text = "Avg : \(Int(total/Double(self.arStates.count))) Steps"
                               print(".......Indicator stopped with data setDateTitle....")
                               self.act_indicator.stopAnimating()
                               self.view.isUserInteractionEnabled = true
                                
                                let cDate = Date().toString(dateFormat: "yyyy-MM-dd")
                                if(self.arDates.map({ $0.toString(dateFormat: "yyyy-MM-dd") }).contains(cDate))
                                {
                                    let idx = self.arDates.map({ $0.toString(dateFormat: "yyyy-MM-dd") }).firstIndex(of: cDate)
                                    let todatCnt = Double(AppDelegate.sharedDelegate().todayAllCount)!
                                    self.arStates[idx!] = todatCnt

                                }
                                self.totalStepsOfRange = self.arStates.reduce(0, +)
                                
                                if(self.selectedSegmentIndex == 2)
                                {
                                    if(StDate.toString(dateFormat: "yyyy-MM") == Date().toString(dateFormat: "yyyy-MM"))
                                    {
                                        self.currentMonthSteps = self.totalStepsOfRange
                                    }
                                }
                                self.setValueAccordingToRange()
                                self.setChart(dataPoints: self.chartLabels, values: self.arStates)
                            }
                        }
                   }
                }
                
                HKHealthStore().execute(query)
            }
        }
        else if(self.selectedSegmentIndex == 3)
        {
            self.arDates.removeAll()
            self.arStates.removeAll()
            
            var total = 0.0
            let startOfTday = Calendar.current.startOfDay(for: StDate)
            let endDate = EndDate
                          
            let query = HKStatisticsCollectionQuery.init(quantityType: self.stepsQuantityType,
                                                       quantitySamplePredicate: nil,
                                                       options: .cumulativeSum,
                                                       anchorDate: startOfTday,
                                                       intervalComponents: DateComponents(month: 1))
             
            query.initialResultsHandler = { query, results, error in
               guard let statsCollection = results else {
                  // Perform proper error handling here...
                    DispatchQueue.main.async {
                        print(".......Indicator stopped with no data setDateTitle year....")
                        self.act_indicator.stopAnimating()
                        self.view.isUserInteractionEnabled = true
                    }
                  return
               }
              
               statsCollection.enumerateStatistics(from: startOfTday, to: endDate) { statistics, stop in
                //print("source is \(statistics.sources)")
                    if let quantity = statistics.sumQuantity() {
                        let stepValue = quantity.doubleValue(for: HKUnit.count())
                        print("month count is \(stepValue) and e date is \(statistics.startDate.toString(dateFormat: "dd-MMM-yyyy"))")
                        
                            self.arDates.append(statistics.startDate)
                            if(statistics.startDate.toString(dateFormat: "yyyy-MM") == Date().toString(dateFormat: "yyyy-MM"))
                            {
                                if(self.currentMonthSteps > stepValue)
                                {
                                    print("=========SET VALUE FROM currentMonthSteps=========")
                                    self.arStates.append(self.currentMonthSteps)
                                }
                                else
                                {
                                    self.arStates.append(stepValue)
                                }
                            }
                            else
                            {
                                self.arStates.append(stepValue)
                            }
                        
//                            let day = statistics.startDate.toString(dateFormat: "d")
//                            let fIndex = self.chartLabels.firstIndex(of: day)
//                            self.arStates[fIndex!] = stepValue
                              total = total + stepValue
                        
                    }
                    else
                    {
                          print("0 steps for month \(statistics.startDate.toString(dateFormat: "dd-MMM-yyyy"))")
                            self.arDates.append(statistics.startDate)
                            self.arStates.append(0.0)
                    }
                    
                    if(self.arStates.count == 12)
                    {
                     
                         print("date array is \(self.arDates)")
                         print("chart label array is \(self.chartLabels)")
                         print("value array is \(self.arStates)")
                        
                         DispatchQueue.main.async {
                             //self.tblStates.reloadData()
                             // self.lblStats.text = "Total : \(Int(total)) Steps"
                             self.act_indicator.stopAnimating()
                             self.view.isUserInteractionEnabled = true
                             self.totalStepsOfRange = self.arStates.reduce(0, +)
                             self.setValueAccordingToRange()
                             self.setChart(dataPoints: self.chartLabels, values: self.arStates)
                         }
                    }
               }
            }
            
            HKHealthStore().execute(query)
        }
        else if(self.selectedSegmentIndex == 0)
        {
            self.arDates.removeAll()
            self.arStates.removeAll()
            //self.tblStates.reloadData()
            if(Date().interval(ofComponent: .day, fromDate: StDate) == 0)
            {
                self.getCurrentCount()
            }
            else
            {
                var total = 0.0
                var anchorComponents = Calendar.current.dateComponents([.hour, .day, .month, .year], from: NSDate() as Date)
                anchorComponents.hour = 0
                let anchorDate = Calendar.current.date(from: anchorComponents)
                let startOfTday = Calendar.current.startOfDay(for: StDate)
                let eDate = Calendar.current.date(byAdding: DateComponents(day: 1), to: startOfTday)!
                let endDate = Calendar.current.startOfDay(for: eDate)
                let query = HKStatisticsCollectionQuery.init(quantityType: self.stepsQuantityType,
                                                                          quantitySamplePredicate: nil,
                                                                          options: .cumulativeSum,
                                                                          anchorDate: anchorDate!,
                                                                          intervalComponents: DateComponents(hour: 6))
                                
                   query.initialResultsHandler = { query, results, error in
                      guard let statsCollection = results else {
                         // Perform proper error handling here...
                        DispatchQueue.main.async {
                            self.act_indicator.stopAnimating()
                            self.view.isUserInteractionEnabled = true
                        }
                         return
                      }
                        
                      statsCollection.enumerateStatistics(from: startOfTday, to: endDate) { statistics, stop in

                           if let quantity = statistics.sumQuantity() {
                               let stepValue = quantity.doubleValue(for: HKUnit.count())
                               print("hour count is \(stepValue) and e date is \(statistics.startDate.toString(dateFormat: "dd-MMM-yyyy h:mm a"))")
                              if(self.arStates.count < 4)
                              {
                                self.arDates.append(statistics.startDate)
                                self.arStates.append(stepValue)
                                total = total + stepValue
                              }
                           }
                           else
                           {
                            print("hour count is 0 and e date is \(statistics.startDate.toString(dateFormat: "dd-MMM-yyyy h:mm a"))")
                                if(self.arStates.count < 4)
                                {
                                    self.arDates.append(statistics.startDate)
                                    self.arStates.append(0.0)
                                }
                           }
                        
                           if(self.arStates.count == 4)
                           {
                            
                                print("date array is \(self.arDates)")
                                print("chart label array is \(self.chartLabels)")
                                print("value array is \(self.arStates)")
                               
                                DispatchQueue.main.async {
                                    //self.tblStates.reloadData()
                                    // self.lblStats.text = "Total : \(Int(total)) Steps"
                                    self.act_indicator.stopAnimating()
                                    self.view.isUserInteractionEnabled = true
                                    self.totalStepsOfRange = self.arStates.reduce(0, +)
                                    self.setValueAccordingToRange()
                                    self.setChart(dataPoints: self.chartLabels, values: self.arStates)
                                }
                           }
                      }
                   }
                   
                HKHealthStore().execute(query)
            }
        }
    }
    
    
    func getCurrentCount()
    {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        let hour = Date().toString(dateFormat: "HH")
        let today = Date().toString(dateFormat: "yyyy-MM-dd")
        var arstartDate : [String] = []
        var arendDate : [String] = []
        
        arstartDate.append(today + " 00:00:00")
        arendDate.append(today + " 06:00:00")
        
        arstartDate.append(today + " 06:00:00")
        arendDate.append(today + " 12:00:00")
        
        arstartDate.append(today + " 12:00:00")
        arendDate.append( today + " 18:00:00")
        
        arstartDate.append(today + " 18:00:00")
        arendDate.append(today + " 23:59:59")
            
        for i in 0...3
        {
            AppDelegate.sharedDelegate().pedometer.queryPedometerData(from: dateFormatter.date(from: arstartDate[i])!, to: dateFormatter.date(from: arendDate[i])!) {
                   [weak self] pedometerData, error in
                   if let error = error {
                       //self?.on(error: error)
                        DispatchQueue.main.async {
                            self!.act_indicator.stopAnimating()
                            self!.view.isUserInteractionEnabled = true
                        }
                       print(error.localizedDescription)
                   } else if let pedometerData = pedometerData {
                        //let hour = Date().toString(dateFormat: "HH")
                        print("===== Total from pedo is \(String(describing: pedometerData.numberOfSteps)) and hour is \(Int(hour)!)")
                        DispatchQueue.main.async {
                            
                            self!.arDates.append(dateFormatter.date(from: arstartDate[i])!)
                            self!.arStates.append(pedometerData.numberOfSteps.doubleValue)
                            //self!.arStates[index] = pedometerData.numberOfSteps.doubleValue
                            
                            if(self!.arStates.count == 4)
                            {
                                print("date array is \(self!.arDates)")
                                print("chart label array is \(self!.chartLabels)")
                                print("value array is \(self!.arStates)")
                               
                                self!.act_indicator.stopAnimating()
                                self!.view.isUserInteractionEnabled = true
                                self!.totalStepsOfRange = self!.arStates.reduce(0, +)
                                self!.setValueAccordingToRange()
                                self!.setChart(dataPoints: self!.chartLabels, values: self!.arStates)
                                
                            }
                        }
                   }
            }
        }
    }
    
    @IBAction func btnPrev_Clicked(_ sender: Any)
    {
        switch self.selectedSegmentIndex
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
         self.setDateTitle(from : "prev clicked")
    }
    
    @IBAction func btnNext_Clicked(_ sender: Any)
    {
        switch self.selectedSegmentIndex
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
         self.setDateTitle(from : "next clicked")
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
