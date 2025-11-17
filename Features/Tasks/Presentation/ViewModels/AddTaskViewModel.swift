import Foundation
import SwiftData
import UIKit

final class AddTaskViewModel: ObservableObject {
    @Published var title: String = ""
    @Published var detail: String = ""
    @Published var showSaveSuccess: Bool = false
    
    var isFormValid: Bool { !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    
    func save(context: ModelContext) {
        guard isFormValid else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        let task = TaskModel(title: title, detail: detail)
        context.insert(task)
        showSaveSuccess = true
    }

    // Convenience method so views that manage their own local title/detail can still delegate persistence
    func save(title: String, detail: String, context: ModelContext) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        let task = TaskModel(title: trimmed, detail: detail)
        context.insert(task)
        showSaveSuccess = true
    }
}
