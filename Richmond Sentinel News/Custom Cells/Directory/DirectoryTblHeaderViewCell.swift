//
//  DirectoryTblHeaderViewCell.swift
//  Richmond Sentinel News
//
//  Created by Intelli on 2020-10-30.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit

class DirectoryTblHeaderViewCell: UITableViewCell {
        
    @IBOutlet weak var btnSectionHeader: UIButton!
    @IBOutlet weak var vw_separator: UILabel!
    @IBOutlet weak var btnArrow: UIButton!
    @IBOutlet weak var cns_separator_right: NSLayoutConstraint!
    @IBOutlet weak var cns_btnTitle_right: NSLayoutConstraint!

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
