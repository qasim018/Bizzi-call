//
//  AppDelegate.swift
//  BizziCall
//
//  Created by Ahmad Qasim on 6/8/24.
//

import UIKit
import Firebase
import FirebaseAuth
import FirebaseCore
import CoreData
import UserNotifications
import IQKeyboardManagerSwift
import AppTrackingTransparency

var showCloseNotification = false

@main
class AppDelegate: UIResponder, UIApplicationDelegate, UNUserNotificationCenterDelegate {

    var window: UIWindow?


    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        FirebaseApp.configure()
        // Override point for customization after application launch.
        IQKeyboardManager.shared.enable = true
                
        // Check if the app was launched from a notification
        if let notification = launchOptions?[.remoteNotification] as? [AnyHashable: Any] {
            handleNotification(userInfo: notification)
        }
        
        // Request notification permissions
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Notification permission granted.")
            } else {
                print("Notification permission denied.")
            }
        }
        
        // Set the delegate
        UNUserNotificationCenter.current().delegate = self

        application.registerForRemoteNotifications()
        
        NotificationCenter.default.addObserver(self, selector: #selector(appDidBecomeActive), name: UIApplication.didBecomeActiveNotification, object: nil)

        return true
    }
    
    
    @objc func appDidBecomeActive() {
            // Request ATT permission when the app becomes active
            requestAppTrackingPermission()
        }

        func requestAppTrackingPermission() {
            if #available(iOS 14, *) {
                ATTrackingManager.requestTrackingAuthorization { status in
                    switch status {
                    case .authorized:
                        print("Tracking authorized")
                    case .denied:
                        print("Tracking denied")
                    case .restricted:
                        print("Tracking restricted")
                    case .notDetermined:
                        print("Tracking not determined")
                    @unknown default:
                        print("Unknown tracking status")
                    }
                }
            } else {
                print("iOS version does not support App Tracking Transparency")
            }
        }
    
    
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
          return .portrait
      }
    
    
    // This method will be called when the app is in the background or killed state and the user taps on the notification
       func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
           handleNotification(userInfo: userInfo)
           completionHandler(.newData)
       }

       // This method will be called when the app is in the foreground and the user taps on the notification
       func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
           let userInfo = response.notification.request.content.userInfo
           handleNotification(userInfo: userInfo)
           completionHandler()
       }
    
    func handleNotification(userInfo: [AnyHashable: Any]) {
        guard let customData = userInfo["customData"] as? String else { return }

  
        
        DispatchQueue.main.asyncAfter(deadline: .now()) {
            // Navigate to the appropriate screen

            
            if self.isUserLoggedIn() {
                NotificationCenter.default.post(name: Notification.Name("showPopup"), object: nil)
            }
        }
        
        
        
        // Get the root view controller
//        if let rootViewController = window?.rootViewController as? UINavigationController {
//            let messageViewController = AlertCloseDndVC() // Instantiate your specific view controller
//            rootViewController.pushViewController(messageViewController, animated: true)
//        }
    }
    
    
    func jumpToViewController() {
        
//        let firstViewController = StatusVC() // Your initial view controller
//        let navigationController = UINavigationController(rootViewController: firstViewController)
////        window = UIWindow(frame: UIScreen.main.bounds)
//        window?.rootViewController = navigationController
        
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.rootViewController = getInitialViewController()
        window?.makeKeyAndVisible()
        
        
        
        if let rootNavController = window?.rootViewController as? UINavigationController {
            // Instantiate the first view controller
            if let firstViewController = rootNavController.viewControllers.first {
                // Pop to the first view controller if it's not the current view controller
//                showCloseNotification = true
//                if rootNavController.viewControllers.count > 1 {
//                    rootNavController.popToViewController(firstViewController, animated: true)
//                } else {
//                    rootNavController.popToRootViewController(animated: true)
//                }
                
                

                
            }
        }
        
        
    }
    
    
    
    func getInitialViewController() -> UIViewController {
        if isUserLoggedIn() {
            // Load the main app flow
            let storyboard = UIStoryboard(name: "Home", bundle: nil)
            let initialViewController = storyboard.instantiateInitialViewController()
            return initialViewController!
        } else {
            if isPermissionsGranted() {
                let storyboard = UIStoryboard(name: "Authentication", bundle: nil)
                let initialViewController = storyboard.instantiateViewController(withIdentifier: "SignupVC") as! SignupVC
                return initialViewController
            } else {
                let storyboard = UIStoryboard(name: "Authentication", bundle: nil)
                let initialViewController = storyboard.instantiateViewController(withIdentifier: "PermissionVC") as! PermissionVC
                return initialViewController
            }
        }
    }
    
    func isPermissionsGranted() -> Bool {
        return UserDefaults.standard.bool(forKey: "permissionsGranted")
    }
    
    func isUserLoggedIn() -> Bool {
        return UserDefaults.standard.bool(forKey: "isLoggedIn")
    }

    

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }
    
    // Add Core Data stack
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "BizziCall") // Replace with your data model name
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        return container
    }()
    
    // Save context
    func saveContext () {
        let context = persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }
    
    
    // Handle notification when the app is in the foreground
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // Show the notification while the app is in the foreground
        completionHandler([.alert, .sound])
    }

    // Handle notification when the app is opened via notification
//    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
//        let userInfo = response.notification.request.content.userInfo
//        
//        // Process the notification data
//        if let customData = userInfo["customData"] as? String {
//            print("Custom data received: \(customData)")
//            // Handle the custom data as needed
//        }
//        
//        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
//            // Navigate to the appropriate screen
//            if let rootViewController = self.window?.rootViewController as? UINavigationController {
//                let storyboard = UIStoryboard(name: "Main", bundle: nil)
//                let alarmViewController = storyboard.instantiateViewController(withIdentifier: "AlertCloseDndVC") as! AlertCloseDndVC
//                rootViewController.pushViewController(alarmViewController, animated: true)
//            }
//        }
//        completionHandler()
//    }


}

