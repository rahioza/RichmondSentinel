//
//  MoreStaticSettingsTblCell.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-11.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class MoreStaticSettingsTblCell: UITableViewCell {

    @IBOutlet weak var sw_all_notification: UISwitch!
    @IBOutlet weak var sw_sound_notification: UISwitch!
    @IBOutlet weak var sw_notification_alert: UISwitch!
    @IBOutlet weak var sw_location_detection: UISwitch!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
