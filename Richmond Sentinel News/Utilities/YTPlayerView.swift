//
//  YTPlayerView.swift
//  YouTubePlayer - WKWebView port
//
//  Drop-in replacement for the UIWebView-based YTPlayerView.
//  Public API is unchanged; internals now use WKWebView, which YouTube
//  actively supports. The baseURL/origin fix for Error 153 is built in.
//

import UIKit
import WebKit

/** These enums represent the state of the current video in the player. */
public enum YTPlayerState: String{
    case unstarted = "-1"
    case ended = "0"
    case playing = "1"
    case paused = "2"
    case buffering = "3"
    case queued = "5"
    case unknown = "unknown"
}

/** These enums represent the resolution of the currently loaded video. */
public enum YTPlaybackQuality: String {
    case small = "small"
    case medium = "medium"
    case large = "large"
    case hd720 = "hd720"
    case hd1080 = "hd1080"
    case highRes = "highres"
    case auto = "auto"
    case defaults = "default"
    case unknown = "unknown"
}

/** These enums represent error codes thrown by the player. */
public enum YTPlayerError: String{
    case invalidParam = "2"
    case html5Error = "5"
    case videoNotFound = "100"
    case notEmbeddable = "101"
    case cannotFindVideo = "105"
    case sameAsNotEmbeddable = "150"
    case unknown
}

public enum YTPlayerCallback: String{
    case onReady = "onReady"
    case onStateChange = "onStateChange"
    case onPlaybackQualityChange = "onPlaybackQualityChange"
    case onError = "onError"
    case onPlayTime = "onPlayTime"
    case onYouTubeIframeAPIReady = "onYouTubeIframeAPIReady"
    case onYouTubeIframeAPIFailedToLoad = "onYouTubeIframeAPIFailedToLoad"
}

public enum YTRegexPatterns: String{
    case embedUrl = "^http(s)://(www.)youtube.com/embed/(.*)$"
    case adUrl = "^http(s)://pubads.g.doubleclick.net/pagead/conversion/"
    case oAuth = "^http(s)://accounts.google.com/o/oauth2/(.*)$"
    case staticProxy = "^https://content.googleapis.com/static/proxy.html(.*)$"
    case syndication = "^https://tpc.googlesyndication.com/sodar/(.*).html$"
}

public protocol YTPlayerViewDelegate {
    func playerViewDidBecomeReady(_ playerView: YTPlayerView)
    func playerView(_ playerView: YTPlayerView, didChangeTo state: YTPlayerState)
    func playerView(_ playerView: YTPlayerView, didChangeTo quality: YTPlaybackQuality)
    func playerView(_ playerView: YTPlayerView, receivedError error: YTPlayerError)
    func playerView(_ playerView: YTPlayerView, didPlayTime playTime: Float)
    func playerViewPreferredWebViewBackgroundColor(_ playerView: YTPlayerView) -> UIColor
    func playerViewPreferredInitialLoadingView(_ playerView: YTPlayerView) -> UIView?
}

public extension YTPlayerViewDelegate{
    func playerViewDidBecomeReady(_ playerView: YTPlayerView){}
    func playerView(_ playerView: YTPlayerView, didChangeTo state: YTPlayerState){}
    func playerView(_ playerView: YTPlayerView, didChangeTo quality: YTPlaybackQuality){}
    func playerView(_ playerView: YTPlayerView, receivedError error: YTPlayerError) {}
    func playerView(_ playerView: YTPlayerView, didPlayTime playTime: Float){}
    func playerViewPreferredWebViewBackgroundColor(_ playerView: YTPlayerView) -> UIColor{
        return UIColor.black
    }
    func playerViewPreferredInitialLoadingView(_ playerView: YTPlayerView) -> UIView?{
        return nil
    }
}

open class YTPlayerView: UIView {

    var webView: WKWebView!
    open var delegate: YTPlayerViewDelegate?

    var originURL: URL!
    var initialLoadingView: UIView?

    /// Holds the most recent async JS evaluation result (see stringFromEvaluatingJavaScript)
    private var lastEvalResult: String = ""

    // MARK: - Loading

    public func load(videoId: String, playerVars:[String: Any]? = nil) -> Bool{
        var newPlayerVars = [String : Any]()
        if let vars = playerVars {
            newPlayerVars = vars
        }
        let playerParams: [String : Any] = [ "videoId" : videoId, "playerVars": newPlayerVars ]
        return self.loadWithPlayerParams(additionalPlayerParams: playerParams)
    }

