//
//  SquareAdvtTblCell.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-03-07.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class SquarePadAdvtTblCell: UITableViewCell {
    
    @IBOutlet weak var imgAdvt: UIButton!
    @IBOutlet weak var iphone_ratio: NSLayoutConstraint!
    @IBOutlet weak var ipad_ratio: NSLayoutConstraint!

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        self.imgAdvt.subviews.first?.contentMode = .scaleAspectFill
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
//        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
//        {
//            self.iphone_ratio.isActive = false
//            self.ipad_ratio.isActive = true
//        }
//        else
//        {
//            self.iphone_ratio.isActive = true
//            self.ipad_ratio.isActive = false
//        }
        // do your thing
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
