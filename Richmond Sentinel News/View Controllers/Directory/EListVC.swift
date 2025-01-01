//
//  EListVC.swift
//  Richmond Sentinel News
//
//  Created by Intelli on 2020-12-31.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit
//import FSCalendar
//import CVCalendar
import JTAppleCalendar
import MonthYearPicker

class EListVC: UIViewController,UITableViewDelegate,UITableViewDataSource
{
    
        @IBOutlet weak var tblListing: UITableView!
        @IBOutlet weak var vw_navigation: UIView!
        @IBOutlet weak var txtSearchbox: UITextField!
        @IBOutlet weak var btnSearch: UIButton!
        @IBOutlet weak var tblHeaderView : UIView!
        @IBOutlet weak var act_indicator: UIActivityIndicatorView!
        @IBOutlet weak var calendarView: JTACMonthView!
        @IBOutlet weak var cns_cl_height: NSLayoutConstraint!
        @IBOutlet weak var lblNoEvents: UILabel!
        @IBOutlet weak var pck_monthYear: MonthYearPickerView!
        @IBOutlet weak var pck_container : UIView!
        @IBOutlet weak var cns_lbl_no_event_top: NSLayoutConstraint!
        @IBOutlet weak var cns_top_superView: NSLayoutConstraint!

         private var red_TopPortrait : NSLayoutConstraint?
         private var red_TopLandscape : NSLayoutConstraint?

         private var red_LeftPortrait : NSLayoutConstraint?
         private var red_LeftLandscape : NSLayoutConstraint?

         private var red_RightPortrait : NSLayoutConstraint?
         private var red_RightLandscape : NSLayoutConstraint?

         private var red_BottomPortrait : NSLayoutConstraint?
         private var red_BottomLandscape : NSLayoutConstraint?

         private var red_HeightPortrait : NSLayoutConstraint?
         private var red_WidthLandscape : NSLayoutConstraint?


         ///
         private var yellow_TopPortrait : NSLayoutConstraint?
         private var yellow_TopLandscape : NSLayoutConstraint?

         private var yellow_LeftPortrait : NSLayoutConstraint?
         private var yellow_LeftLandscape : NSLayoutConstraint?

         private var yellow_RightPortrait : NSLayoutConstraint?
         private var yellow_RightLandscape : NSLayoutConstraint?

         private var yellow_BottomPortrait : NSLayoutConstraint?
         private var yellow_BottomLandscape : NSLayoutConstraint?

         private let H_SpaceBetween = CGFloat(0)
         private let V_SpaceBetween = CGFloat(15)
                
        var arEventsOld : [String] = []
        var arEvents : [clsDateEvent] = []
        var selectedDate = Date()
        var StopScrollOffset = 0
        var currentOffset : CGFloat = 0.0
        var lastOffset : CGFloat = 0.0
        var calendarHeight : CGFloat = (AppDelegate.sharedDelegate().CurrentDevice == "ipad") ? 500.0 : 300.0
        var statusbarHgtForiPadLandscape : CGFloat = (AppDelegate.sharedDelegate().CurrentDevice == "ipad") ? 24.0 : 0.0
        let todayComponents = Calendar.current.dateComponents([.day, .month, .year], from: Date())
        var selectedComponents = Calendar.current.dateComponents([.day, .month, .year], from: Date())
        let startPointY : CGFloat = 0
        var hideTblData = true
        var isFromPush = false

        override func viewDidLoad() {
            super.viewDidLoad()
                        
            self.calendarView.translatesAutoresizingMaskIntoConstraints = false
            self.tblListing.translatesAutoresizingMaskIntoConstraints = false
            self.lblNoEvents.translatesAutoresizingMaskIntoConstraints = false

            self.tblListing.tableHeaderView = self.tblHeaderView
//            buildConstraintsForRed()
//            buildConstraintsForYellow()
//
//            applyConstraints()
            
            if(self.isFromPush == true)
            {
                self.vw_navigation.isHidden = false
                let orient = UIApplication.shared.statusBarOrientation

                switch orient
                {
                    case .portrait:
                        self.cns_top_superView.constant = 44 + AppDelegate.sharedDelegate().topPadding
                        break
                        // Do something
                    default:
                        self.cns_top_superView.constant = 44 + ((AppDelegate.sharedDelegate().CurrentDevice == "ipad") ? 24.0 : 0.0)
                        // Do something else
                        break
                }
            }
                
            self.pck_monthYear.minimumDate = Date()
            self.pck_monthYear.maximumDate = Calendar.current.date(byAdding: .year, value: 5, to: Date())
            
            self.tblListing.register(UINib.init(nibName: "EventListTblCell", bundle: nil), forCellReuseIdentifier: "EventListTblCell")
            self.arEventsOld = ["Event 1","Event 2","Event 3","Event 4","Event 5","Event 6"]
            self.txtSearchbox.setUpTopSearchBoxAttributes()
            self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
                //self.view.backgroundColor = UIColor.ColorCodes.navigationbar
            // Do any additional setup after loading the view.
             self.getListing()
             self.calendarView.scrollDirection = .horizontal
             self.calendarView.scrollingMode   = .stopAtEachCalendarFrame
             self.calendarView.showsHorizontalScrollIndicator = false
             self.calendarView.isDirectionalLockEnabled = false
            
            if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
            {
               // self.cns_cl_height.constant = 500.0
               // self.calendarView.cellSize = 70.0
            }
            else
            {
               // self.calendarView.cellSize = 54.0
            }
    //        calendarView.scrollToDate(Date())
            self.calendarView.selectDates([Date()])
            let todaycmpt = Date().get(.day, .month, .year)

            if(todaycmpt.day != 1)
            {
                self.StopScrollOffset = Int(calendarView.cellSize) * (todaycmpt.day! - 1)
            }
            self.currentOffset = CGFloat(self.StopScrollOffset)
    //        self.cl_view.scope = .week
    //        self.cl_view.dataSource = self
    //        self.cl_view.delegate = self
    //        self.cl_view.backgroundColor = UIColor.white
    //                    //self.view.addSubview(calendar)
    //        self.calendar = self.cl_view
    //        self.calendar.today = nil
        }
    
    
        