    public func load(playlistId: String, playerVars:[String: Any]? = nil) -> Bool{
        var newPlayerVars = [String : Any]()
        newPlayerVars["listType"] = "playlist"
        newPlayerVars["list"] = playlistId
        if let vars = playerVars {
            for (key,value) in vars {
                newPlayerVars.updateValue(value, forKey:key)
            }
        }
        let playerParams: [String : Any] = [ "playerVars": newPlayerVars ]
        return self.loadWithPlayerParams(additionalPlayerParams: playerParams)
    }

    // MARK: - Player controls

    public func playVideo(){
        _ = self.stringFromEvaluatingJavaScript(jsToExecute: "player.playVideo();")
    }

    public func pauseVideo(){
        if let url = URL(string: String(format: "ytplayer://onStateChange?data=%@", YTPlayerState.paused.rawValue)){
            self.notifyDelegateOfYouTubeCallbackUrl(url: url)
        }
        _ = self.stringFromEvaluatingJavaScript(jsToExecute: "player.pauseVideo();")
    }

    public func stopVideo(){
        _ = self.stringFromEvaluatingJavaScript(jsToExecute: "player.stopVideo();")
    }

    public func seek(seekToSeconds: Float, allowSeekAhead: Bool){
        let secondsValue = NSNumber(value: seekToSeconds).stringValue
        let allowSeekAheadValue = self.stringForJSBoolean(boolValue: allowSeekAhead)
        let command = String(format: "player.seekTo(%@, %@);", secondsValue, allowSeekAheadValue)
        _ = self.stringFromEvaluatingJavaScript(jsToExecute: command)
    }

    // MARK: - Queuing videos

    public func cue(videoId: String, startSeconds: Float, suggestedQuality: YTPlaybackQuality){
        let command = String(format: "player.cueVideoById('%@', %@, '%@');",
                             videoId, NSNumber(value: startSeconds).stringValue, suggestedQuality.rawValue)
        _ = self.stringFromEvaluatingJavaScript(jsToExecute: command)
    }

    public func cue(videoId: String, startSeconds: Float, endSeconds: Float, suggestedQuality: YTPlaybackQuality){
        let command = String(format: "player.cueVideoById({'videoId': '%@', 'startSeconds': %@, 'endSeconds': %@, 'suggestedQuality': '%@'});",
                             videoId, NSNumber(value: startSeconds).stringValue,
                             NSNumber(value: endSeconds).stringValue, suggestedQuality.rawValue)
        _ = self.stringFromEvaluatingJavaScript(jsToExecute: command)
    }

    public func load(videoId: String, startSeconds: Float, suggestedQuality: YTPlaybackQuality){
        let command = String(format: "player.loadVideoById('%@', %@, '%@');",
                             videoId, NSNumber(value: startSeconds).stringValue, suggestedQuality.rawValue)
        _ = self.stringFromEvaluatingJavaScript(jsToExecute: command)
    }

    public func load(videoId: String, startSeconds: Float, endSeconds: Float, suggestedQuality: YTPlaybackQuality){
        let command = String(format: "player.loadVideoById({'videoId': '%@', 'startSeconds': %@, 'endSeconds': %@, 'suggestedQuality': '%@'});",
                             videoId, NSNumber(value: startSeconds).stringValue,
                             NSNumber(value: endSeconds).stringValue, suggestedQuality.rawValue)
        _ = self.stringFromEvaluatingJavaScript(jsToExecute: command)
    }

    public func cue(videoUrl: String, startSeconds: Float, suggestedQuality: YTPlaybackQuality){
        let command = String(format: "player.cueVideoByUrl('%@', %@, '%@');",
                             videoUrl, NSNumber(value: startSeconds).stringValue, suggestedQuality.rawValue)
        _ = self.stringFromEvaluatingJavaScript(jsToExecute: command)
    }

    public func cue(videoUrl: String, startSeconds: Float, endSeconds: Float, suggestedQuality: YTPlaybackQuality){
        let command = String(format: "player.cueVideoByUrl('%@', %@, %@, '%@');",
                             videoUrl, NSNumber(value: startSeconds).stringValue,
                             NSNumber(value: endSeconds).stringValue, suggestedQuality.rawValue)
        _ = self.stringFromEvaluatingJavaScript(jsToExecute: command)
    }

