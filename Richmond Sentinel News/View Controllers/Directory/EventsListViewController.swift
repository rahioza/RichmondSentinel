//
//  EventsListViewController.swift
//  Richmond Sentinel News
//
//  Created by Intelli on 2020-11-26.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit
//import FSCalendar
//import CVCalendar
import JTAppleCalendar
import MonthYearPicker

class EventsListViewController: UIViewController,UITableViewDelegate,UITableViewDataSource
    //CVCalendarViewDelegate, CVCalendarMenuViewDelegate
//,FSCalendarDataSource, FSCalendarDelegate {
{
//    func presentationMode() -> CalendarMode {
//        return .weekView
//    }
//
//    func firstWeekday() -> Weekday {
//        return .monday
//    }
    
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
            
    var arEventsOld : [String] = []
    var arEvents : [clsDateEvent] = []
    var selectedDate = Date()
    var StopScrollOffset = 0
    var currentOffset : CGFloat = 0.0
    var lastOffset : CGFloat = 0.0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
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
            self.cns_cl_height.constant = 500.0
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
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
     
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
        return self.arEvents[section].iDate.WithDayString(dateFormat: "MMM dd")
        //return self.selectedDate.WithDayString(dateFormat: "MMM dd")
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat
    {
        return 40.0
    }
    
     func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int) {
        if let header = view as? UITableViewHeaderFooterView {
            header.textLabel!.font = CustomFont.getHelveticaBoldWithSize(size: (AppDelegate.sharedDelegate().CurrentDevice == "ipad") ? 25 : 20)
            header.textLabel!.textColor = UIColor.ColorCodes.homeUnselectedCategory
            header.textLabel!.text = self.arEvents[section].iDate.WithDayString(dateFormat: "MMM dd")
                //self.selectedDate.WithDayString(dateFormat: "MMM dd")
            //"Mon, Oct 8"
            header.textLabel!.backgroundColor = UIColor.clear
            header.contentView.backgroundColor = UIColor.white
        }
    }

    func numberOfSections(in tableView: UITableView) -> Int {
        return self.arEvents.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.arEvents[section].EData.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
//        var cell = tableView.dequeueReusableCell(withIdentifier: "Cell")
//
//        if (cell == nil) {
//            cell = UITableViewCell(style: UITableViewCell.CellStyle.default, reuseIdentifier: "Cell")
//        }
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "EventListTblCell", for: indexPath) as! EventListTblCell
        cell.selectionStyle = .none
        let objEvent = self.arEvents[indexPath.section].EData[indexPath.row]
        cell.lblEventTitle.text = objEvent.Name
        let time = objEvent.EventTime
        let ar_time = time?.split(separator: " ").map({ String($0)})
//        if(Int(ar_time![0])! < 12)
//        {
            cell.lblTime.text = ar_time![0]
                //time?.split(separator: " ").map({ String($0)})[0]
            cell.lblAMPM.text = ar_time![1]
//        }
//        else
//        {
//            cell.lblTime.text = "\(Int(ar_time![0])! - 12):\(ar_time![1])"
//            cell.lblAMPM.text = ar_time![1]
//        }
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
        let eventDetailsVC = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "EventDetailsViewController") as! EventDetailsViewController
        eventDetailsVC.EventId = self.arEvents[indexPath.section].EData[indexPath.row].Id
        self.tabBarController?.tabBar.isHidden = true
        self.navigationController?.pushViewController(eventDetailsVC, animated: false)
    }
    
//    func calendar(_ calendar: FSCalendar, boundingRectWillChange bounds: CGRect, animated: Bool) {
//        self.calendar_height.constant = bounds.height
//        self.view.layoutIfNeeded()
//    }
    
    @objc func btnMonth_Clicked(sender: UIButton)
    {
        self.pck_monthYear.setDate(self.selectedDate, animated: false)
        self.pck_container.isHidden = false
    }
    
    @IBAction func btnCancelPicker_Clicked(_ sender: Any) {
       self.pck_container.isHidden = true
    }
    
    @IBAction func btnDonePicker_Clicked(_ sender: Any) {
       self.calendarView.scrollToDate(self.pck_monthYear.date)
       self.selectedDate = self.pck_monthYear.date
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
        
       self.lblNoEvents.isHidden = true
       self.arEvents.removeAll()
       self.tblListing.reloadData()
       
       NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.get_event_list_by_date, parameters: [GetEventListKey.keyEventDate : self.selectedDate.toString(dateFormat: "yyyy-MM")])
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
                }
                else
                {
                    self.lblNoEvents.isHidden = false
                }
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

extension EventsListViewController: JTACMonthViewDataSource {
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


extension EventsListViewController: JTACMonthViewDelegate {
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
       handleCellTextColor(cell: cell, cellState: cellState)
       handleCellSelected(cell: cell, cellState: cellState)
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
        let visibleDates = self.calendarView.visibleDates()
        self.calendarView.viewWillTransition(to: .zero, with: coordinator, anchorDate: visibleDates.monthDates.first?.date)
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
        configureCell(view: cell, cellState: cellState)
    }

    func calendar(_ calendar: JTACMonthView, didSelectDate date: Date, cell: JTACDayCell?, cellState: CellState, indexPath: IndexPath) {
        configureCell(view: cell, cellState: cellState)
        //self.selectedDate = date
        //self.getListing()
    }
    
    internal func calendar(_ calendar: JTACMonthView, headerViewForDateRange range: (start: Date, end: Date), at indexPath: IndexPath) -> JTACMonthReusableView {
        //let formatter = DateFormatter()  // Declare this outside, to avoid instancing this heavy class multiple times.
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        
        let header = calendar.dequeueReusableJTAppleSupplementaryView(withReuseIdentifier: "DateHeader", for: indexPath) as! DateHeader
        header.monthTitle.setTitle(formatter.string(from: range.start), for: .normal)
        header.monthTitle.addTarget(self, action: #selector(btnMonth_Clicked(sender:)), for: .touchUpInside)
        return header
    }
    
    func calendar(_ calendar: JTACMonthView, didScrollToDateSegmentWith visibleDates: DateSegmentInfo) {
        if(self.calendarView.contentOffset.x - self.lastOffset >= UIScreen.main.bounds.size.width)
        {
            self.selectedDate = visibleDates.monthDates[0].date
            self.getListing()
            print("    MONTH CHANGED  ")
        }
        else if(self.calendarView.contentOffset.x + UIScreen.main.bounds.size.width >= self.lastOffset && self.lastOffset != 0.0)
        {
            self.selectedDate = visibleDates.monthDates[0].date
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