        final private func buildConstraintsForRed(){
            
            let portraitTopMargin = CGFloat(self.startPointY + AppDelegate.sharedDelegate().topPadding)
            let portraitLeftMargin = CGFloat(0)
            let portraitRightMargin = CGFloat(0)
            
            let landscapeTopMargin = CGFloat(self.startPointY + statusbarHgtForiPadLandscape)
            let landscapeLeftMargin = CGFloat( (AppDelegate.sharedDelegate().bottomPadding == 0) ? 0 : AppDelegate.sharedDelegate().topPadding)
            let landscapeBottomMargin = CGFloat(AppDelegate.sharedDelegate().bottomPadding)

            // TOP P
            red_TopPortrait = NSLayoutConstraint(item: self.calendarView as Any,
                                                 attribute: .top,
                                                 relatedBy: .equal,
                                                 toItem: self.view,
                                                 attribute: .top,
                                                 multiplier: 1,
                                                 constant: portraitTopMargin)
            red_TopPortrait!.identifier = "red_TopPortrait"

            // LEFT-Heading P
            red_LeftPortrait = NSLayoutConstraint(item: self.calendarView as Any,
                                                  attribute: .leading,
                                                  relatedBy: .equal,
                                                  toItem: self.view,
                                                  attribute: .leading,
                                                  multiplier: 1,
                                                  constant: portraitLeftMargin)
            red_LeftPortrait!.identifier = "red_LeftPortrait"

            // RIGHT - trailing P
            red_RightPortrait = NSLayoutConstraint(item: self.calendarView as Any,
                                                   attribute: .trailing,
                                                   relatedBy: .equal,
                                                   toItem: self.view,
                                                   attribute: .trailing,
                                                   multiplier: 1,
                                                   constant: -portraitRightMargin)
            red_RightPortrait!.identifier = "red_RightPortrait"

            // BOTTOM: P
            red_BottomPortrait = NSLayoutConstraint(item: self.calendarView as Any,
                                                    attribute: .bottom,
                                                    relatedBy: .equal,
                                                    toItem:  self.tblListing,
                                                    attribute: .top,
                                                    multiplier: 1,
                                                    constant: -V_SpaceBetween)
            red_BottomPortrait!.identifier = "red_BottomPortrait"

            // HEIGHT: P
            red_HeightPortrait = NSLayoutConstraint(item: self.calendarView as Any,
                                              attribute: .height,
                                              relatedBy: .equal, toItem: nil,
                                              attribute: NSLayoutConstraint.Attribute.notAnAttribute,
                                              multiplier: 1,
                                              constant: self.calendarHeight)
            red_HeightPortrait?.identifier = "red_HeightPortrait"



            //LANDSCAPE
            // TOP L
            red_TopLandscape = NSLayoutConstraint(item: self.calendarView as Any,
                                                  attribute: .top,
                                                  relatedBy: .equal,
                                                  toItem: self.view,
                                                  attribute: .top,
                                                  multiplier: 1,
                                                  constant: landscapeTopMargin)
            red_TopLandscape!.identifier = "red_TopLandscape"

            // LEFT-Heading L
            red_LeftLandscape = NSLayoutConstraint(item: self.calendarView as Any,
                                                   attribute: .leading,
                                                   relatedBy: .equal,
                                                   toItem: self.view,
                                                   attribute: .leading,
                                                   multiplier: 1,
                                                   constant: landscapeLeftMargin)
            red_LeftLandscape!.identifier = "red_LeftLandscape"


            // RIGHT - trailing L
            red_RightLandscape = NSLayoutConstraint(item: self.calendarView as Any,
                                                    attribute: .trailing,
                                                    relatedBy: .equal,
                                                    toItem: self.tblListing,
                                                    attribute: .leading,
                                                    multiplier: 1,
                                                    constant: -H_SpaceBetween)
            red_RightLandscape!.identifier = "red_RightLandscape"


            // BOTTOM: L
            red_BottomLandscape = NSLayoutConstraint(item: self.calendarView as Any,
                                                     attribute: .bottom,
                                                     relatedBy: .equal,
                                                     toItem: self.view,
                                                     attribute: .bottom,
                                                     multiplier: 1,
                                                     constant: -landscapeBottomMargin)
            red_BottomLandscape?.identifier = "red_BottomLandscape"

            // Width L:
            red_WidthLandscape = NSLayoutConstraint(item: self.calendarView as Any,
                                              attribute: .width,
                                              relatedBy: .equal,
                                              toItem: nil,
                                              attribute: .notAnAttribute,
                                              multiplier: 1,
                                              constant: self.calendarHeight)
            red_WidthLandscape!.identifier = "red_WidthLandscape"
        }


