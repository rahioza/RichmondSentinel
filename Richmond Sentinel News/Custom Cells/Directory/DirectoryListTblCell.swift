//
//  DirectoryListTblCell.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-01-21.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class DirectoryListTblCell: UITableViewCell {

    
    @IBOutlet weak var imgNews: UIImageView!
    @IBOutlet weak var lblBusinessTitle: UILabel!
    @IBOutlet weak var lblBusinessAddress: UILabel!
    @IBOutlet weak var vw_seperator: UILabel!
    @IBOutlet weak var btn_Call: UIButton!
    @IBOutlet weak var btn_Direction: UIButton!
    @IBOutlet weak var btn_Website: UIButton!
    @IBOutlet weak var cns_ImageTop: NSLayoutConstraint!
    @IBOutlet weak var cns_btnCallWidth: NSLayoutConstraint!
    @IBOutlet weak var cns_btnDirectionLeft: NSLayoutConstraint!
    @IBOutlet weak var lblDistance: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
          self.vw_seperator.backgroundColor = UIColor.ColorCodes.NewsSeperator
          self.imgNews.layer.borderColor = UIColor.ColorCodes.NewsSeperator.cgColor
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