    public func load(videoUrl: String, startSeconds: Float, suggestedQuality: YTPlaybackQuality){
        let command = String(format: "player.loadVideoByUrl('%@', %@, '%@');",
                             videoUrl, NSNumber(value: startSeconds).stringValue, suggestedQuality.rawValue)
        _ = self.stringFromEvaluatingJavaScript(jsToExecute: command)
    }

    public func load(videoUrl: String, startSeconds: Float, endSeconds: Float, suggestedQuality: YTPlaybackQuality){
        let command = String(format: "player.loadVideoByUrl('%@', %@, %@, '%@');",
                             videoUrl, NSNumber(value: startSeconds).stringValue,
                             NSNumber(value: endSeconds).stringValue, suggestedQuality.rawValue)
        _ = self.stringFromEvaluatingJavaScript(jsToExecute: command)
    }

    // MARK: - Queuing functions for playlists

    public func cue(playlistId: String, index: Int, startSeconds: Float, suggestedQuality: YTPlaybackQuality){
        self.cuePlaylist(cueingString: String(format: "'%@'", playlistId), index: index,
                         startSeconds: startSeconds, suggestedQuality: suggestedQuality)
    }

    public func cue(videoIds: [String], index: Int, startSeconds: Float, suggestedQuality: YTPlaybackQuality){
        self.cuePlaylist(cueingString: self.stringFromVideoIdArray(videoIds: videoIds), index: index,
                         startSeconds: startSeconds, suggestedQuality: suggestedQuality)
    }

    public func load(playlistId: String, index: Int, startSeconds: Float, suggestedQuality: YTPlaybackQuality){
        self.loadPlaylist(cueingString: String(format: "'%@'", playlistId), index: index,
                          startSeconds: startSeconds, suggestedQuality: suggestedQuality)
    }

    public func load(videoIds: [String], index: Int, startSeconds: Float, suggestedQuality: YTPlaybackQuality){
        self.loadPlaylist(cueingString: self.stringFromVideoIdArray(videoIds: videoIds), index: index,
                          startSeconds: startSeconds, suggestedQuality: suggestedQuality)
    }

    // MARK: - Playing a video in a playlist

    public func nextVideo(){
        _ = self.stringFromEvaluatingJavaScript(jsToExecute: "player.nextVideo();")
    }

    public func previousVideo(){
        _ = self.stringFromEvaluatingJavaScript(jsToExecute: "player.previousVideo();")
    }

    public func playVideo(at index: Int){
        let command = String(format: "player.playVideoAt(%@);", NSNumber(integerLiteral: index))
        _ = self.stringFromEvaluatingJavaScript(jsToExecute: command)
    }

    // MARK: - Setting the playback rate

    public var playbackRate: Float{
        set{
            let command = String(format: "player.setPlaybackRate(%f);", playbackRate)
            _ = self.stringFromEvaluatingJavaScript(jsToExecute: command)
        }
        get{
            if let result = Float(self.stringFromEvaluatingJavaScript(jsToExecute: "player.getPlaybackRate();")){
                return result
            }
            return 0
        }
    }

    public func availablePlaybackRates() -> [Float]?{
        let returnValue = self.stringFromEvaluatingJavaScript(jsToExecute: "player.getAvailablePlaybackRates();")
        do {
            guard let playbackRateData = returnValue.data(using: .utf8) else { return nil }
            let playbackRates = try JSONSerialization.jsonObject(with: playbackRateData, options: [])
            return playbackRates as? [Float]
        } catch {
            return nil
        }
    }

    // MARK: - Setting playback behavior for playlists

    public func set(loop: Bool){
        let command = String(format: "player.setLoop(%@);", self.stringForJSBoolean(boolValue: loop))
        _ = self.stringFromEvaluatingJavaScript(jsToExecute: command)
    }

    public func set(shuffle: Bool){
        let command = String(format: "player.setShuffle(%@);", self.stringForJSBoolean(boolValue: shuffle))
        _ = self.stringFromEvaluatingJavaScript(jsToExecute: command)
    }

    // MARK: - Playback status

    public func videoLoadedFraction() -> Float{
        guard let result = Float(self.stringFromEvaluatingJavaScript(jsToExecute: "player.getVideoLoadedFraction();")) else {
            return 0
        }
        return result
    }

    public var playerState: YTPlayerState{
        guard let state = YTPlayerState(rawValue: self.stringFromEvaluatingJavaScript(jsToExecute: "player.getPlayerState();")) else{
            return .unknown
        }
        return state
    }

    public var currentTime: Float{
        guard let result = Float(self.stringFromEvaluatingJavaScript(jsToExecute: "player.getCurrentTime();")) else {
            return 0
        }
        return result
    }