        final private func buildConstraintsForYellow(){

            let portraitLeftMargin = CGFloat(0)
            let portraitRightMargin = CGFloat(0)
            //let portraitHorizMargin = CGFloat(100)
            let portraitBottomMargin = CGFloat(AppDelegate.sharedDelegate().bottomPadding)

            let landscaspeTopMargin = CGFloat(self.startPointY + statusbarHgtForiPadLandscape)
            let landscaspeRightMargin = CGFloat( (AppDelegate.sharedDelegate().bottomPadding == 0) ? 0 : AppDelegate.sharedDelegate().topPadding)
            let landscapeBottomMargin = CGFloat(AppDelegate.sharedDelegate().bottomPadding)

            // TOP P
            yellow_TopPortrait = NSLayoutConstraint(item: self.tblListing as Any,
                                                 attribute: .top,
                                                 relatedBy: .equal,
                                                 toItem: self.calendarView,
                                                 attribute: .bottom,
                                                 multiplier: 1,
                                                 constant: V_SpaceBetween)
            yellow_TopPortrait!.identifier = "yellow_TopPortrait"

            // LEFT-Heading P
            yellow_LeftPortrait = NSLayoutConstraint(item: self.tblListing as Any,
                                                     attribute: .leading,
                                                     relatedBy: .equal,
                                                     toItem: self.view,
                                                     attribute: .leading,
                                                     multiplier: 1,
                                                     constant: portraitLeftMargin)
            yellow_LeftPortrait!.identifier = "yellow_LeftPortrait"

            // RIGHT - trailing P
            yellow_RightPortrait = NSLayoutConstraint(item: self.tblListing as Any,
                                                      attribute: .trailing,
                                                      relatedBy: .equal,
                                                      toItem: self.view,
                                                      attribute: .trailing,
                                                      multiplier: 1,
                                                      constant: -portraitRightMargin)
            yellow_RightPortrait!.identifier = "yellow_RightPortrait"

            // BOTTOM: P
            yellow_BottomPortrait = NSLayoutConstraint(item: self.tblListing as Any,
                                                       attribute: .bottom,
                                                       relatedBy: .equal,
                                                       toItem: self.view,
                                                       attribute: .bottom,
                                                       multiplier: 1,
                                                       constant: -portraitBottomMargin)
            yellow_BottomPortrait!.identifier = "yellow_BottomPortrait"

            //LANDSSCAPE
            // TOP L
            yellow_TopLandscape = NSLayoutConstraint(item: self.tblListing as Any,
                                                  attribute: .top,
                                                  relatedBy: .equal,
                                                  toItem: self.view,
                                                  attribute: .top,
                                                  multiplier: 1,
                                                  constant: landscaspeTopMargin)
            yellow_TopLandscape!.identifier = "yellow_TopLandscape"

            // LEFT-Heading L
            yellow_LeftLandscape = NSLayoutConstraint(item: self.tblListing as Any,
                                                   attribute: .leading,
                                                   relatedBy: .equal,
                                                   toItem: self.self.calendarView,
                                                   attribute: .trailing,
                                                   multiplier: 1,
                                                   constant: H_SpaceBetween)
            yellow_LeftLandscape!.identifier = "yellow_LeftLandscape"

            // RIGHT - trailing L
            yellow_RightLandscape = NSLayoutConstraint(item: self.tblListing as Any,
                                                    attribute: .trailing,
                                                    relatedBy: .equal,
                                                    toItem: self.view,
                                                    attribute: .trailing,
                                                    multiplier: 1,
                                                    constant: -landscaspeRightMargin)
            yellow_RightLandscape!.identifier = "yellow_RightLandscape"

            // BOTTOM: L
            yellow_BottomLandscape = NSLayoutConstraint(item: self.tblListing as Any,
                                                     attribute: .bottom,
                                                     relatedBy: .equal,
                                                     toItem: self.view,
                                                     attribute: .bottom,
                                                     multiplier: 1,
                                                     constant: -landscapeBottomMargin)
            yellow_BottomLandscape!.identifier = "yellow_BottomLandscape"
        }


