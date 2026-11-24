//
//  HomeNewsTblCell.swift
//  Richmond Sentinel
//
//  Created by Intelli on 2019-01-25.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import AVFoundation
import AVKit
//import youtube_ios_player_helper_swift

protocol AddChildVCProtocol: class {
    func addThisViewControllerAsChild(playerViewController :AVPlayerViewController)
}


class VideoNewsTblCell: UITableViewCell {

    @IBOutlet weak var btnSoundOnOff: UIButton!
    @IBOutlet weak var lblNewsTitle: UILabel!
    @IBOutlet weak var imgAuthor: UIImageView!
    @IBOutlet weak var lnlNewsDate: UILabel!
    @IBOutlet weak var btnVideoView: UIButton!
    @IBOutlet weak var lblNewsSummary: UILabel!
    @IBOutlet weak var imgNews: UIImageView!
    @IBOutlet weak var btnShare: UIButton!
    @IBOutlet weak var btnBookMark: UIButton!
    @IBOutlet weak var lblAuthorName: UILabel!
    @IBOutlet weak var lblPhotoSource: UILabel!
    @IBOutlet weak var vw_seperator: UIView!
    @IBOutlet weak var photoSourceHeight : NSLayoutConstraint!
//    @IBOutlet weak var lblAuthorLeadingToImage : NSLayoutConstraint!
//    @IBOutlet weak var lblDateLeadingToAuthor : NSLayoutConstraint!
//    @IBOutlet weak var imgAuthorWidth : NSLayoutConstraint!
//    @IBOutlet weak var lblDateWidth : NSLayoutConstraint!
    @IBOutlet weak var lblVideoLengthHeight : NSLayoutConstraint!
    @IBOutlet weak var videoView: UIView!
    @IBOutlet weak var YouTubePlayerView: YTPlayerView!
    //var player : AVPlayer!
    let avpController = AVPlayerViewController()
    //var avLayer : AVPlayerLayer!
    //var videoItem : AVPlayerItem!
    @IBOutlet weak var video_length: UILabel!
    
    weak var AddChildVCDelegate:AddChildVCProtocol?
    
    var avPlayer: AVPlayer?
    //var avPlayerLayer: AVPlayerLayer?
    var paused: Bool = false
    
    var youTubeId : String = ""
    
    var videoPlayerItem: AVPlayerItem? = nil {
        didSet {
            avPlayer?.replaceCurrentItem(with: self.videoPlayerItem)
        }
    }
    
    func setupMoviePlayer(){
        
        if(self.youTubeId.count == 0)
        {
            self.avPlayer = AVPlayer.init(playerItem: self.videoPlayerItem)
            //self.avPlayerLayer = AVPlayerLayer(player: avPlayer)
            //avPlayerLayer?.videoGravity = AVLayerVideoGravity.resizeAspect
            //self.avPlayer?.volume = 3
            //self.avPlayer?.actionAtItemEnd = .none
            
            //avPlayerLayer?.frame = videoView.bounds
            
            //self.backgroundColor = .clear
            //self.videoView.layer.insertSublayer(avPlayerLayer!, at: 0)
            //self.videoView.layer.masksToBounds = true
            
            //cell.player = AVPlayer(url: url!)
            self.avpController.player = self.avPlayer
            self.avpController.showsPlaybackControls = false
            self.avpController.view.frame = videoView.bounds
                //CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width, height: cell.videoView.frame.size.height)
                //self.addChild(self.avpController)
                self.videoView.addSubview(self.avpController.view)
            self.avPlayer!.isMuted = true
        }
        
//        if(self.youTubeId.count > 0)
//        {
//            let playerVars:[String: Any] = [
//                "controls" : "1",
//                "showinfo" : "0",
//                "autoplay": "0",
//                "rel": "0",
//                "modestbranding": "0",
//                "iv_load_policy" : "3",
//                "fs": "0",
//                "playsinline" : "1"
//            ]
//             _ = self.YouTubePlayerView.load(videoId: self.youTubeId, playerVars: playerVars)
//        }
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(self.playerItemDidReachEnd(notification:)),
                                               name: NSNotification.Name.AVPlayerItemDidPlayToEndTime,
                                               object: avPlayer?.currentItem)
    }
    
    func stopPlayback(){
        self.avPlayer?.pause()
        //self.imgNews.isHidden = false
        //self.videoView.isHidden = true
    }
    
    func startPlayback(){
        
        self.avPlayer?.play()
        if(AppDelegate.sharedDelegate().isvideoListingSoundOn == true)
        {
            self.avPlayer!.isMuted = false
        }
        else
        {
            self.avPlayer!.isMuted = true
        }
        //self.imgNews.isHidden = true
        //self.videoView.isHidden = false
    }
    
    func stopYouTubePlayback(){
        self.YouTubePlayerView?.pauseVideo()
        //self.imgNews.isHidden = false
        //self.videoView.isHidden = true
    }
    
    func startYouTubePlayback(){
        self.YouTubePlayerView?.playVideo()
        //self.YouTubePlayerView?.mute()
        if(AppDelegate.sharedDelegate().isvideoListingSoundOn == true)
        {
            self.YouTubePlayerView?.unMute()
        }
        else
        {
            self.YouTubePlayerView?.mute()
        }
        //self.imgNews.isHidden = true
        //self.videoView.isHidden = false
    }
    
    func MuteYouTubePlayer(){
        self.YouTubePlayerView?.mute()
    }
    
    func UnMuteYouTubePlayer(){
        self.YouTubePlayerView?.unMute()
    }
    
    func MuteAvPlayer()
    {
        self.avPlayer!.isMuted = true
    }
    
    func UnMuteAvPlayer()
    {
        self.avPlayer!.isMuted = false
    }
    
    
    @objc func playerItemDidReachEnd(notification: Notification) {
        let p: AVPlayerItem = notification.object as! AVPlayerItem
        p.seek(to: CMTime.zero)
    }
    
    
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
        
        self.setupMoviePlayer()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        // Configure the view for the selected state
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
       // avPlayerLayer?.frame = videoView.bounds
        self.avpController.view.frame = videoView.bounds
//        self.avLayer.frame = CGRect(x: self.imgNews.frame.origin.x, y: self.imgNews.frame.origin.y, width: self.imgNews.frame.size.width, height: self.imgNews.frame.size.height)
    }
    
}
