//
//  NotificationService.swift
//  TodoWeatherApp
//
//  Notification and reminder service for tasks
//  Follows SRP - Single responsibility: Managing notifications
//

import Foundation
import UserNotifications
import Combine

// MARK: - Protocol

protocol NotificationServiceProtocol {
    func requestAuthorization() async -> Bool
    func scheduleNotification(for task: TaskModel) async -> String?
    func cancelNotification(id: String)
    func cancelAllNotifications()
    func updateNotification(for task: TaskModel) async
}

// MARK: - Implementation

final class NotificationService: NotificationServiceProtocol {
    private let notificationCenter = UNUserNotificationCenter.current()
    
    // Request notification permissions
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await notificationCenter.requestAuthorization(options: [.alert, .sound, .badge])
            print("📱 Notification authorization: \(granted ? "Granted" : "Denied")")
            return granted
        } catch {
            print("❌ Notification authorization error: \(error)")
            return false
        }
    }
    
    // Schedule a notification for a task
    func scheduleNotification(for task: TaskModel) async -> String? {
        guard let reminderTime = task.reminderTime else {
            print("⚠️ No reminder time set for task: \(task.title)")
            return nil
        }
        
        // Check if reminder time is in the future
        guard reminderTime > Date() else {
            print("⚠️ Reminder time is in the past for task: \(task.title)")
            return nil
        }
        
        let content = UNMutableNotificationContent()
        content.title = "Task Reminder"
        content.body = task.title
        content.sound = .default
        content.badge = 1
        
        // Add priority indicator
        if task.priority == .high {
            content.subtitle = "High Priority"
        }
        
        // Add category info
        content.categoryIdentifier = task.category.rawValue
        
        // Create trigger
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderTime)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: task.recurrence != .none)
        
        // Create unique identifier
        let identifier = UUID().uuidString
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        do {
            try await notificationCenter.add(request)
            print("✅ Notification scheduled for: \(task.title) at \(reminderTime)")
            return identifier
        } catch {
            print("❌ Failed to schedule notification: \(error)")
            return nil
        }
    }
    
    // Cancel a specific notification
    func cancelNotification(id: String) {
        notificationCenter.removePendingNotificationRequests(withIdentifiers: [id])
        print("🗑️ Cancelled notification: \(id)")
    }
    
    // Cancel all notifications
    func cancelAllNotifications() {
        notificationCenter.removeAllPendingNotificationRequests()
        print("🗑️ Cancelled all notifications")
    }
    
    // Update notification for a task
    func updateNotification(for task: TaskModel) async {
        // Cancel existing notification if any
        if let notificationId = task.notificationId {
            cancelNotification(id: notificationId)
        }
        
        // Schedule new notification if task has reminder time
        if let newId = await scheduleNotification(for: task) {
            task.notificationId = newId
        }
    }
    
    // Get pending notifications count
    func getPendingNotificationsCount() async -> Int {
        let requests = await notificationCenter.pendingNotificationRequests()
        return requests.count
    }
    
    // Check if task has overdue notification
    func scheduleOverdueNotification(for task: TaskModel) async {
        guard task.isOverdue, !task.isCompleted else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "⚠️ Task Overdue"
        content.body = task.title
        content.sound = .defaultCritical
        content.badge = 1
        
        // Trigger immediately
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let identifier = "overdue-\(UUID().uuidString)"
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        do {
            try await notificationCenter.add(request)
            print("⚠️ Overdue notification sent for: \(task.title)")
        } catch {
            print("❌ Failed to send overdue notification: \(error)")
        }
    }
}

// MARK: - Notification Categories

extension NotificationService {
    func setupNotificationCategories() {
        let completeAction = UNNotificationAction(
            identifier: "COMPLETE_ACTION",
            title: "Mark Complete",
            options: .foreground
        )
        
        let snoozeAction = UNNotificationAction(
            identifier: "SNOOZE_ACTION",
            title: "Snooze 1 hour",
            options: []
        )
        
        let taskCategory = UNNotificationCategory(
            identifier: "TASK_REMINDER",
            actions: [completeAction, snoozeAction],
            intentIdentifiers: [],
            options: .customDismissAction
        )
        
        notificationCenter.setNotificationCategories([taskCategory])
    }
}
