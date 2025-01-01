//
//  HoursListTblCell.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-07.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class HoursListTblCell: UITableViewCell {

    @IBOutlet weak var lblDay : UILabel!
    @IBOutlet weak var lblTime : UILabel!
    @IBOutlet weak var lblTime_width : NSLayoutConstraint!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
            self.lblTime_width.constant = 195
        }
        else
        {
            self.lblTime_width.constant = 148
        }
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
