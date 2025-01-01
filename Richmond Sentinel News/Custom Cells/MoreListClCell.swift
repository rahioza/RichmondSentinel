//
//  MoreListClCell.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-06.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class MoreListClCell: UICollectionViewCell {

    @IBOutlet weak var lblDate: UILabel!
    @IBOutlet weak var lblSubTitle: UILabel!
    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var imgNews: UIImageView!
    @IBOutlet weak var img_play_icon: UIImageView!
    @IBOutlet weak var video_length: UILabel!
    @IBOutlet weak var lblDateLeading: NSLayoutConstraint!
    @IBOutlet weak var lblDateWidth : NSLayoutConstraint!
    @IBOutlet weak var lblSubTitleWidth : NSLayoutConstraint!
    @IBOutlet weak var lblVideoLengthHeight : NSLayoutConstraint!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
            self.lblDateWidth.constant = 118
            self.lblVideoLengthHeight.constant = 21
            self.video_length.layer.cornerRadius = 4.0
            self.lblSubTitleWidth.constant = -133
        }
        else
        {
            self.lblDateWidth.constant = 88
            self.lblVideoLengthHeight.constant = 15
            self.video_length.layer.cornerRadius = 3.0
            self.lblSubTitleWidth.constant = -103
        }
    }

}
