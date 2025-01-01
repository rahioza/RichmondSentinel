//
//  SearchStoreListTblCell.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-01-21.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class SearchStoreListTblCell: UITableViewCell {

    
    @IBOutlet weak var imgNews: UIImageView!
    @IBOutlet weak var lblBusinessTitle: UILabel!
    @IBOutlet weak var lblBusinessAddress: UILabel!
    @IBOutlet weak var vw_seperator: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
          self.vw_seperator.backgroundColor = UIColor.ColorCodes.NewsSeperator
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