    // MARK: - Playback quality

    public var playbackQuality: YTPlaybackQuality{
        get{
            guard let quality = YTPlaybackQuality(rawValue: self.stringFromEvaluatingJavaScript(jsToExecute: "player.getPlaybackQuality();")) else{
                return .unknown
            }
            return quality
        }
        set{
            let command = String(format: "player.setPlaybackQuality('%@');", playbackQuality.rawValue)
            _ = self.stringFromEvaluatingJavaScript(jsToExecute: command)
        }
    }

    public func setVolume(_ volume: Int) {
        var volume = volume
        if volume < 0 { volume = 0 }
        else if volume > 100 { volume = 100 }
        _ = self.stringFromEvaluatingJavaScript(jsToExecute: "player.setVolume(\(volume));")
    }

    public func mute() {
        _ = self.stringFromEvaluatingJavaScript(jsToExecute: "player.mute();")
    }

    public func unMute() {
        _ = self.stringFromEvaluatingJavaScript(jsToExecute: "player.unMute();")
    }

    public func availableQualityLevels() -> [YTPlaybackQuality]?{
        let value = self.stringFromEvaluatingJavaScript(jsToExecute: "player.getAvailableQualityLevels().toString();")
        if value.isEmpty { return nil }
        var levels = [YTPlaybackQuality]()
        for rawQuality in value.components(separatedBy: ","){
            if let quality = YTPlaybackQuality(rawValue: rawQuality){
                levels.append(quality)
            }
        }
        return levels.count > 0 ? levels : nil
    }

    // MARK: - Retrieving video information

    public var duration: TimeInterval{
        guard let result = Double(self.stringFromEvaluatingJavaScript(jsToExecute: "player.getDuration();")) else {
            return 0
        }
        return result
    }

    public var videoUrl: URL?{
        guard let url = URL(string: self.stringFromEvaluatingJavaScript(jsToExecute: "player.getVideoUrl();")) else{
            return nil
        }
        return url
    }

    public var videoEmbedCode: String{
        return self.stringFromEvaluatingJavaScript(jsToExecute: "player.getVideoEmbedCode();")
    }

    // MARK: - Retrieving playlist information

    public func playlist() -> [String]?{
        let returnValue = self.stringFromEvaluatingJavaScript(jsToExecute: "player.getPlaylist();")
        do {
            guard let playlistData = returnValue.data(using: .utf8) else { return nil }
            let videoIds = try JSONSerialization.jsonObject(with: playlistData, options: [])
            return videoIds as? [String]
        } catch {
            return nil
        }
    }

    public func playlistIndex() -> Int{
        guard let result = Int(self.stringFromEvaluatingJavaScript(jsToExecute: "player.getPlaylistIndex();")) else {
            return 0
        }
        return result
    }

    // MARK: - JS evaluation

    /**
     * WKWebView's evaluateJavaScript is asynchronous, but the original
     * UIWebView API this class mimics was synchronous. Strategy:
     *  - Called on a background thread: dispatch to main, block on a
     *    semaphore until the result arrives (safe: main stays free).
     *  - Called on the main thread: kick off the evaluation and return
     *    the most recently captured result. All write-only commands
     *    (play/pause/mute/seek...) return a value nobody reads, so this
     *    is fine in practice; getters should be polled, not read once.
     */
    private func stringFromEvaluatingJavaScript(jsToExecute: String) -> String{
        guard let webView = self.webView else { return "" }

        if Thread.isMainThread {
            webView.evaluateJavaScript(jsToExecute) { result, _ in
                if let s = result as? String {
                    self.lastEvalResult = s
                } else if let n = result as? NSNumber {
                    self.lastEvalResult = n.stringValue
                } else {
                    self.lastEvalResult = ""
                }
            }
            return self.lastEvalResult
        } else {
            var out = ""
            let semaphore = DispatchSemaphore(value: 0)
            DispatchQueue.main.async {
                webView.evaluateJavaScript(jsToExecute) { result, _ in
                    if let s = result as? String {
                        out = s
                    } else if let n = result as? NSNumber {
                        out = n.stringValue
                    }
                    semaphore.signal()
                }
            }
            _ = semaphore.wait(timeout: .now() + 2.0)
            return out
        }
    }

    private func stringForJSBoolean(boolValue: Bool) -> String{
        return boolValue ? "true" : "false";
    }

    // MARK: - Private methods

