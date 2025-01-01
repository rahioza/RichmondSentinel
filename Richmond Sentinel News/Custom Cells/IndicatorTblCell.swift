//
//  IndicatorTblCell.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-27.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class IndicatorTblCell: UITableViewCell {

    @IBOutlet weak var indc : UIActivityIndicatorView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
