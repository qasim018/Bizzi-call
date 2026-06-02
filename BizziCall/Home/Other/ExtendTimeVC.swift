//
//  ExtendTimeVC.swift
//  BizzCall
//
//  Created by Ahmad Qasim on 5/29/24.
//

import UIKit

class ExtendTimeVC: UIViewController {

    @IBOutlet weak var btn15Minutes: UIButton!
    @IBOutlet weak var btn45Minutes: UIButton!
    @IBOutlet weak var btn1Hour: UIButton!
    @IBOutlet weak var btn2Hour: UIButton!
    @IBOutlet weak var btn3Hour: UIButton!
    @IBOutlet weak var btn4Hour: UIButton!
    @IBOutlet weak var btnAvailabe: UIButton!
    @IBOutlet weak var btnExtendTime: UIButton!
    @IBOutlet weak var lblStatusEndTime: UILabel!
    @IBOutlet weak var txtStatusMessage: UITextField!
    @IBOutlet weak var extendTimeView: UIView!
    @IBOutlet weak var extTimeHeightConstraint: NSLayoutConstraint!
    
    var message: String = ""
    var availableTime: String = ""
    
    private var selectedDurationButton: UIButton?
    
    var selectedDuration: String?
    var selectedAvailabilty: TimeInterval = 0
    var statusString = ""
    var selectedDurationMinutes = 0
    var selectedDurationStatic = 0
    var initial_StartTime : Date?
    private var sideMenuViewController: DrawerTVC!
    private var isSideMenuOpen = false
    var userStatus = StatusModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupButtons()
        extendTimeView.isHidden = true
        extTimeHeightConstraint.constant = 0.0
        lblStatusEndTime.text = availableTime
        txtStatusMessage.text = "\(message) \(availableTime)"
        // Do any additional setup after loading the view.
    }
    
    private func setupButtons() {
        let buttons: [UIButton] = [btn15Minutes, btn45Minutes, btn1Hour, btn2Hour, btn3Hour, btn4Hour]
        
        for button in buttons {
            button.layer.cornerRadius = 7.0
            button.addTarget(self, action: #selector(handleButtonTap(_:)), for: .touchUpInside)
        }
        btnAvailabe.layer.cornerRadius = 7.0
        btnExtendTime.layer.cornerRadius = 7.0
        
    }
    
    @objc private func handleButtonTap(_ sender: UIButton) {

        if [btn15Minutes, btn45Minutes, btn1Hour, btn2Hour, btn3Hour, btn4Hour].contains(sender) {
            handleDurationButton(sender)
        }
    }
    
    private func handleDurationButton(_ sender: UIButton) {
        // Deselect the previous duration button
        if let previousButton = selectedDurationButton {
            previousButton.layer.borderWidth = 1.0
            previousButton.layer.borderColor = UIColor.clear.cgColor
        }
        
//        if selectedDurationButton != sender {
//            selectedAvailabilty = 0
//        }
        
        // Select the new duration button
        sender.layer.borderWidth = 1.0
        sender.layer.borderColor = UIColor.btnBorder.cgColor
        selectedDurationButton = sender
        
        // Save the selected duration
        switch sender {
        case btn15Minutes:
            selectedDuration = "15 Minutes"
            selectedDurationMinutes = 15
        case btn45Minutes:
            selectedDuration = "45 Minutes"
            selectedDurationMinutes = 45
        case btn1Hour:
            selectedDuration = "1 Hour"
            selectedDurationMinutes = 60
        case btn2Hour:
            selectedDuration = "2 Hours"
            selectedDurationMinutes = 120
        case btn3Hour:
            selectedDuration = "3 Hours"
            selectedDurationMinutes = 180
        case btn4Hour:
            selectedDuration = "4 Hours"
            selectedDurationMinutes = 240
        default:
            selectedDuration = "0"
            selectedDurationMinutes = 0
        }
        
        if let duration = selectedDuration {
            let availabilityTime = calculateAvailabilityTime(duration: duration)
            statusString = "\(message) \(availabilityTime)"
            txtStatusMessage.text = statusString
            lblStatusEndTime.text = availabilityTime
        }
    }
    
    private func calculateAvailabilityTime(duration: String) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "h:mm a"
        
        // Get the current time
        let currentTime = Date()
        
        // Determine the time interval based on the selected duration
        var timeInterval: TimeInterval = 0
        switch duration {
        case "15 Minutes":
            timeInterval = 15 * 60
        case "45 Minutes":
            timeInterval = 45 * 60
        case "1 Hour":
            timeInterval = 60 * 60
        case "2 Hours":
            timeInterval = 2 * 60 * 60
        case "3 Hours":
            timeInterval = 3 * 60 * 60
        case "4 Hours":
            timeInterval = 4 * 60 * 60
        default:
            break
        }
        
        // Calculate the new availability time
        selectedAvailabilty += timeInterval
        let availability = currentTime.addingTimeInterval(selectedAvailabilty)
        
        let formatedDate = dateFormatter.string(from: availability)
        // Format the availability time
        alertUpdatedTime(time: formatedDate)
        return formatedDate
    }
    
    
    func alertUpdatedTime(time: String) {
        
        
        //1. initalStoptime - current time
        let timeDifference = differentBTWDate()
        
        
        //2. Add timedifference + extended time + curren Time
        
        let newExtendedTime = calculateDateBetween(Date_A: timeDifference, Date_B: Date(), selectedDurationMinutes: selectedDurationMinutes)
        
        //3. Inital time is now updated
        initial_StartTime = newExtendedTime
        
        //4. call alarm function that update the time.
        scheduleAlarm(targetDate: initial_StartTime ?? Date())
        
    }
        
    func successfullyTimeUpdatedPopup() {
        
        let AlertController = UIAlertController(title: "Success", message: "Time updated successfully!", preferredStyle: .alert)
        
        let okAction = UIAlertAction(title: "Ok", style: .default)
        
        AlertController.addAction(okAction)
        self.present(AlertController, animated: true)
    }
    
    
    func differentBTWDate() -> Date {
        
        let date1 = Date()
        // Simulate a delay to create a different date
        let date2 = initial_StartTime ?? Date()

        let timeInterval = date2.timeIntervalSince(date1)
        
        // Convert time interval to a Date object (relative to the reference date)
        let differenceDate = Date(timeIntervalSince1970: timeInterval)

        // Print the result
        return differenceDate
    }
    
    
    func calculateDateBetween(Date_A: Date, Date_B: Date, selectedDurationMinutes: Int) -> Date {
        // Convert selectedDurationMinutes to seconds
        let durationInSeconds = TimeInterval(selectedDurationMinutes * 60)
        
        // Calculate the new date by adding the duration to Date_A
        let calculatedDate = Date_A.addingTimeInterval(durationInSeconds)
        
        // Ensure the calculated date does not exceed Date_B
        if calculatedDate > Date_B {
            return Date_B
        } else {
            return calculatedDate
        }
    }
    
    
    var notificationIdentifier: String?

    func scheduleAlarm(targetDate: Date) {
        
        //1. remove previous alarm
        
        if let notificationkey = UserDefaults.standard.value(forKey: "notification_key") as? String {
            removePreviousAlarm(key_: notificationkey)
        }
        
        //2. recall Alarm
        
        let content = UNMutableNotificationContent()
        content.title = "Alert"
        content.body = "Turn off your DND Mode"
        content.sound = UNNotificationSound.default
        content.userInfo = ["customData": "Some custom data here"]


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
        
        successfullyTimeUpdatedPopup()
    }
    
    
    func removePreviousAlarm(key_: String) {
        
        if let identifier = UserDefaults.standard.string(forKey: key_) {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
        }
    }
    
    
    @IBAction func btn15MinutesTapped(_ sender: UIButton) {  }
    
    @IBAction func btn45MinutesTapped(_ sender: UIButton) {  }
    
    @IBAction func btn1HourTapped(_ sender: UIButton) { }
    
    @IBAction func btn2HourTapped(_ sender: UIButton) {    }
    
    
    @IBAction func btn3HourTapped(_ sender: UIButton) {    }
    
    @IBAction func btn4HourTapped(_ sender: UIButton) {    }
    
    @IBAction func btnAvailableTapped(_ sender: UIButton) { 
        
        
        let storyboard = UIStoryboard(name: "Home", bundle: nil)
        if let popupVC = storyboard.instantiateViewController(withIdentifier: "AlertCloseDndVC") as? AlertCloseDndVC {
            popupVC.modalPresentationStyle = .overFullScreen
            
            popupVC.okImAvailableScreen = {
                self.dismiss(animated: false)
            }
            present(popupVC, animated: true)
        }
        
//        FirebaseDatabaseManager.shared.updateStatus(status: "")
        
//        let storyboard = UIStoryboard(name: "Home", bundle: nil)
//        if let customSettingsVC = storyboard.instantiateViewController(withIdentifier: "HistoryVC") as? HistoryVC {
//            customSettingsVC.modalTransitionStyle = .coverVertical
//            customSettingsVC.modalPresentationStyle = .overCurrentContext
////            self.navigationController?.pushViewController(customSettingsVC, animated: true)
//            
//            present(customSettingsVC, animated: true)
//        }
    }
    
    @IBAction func btnExtendTimeTapped(_ sender: UIButton){
        extendTimeView.isHidden = false
        extTimeHeightConstraint.constant = 165.0
    }
    
    @IBAction func btnMenuTapped(_ sender: UIButton) {
//        toggleSideMenu()
        dismiss(animated: false)
    }
    
    private func toggleSideMenu() {
        UIView.animate(withDuration: 0.3, animations: {
            if self.isSideMenuOpen {
                // Hide side menu
                self.sideMenuViewController.view.frame = CGRect(x: -self.view.frame.width, y: 0, width: self.view.frame.width * 0.8, height: self.view.frame.height)
            } else {
                // Show side menu
                self.sideMenuViewController.view.frame = CGRect(x: 0, y: 0, width: self.view.frame.width * 0.8, height: self.view.frame.height)
            }
        }) { _ in
            self.isSideMenuOpen.toggle()
        }
    }
    
    private func setupSideMenu() {
        // Instantiate SideMenuViewController from storyboard
        let storyboard = UIStoryboard(name: "Home", bundle: nil)
        sideMenuViewController = storyboard.instantiateViewController(withIdentifier: "DrawerTVC") as? DrawerTVC
        
        // Add SideMenuViewController as child
        addChild(sideMenuViewController)
        view.addSubview(sideMenuViewController.view)
        sideMenuViewController.didMove(toParent: self)
        
        // Set initial frame (off-screen)
        sideMenuViewController.view.frame = CGRect(x: -view.frame.width, y: 0, width: view.frame.width * 0.65, height: view.frame.height)
    }
}
