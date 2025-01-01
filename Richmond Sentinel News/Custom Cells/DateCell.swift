//
//  DateCell.swift
//  Richmond Sentinel News
//
//  Created by Intelli on 2020-12-02.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit
import JTAppleCalendar

class DateCell: JTACDayCell {
    @IBOutlet var selectedView: UIView!
    @IBOutlet var dayLabel: UILabel!
    @IBOutlet var monthLabel: UILabel!
}
