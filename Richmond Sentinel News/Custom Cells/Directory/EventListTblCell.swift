//
//  EventListTblCell.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-01-21.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class EventListTblCell: UITableViewCell {
    
    @IBOutlet weak var lblTime: UILabel!
    @IBOutlet weak var lblAMPM: UILabel!
    @IBOutlet weak var lblEventTitle: UILabel!
    @IBOutlet weak var lblEventFee: UILabel!
    @IBOutlet weak var btnTicketURL: UIButton!
    @IBOutlet weak var vw_seperator: UILabel!
    @IBOutlet weak var cns_TimeWidth: NSLayoutConstraint!
    @IBOutlet weak var lblNoEvents: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.cns_TimeWidth.constant = (AppDelegate.sharedDelegate().CurrentDevice == "ipad") ? 82 : 65
        self.btnTicketURL.layer.cornerRadius = (AppDelegate.sharedDelegate().CurrentDevice == "ipad") ? 17 : 14
 
          self.vw_seperator.backgroundColor = UIColor.ColorCodes.NewsSeperator
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        // Configure the view for the selected state
    }
    
}
