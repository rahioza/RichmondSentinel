//
//  NewsListTblCell.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-01-21.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class NewsListTblCell: UITableViewCell {

    
    @IBOutlet weak var imgNews: UIImageView!
    
    @IBOutlet weak var lblNewsDate: UILabel!
    @IBOutlet weak var lblNewsTitle: UILabel!
    @IBOutlet weak var vw_seperator: UILabel!
    @IBOutlet weak var btn_ReadUnread: UIButton!
    @IBOutlet weak var btn_Delete: UIButton!
    @IBOutlet weak var icon_Video: UIImageView!
    @IBOutlet weak var video_length: UILabel!
    @IBOutlet weak var lblDateHeight : NSLayoutConstraint!
    @IBOutlet weak var lblVideoLengthHeight : NSLayoutConstraint!
    
    override func awakeFromNib() {
        super.awakeFromNib()
          self.vw_seperator.backgroundColor = UIColor.ColorCodes.NewsSeperator
        
        
        if(AppDelegate.sharedDelegate().CurrentDevice == "ipad")
        {
            self.lblDateHeight.constant = 21
            self.lblVideoLengthHeight.constant = 21
            self.video_length.layer.cornerRadius = 4.0
        }
        else
        {
            self.lblDateHeight.constant = 15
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
