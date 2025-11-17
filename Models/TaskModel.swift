//
//  TaskModel.swift
//  TodoWeatherApp
//
//  Created by Lubelihle Ndlovu on 2025/06/20.
//

import Foundation
import SwiftData

// MARK: - Enums

enum TaskPriority: String, Codable, CaseIterable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case overdue = "Overdue"
    
    var color: String {
        switch self {
        case .low: return "blue"
        case .medium: return "orange"
        case .high: return "red"
        case .overdue: return "purple"
        }
    }
}

enum TaskRecurrence: String, Codable, CaseIterable {
    case none = "None"
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"
}

enum TaskCategory: String, Codable, CaseIterable {
    case personal = "Personal"
    case work = "Work"
    case shopping = "Shopping"
    case health = "Health"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .personal: return "person.fill"
        case .work: return "briefcase.fill"
        case .shopping: return "cart.fill"
        case .health: return "heart.fill"
        case .other: return "folder.fill"
        }
    }
}

@Model
class TaskModel {
    var title: String
    var detail: String
    var isCompleted: Bool
    var createdAt: Date
    var dueDate: Date?
    var completedAt: Date?
    var reminderTime: Date?
    var priorityRaw: String
    var recurrenceRaw: String
    var categoryRaw: String
    var notificationId: String?
    
    // Computed properties for type-safe access
    var priority: TaskPriority {
        get { TaskPriority(rawValue: priorityRaw) ?? .medium }
        set { priorityRaw = newValue.rawValue }
    }
    
    var recurrence: TaskRecurrence {
        get { TaskRecurrence(rawValue: recurrenceRaw) ?? .none }
        set { recurrenceRaw = newValue.rawValue }
    }
    
    var category: TaskCategory {
        get { TaskCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }
    
    // Computed property to check if task is overdue
    var isOverdue: Bool {
        guard let dueDate = dueDate, !isCompleted else { return false }
        return dueDate < Date()
    }
    
    // Computed property for effective priority (considers overdue)
    var effectivePriority: TaskPriority {
        return isOverdue ? .overdue : priority
    }

    init(
        title: String,
        detail: String = "",
        isCompleted: Bool = false,
        dueDate: Date? = nil,
        reminderTime: Date? = nil,
        priority: TaskPriority = .medium,
        recurrence: TaskRecurrence = .none,
        category: TaskCategory = .other
    ) {
        self.title = title
        self.detail = detail
        self.isCompleted = isCompleted
        self.createdAt = Date()
        self.dueDate = dueDate
        self.reminderTime = reminderTime
        self.priorityRaw = priority.rawValue
        self.recurrenceRaw = recurrence.rawValue
        self.categoryRaw = category.rawValue
    }
    
    // Mark task as completed
    func complete() {
        isCompleted = true
        completedAt = Date()
    }
    
    // Mark task as incomplete
    func uncomplete() {
        isCompleted = false
        completedAt = nil
    }
}

