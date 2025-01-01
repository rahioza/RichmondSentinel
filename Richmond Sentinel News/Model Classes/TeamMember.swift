//
//  TeamMember.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-11.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class TeamMember: NSObject
{
    var MemberId : Int = 0
    var MemberName : String = ""
    var MemberDesignation : String = ""
    var MemberDescription : String = ""
    var MemberImage : String = ""
    
    init(MId : Int, MName : String, MDesig : String, MDesc : String, MImg : String)
    {
        self.MemberId = MId
        self.MemberName = MName
        self.MemberDesignation = MDesig
        self.MemberDescription = MDesc
        self.MemberImage = MImg
        
    }
    
    override init() {
        
    }
}
