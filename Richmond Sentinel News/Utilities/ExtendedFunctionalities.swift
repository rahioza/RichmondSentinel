//
//  ExtendedFunctionalities.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-06.
//  Copyright © 2019 Intelli. All rights reserved.
//

import Foundation
import UIKit

extension UITextField {
    func setLeftPaddingPoints(_ amount:CGFloat){
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: amount, height: self.frame.size.height))
        self.leftView = paddingView
        self.leftViewMode = .always
    }
    func setRightPaddingPoints(_ amount:CGFloat) {
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: amount, height: self.frame.size.height))
        self.rightView = paddingView
        self.rightViewMode = .always
    }
    
    func setUpTopSearchBoxAttributes()
    {
        self.setLeftPaddingPoints(12)
        self.setRightPaddingPoints(12)
        self.backgroundColor = UIColor.ColorCodes.searchbg
        self.textColor = UIColor.ColorCodes.searchtext
        var fontSize : CGFloat = 14.0
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
            self.font = CustomFont.getHelveticaRegularWithSize(size: 19.0)
            fontSize = 19.0
        }
        else
        {
            self.font = CustomFont.getHelveticaRegularWithSize(size: 14.0)
        }
        self.attributedPlaceholder = NSAttributedString(string: "Enter Keywords",
                                                                     attributes: [NSAttributedString.Key.foregroundColor: UIColor.ColorCodes.searchplaceholder,NSAttributedString.Key.font: CustomFont.getHelveticaRegularWithSize(size: fontSize)])
    }
        
    func checkIfEmpty() -> Bool
    {
        if(self.text?.replacingOccurrences(of: " ", with: "").count == 0)
        {
            return true
        }
        else
        {
            return false
        }
    }
}


extension Int {
    init(_ bool:Bool) {
        self = bool ? 1 : 0
    }
}

extension UIColor
{
    struct ColorCodes
    {
        static let navigationbar  = UIColor(red: 20.0/255.0, green: 29.0/255.0, blue: 60.0/255.0, alpha: 1)
        static let statusbar  = UIColor(red: 20.0/255.0, green: 29.0/255.0, blue: 60.0/255.0, alpha: 1)
        
        static let searchbg  = UIColor(red: 36.0/255.0, green: 63.0/255.0, blue: 114.0/255.0, alpha: 1)
        static let searchplaceholder  = UIColor(red: 131.0/255.0, green: 144.0/255.0, blue: 183.0/255.0, alpha: 1)
        static let searchtext  = UIColor(red: 255.0/255.0, green: 255.0/255.0, blue: 255.0/255.0, alpha: 1)
        
        static let homeSelectedCategory  = UIColor(red: 31.0/255.0, green: 56.0/255.0, blue: 139.0/255.0, alpha: 1)
        static let homeUnselectedCategory  = UIColor(red: 51.0/255.0, green: 51.0/255.0, blue: 51.0/255.0, alpha: 1)
        
        static let SliderSelectedpageIndicator  = UIColor(red: 170.0/255.0, green: 170.0/255.0, blue: 170.0/255.0, alpha: 1)
        static let SliderUnSelectedpageIndicator  = UIColor(red: 205.0/255.0, green: 205.0/255.0, blue: 205.0/255.0, alpha: 1)
        static let SliderNewsTitle = UIColor(red: 51.0/255.0, green: 51.0/255.0, blue: 51.0/255.0, alpha: 1)
        
        static let NewsSeperator  = UIColor(red: 221.0/255.0, green: 221.0/255.0, blue: 221.0/255.0, alpha: 1)
        
        static let DataMainTitleColor = UIColor(red: 51.0/255.0, green: 51.0/255.0, blue: 51.0/255.0, alpha: 1)
        
        static let tabselectedfontcolor  = UIColor(red: 98.0/255.0, green: 117.0/255.0, blue: 183.0/255.0, alpha: 1)
        static let tabsunelectedfontcolor  = UIColor(red: 51.0/255.0, green: 51.0/255.0, blue: 51.0/255.0, alpha: 1)
        
        static let MorePageCategoryColor  = UIColor(red: 51.0/255.0, green: 51.0/255.0, blue: 51.0/255.0, alpha: 1)
        static let MorePageSubCategoryColor  = UIColor(red: 102.0/255.0, green: 102.0/255.0, blue: 102.0/255.0, alpha: 1)
        
