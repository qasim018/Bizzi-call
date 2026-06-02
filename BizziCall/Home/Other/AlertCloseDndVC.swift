//
//  AlertCloseDndVC.swift
//  BizziCall
//
//  Created by Muhammad Qasim on 31/07/2024.
//

import UIKit
import AVFoundation

class AlertCloseDndVC: UIViewController {
    
    @IBOutlet weak var viewBack: UIView!
    @IBOutlet weak var videoView: UIView!

    
    var player: AVPlayer?
    var playerLayer: AVPlayerLayer?
    
    
    var okImAvailableScreen : (()->())?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Path to the video file in your project
        guard let path = Bundle.main.path(forResource: "disablednd-video", ofType:"mp4") else {
            debugPrint("enablednd-video.mp4 not found")
            return
        }
        
        let url = URL(fileURLWithPath: path)
        
        // Create the AVPlayer
        player = AVPlayer(url: url)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // Create the AVPlayerLayer
            self.playerLayer = AVPlayerLayer(player: self.player)
            
            // Set the video gravity
            self.playerLayer?.videoGravity = .resizeAspect
            
            // Add the playerLayer to the view
            self.playerLayer?.frame = self.videoView.bounds
            if let playerLayer = self.playerLayer {
                self.videoView.layer.addSublayer(playerLayer)
            }
            
            // Play the video
            self.player?.play()
            
        }
        
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        playerLayer?.frame = self.videoView.bounds
    }
    
    
    @IBAction func okTapped(_ sender: Any) {
        
        
        if let notificationkey = UserDefaults.standard.value(forKey: "notification_key") as? String {
            cancelAlarm(key_: notificationkey)
        }
        self.dismiss(animated: true) {
            if let okImAvailableScreen = self.okImAvailableScreen {
                okImAvailableScreen()
            }
        }
        
        if let url = URL(string: "App-Prefs:root=General") {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        }
    }
    
    @IBAction func cancelTapped(_ sender: Any) {
        dismiss(animated: true)
    }

    
    func cancelAlarm(key_: String) {
        
        if let identifier = UserDefaults.standard.string(forKey: key_) {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
        }
    }
}
