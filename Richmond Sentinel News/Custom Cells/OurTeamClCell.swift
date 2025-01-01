//
//  OurTeamClCell.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-11.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class OurTeamClCell: UICollectionViewCell {

    @IBOutlet weak var lblDescription: UILabel!
    @IBOutlet weak var lblDesignation: UILabel!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var imgMember: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
       // contentView.translatesAutoresizingMaskIntoConstraints = false
    }
    
//    lazy var width: NSLayoutConstraint = {
//        let width = contentView.widthAnchor.constraint(equalToConstant: bounds.size.width)
//        width.isActive = true
//        return width
//    }()
    
    
//    override init(frame: CGRect) {
//        super.init(frame: frame)
//        contentView.translatesAutoresizingMaskIntoConstraints = false
//    }
//
//    required init?(coder aDecoder: NSCoder) {
//        fatalError("init(coder:) has not been implemented")
//    }
//
//    override func systemLayoutSizeFitting(_ targetSize: CGSize, withHorizontalFittingPriority horizontalFittingPriority: UILayoutPriority, verticalFittingPriority: UILayoutPriority) -> CGSize {
//        width.constant = bounds.size.width
//        return contentView.systemLayoutSizeFitting(CGSize(width: targetSize.width, height: 1))
//    }
    
}
