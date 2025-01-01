//
//  MoreTblCell.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-01-22.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class MoreTblCell: UITableViewCell {

    
    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var lblSeparator: UILabel!
    @IBOutlet weak var imgIcon: UIImageView!
    @IBOutlet weak var sw_notification: UISwitch!
    @IBOutlet weak var imgLeadingConstrant : NSLayoutConstraint!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        // Configure the view for the selected state
    }
    
}
