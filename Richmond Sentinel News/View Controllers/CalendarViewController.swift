//
//  CalendarViewController.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-03-11.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import FSCalendar

class CalendarViewController: UIViewController, FSCalendarDataSource, FSCalendarDelegate  {

    @IBOutlet weak var vw_navigation: UIView!
    @IBOutlet weak var cl_view: FSCalendar!
    @IBOutlet weak var btnCancel_width : NSLayoutConstraint!
    @IBOutlet weak var btnDone_width : NSLayoutConstraint!
    
    var FilteringFor = ""
    private weak var calendar: FSCalendar!
    // first date in the range
    private var firstDate: Date?
    // last date in the range
    private var lastDate: Date?
    
    private var datesRange: [Date]?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.vw_navigation.backgroundColor = UIColor.ColorCodes.navigationbar
        //self.view.backgroundColor = UIColor.ColorCodes.navigationbar
        
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
            self.btnCancel_width.constant = 85
            self.btnDone_width.constant = 70
        }
        else
        {
            self.btnCancel_width.constant = 55
            self.btnDone_width.constant = 40
        }
        
      
        //let height: CGFloat = UIDevice.current.model.hasPrefix("iPad") ? 400 : 300
       //FSCalendar(frame: CGRect(x: 0, y: self.vw_navigation.frame.origin.y + self.vw_navigation.frame.size.height, width: self.view.bounds.width, height: height))
        self.cl_view.dataSource = self
        self.cl_view.delegate = self
        //self.cl_view.setScope(.week, animated: false)
        self.cl_view.backgroundColor = UIColor.white
        //self.view.addSubview(calendar)
        self.calendar = self.cl_view
        //self.calendar.setScope(.week, animated: true)
        self.calendar.allowsMultipleSelection = true
        self.calendar.today = nil
        
        if(self.FilteringFor == "BookMark")
        {
            if(AppDelegate.sharedDelegate().StartDateRange_for_bookmark != nil && (AppDelegate.sharedDelegate().EndDateRange_for_bookmark != nil))
            {
                firstDate = AppDelegate.sharedDelegate().StartDateRange_for_bookmark
                lastDate = AppDelegate.sharedDelegate().EndDateRange_for_bookmark
                
                //self.calendar.selectedDates = self.datesRange(from: AppDelegate.sharedDelegate().StartDateRange, to: AppDelegate.sharedDelegate().EndDateRange)
            }
        }
        else if(self.FilteringFor == "Search")
        {
            if(AppDelegate.sharedDelegate().StartDateRange_for_search != nil && (AppDelegate.sharedDelegate().EndDateRange_for_search != nil))
            {
                firstDate = AppDelegate.sharedDelegate().StartDateRange_for_search
                lastDate = AppDelegate.sharedDelegate().EndDateRange_for_search
                
                //self.calendar.selectedDates = self.datesRange(from: AppDelegate.sharedDelegate().StartDateRange, to: AppDelegate.sharedDelegate().EndDateRange)
            }
        }
        
        // Do any additional setup after loading the view.
    }
    
    func datesRange(from: Date, to: Date) -> [Date] {
        // in case of the "from" date is more than "to" date,
        // it should returns an empty array:
        if from > to { return [Date]() }
        
        var tempDate = from
        var array = [tempDate]
        
        while tempDate < to {
            tempDate = Calendar.current.date(byAdding: .day, value: 1, to: tempDate)!
            array.append(tempDate)
        }
        
        return array
    }
    
    func calendar(_ calendar: FSCalendar, didSelect date: Date, at monthPosition: FSCalendarMonthPosition) {
        // nothing selected:
        
        if firstDate == nil {
            firstDate = date
            datesRange = [firstDate!]
            
            print("datesRange contains: \(datesRange!)")
            
            return
        }
        
        // only first date is selected:
        if firstDate != nil && lastDate == nil {
            // handle the case of if the last date is less than the first date:
            if date <= firstDate! {
                calendar.deselect(firstDate!)
                firstDate = date
                datesRange = [firstDate!]
                
                print("datesRange contains: \(datesRange!)")
                
                return
            }
            
            let range = datesRange(from: firstDate!, to: date)
            
            lastDate = range.last
            
            for d in range {
                calendar.select(d)
            }
            
            datesRange = range
            
            print("datesRange contains: \(datesRange!)")
            
            return
        }
        
        // both are selected:
        if firstDate != nil && lastDate != nil {
            for d in calendar.selectedDates {
                calendar.deselect(d)
            }
            
            lastDate = nil
            firstDate = nil
            
            datesRange = []
            calendar.deselect(date)
            print("datesRange contains: \(datesRange!)")
        }
    }
    
    func calendar(_ calendar: FSCalendar, didDeselect date: Date, at monthPosition: FSCalendarMonthPosition) {
        // both are selected:
        
        // NOTE: the is a REDUANDENT CODE:
        if firstDate != nil && lastDate != nil {
            for d in calendar.selectedDates {
                calendar.deselect(d)
            }
            
            lastDate = nil
            firstDate = nil
            
            datesRange = []
            print("datesRange contains: \(datesRange!)")
        }
    }
    
    @IBAction func btnCancelClicked(_ sender: Any)
    {
        self.navigationController?.popViewController(animated: false)
    }
    
    @IBAction func btnDoneClicked(_ sender: Any)
    {
        if(firstDate == nil || lastDate == nil)
        {
            self.showErrorAlert(message: "Please select Start and End date.")
        }
        else
        {
            
            if(self.FilteringFor == "BookMark")
            {
                AppDelegate.sharedDelegate().StartDateRange_for_bookmark = firstDate
                AppDelegate.sharedDelegate().EndDateRange_for_bookmark  = lastDate
            }
            else if(self.FilteringFor == "Search")
            {
                AppDelegate.sharedDelegate().StartDateRange_for_search = firstDate
                AppDelegate.sharedDelegate().EndDateRange_for_search  = lastDate
            }
          
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyDateRangeSelectedNotification), object: nil, userInfo: nil)
            
            self.navigationController?.popViewController(animated: false)
        }
    }
}
