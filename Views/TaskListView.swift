//
//  TaskListView.swift
//  TodoWeatherApp
//
//  Restored simplified version following SRP.
//

import SwiftUI
import SwiftData

struct TaskListView: View {
    @Environment(\.modelContext) private var context
    @Query private var tasks: [TaskModel]
    @State private var showingAddTask = false
    @StateObject private var viewModel = TaskListViewModel()
    
    private var incompleteTasks: [TaskModel] { tasks.filter { !$0.isCompleted } }
    private var completedTasks: [TaskModel] { tasks.filter { $0.isCompleted } }
    
    var body: some View {
        NavigationView {
            List {
                if !incompleteTasks.isEmpty {
                    Section(header: Text("TO DO")) {
                        ForEach(incompleteTasks, id: \.id) { task in
                            TaskRow(task: task) {
                                toggleTask(task)
                            }
                        }
                        .onDelete { indexSet in
                            deleteIncompleteTasks(at: indexSet)
                        }
                    }
                }
                if !completedTasks.isEmpty {
                    Section(header: Text("COMPLETED")) {
                        ForEach(completedTasks, id: \.id) { task in
                            TaskRow(task: task) {
                                toggleTask(task)
                            }
                        }
                        .onDelete { indexSet in
                            deleteCompletedTasks(at: indexSet)
                        }
                    }
                }
                if tasks.isEmpty {
                    Section { Text("No tasks yet").foregroundStyle(.secondary) }
                }
            }
            .navigationTitle("My Tasks")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showingAddTask = true } label: { Image(systemName: "plus") }
                }
            }
        }
        .sheet(isPresented: $showingAddTask) { AddTaskView() }
    }
    
    private func toggleTask(_ task: TaskModel) {
        withAnimation { viewModel.toggle(task, context: context) }
    }
    private func deleteIncompleteTasks(at offsets: IndexSet) {
        withAnimation { viewModel.delete(incompleteTasks, at: offsets, context: context) }
    }
    private func deleteCompletedTasks(at offsets: IndexSet) {
        withAnimation { viewModel.delete(completedTasks, at: offsets, context: context) }
    }
}
