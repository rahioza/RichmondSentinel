//
//  EventsListViewController.swift
//  Richmond Sentinel News
//
//  Created by Intelli on 2020-11-26.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit
//import FSCalendar
import CVCalendar


class TempListViewController: UIViewController,UITableViewDelegate,UITableViewDataSource,CVCalendarViewDelegate,CVCalendarMenuViewDelegate
//,FSCalendarDataSource, FSCalendarDelegate {
{
    func presentationMode() -> CalendarMode {
        return .monthView
    }
    
    func firstWeekday() -> Weekday {
        return .sunday
    }
    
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
    @IBOutlet weak var cns_cl_height: NSLayoutConstraint!
    @IBOutlet weak var lblNoEvents: UILabel!
    @IBOutlet weak var menuView: CVCalendarMenuView!
    @IBOutlet weak var calendarView: CVCalendarView!
            
    var arEventsOld : [String] = []
    var arEvents : [clsEvent] = []
    var selectedDate = Date()
    var StopScrollOffset = 0
    var currentOffset : CGFloat = 0.0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.tblListing.register(UINib.init(nibName: "EventListTblCell", bundle: nil), forCellReuseIdentifier: "EventListTblCell")
        self.arEventsOld = ["Event 1","Event 2","Event 3","Event 4","Event 5","Event 6"]
        self.txtSearchbox.setUpTopSearchBoxAttributes()
        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
            //self.view.backgroundColor = UIColor.ColorCodes.navigationbar
        // Do any additional setup after loading the view.
         self.getListing()
        
        //self.calendarView.presentedv
        
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
           // self.cns_cl_height.constant = 500.0

        }
        else
        {
           // self.calendarView.cellSize = 54.0
        }
//        calendarView.scrollToDate(Date())
//       self.calendarView.selectDates([Date()])
//        let todaycmpt = Date().get(.day, .month, .year)

//        if(todaycmpt.day != 1)
//        {
//            self.StopScrollOffset = Int(calendarView.cellSize) * (todaycmpt.day! - 1)
//        }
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
        menuView.commitMenuViewUpdate()
        calendarView.commitCalendarViewUpdate()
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
        return self.selectedDate.WithDayString(dateFormat: "MMM dd")
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat
    {
        return 50.0
    }
    
     func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int) {
        if let header = view as? UITableViewHeaderFooterView {
            header.textLabel!.font = CustomFont.getHelveticaBoldWithSize(size: (AppDelegate.sharedDelegate().CurrentDevice == "ipad") ? 25 : 20)
            header.textLabel!.textColor = UIColor.ColorCodes.homeUnselectedCategory
            header.textLabel!.text = self.selectedDate.WithDayString(dateFormat: "MMM dd")
            //"Mon, Oct 8"
            header.textLabel!.backgroundColor = UIColor.clear
            header.contentView.backgroundColor = UIColor.white
        }
    }

    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        self.arEvents.count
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
        let objEvent = self.arEvents[indexPath.row]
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
        
        cell.btnTicketURL.tag = indexPath.row
        cell.btnTicketURL.addTarget(self, action: #selector(btnURL_Clicked(sender:)), for: .touchUpInside)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        let eventDetailsVC = StoryBoardConstant.SCONTENT_STORYBOARD.instantiateViewController(withIdentifier: "EventDetailsViewController") as! EventDetailsViewController
        eventDetailsVC.EventId = self.arEvents[indexPath.row].Id
        self.tabBarController?.tabBar.isHidden = true
        self.navigationController?.pushViewController(eventDetailsVC, animated: false)
    }
    
//    func calendar(_ calendar: FSCalendar, boundingRectWillChange bounds: CGRect, animated: Bool) {
//        self.calendar_height.constant = bounds.height
//        self.view.layoutIfNeeded()
//    }
    
    @objc func btnURL_Clicked(sender: UIButton)
    {
        if(self.arEvents[sender.tag].BookingLink.count > 0)
        {
            if let url = URL(string: self.arEvents[sender.tag].BookingLink.ChangeSpacetoPer20()), UIApplication.shared.canOpenURL(url) {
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
       
       NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.get_event_list, parameters: [GetEventListKey.keyEventDate : self.selectedDate.toString(dateFormat: "yyyy-MM-dd")])
       {
               (response) in
           
           self.tblListing.isHidden = false
           self.act_indicator.stopAnimating()
           self.view.isUserInteractionEnabled = true
           
           if (response.error == nil)
           {
               if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
               {
                   self.arEvents = response.result[MainResponseListingConstant.keyEventsListing].arrayValue.compactMap(clsEvent.init)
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



