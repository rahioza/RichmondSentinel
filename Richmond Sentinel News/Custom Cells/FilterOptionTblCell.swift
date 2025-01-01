//
//  FilterOptionTblCell.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-22.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class FilterOptionTblCell: UITableViewCell {

    @IBOutlet weak var lblSortOption : UILabel!
    @IBOutlet weak var left_margin : NSLayoutConstraint!
    @IBOutlet weak var btnCheckMark : UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