        final private  func removeRedConstraints() {
            if let c = red_LeftPortrait  {self.view.removeConstraint(c)}
            if let c = red_LeftLandscape  {self.view.removeConstraint(c)}

            if let c = red_RightPortrait  {self.view.removeConstraint(c)}
            if let c = red_RightLandscape  {self.view.removeConstraint(c)}

            if let c = red_TopPortrait  {self.view.removeConstraint(c)}
            if let c = red_TopLandscape  {self.view.removeConstraint(c)}

            if let c = red_BottomPortrait  {self.view.removeConstraint(c)}
            if let c = red_BottomLandscape  {self.view.removeConstraint(c)}

            if let c = red_HeightPortrait  {self.view.removeConstraint(c)}
            if let c = red_WidthLandscape  {self.view.removeConstraint(c)}



        }


        final private  func removeYellowConstraints() {
            if let c = yellow_LeftPortrait  {self.view.removeConstraint(c)}
            if let c = yellow_LeftLandscape  {self.view.removeConstraint(c)}

            if let c = yellow_RightPortrait  {self.view.removeConstraint(c)}
            if let c = yellow_RightLandscape  {self.view.removeConstraint(c)}

            if let c = yellow_TopPortrait  {self.view.removeConstraint(c)}
            if let c = yellow_TopLandscape  {self.view.removeConstraint(c)}

            if let c = yellow_BottomPortrait  {self.view.removeConstraint(c)}
            if let c = yellow_BottomLandscape  {self.view.removeConstraint(c)}

        }


        final private func applyPortraitConstraint(){
            removeRedConstraints()
            removeYellowConstraints()
            self.view.addConstraint(self.red_LeftPortrait!)
            self.view.addConstraint(self.red_RightPortrait!)
            self.view.addConstraint(self.red_TopPortrait!)
            self.view.addConstraint(self.red_BottomPortrait!)

            self.view.addConstraint(self.red_HeightPortrait!)

            self.view.addConstraint(self.yellow_LeftPortrait!)
            self.view.addConstraint(self.yellow_RightPortrait!)
            self.view.addConstraint(self.yellow_TopPortrait!)
            self.view.addConstraint(self.yellow_BottomPortrait!)
            
        }

        final private func applyLandscapeConstraint(){
            removeRedConstraints()
            removeYellowConstraints()
            self.view.addConstraint(self.red_LeftLandscape!)
            self.view.addConstraint(self.red_RightLandscape!)
            self.view.addConstraint(self.red_TopLandscape!)
            self.view.addConstraint(self.red_BottomLandscape!)

            self.view.addConstraint(self.red_WidthLandscape!)

            self.view.addConstraint(self.yellow_LeftLandscape!)
            self.view.addConstraint(self.yellow_RightLandscape!)
            self.view.addConstraint(self.yellow_TopLandscape!)
            self.view.addConstraint(self.yellow_BottomLandscape!)
                       
        }

        final private func applyConstraints(){
            
            let orient = UIApplication.shared.statusBarOrientation

            switch orient {
            case .portrait:
                print("Portrait")
                self.applyPortraitConstraint()
                break
                // Do something

            default:
                print("LandScape")
                // Do something else
                self.applyLandscapeConstraint()
                break
            }

        }
    
        
        override func viewDidLayoutSubviews()
        {
            super.viewDidLayoutSubviews()
            self.tblListing.tableHeaderView = self.tblHeaderView
            self.cns_lbl_no_event_top.constant = 40 + self.tblHeaderView.frame.size.height
           if(self.isFromPush == true)
           {
                let orient = UIApplication.shared.statusBarOrientation
                switch orient
                {
                    case .portrait:
                        self.cns_top_superView.constant = 44 + AppDelegate.sharedDelegate().topPadding
                        break
                        // Do something
                    default:
                        self.cns_top_superView.constant = 44 + ((AppDelegate.sharedDelegate().CurrentDevice == "ipad") ? 24.0 : 0.0)
                        // Do something else
                        break
                }
           }
            
//            self.lblNoEvents.frame = CGRect(x: 0, y: self.calendarView.frame.origin.y +     self.calendarView.frame.size.height + 30, width: UIScreen.main.bounds.size.width, height: 40)
//           let orient = UIApplication.shared.statusBarOrientation
//
//           switch orient {
//               case .portrait:
//                self.lblNoEvents.frame = CGRect(x: 0, y: self.calendarView.frame.origin.y +     self.calendarView.frame.size.height + 30, width: UIScreen.main.bounds.size.width, height: 40)
//                break
//               default:
//                   print("LandScape")
//                   // Do something else
//                     self.lblNoEvents.frame = CGRect(x: self.tblListing.frame.origin.x, y: self.tblListing.frame.origin.y + 30, width: self.tblListing.frame.size.width, height: 40)
//                   break
//           }
         
     //       calendarView.reloadData()
    //        menuView.commitMenuViewUpdate()
    //        calendarView.commitCalendarViewUpdate()
        }
        
            
        @IBAction func btnBack_Clicked(_ sender: Any) {
            self.navigationController?.popViewController(animated: false)
        }
       
