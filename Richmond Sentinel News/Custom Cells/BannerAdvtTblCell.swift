//
//  BannerAdvtTblCell.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-03-07.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class BannerAdvtTblCell: UITableViewCell {

    @IBOutlet weak var top_margin: NSLayoutConstraint!
    @IBOutlet weak var bottom_margin: NSLayoutConstraint!
    @IBOutlet weak var vw_separator : UIView!
    @IBOutlet weak var imgAdvt: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        self.imgAdvt.subviews.first?.contentMode = .scaleAspectFill
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