        static let OpenLabelColor  = UIColor(red: 80.0/255.0, green: 151.0/255.0, blue: 81.0/255.0, alpha: 1)
        static let CloseLabelColor  = UIColor(red: 153.0/255.0, green: 153.0/255.0, blue: 153.0/255.0, alpha: 1)
        
        static let SelectedCalendarDateBgColor = UIColor(red: 149.0/255.0, green: 173.0/255.0, blue: 209.0/255.0, alpha: 1)
        
        static let CalendarHeaderBgColor  = UIColor(red: 235.0/255.0, green: 235.0/255.0, blue: 235.0/255.0, alpha: 1)
        
        //static let StepsCountViewBgColor = UIColor(red: 92.0/255.0, green: 121.0/255.0, blue: 179.0/255.0, alpha: 1)
        static let StepsCountViewFontColor = UIColor(red: 84.0/255.0, green: 118.0/255.0, blue: 216.0/255.0, alpha: 1)
        static let StepsCountViewBgColor = UIColor(red: 45.0/255.0, green: 87.0/255.0, blue: 169.0/255.0, alpha: 1)
        static let StepsCounttblBorderColor = UIColor(red: 0.0/255.0, green: 148.0/255.0, blue: 216.0/255.0, alpha: 1)
        
        static let custWhite  = UIColor(red: 254.0/255.0, green: 254.0/255.0, blue: 254.0/255.0, alpha: 1)
        static let leaderboard_yellow  = UIColor(red: 255.0/255.0, green: 192.0/255.0, blue: 80.0/255.0, alpha: 1)
        
        static let leaderboard_winner_Border  = UIColor(red: 255.0/255.0, green: 144.0/255.0, blue: 0.0/255.0, alpha: 1)
    }
}

extension UITextField
{
    func isValidEmail() -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        
        let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailPred.evaluate(with: self.text)
    }
}

// MARK:-  Error
extension NSError {
    class func error(with message: String) -> NSError {
        let error = NSError.init(domain: "Local", code: 0, userInfo: [NSLocalizedDescriptionKey : message])
        return error
    }
}

extension UIViewController{
    
    func showErrorAlert(_ title: String = "Error", message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Ok", style: .default, handler: { (action) in
        }))
        
        DispatchQueue.main.async {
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
    
    func showAppCellularDataAlert(_ title: String = "Cellular Data is Turned Off for \"Richmond Sentinel News\"", message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "Settings", style: .default, handler: { (action) in
            
                guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else {
                    return
                }

                if UIApplication.shared.canOpenURL(settingsUrl) {
                    UIApplication.shared.open(settingsUrl, completionHandler: { (success) in
                        print("Settings opened: \(success)") // Prints true
                    })
                }
            
               }))
        alert.addAction(UIAlertAction(title: "Ok", style: .default, handler: { (action) in
        }))
        
        DispatchQueue.main.async {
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
}

extension UILabel {

    func animate(newText: String, characterDelay: TimeInterval) {

        DispatchQueue.main.async {

            self.text = ""
            for (index, character) in newText.enumerated() {
                DispatchQueue.main.asyncAfter(deadline: .now() + characterDelay * Double(index)) {
                    self.text?.append(character)
                }
            }
        }
    }
}

extension UITableView
{
    func PaginationSetUp()
    {              
        // Set custom indicator
        self.infiniteScrollIndicatorView = CustomInfiniteIndicator(frame: CGRect(x: 0, y: 0, width: 24, height: 24))
        
        // Set custom indicator margin
        self.infiniteScrollIndicatorMargin = 40
        //self.tblNews.beginInfiniteScroll(true)
        
        // Set custom trigger offset
        self.infiniteScrollTriggerOffset = 500
    }
}

extension NSMutableString
{
    func PhoneNumberFormate()->String{
        self.insert("-", at: 3)
        self.insert("-", at: 7)
        return self as String
    }
}

extension String
{
    func ChangeSpacetoPer20()->String{
        return self.replacingOccurrences(of: " ", with: "%20")
    }
    
    func toDouble()->Double {
        return Double(self) ?? 0.0
    }
}

extension UIApplication {
    var statusBarView: UIView? {
        return value(forKey: "statusBar") as? UIView
    }
}

