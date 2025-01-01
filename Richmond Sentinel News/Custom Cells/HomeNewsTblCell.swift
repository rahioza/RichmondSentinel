//
//  HomeNewsTblCell.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-01-25.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class HomeNewsTblCell: UITableViewCell {

    
    @IBOutlet weak var lblNewsTitle: UILabel!
    @IBOutlet weak var imgAuthor: UIImageView!
    @IBOutlet weak var lnlNewsDate: UILabel!
    //@IBOutlet weak var icon_Video: UIImageView!
    @IBOutlet weak var lblNewsSummary: UILabel!
    @IBOutlet weak var imgNews: UIImageView!
    @IBOutlet weak var btnShare: UIButton!
    @IBOutlet weak var btnBookMark: UIButton!
    @IBOutlet weak var lblAuthorName: UILabel!
    @IBOutlet weak var lblPhotoSource: UILabel!
    @IBOutlet weak var vw_seperator: UIView!
    @IBOutlet weak var photoSourceHeight : NSLayoutConstraint!
    //@IBOutlet weak var lblDateWidth : NSLayoutConstraint!
    @IBOutlet weak var lblVideoLengthHeight : NSLayoutConstraint!
    @IBOutlet weak var video_length: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.vw_seperator.backgroundColor = UIColor.ColorCodes.NewsSeperator
        
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
            //self.lblDateWidth.constant = 124
            self.lblVideoLengthHeight.constant = 21
            self.video_length.layer.cornerRadius = 4.0
        }
        else
        {
            //self.lblDateWidth.constant = 95
            self.lblVideoLengthHeight.constant = 15
            self.video_length.layer.cornerRadius = 3.0
        }
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
