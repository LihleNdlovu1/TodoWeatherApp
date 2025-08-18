//
//  TaskModel.swift
//  TodoWeatherApp
//
//  Created by Lubelihle Ndlovu on 2025/06/20.
//

import Foundation
import SwiftData

@Model
class TaskModel {
    var title: String
    var detail: String
    var isCompleted: Bool
    var createdAt: Date

    init(title: String, detail: String, isCompleted: Bool = false) {
        self.title = title
        self.detail = detail
        self.isCompleted = isCompleted
        self.createdAt = Date()
    }
}