        @IBAction func btnHome_Clicked(_ sender: Any) {
            AppDelegate.sharedDelegate().loadTabView()
            //calendarView.cellSize += 1
            //calendarView.reloadData()
        }
        
        func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String?
        {
            if(self.arEvents.count == 0) { return "" }
            return self.arEvents[section].iDate.WithDayString(dateFormat: "MMM dd")
            //return self.selectedDate.WithDayString(dateFormat: "MMM dd")
        }
        
        func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat
        {
            if(self.arEvents.count == 0) { return 18 }
            return 40.0
        }
        
         func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int) {
            if let header = view as? UITableViewHeaderFooterView {
                header.textLabel!.font = CustomFont.getHelveticaBoldWithSize(size: (AppDelegate.sharedDelegate().CurrentDevice == "ipad") ? 22 : 17)
                if(section < self.arEvents.count)
                {
                    if(self.arEvents[section].iDate.toString(dateFormat: "yyyy-MM-dd") == Date().toString(dateFormat: "yyyy-MM-dd"))
                    {
                        header.textLabel!.textColor = UIColor.ColorCodes.homeSelectedCategory
                    }
                    else
                    {
                        header.textLabel!.textColor = UIColor.ColorCodes.homeUnselectedCategory
                    }
                }
                    header.textLabel!.text = (self.arEvents.count == 0) ? "" : self.arEvents[section].iDate.WithDayString(dateFormat: "MMM dd")
                        //self.selectedDate.WithDayString(dateFormat: "MMM dd")
                    //"Mon, Oct 8"
                    header.textLabel!.backgroundColor = UIColor.clear
                    header.contentView.backgroundColor = (self.arEvents.count == 0) ? UIColor.white : UIColor.ColorCodes.CalendarHeaderBgColor //UIColor.ColorCodes.NewsSeperator                
            }
        }

        func numberOfSections(in tableView: UITableView) -> Int {
            if(self.hideTblData == true)
            {
                return 0
            }
            return (self.arEvents.count == 0) ? 1 : self.arEvents.count
        }
        
        func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
            if(self.arEvents.count == 0)
            {
                return 1
            }
            if(self.arEvents[section].EData.count == 0)
            {
                return 1
            }
            return self.arEvents[section].EData.count
        }
        
        func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
        {
            let cell = tableView.dequeueReusableCell(withIdentifier: "EventListTblCell", for: indexPath) as! EventListTblCell
            cell.selectionStyle = .none
            if(self.arEvents.count == 0)
            {
                cell.lblNoEvents.isHidden = false
                cell.lblNoEvents.text = "No Events Found."
                return cell
            }
            if(self.arEvents[indexPath.section].EData.count == 0)
            {
                cell.lblNoEvents.isHidden = false
                return cell
            }
            
            cell.lblNoEvents.isHidden = true
            let objEvent = self.arEvents[indexPath.section].EData[indexPath.row]
            cell.lblEventTitle.text = objEvent.Name
            let time = objEvent.EventTime
            let ar_time = time?.split(separator: " ").map({ String($0)})

            cell.lblTime.text = ar_time![0]
            cell.lblAMPM.text = ar_time![1]

            let cst = objEvent.Cost
            cell.lblEventFee.text = (cst!.count > 0) ? "$ \(cst!)" : objEvent.Price
            if(objEvent.BookingLink.count > 0)
            {
                cell.btnTicketURL.isHidden = false
                cell.btnTicketURL.setTitle("  \(objEvent.LinkText!)  ", for: .normal)
            }
            else
            {
                cell.btnTicketURL.isHidden = true
            }
            
            cell.btnTicketURL.tag = (indexPath.section * 1000) + indexPath.row
            cell.btnTicketURL.addTarget(self, action: #selector(btnURL_Clicked(sender:)), for: .touchUpInside)
            
            return cell
        }
        
        func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
        {
            if(self.arEvents[indexPath.section].EData.count > 0)
            {
                let eventDetailsVC = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "EventDetailsViewController") as! EventDetailsViewController
                eventDetailsVC.EventId = self.arEvents[indexPath.section].EData[indexPath.row].Id
                self.tabBarController?.tabBar.isHidden = true
                self.navigationController?.pushViewController(eventDetailsVC, animated: false)
            }
        }
        
    //    func calendar(_ calendar: FSCalendar, boundingRectWillChange bounds: CGRect, animated: Bool) {
    //        self.calendar_height.constant = bounds.height
    //        self.view.layoutIfNeeded()
    //    }
        
        @objc func btnMonth_Clicked(sender: UIButton)
        {
            self.pck_monthYear.setDate( Calendar.current.date(byAdding: .day, value: 1, to: self.selectedDate)!, animated: false)
            self.pck_container.isHidden = false
        }
        
        @IBAction func btnCancelPicker_Clicked(_ sender: Any) {
           self.pck_container.isHidden = true
        }
        
        @IBAction func btnDonePicker_Clicked(_ sender: Any) {
           self.calendarView.scrollToDate(self.pck_monthYear.date)
            self.selectedComponents = Calendar.current.dateComponents([.day, .month, .year], from: self.pck_monthYear.date)
           if(self.selectedComponents.month == self.todayComponents.month && self.selectedComponents.year == self.todayComponents.year)
           {
                self.selectedDate = Date()
           }
           else
           {
                self.selectedDate = self.pck_monthYear.date
           }
           self.getListing()
           self.pck_container.isHidden = true
        }
        
        @objc func btnURL_Clicked(sender: UIButton)
        {
            let section = sender.tag/1000
            let row = sender.tag%1000
            if(self.arEvents[section].EData[row].BookingLink.count > 0)
            {
                if let url = URL(string: self.arEvents[section].EData[row].BookingLink.ChangeSpacetoPer20()), UIApplication.shared.canOpenURL(url) {
                        UIApplication.shared.open(url, options: [:], completionHandler: nil)
            //            let vc = SFSafariViewController(url: url)
            //            present(vc, animated: true)
                    }
            }
        }
        
        func getListing()
        {
           self.act_indicator.startAnimating()
           self.view.isUserInteractionEnabled = false
            
           self.hideTblData = true
           self.lblNoEvents.isHidden = true
           self.arEvents.removeAll()
           self.tblListing.reloadData()
            
//            let dateFormatter = DateFormatter()
//            dateFormatter.dateFormat = "yyyy-MM-dd"
//            dateFormatter.string(from: self.selectedDate)
           
           NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.get_event_list_by_date, parameters: [GetEventListKey.keyStartDate : self.selectedDate.toString(dateFormat: "yyyy-MM-dd"), GetEventListKey.keyEventDate : self.selectedDate.toString(dateFormat: "yyyy-MM")])
           {
                   (response) in
               
               self.tblListing.isHidden = false
               self.act_indicator.stopAnimating()
               self.view.isUserInteractionEnabled = true
               
               if (response.error == nil)
               {
                   if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                   {
                       self.arEvents = response.result[MainResponseListingConstant.keyEventsListing].arrayValue.compactMap(clsDateEvent.init)
                    if(self.arEvents.count > 0)
                    {
                        self.lblNoEvents.isHidden = true
                        self.calendarView.reloadData()
                    }
                    else
                    {
                        self.lblNoEvents.isHidden = true
                    }
                    
                    self.hideTblData = false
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

    extension EListVC: JTACMonthViewDataSource
    {
        func configureCalendar(_ calendar: JTACMonthView) -> ConfigurationParameters {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy MM dd"
            let startDate = formatter.date(from: Date().toString(dateFormat: "yyyy MM dd"))!
            //formatter.date(from: "2020 12 04")!
            var dayComponents = DateComponents()
            dayComponents.day = 365 * 5
            let endDate = Calendar.current.date(byAdding: .year, value: 5, to: formatter.date(from: Date().toString(dateFormat: "yyyy MM dd"))!)!
             //Calendar.current.date(byAdding: .year, value: 5, to: Date())
           // let endDate = formatter.date(after: 365, from : Date().toString(dateFormat: "yyyy MM dd"))!
           // return ConfigurationParameters(startDate: startDate, endDate: endDate,numberOfRows: 1)
            return ConfigurationParameters(startDate: startDate,
                                                    endDate: endDate,
                                                    numberOfRows: 6)//,
    //                                                generateInDates: .forFirstMonthOnly,
    //                                                generateOutDates: .off,
    //                                                hasStrictBoundaries: false)
        }
    }


    //extension EventsListViewController: JTACMonthViewDelegate {
    //    func calendar(_ calendar: JTACMonthView, cellForItemAt date: Date, cellState: CellState, indexPath: IndexPath) -> JTACDayCell {
    //        let cell = calendar.dequeueReusableJTAppleCell(withReuseIdentifier: "dateCell", for: indexPath) as! DateCell
    //        cell.dayLabel.text = cellState.text
    //        return cell
    //    }
    //    func calendar(_ calendar: JTACMonthView, willDisplay cell: JTACDayCell, forItemAt date: Date, cellState: CellState, indexPath: IndexPath) {
    //        let cell = cell as! DateCell
    //        cell.dayLabel.text = cellState.text
    //    }
    //}


extension EListVC: JTACMonthViewDelegate
{
        func calendar(_ calendar: JTACMonthView, cellForItemAt date: Date, cellState: CellState, indexPath: IndexPath) -> JTACDayCell {
            let cell = calendar.dequeueReusableJTAppleCell(withReuseIdentifier: "dateCell", for: indexPath) as! DateCell
            self.calendar(calendar, willDisplay: cell, forItemAt: date, cellState: cellState, indexPath: indexPath)
            return cell
        }
        func calendar(_ calendar: JTACMonthView, willDisplay cell: JTACDayCell, forItemAt date: Date, cellState: CellState, indexPath: IndexPath) {
           configureCell(view: cell, cellState: cellState)
        }

        func configureCell(view: JTACDayCell?, cellState: CellState) {
           guard let cell = view as? DateCell  else { return }
           cell.dayLabel.text = cellState.text
    //        let formatter = DateFormatter()
    //        formatter.dateFormat = "MMM"
    //        print("======= date is \(cellState.date)")
    //        let month = formatter.string(from: cellState.date)
    //        cell.monthLabel.text = "\(month)"
    //        let cmpt = cellState.date.get(.day, .month, .year)
    //        let todaycmpt = Date().get(.day, .month, .year)
    //        if(todaycmpt.year == cmpt.year)
    //        {
    //            if(todaycmpt.month == cmpt.month)
    //            {
    //                if(cmpt.day! < todaycmpt.day!)
    //                {
    //                    cell.isHidden = true
    //                }
    //                else
    //                {
    //                    cell.isHidden = false
    //                }
    //            }
    //            else
    //            {
    //                cell.isHidden = false
    //            }
    //        }
    //        else
    //        {
    //            cell.isHidden = false
    //        }
           //handleCellTextColor(cell: cell, cellState: cellState)
          // handleCellSelected(cell: cell, cellState: cellState)
            HighlightEventCells(cell: cell, cellState: cellState)
        }

        func handleCellTextColor(cell: DateCell, cellState: CellState) {
            
           //if cellState.dateBelongsTo == .thisMonth {
           if cellState.isSelected  && cellState.dateBelongsTo == .thisMonth{
                cell.dayLabel.textColor = UIColor.white
              //  cell.isHidden = false
                  cell.isUserInteractionEnabled = true
             //   cell.monthLabel.textColor = UIColor.white
           } else {
            
                if cellState.dateBelongsTo == .thisMonth {
                    cell.dayLabel.textColor = UIColor.ColorCodes.SliderNewsTitle
                    cell.isUserInteractionEnabled = true
                   // cell.isHidden = false
                } else {
                    cell.dayLabel.textColor = UIColor.gray
                    cell.isUserInteractionEnabled = false
                   // cell.isHidden = true
                }
               // cell.dayLabel.textColor = UIColor.ColorCodes.SliderNewsTitle
            //    cell.monthLabel.textColor = UIColor.ColorCodes.SliderNewsTitle
           }
        }
        
        override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
            
            coordinator.animate(alongsideTransition: { (UIViewControllerTransitionCoordinatorContext) -> Void in

                        // self.applyConstraints()
                     }, completion: { (UIViewControllerTransitionCoordinatorContext) -> Void in
                         print("rotation completed")
                     })

                let visibleDates = self.calendarView.visibleDates()
                self.calendarView.viewWillTransition(to: .zero, with: coordinator, anchorDate: visibleDates.monthDates.first?.date)
                super.viewWillTransition(to: size, with: coordinator)
        }
    
        func HighlightEventCells(cell: DateCell, cellState: CellState) {
//            if self.arEvents.map({ $0.EDate}).contains(cellState.date.toString(dateFormat: "yyyy-MM-dd"))
//            {
//                cell.selectedView.layer.cornerRadius = 17
//                    //(AppDelegate.sharedDelegate().CurrentDevice == "ipad") ? 17 : 17
//                cell.selectedView.isHidden = false
//            }
//            else {
//                cell.selectedView.isHidden = true
//            }
            
            if cellState.dateBelongsTo == .thisMonth
            {
                if(cellState.date.toString(dateFormat: "yyyy-MM-dd") == Date().toString(dateFormat: "yyyy-MM-dd"))
                {
                    cell.selectedView.layer.cornerRadius = 17
                    cell.selectedView.isHidden = false
                    cell.dayLabel.textColor = UIColor.white
                    
                    if self.arEvents.map({ $0.EDate}).contains(cellState.date.toString(dateFormat: "yyyy-MM-dd"))
                    {
                        cell.selectedView.backgroundColor = UIColor.ColorCodes.homeSelectedCategory
                        //cell.dayLabel.textColor = UIColor.white
                    }
                    else
                    {
                        cell.selectedView.backgroundColor = UIColor.ColorCodes.NewsSeperator
                        //cell.dayLabel.textColor = UIColor.ColorCodes.homeSelectedCategory
                    }
                }
                else if self.arEvents.map({ $0.EDate}).contains(cellState.date.toString(dateFormat: "yyyy-MM-dd"))
                {
                     cell.selectedView.layer.cornerRadius = 17
                     cell.selectedView.isHidden = false
                     cell.dayLabel.textColor = UIColor.white //UIColor.ColorCodes.homeSelectedCategory
                     cell.selectedView.backgroundColor = UIColor.ColorCodes.SelectedCalendarDateBgColor
                }
                else
                {
                    cell.selectedView.isHidden = true
                    cell.dayLabel.textColor = UIColor.ColorCodes.SliderNewsTitle
                }
                
                cell.isUserInteractionEnabled = true
                // cell.isHidden = false
            } else {
                cell.dayLabel.textColor = UIColor.gray
                cell.isUserInteractionEnabled = false
                
                cell.selectedView.isHidden = true
                // cell.isHidden = true
            }
        }

        func handleCellSelected(cell: DateCell, cellState: CellState) {
            if cellState.isSelected
            {
                if cellState.dateBelongsTo == .thisMonth
                {
                    cell.selectedView.layer.cornerRadius = 17
                        //(AppDelegate.sharedDelegate().CurrentDevice == "ipad") ? 17 : 17
                    cell.selectedView.isHidden = false
                }
                else
                {
                    cell.selectedView.isHidden = true
                }
            }
            else {
                cell.selectedView.isHidden = true
            }
        }

        func calendar(_ calendar: JTACMonthView, didDeselectDate date: Date, cell: JTACDayCell?, cellState: CellState, indexPath: IndexPath) {
           // configureCell(view: cell, cellState: cellState)
        }

        func calendar(_ calendar: JTACMonthView, didSelectDate date: Date, cell: JTACDayCell?, cellState: CellState, indexPath: IndexPath) {
           // configureCell(view: cell, cellState: cellState)
            //self.selectedDate = date
            //self.getListing()
            
            if self.arEvents.map({ $0.EDate}).contains(cellState.date.toString(dateFormat: "yyyy-MM-dd"))
            {
                let sec = self.arEvents.map({ $0.EDate}).firstIndex(of: cellState.date.toString(dateFormat: "yyyy-MM-dd"))
                self.tblListing.scrollToRow(at: IndexPath(item: 0, section: sec!), at: .top, animated: true)
            }
            
        }
        
        internal func calendar(_ calendar: JTACMonthView, headerViewForDateRange range: (start: Date, end: Date), at indexPath: IndexPath) -> JTACMonthReusableView {
            //let formatter = DateFormatter()  // Declare this outside, to avoid instancing this heavy class multiple times.
            let formatter = DateFormatter()
            formatter.dateFormat = "MMMM yyyy"
            
            let header = calendar.dequeueReusableJTAppleSupplementaryView(withReuseIdentifier: "DateHeader", for: indexPath) as! DateHeader
            header.monthTitle.setTitle(formatter.string(from: range.start), for: .normal)
            header.monthTitle.addTarget(self, action: #selector(btnMonth_Clicked(sender:)), for: .touchUpInside)
            return header
        }
        
        func calendar(_ calendar: JTACMonthView, didScrollToDateSegmentWith visibleDates: DateSegmentInfo) {
            
            var screenWidth = UIScreen.main.bounds.size.width
            let orient = UIApplication.shared.statusBarOrientation
            switch orient {
            case .portrait:
                 screenWidth = UIScreen.main.bounds.size.width
                 break
            default:
                screenWidth = UIScreen.main.bounds.size.width
                    //self.calendarHeight
                break
            }
            
            self.selectedComponents = Calendar.current.dateComponents([.day, .month, .year], from: visibleDates.monthDates[0].date)
            
            if(self.calendarView.contentOffset.x - self.lastOffset >= screenWidth)
            {
                if(self.selectedComponents.month == self.todayComponents.month && self.selectedComponents.year == self.todayComponents.year)
                {
                    self.selectedDate = Date()
                }
                else
                {
                    self.selectedDate = visibleDates.monthDates[0].date
                }
                self.getListing()
                print("    MONTH CHANGED  ")
            }
            else if(self.calendarView.contentOffset.x + screenWidth >= self.lastOffset && self.lastOffset != 0.0)
            {
                if(self.selectedComponents.month == self.todayComponents.month && self.selectedComponents.year == self.todayComponents.year)
                {
                    self.selectedDate = Date()
                }
                else
                {
                    self.selectedDate =  visibleDates.monthDates[0].date
                }
                self.getListing()
                print("    MONTH CHANGED  ")
            }
            self.lastOffset = self.calendarView.contentOffset.x
        }

        func calendarSizeForMonths(_ calendar: JTACMonthView?) -> MonthSize? {
            return (AppDelegate.sharedDelegate().CurrentDevice == "ipad") ? MonthSize(defaultSize: 90) : MonthSize(defaultSize: 80)
        }

        

    //    func scrollDidEndDecelerating(for calendar: JTACMonthView) {
    //
    ////        if(calendar.panGestureRecognizer.translation(in: calendar).x > 0
    ////            && self.currentOffset  == CGFloat(self.StopScrollOffset) )
    //           // && calendar.contentOffset.x == CGFloat(self.StopScrollOffset))
    //        if(calendar.contentOffset.x < CGFloat(self.StopScrollOffset))
    //        {
    //            calendar.setContentOffset(CGPoint(x: self.StopScrollOffset, y: 0), animated: false)
    //            print("...... STOP AT THIS........")
    //        }
    //        self.currentOffset = calendar.contentOffset.x
    //         //print("...... STOP AT THIS........")
    //    }

    //    func calendarDidScroll(_ calendar: JTACMonthView) {
    //        if(calendar.contentOffset.x < CGFloat(self.StopScrollOffset))
    //        {
    //            calendar.setContentOffset(CGPoint(x: self.StopScrollOffset, y: 0), animated: false)
    //            print("...... STOP AT THIS........")
    //        }
    //        self.currentOffset = calendar.contentOffset.x
    //    }

}
