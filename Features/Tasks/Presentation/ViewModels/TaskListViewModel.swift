import Foundation
import SwiftData

final class TaskListViewModel: ObservableObject {
    @Published var errorMessage: String?
    
    func toggle(_ task: TaskModel, context: ModelContext) {
        task.isCompleted.toggle()
        do { try context.save() } catch { errorMessage = error.localizedDescription }
    }
    
    func delete(_ tasks: [TaskModel], at offsets: IndexSet, context: ModelContext) {
        for index in offsets { context.delete(tasks[index]) }
        do { try context.save() } catch { errorMessage = error.localizedDescription }
    }
}
