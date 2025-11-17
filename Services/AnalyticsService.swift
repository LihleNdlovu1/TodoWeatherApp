//
//  AnalyticsService.swift
//  TodoWeatherApp
//
//  Analytics and statistics service for task tracking
//  Follows SRP - Single responsibility: Computing task analytics
//

import Foundation
import SwiftData

// MARK: - Analytics Models

struct TaskStatistics {
    let totalTasks: Int
    let completedTasks: Int
    let incompleteTasks: Int
    let overdueTasks: Int
    let completionRate: Double
    let tasksCompletedToday: Int
    let tasksCompletedThisWeek: Int
    let tasksCompletedThisMonth: Int
    let averageCompletionTime: TimeInterval?
    let productivityScore: Double
    
    var completionPercentage: Int {
        guard totalTasks > 0 else { return 0 }
        return Int((Double(completedTasks) / Double(totalTasks)) * 100)
    }
}

struct CategoryStatistics {
    let category: TaskCategory
    let totalTasks: Int
    let completedTasks: Int
    let completionRate: Double
}

struct PriorityStatistics {
    let priority: TaskPriority
    let totalTasks: Int
    let completedTasks: Int
    let averageCompletionTime: TimeInterval?
}

// MARK: - Protocol

protocol AnalyticsServiceProtocol {
    func calculateStatistics(from tasks: [TaskModel]) -> TaskStatistics
    func getCategoryStatistics(from tasks: [TaskModel]) -> [CategoryStatistics]
    func getPriorityStatistics(from tasks: [TaskModel]) -> [PriorityStatistics]
    func getProductivityTrend(from tasks: [TaskModel], days: Int) -> [Date: Int]
}

// MARK: - Implementation

final class AnalyticsService: AnalyticsServiceProtocol {
    
    // Calculate overall task statistics
    func calculateStatistics(from tasks: [TaskModel]) -> TaskStatistics {
        let totalTasks = tasks.count
        let completedTasks = tasks.filter { $0.isCompleted }.count
        let incompleteTasks = tasks.filter { !$0.isCompleted }.count
        let overdueTasks = tasks.filter { $0.isOverdue }.count
        
        let completionRate = totalTasks > 0 ? Double(completedTasks) / Double(totalTasks) : 0.0
        
        // Tasks completed today
        let today = Calendar.current.startOfDay(for: Date())
        let tasksCompletedToday = tasks.filter { task in
            guard let completedAt = task.completedAt else { return false }
            return Calendar.current.isDate(completedAt, inSameDayAs: today)
        }.count
        
        // Tasks completed this week
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        let tasksCompletedThisWeek = tasks.filter { task in
            guard let completedAt = task.completedAt else { return false }
            return completedAt >= weekAgo
        }.count
        
        // Tasks completed this month
        let monthAgo = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
        let tasksCompletedThisMonth = tasks.filter { task in
            guard let completedAt = task.completedAt else { return false }
            return completedAt >= monthAgo
        }.count
        
        // Average completion time
        let completedTasksWithDates = tasks.filter { $0.isCompleted && $0.completedAt != nil }
        let totalCompletionTime = completedTasksWithDates.reduce(0.0) { sum, task in
            guard let completedAt = task.completedAt else { return sum }
            return sum + completedAt.timeIntervalSince(task.createdAt)
        }
        let averageCompletionTime = completedTasksWithDates.isEmpty ? nil : totalCompletionTime / Double(completedTasksWithDates.count)
        
        // Productivity score (0-100)
        let productivityScore = calculateProductivityScore(
            completionRate: completionRate,
            tasksCompletedToday: tasksCompletedToday,
            overdueTasks: overdueTasks,
            totalTasks: totalTasks
        )
        
        return TaskStatistics(
            totalTasks: totalTasks,
            completedTasks: completedTasks,
            incompleteTasks: incompleteTasks,
            overdueTasks: overdueTasks,
            completionRate: completionRate,
            tasksCompletedToday: tasksCompletedToday,
            tasksCompletedThisWeek: tasksCompletedThisWeek,
            tasksCompletedThisMonth: tasksCompletedThisMonth,
            averageCompletionTime: averageCompletionTime,
            productivityScore: productivityScore
        )
    }
    
    // Get statistics by category
    func getCategoryStatistics(from tasks: [TaskModel]) -> [CategoryStatistics] {
        let categories = TaskCategory.allCases
        
        return categories.map { category in
            let categoryTasks = tasks.filter { $0.category == category }
            let totalTasks = categoryTasks.count
            let completedTasks = categoryTasks.filter { $0.isCompleted }.count
            let completionRate = totalTasks > 0 ? Double(completedTasks) / Double(totalTasks) : 0.0
            
            return CategoryStatistics(
                category: category,
                totalTasks: totalTasks,
                completedTasks: completedTasks,
                completionRate: completionRate
            )
        }.filter { $0.totalTasks > 0 }
    }
    
    // Get statistics by priority
    func getPriorityStatistics(from tasks: [TaskModel]) -> [PriorityStatistics] {
        let priorities = TaskPriority.allCases.filter { $0 != .overdue }
        
        return priorities.map { priority in
            let priorityTasks = tasks.filter { $0.priority == priority }
            let totalTasks = priorityTasks.count
            let completedTasks = priorityTasks.filter { $0.isCompleted }.count
            
            let completedWithDates = priorityTasks.filter { $0.isCompleted && $0.completedAt != nil }
            let totalTime = completedWithDates.reduce(0.0) { sum, task in
                guard let completedAt = task.completedAt else { return sum }
                return sum + completedAt.timeIntervalSince(task.createdAt)
            }
            let averageTime = completedWithDates.isEmpty ? nil : totalTime / Double(completedWithDates.count)
            
            return PriorityStatistics(
                priority: priority,
                totalTasks: totalTasks,
                completedTasks: completedTasks,
                averageCompletionTime: averageTime
            )
        }.filter { $0.totalTasks > 0 }
    }
    
    // Get productivity trend over time
    func getProductivityTrend(from tasks: [TaskModel], days: Int) -> [Date: Int] {
        var trend: [Date: Int] = [:]
        let calendar = Calendar.current
        
        for dayOffset in 0..<days {
            guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: Date()) else { continue }
            let startOfDay = calendar.startOfDay(for: date)
            
            let completedCount = tasks.filter { task in
                guard let completedAt = task.completedAt else { return false }
                return calendar.isDate(completedAt, inSameDayAs: startOfDay)
            }.count
            
            trend[startOfDay] = completedCount
        }
        
        return trend
    }
    
    // MARK: - Private Helpers
    
    private func calculateProductivityScore(
        completionRate: Double,
        tasksCompletedToday: Int,
        overdueTasks: Int,
        totalTasks: Int
    ) -> Double {
        // Base score from completion rate (0-50 points)
        var score = completionRate * 50
        
        // Bonus for completing tasks today (0-30 points)
        let todayBonus = min(Double(tasksCompletedToday) * 5, 30)
        score += todayBonus
        
        // Penalty for overdue tasks (0-20 points deduction)
        let overduePenalty = totalTasks > 0 ? (Double(overdueTasks) / Double(totalTasks)) * 20 : 0
        score -= overduePenalty
        
        // Bonus for consistency (0-20 points)
        if tasksCompletedToday > 0 {
            score += 20
        }
        
        return max(0, min(100, score))
    }
}
