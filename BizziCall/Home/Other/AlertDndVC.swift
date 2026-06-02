//
//  AlertDndVC.swift
//  BizziCall
//
//  Created by Muhammad Qasim on 30/07/2024.
//

import UIKit
import AVFoundation

class AlertDndVC: UIViewController {

    @IBOutlet weak var viewBack: UIView!
    @IBOutlet weak var videoView: UIView!

    var selectedDurationMinutes = 0
    
    var player: AVPlayer?
    var playerLayer: AVPlayerLayer?
    
    
    var okPressed : (()->())?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Path to the video file in your project
        guard let path = Bundle.main.path(forResource: "enablednd-video", ofType:"mp4") else {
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
        
        self.dismiss(animated: false)
        
        if let okPressed = okPressed {
            okPressed()
        }
        
        
        DispatchQueue.main.asyncAfter(deadline: .now()) {
            self.scheduleAlarm()
            
            if let url = URL(string: "App-Prefs:root=General") {
                if UIApplication.shared.canOpenURL(url) {
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
                }
            }
            
            
        }
    }
    
    @IBAction func cancelTapped(_ sender: Any) {
        dismiss(animated: true)
    }
    
//    func scheduleAlarmTest() {
//        
//        let content = UNMutableNotificationContent()
//        content.title = "Alert"
//        content.body = "Turn off your DND Mode"
//        content.sound = UNNotificationSound.default
//        content.userInfo = ["customData": "Some custom data here"]
//
//        var dateComponents = DateComponents()
//        dateComponents.hour = 22
//        dateComponents.minute = 11
//
//        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
//        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
//
//        UNUserNotificationCenter.current().add(request) { error in
//            if let error = error {
//                print("Error adding notification: \(error.localizedDescription)")
//            }
//        }
//
//    }
    
    var notificationIdentifier: String?

    func scheduleAlarm() {
        let content = UNMutableNotificationContent()
        content.title = "Alert"
        content.body = "Turn off your DND Mode"
        content.sound = UNNotificationSound.default
        content.userInfo = ["customData": "Some custom data here"]

        let currentDate = Date()
        
        // Calculate the target date by adding the selected duration in minutes
        guard let targetDate = Calendar.current.date(byAdding: .minute, value: selectedDurationMinutes, to: currentDate) else {
            print("Error calculating target date")
            return
        }

        let targetDateComponents = Calendar.current.dateComponents([.hour, .minute], from: targetDate)

        // Here we define the 'trigger' variable within the scope of the function
        let trigger = UNCalendarNotificationTrigger(dateMatching: targetDateComponents, repeats: false)

        let identifier = UUID().uuidString // Generate the identifier
        notificationIdentifier = identifier // Store the identifier

        
        UserDefaults.standard.set(identifier, forKey: "notification_key")
        
        
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error adding notification: \(error.localizedDescription)")
            }
        }
    }

    

}