extension Date
{
    func toString( dateFormat format  : String ) -> String
    {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = format
        return dateFormatter.string(from: self)
    }
    
    func WithDayString( dateFormat format  : String ) -> String
    {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "E"
        let day = dateFormatter.string(from: self)
        dateFormatter.dateFormat = format
        return "\(day), \(dateFormatter.string(from: self))"
    }
    
    func get(_ components: Calendar.Component..., calendar: Calendar = Calendar.current) -> DateComponents {
        return calendar.dateComponents(Set(components), from: self)
    }

    func get(_ component: Calendar.Component, calendar: Calendar = Calendar.current) -> Int {
        return calendar.component(component, from: self)
    }
    
}

extension Array {

    func filterDuplicates(includeElement: (_ lhs:Element, _ rhs:Element) -> Bool) -> [Element]{
        var results = [Element]()

        forEach { (element) in
            let existingElements = results.filter {
                return includeElement(element, $0)
            }
            if existingElements.count == 0 {
                results.append(element)
            }
        }

        return results
    }
}

extension Array where Element:Equatable {
    func removeDuplicates() -> [Element] {
        var result = [Element]()

        for value in self {
            if result.contains(value) == false {
                result.append(value)
            }
        }

        return result
    }
}

extension Double {
    func roundToDecimal(_ fractionDigits: Int) -> Double {
        let multiplier = pow(10, Double(fractionDigits))
        return Darwin.round(self * multiplier) / multiplier
    }
      
    func reduceScale(to places: Int) -> Double {
        let multiplier = pow(10, Double(places))
        let newDecimal = multiplier * self // move the decimal right
        let truncated = Double(Int(newDecimal)) // drop the fraction
        let originalDecimal = truncated / multiplier // move the decimal back
        return originalDecimal
    }
}

extension Date {

    func interval(ofComponent comp: Calendar.Component, fromDate date: Date) -> Int {

        let currentCalendar = Calendar.current

        guard let start = currentCalendar.ordinality(of: comp, in: .era, for: date) else { return 0 }
        guard let end = currentCalendar.ordinality(of: comp, in: .era, for: self) else { return 0 }

        return end - start
    }
       
    var startOfWeek: Date? {
        let gregorian = Calendar(identifier: .gregorian)
        guard let sunday = gregorian.date(from: gregorian.dateComponents([.yearForWeekOfYear, .weekOfYear], from: self)) else { return nil }
        if(sunday.toString(dateFormat: "dd-MMM-yyyy") == self.toString(dateFormat: "dd-MMM-yyyy"))
        {
            guard let sunday1 = gregorian.date(from: gregorian.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Calendar.current.date(byAdding: .day, value: -1, to: self)!)) else { return nil }
            return gregorian.date(byAdding: .day, value: 1, to: sunday1)
        }
        return gregorian.date(byAdding: .day, value: 1, to: sunday)
    }

    var endOfWeek: Date? {
        let gregorian = Calendar(identifier: .gregorian)
        guard let sunday = gregorian.date(from: gregorian.dateComponents([.yearForWeekOfYear, .weekOfYear], from: self)) else { return nil }
        if(sunday.toString(dateFormat: "dd-MMM-yyyy") == self.toString(dateFormat: "dd-MMM-yyyy"))
        {
            guard let sunday1 = gregorian.date(from: gregorian.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Calendar.current.date(byAdding: .day, value: -1, to: self)!)) else { return nil }
            return gregorian.date(byAdding: .day, value: 7, to: sunday1)
        }
        return gregorian.date(byAdding: .day, value: 7, to: sunday)
    }
    
    var startOfMonth: Date? {
        let comp: DateComponents = Calendar.current.dateComponents([.year, .month], from: self)
        return Calendar.current.date(from: comp)!
    }
    
    var endOfMonth: Date? {
       var comps = DateComponents()
       comps.month = 1
       comps.day = -1
        return Calendar.current.date(byAdding: comps, to: self.startOfMonth!)
    }
    
    var startOfYear: Date? {
       let comp: DateComponents = Calendar.current.dateComponents([.year], from: self)
       return Calendar.current.date(from: comp)!
    }
    
    var endOfYear: Date? {
       var comps = DateComponents()
       comps.year = 1
       //comps.month = -1
       comps.day = -1
       return Calendar.current.date(byAdding: comps, to: self.startOfYear!)
    }
    
}