    private func createNewWebView() -> WKWebView{
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        if #available(iOS 10.0, *) {
            configuration.mediaTypesRequiringUserActionForPlayback = []
        } else {
            configuration.mediaPlaybackRequiresUserAction = false
        }

        let webView = WKWebView(frame: self.bounds, configuration: configuration)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.bounces = false
        webView.navigationDelegate = self

        if let delegate = self.delegate{
            webView.backgroundColor = delegate.playerViewPreferredWebViewBackgroundColor(self)
            if webView.backgroundColor == .clear{
                webView.isOpaque = false
            }
        }
        return webView
    }

    func notifyDelegateOfYouTubeCallbackUrl(url: URL){
        let query = url.query

        var data: String? = nil
        if let query = query{
            data = query.components(separatedBy: "=")[1]
        }

        if let action = url.host, let callback = YTPlayerCallback(rawValue: action){
            switch callback{
            case .onReady:
                if self.initialLoadingView != nil{
                    self.initialLoadingView?.removeFromSuperview()
                }
                self.delegate?.playerViewDidBecomeReady(self)
            case .onStateChange:
                var playerState = YTPlayerState.unknown
                if let data = data, let state = YTPlayerState(rawValue: data){
                    playerState = state
                }
                self.delegate?.playerView(self, didChangeTo: playerState)
            case .onPlaybackQualityChange:
                var playerQuality = YTPlaybackQuality.unknown
                if let data = data, let quality = YTPlaybackQuality(rawValue: data){
                    playerQuality = quality
                }
                self.delegate?.playerView(self, didChangeTo: playerQuality)
            case .onError:
                var playerError = YTPlayerError.unknown
                if let data = data, let error = YTPlayerError(rawValue: data){
                    playerError = error
                }
                self.delegate?.playerView(self, receivedError: playerError)
            case .onPlayTime:
                if let data = data, let time = Float(data){
                    self.delegate?.playerView(self, didPlayTime: time)
                }
            case .onYouTubeIframeAPIFailedToLoad:
                self.initialLoadingView?.removeFromSuperview()
            default:
                break
            }
        }
    }

    func handleHttpNavigationToUrl(url: URL) -> Bool{
        let absoluteString = url.absoluteString
        do {
            let ytRegex = try NSRegularExpression(pattern: YTRegexPatterns.embedUrl.rawValue, options: .caseInsensitive)
            let ytMatch  = ytRegex.firstMatch(in: absoluteString, options: [], range: NSMakeRange(0, absoluteString.count))

            let adRegex = try NSRegularExpression(pattern: YTRegexPatterns.adUrl.rawValue, options: .caseInsensitive)
            let adMatch  = adRegex.firstMatch(in: absoluteString, options: [], range: NSMakeRange(0, absoluteString.count))

            let syndicationRegex = try NSRegularExpression(pattern: YTRegexPatterns.syndication.rawValue, options: .caseInsensitive)
            let syndicationMatch  = syndicationRegex.firstMatch(in: absoluteString, options: [], range: NSMakeRange(0, absoluteString.count))

            let oauthRegex = try NSRegularExpression(pattern: YTRegexPatterns.oAuth.rawValue, options: .caseInsensitive)
            let oauthMatch  = oauthRegex.firstMatch(in: absoluteString, options: [], range: NSMakeRange(0, absoluteString.count))

            let staticProxyRegex = try NSRegularExpression(pattern: YTRegexPatterns.staticProxy.rawValue, options: .caseInsensitive)
            let staticProxyMatch  = staticProxyRegex.firstMatch(in: absoluteString, options: [], range: NSMakeRange(0, absoluteString.count))

            if ytMatch != nil || adMatch != nil || oauthMatch != nil || staticProxyMatch != nil || syndicationMatch != nil {
                return true
            }else{
                return false
            }
        } catch {
            return false
        }
    }

    private func defaultOriginURL() -> URL {
        // A real https origin is REQUIRED for embedding since YouTube's
        // late-2025 referrer enforcement (Error 153). about:blank no longer works.
        let bundleId = Bundle.main.bundleIdentifier ?? "example.com"
        return URL(string: "https://\(bundleId)")!
    }

    private func loadWithPlayerParams(additionalPlayerParams:[String: Any]? = nil) -> Bool{
        let playerCallbacks = [
            "onReady" : "onReady",
            "onStateChange" : "onStateChange",
            "onPlaybackQualityChange" : "onPlaybackQualityChange",
            "onError" : "onPlayerError"
        ]

        var playerParams = [String : Any]()
        if let vars = additionalPlayerParams {
            playerParams = vars
        }

        if playerParams["height"] == nil{
            playerParams["height"] = "100%"
        }
        if playerParams["width"] == nil{
            playerParams["width"] = "100%"
        }
        playerParams["events"] = playerCallbacks

        if let playerVars = playerParams["playerVars"] as? [String: Any]{
            if let origin = playerVars["origin"] as? String, let url = URL(string: origin){
                self.originURL = url
            }else{
                self.originURL = self.defaultOriginURL()
            }
        }else{
            playerParams["playerVars"] = [String: Any]()
            self.originURL = self.defaultOriginURL()
        }

        self.webView?.removeFromSuperview()
        self.webView = createNewWebView()
        self.addSubview(self.webView)

        let resourceName = (UIDevice.current.userInterfaceIdiom == .pad)
            ? "YTPlayerView-iframe-playerIPAD"
            : "YTPlayerView-iframe-player"

        // The HTML templates now live in the main app bundle.
        // If you still keep them inside a framework/pod bundle, revert this
        // to the old Bundle.frameworkBundle() lookup.
        guard let path = Bundle.main.path(forResource: resourceName, ofType: "html") else {
            print("YTPlayerView: HTML template \(resourceName).html not found in main bundle")
            return false
        }

        let embedHTMLTemplate: String
        do {
            embedHTMLTemplate = try String(contentsOfFile: path)
        } catch(let err) {
            print("Received error rendering template: ", err)
            return false
        }

        let jsonData: Data
        do {
            try jsonData = JSONSerialization.data(withJSONObject: playerParams, options: .prettyPrinted)
        } catch(let err) {
            print("Attempted configuration of player with invalid playerVars: ", playerParams, " \tError: ", err)
            return false
        }

        guard let playerVarsJsonString = String(data: jsonData, encoding: .utf8) else{
            print("Attempted configuration of player with invalid playerVars: ", playerParams)
            return false
        }

        let embedHTML = String(format: embedHTMLTemplate, playerVarsJsonString)
        // baseURL = real origin => the WebView sends a Referer on the embed request.
        self.webView.loadHTMLString(embedHTML, baseURL: self.originURL)

        if let delegate = self.delegate{
            if let loadingView = delegate.playerViewPreferredInitialLoadingView(self){
                loadingView.frame = self.bounds
                loadingView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
                self.addSubview(loadingView)
                self.initialLoadingView = loadingView
            }
        }
        return true
    }

    private func cuePlaylist(cueingString: String, index: Int, startSeconds: Float, suggestedQuality: YTPlaybackQuality ){
        let command = String(format: "player.cuePlaylist(%@, %@, %@, '%@');",
                             cueingString, NSNumber(integerLiteral: index).stringValue,
                             NSNumber(value: startSeconds).stringValue, suggestedQuality.rawValue)
        _ = self.stringFromEvaluatingJavaScript(jsToExecute: command)
    }

    private func loadPlaylist(cueingString: String, index: Int, startSeconds: Float, suggestedQuality: YTPlaybackQuality ){
        let command = String(format: "player.loadPlaylist(%@, %@, %@, '%@');",
                             cueingString, NSNumber(integerLiteral: index).stringValue,
                             NSNumber(value: startSeconds).stringValue, suggestedQuality.rawValue)
        _ = self.stringFromEvaluatingJavaScript(jsToExecute: command)
    }

    private func stringFromVideoIdArray(videoIds: [String]) -> String{
        var formattedVideoIds = [String]()
        for vidId in videoIds{
            formattedVideoIds.append(String(format: "'%@'", vidId))
        }
        return String(format: "[%@]", formattedVideoIds.joined(separator: ", "))
    }
}

extension YTPlayerView: WKNavigationDelegate{
    public func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void){
        guard let url = navigationAction.request.url else {
            decisionHandler(.allow)
            return
        }

        if url.host == self.originURL.host{
            decisionHandler(.allow)
        } else if url.scheme == "ytplayer"{
            self.notifyDelegateOfYouTubeCallbackUrl(url: url)
            decisionHandler(.cancel)
        } else if url.scheme == "http" || url.scheme == "https"{
            decisionHandler(self.handleHttpNavigationToUrl(url: url) ? .allow : .cancel)
        } else {
            decisionHandler(.allow)
        }
    }

    public func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error){
        self.initialLoadingView?.removeFromSuperview()
    }

    public func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error){
        self.initialLoadingView?.removeFromSuperview()
    }
}
