//
//  AnalyticsDashboardView.swift
//  TodoWeatherApp
//
//  Analytics and statistics dashboard for task tracking
//

import SwiftUI
import SwiftData
import Charts

struct AnalyticsDashboardView: View {
    @Query private var tasks: [TaskModel]
    @State private var selectedTimeRange = 7
    
    private let analyticsService = AnalyticsService()
    
    private var statistics: TaskStatistics {
        analyticsService.calculateStatistics(from: tasks)
    }
    
    private var categoryStats: [CategoryStatistics] {
        analyticsService.getCategoryStatistics(from: tasks)
    }
    
    private var priorityStats: [PriorityStatistics] {
        analyticsService.getPriorityStatistics(from: tasks)
    }
    
    private var productivityTrend: [Date: Int] {
        analyticsService.getProductivityTrend(from: tasks, days: selectedTimeRange)
    }
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Analytics")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.white)
                            Text("Track your productivity")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    
                    // Productivity Score Card
                    ProductivityScoreCard(score: statistics.productivityScore)
                        .padding(.horizontal, 20)
                    
                    // Overview Stats
                    OverviewStatsGrid(statistics: statistics)
                        .padding(.horizontal, 20)
                    
                    // Productivity Trend Chart
                    ProductivityTrendChart(
                        trend: productivityTrend,
                        selectedRange: $selectedTimeRange
                    )
                    .padding(.horizontal, 20)
                    
                    // Category Breakdown
                    if !categoryStats.isEmpty {
                        CategoryBreakdownView(categories: categoryStats)
                            .padding(.horizontal, 20)
                    }
                    
                    // Priority Stats
                    if !priorityStats.isEmpty {
                        PriorityStatsView(priorities: priorityStats)
                            .padding(.horizontal, 20)
                    }
                    
                    // Completion Stats
                    CompletionStatsView(statistics: statistics)
                        .padding(.horizontal, 20)
                }
                .padding(.bottom, 100)
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Productivity Score Card

struct ProductivityScoreCard: View {
    let score: Double
    
    private var scoreColor: Color {
        if score >= 80 { return .green }
        else if score >= 60 { return Color(red: 0.8, green: 0.9, blue: 0.4) }
        else if score >= 40 { return .orange }
        else { return .red }
    }
    
    private var scoreEmoji: String {
        if score >= 80 { return "🔥" }
        else if score >= 60 { return "💪" }
        else if score >= 40 { return "📈" }
        else { return "💤" }
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Productivity Score")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(Int(score))")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(scoreColor)
                        Text("/ 100")
                            .font(.title3)
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                Text(scoreEmoji)
                    .font(.system(size: 60))
            }
            
            // Progress Bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(white: 0.2))
                        .frame(height: 12)
                    
                    RoundedRectangle(cornerRadius: 8)
                        .fill(scoreColor)
                        .frame(width: geometry.size.width * CGFloat(score / 100), height: 12)
                }
            }
            .frame(height: 12)
        }
        .padding(20)
        .background(Color(white: 0.12))
        .cornerRadius(16)
    }
}

// MARK: - Overview Stats Grid

struct OverviewStatsGrid: View {
    let statistics: TaskStatistics
    
    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            StatCard(
                title: "Total Tasks",
                value: "\(statistics.totalTasks)",
                icon: "list.bullet",
                color: .blue
            )
            
            StatCard(
                title: "Completed",
                value: "\(statistics.completedTasks)",
                icon: "checkmark.circle.fill",
                color: .green
            )
            
            StatCard(
                title: "In Progress",
                value: "\(statistics.incompleteTasks)",
                icon: "clock.fill",
                color: .orange
            )
            
            StatCard(
                title: "Overdue",
                value: "\(statistics.overdueTasks)",
                icon: "exclamationmark.triangle.fill",
                color: .red
            )
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Spacer()
            }
            
            Text(value)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.12))
        .cornerRadius(12)
    }
}

// MARK: - Productivity Trend Chart

struct ProductivityTrendChart: View {
    let trend: [Date: Int]
    @Binding var selectedRange: Int
    
    private var sortedTrend: [(Date, Int)] {
        trend.sorted { $0.key < $1.key }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Productivity Trend")
                    .font(.headline)
                    .foregroundColor(.white)
                
                Spacer()
                
                Picker("Range", selection: $selectedRange) {
                    Text("7D").tag(7)
                    Text("14D").tag(14)
                    Text("30D").tag(30)
                }
                .pickerStyle(.segmented)
                .frame(width: 150)
            }
            
