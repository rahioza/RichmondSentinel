//
//  ClsTeamMember.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-02-11.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import SwiftyJSON

class ClsTeamMember: NSObject
{
    var Name : String = ""
    var ProfileImage : String = ""
    var Designation : String = ""
    var TwitterURL : String = ""
    var EmailId : String = ""
    var Description : String = ""
    
    init?(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        self.Name = json[TeamMemberKey.Name].stringValue
        self.ProfileImage = json[TeamMemberKey.ProfileImage].stringValue
        self.Designation = json[TeamMemberKey.Designation].stringValue
        self.TwitterURL = json[TeamMemberKey.TwitterURL].stringValue
        self.EmailId = json[TeamMemberKey.EmailId].stringValue
        self.Description = json[TeamMemberKey.Description].stringValue
    }
}
