//
//  TaskListView.swift
//  TodoWeatherApp
//
//  Created by Lubelihle Ndlovu on 2025/06/20.
//

import SwiftUI
import SwiftData

struct TaskListView: View {
    @Environment(\.modelContext) private var context
    @Query private var tasks: [TaskModel]
    @State private var showingAddTask = false
    
    private var incompleteTasks: [TaskModel] {
        tasks.filter { !$0.isCompleted }
    }
    
    private var completedTasks: [TaskModel] {
        tasks.filter { $0.isCompleted }
    }

    var body: some View {
        NavigationView {
            ZStack(alignment: .bottomTrailing) {
                List {
                    if !incompleteTasks.isEmpty {
                        Section(header: Text("TO DO")) {
                            ForEach(incompleteTasks) { task in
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
                            ForEach(completedTasks) { task in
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
                        Section {
                            Text("No tasks yet")
                                .foregroundColor(.secondary)
                                .italic()
                        }
                    }
                }
                .listStyle(InsetGroupedListStyle())
                .navigationTitle("My Tasks")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: {
                            showingAddTask = true
                        }) {
                            //Image(systemName: "plus")
                        }
                    }
                }
                
                
                Button(action: {
                    showingAddTask = true
                }) {
                    Image(systemName: "pencil.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.blue)
                        .padding()
                }
            }
        }
        .sheet(isPresented: $showingAddTask) {
            NavigationView {
                AddTaskView()
            }
        }
    }
    
    private func toggleTask(_ task: TaskModel) {
        withAnimation {
            task.isCompleted.toggle()
            try? context.save()
        }
    }
    
    private func deleteIncompleteTasks(at offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                context.delete(incompleteTasks[index])
            }
            try? context.save()
        }
    }
    
    private func deleteCompletedTasks(at offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                context.delete(completedTasks[index])
            }
            try? context.save()
        }
    }
}