            if !sortedTrend.isEmpty {
                Chart {
                    ForEach(sortedTrend, id: \.0) { date, count in
                        LineMark(
                            x: .value("Date", date),
                            y: .value("Tasks", count)
                        )
                        .foregroundStyle(Color(red: 0.8, green: 0.9, blue: 0.4))
                        
                        AreaMark(
                            x: .value("Date", date),
                            y: .value("Tasks", count)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(red: 0.8, green: 0.9, blue: 0.4).opacity(0.3), .clear],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    }
                }
                .frame(height: 200)
                .chartXAxis {
                    AxisMarks(values: .automatic) { _ in
                        AxisGridLine().foregroundStyle(Color.white.opacity(0.1))
                        AxisValueLabel().foregroundStyle(.gray)
                    }
                }
                .chartYAxis {
                    AxisMarks { _ in
                        AxisGridLine().foregroundStyle(Color.white.opacity(0.1))
                        AxisValueLabel().foregroundStyle(.gray)
                    }
                }
            } else {
                Text("No data available")
                    .foregroundColor(.gray)
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(20)
        .background(Color(white: 0.12))
        .cornerRadius(16)
    }
}

// MARK: - Category Breakdown

struct CategoryBreakdownView: View {
    let categories: [CategoryStatistics]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Category Breakdown")
                .font(.headline)
                .foregroundColor(.white)
            
            ForEach(categories, id: \.category) { stat in
                CategoryStatRow(stat: stat)
            }
        }
        .padding(20)
        .background(Color(white: 0.12))
        .cornerRadius(16)
    }
}

struct CategoryStatRow: View {
    let stat: CategoryStatistics
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: stat.category.icon)
                    .foregroundColor(Color(red: 0.8, green: 0.9, blue: 0.4))
                Text(stat.category.rawValue)
                    .foregroundColor(.white)
                Spacer()
                Text("\(stat.completedTasks)/\(stat.totalTasks)")
                    .foregroundColor(.gray)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(white: 0.2))
                        .frame(height: 6)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(red: 0.8, green: 0.9, blue: 0.4))
                        .frame(width: geometry.size.width * CGFloat(stat.completionRate), height: 6)
                }
            }
            .frame(height: 6)
        }
    }
}

// MARK: - Priority Stats

struct PriorityStatsView: View {
    let priorities: [PriorityStatistics]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Priority Distribution")
                .font(.headline)
                .foregroundColor(.white)
            
            ForEach(priorities, id: \.priority) { stat in
                PriorityStatRow(stat: stat)
            }
        }
        .padding(20)
        .background(Color(white: 0.12))
        .cornerRadius(16)
    }
}

struct PriorityStatRow: View {
    let stat: PriorityStatistics
    
    private var color: Color {
        switch stat.priority {
        case .low: return .blue
        case .medium: return .orange
        case .high: return .red
        case .overdue: return .purple
        }
    }
    
    var body: some View {
        HStack {
            Image(systemName: "flag.fill")
                .foregroundColor(color)
            Text(stat.priority.rawValue)
                .foregroundColor(.white)
            Spacer()
            Text("\(stat.completedTasks)/\(stat.totalTasks)")
                .foregroundColor(.gray)
        }
    }
}

// MARK: - Completion Stats

struct CompletionStatsView: View {
    let statistics: TaskStatistics
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Completion Stats")
                .font(.headline)
                .foregroundColor(.white)
            
            HStack(spacing: 20) {
                CompletionStatItem(
                    title: "Today",
                    count: statistics.tasksCompletedToday,
                    icon: "calendar",
                    color: .green
                )
                
                CompletionStatItem(
                    title: "This Week",
                    count: statistics.tasksCompletedThisWeek,
                    icon: "calendar.badge.clock",
                    color: .blue
                )
                
                CompletionStatItem(
                    title: "This Month",
                    count: statistics.tasksCompletedThisMonth,
                    icon: "calendar.badge.checkmark",
                    color: .orange
                )
            }
        }
        .padding(20)
        .background(Color(white: 0.12))
        .cornerRadius(16)
    }
}

struct CompletionStatItem: View {
    let title: String
    let count: Int
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text("\(count)")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    AnalyticsDashboardView()
        .modelContainer(for: TaskModel.self)
}
