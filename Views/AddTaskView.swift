//
//  AddTaskView.swift
//  TodoWeatherApp
//
//  Created by Lubelihle Ndlovu on 2025/06/20.
//

import SwiftUI
import Foundation
import SwiftData

// MARK: - AddTaskViewModel (MVVM Pattern)

/// AddTaskViewModel - Handles add task operations
/// Single Responsibility: Task creation logic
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

struct AddTaskView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var context
    @StateObject private var viewModel = AddTaskViewModel()
    
    @State private var title = ""
    @State private var detail = ""
    @State private var showingSuccess = false
    @State private var animateBackground = false
    @State private var animateForm = false
    @State private var titleFieldFocused = false
    @State private var detailFieldFocused = false
    @State private var saveButtonScale = 1.0
    @State private var showSaveSuccess = false
    @State private var particles: [SaveParticle] = []
    
    @FocusState private var titleFocus: Bool
    @FocusState private var detailFocus: Bool
    
    var isFormValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        NavigationView {
            GeometryReader { geometry in
                ZStack {
                    // Dynamic animated background
                    AnimatedFormBackground()
                        .ignoresSafeArea()
                    
                    // Floating particles
                    ParticleBackgroundView()
                    
                    // Success particles overlay
                    ZStack {
                        ForEach(particles, id: \.id) { particle in
                            Circle()
                                .fill(.green)
                                .frame(width: particle.size, height: particle.size)
                                .position(x: particle.x, y: particle.y)
                                .opacity(particle.opacity)
                                .scaleEffect(particle.scale)
                        }
                    }
                    
                    ScrollView {
                        VStack(spacing: 24) {
                            // Header section with animated icon
                            HeaderSection()
                                .scaleEffect(animateForm ? 1.0 : 0.8)
                                .opacity(animateForm ? 1.0 : 0)
                                .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.1), value: animateForm)
                            
                            // Form content
                            VStack(spacing: 20) {
                                // Title field
                                AnimatedTextField(
                                    title: "Task Title",
                                    text: $title,
                                    icon: "doc.text.fill",
                                    focused: titleFocus,
                                    onFocusChange: { focused in
                                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                            titleFieldFocused = focused
                                        }
                                    }
                                )
                                .focused($titleFocus)
                                .scaleEffect(animateForm ? 1.0 : 0.9)
                                .opacity(animateForm ? 1.0 : 0)
                                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.2), value: animateForm)
                                
                                // Detail field
                                AnimatedTextField(
                                    title: "Details (Optional)",
                                    text: $detail,
                                    icon: "list.bullet.rectangle.fill",
                                    focused: detailFocus,
                                    isMultiline: true,
                                    onFocusChange: { focused in
                                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                            detailFieldFocused = focused
                                        }
                                    }
                                )
                                .focused($detailFocus)
                                .scaleEffect(animateForm ? 1.0 : 0.9)
                                .opacity(animateForm ? 1.0 : 0)
                                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.3), value: animateForm)
                                
                                // Action buttons
                                ActionButtonsSection()
                                    .scaleEffect(animateForm ? 1.0 : 0.9)
                                    .opacity(animateForm ? 1.0 : 0)
                                    .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.4), value: animateForm)
                            }
                            .padding(.horizontal, 20)
                        }
                        .padding(.top, 20)
                    }
                }
            }
            .navigationTitle("Add New Task")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            animateForm = false
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            dismiss()
                        }
                    }
                    .foregroundStyle(.primary)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveTask()
                    }
                    .disabled(!isFormValid)
                    .foregroundStyle(isFormValid ? .blue : .secondary)
                    .scaleEffect(saveButtonScale)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: saveButtonScale)
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.8)) {
                animateForm = true
                animateBackground = true
            }
            
            // Focus on title field after a short delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                titleFocus = true
            }
        }
        .alert("Task Created! 🎉", isPresented: $showSaveSuccess) {
            Button("OK") {
                dismiss()
            }
        } message: {
            Text("Your task '\(title)' has been successfully added.")
        }
    }
    
    // MARK: - Header Section
    @ViewBuilder
    private func HeaderSection() -> some View {
        VStack(spacing: 16) {
            // Animated task icon
            ZStack {
                Circle()
                    .fill(.ultraThinMaterial)
                    .frame(width: 80, height: 80)
                    .overlay(
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [.blue, .purple],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 2
                            )
                    )
                    .shadow(color: .blue.opacity(0.3), radius: 15, x: 0, y: 5)
                
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(.blue)
                    .scaleEffect(animateBackground ? 1.1 : 1.0)
                    .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: animateBackground)
            }
            
            VStack(spacing: 4) {
                Text("Create New Task")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)
                
                Text("Stay organized and productive")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    // MARK: - Action Buttons Section
    @ViewBuilder
    private func ActionButtonsSection() -> some View {
        VStack(spacing: 16) {
            // Primary save button
            Button(action: saveTask) {
                HStack(spacing: 12) {
                    Image(systemName: showSaveSuccess ? "checkmark.circle.fill" : "plus.circle.fill")
                        .font(.title3)
                        .scaleEffect(showSaveSuccess ? 1.2 : 1.0)
                        .animation(.spring(response: 0.4, dampingFraction: 0.6), value: showSaveSuccess)
                    
                    Text(showSaveSuccess ? "Task Created!" : "Create Task")
                        .font(.headline)
                        .fontWeight(.semibold)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            LinearGradient(
                                colors: isFormValid ? [.blue, .purple] : [.gray.opacity(0.3), .gray.opacity(0.2)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .shadow(
                            color: isFormValid ? .blue.opacity(0.4) : .clear,
                            radius: isFormValid ? 15 : 0,
                            x: 0,
                            y: 5
                        )
                )
            }
            .disabled(!isFormValid || showSaveSuccess)
            .scaleEffect(saveButtonScale)
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: isFormValid)
            .onTapGesture {
                withAnimation(.spring(response: 0.2, dampingFraction: 0.5)) {
                    saveButtonScale = 0.95
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        saveButtonScale = 1.0
                    }
                }
            }
            
            // Secondary cancel button
            Button("Cancel") {
                let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                impactFeedback.impactOccurred()
                
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    animateForm = false
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    dismiss()
                }
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .frame(height: 44)
        }
    }
    
    // MARK: - Save Task Function
    private func saveTask() {
        guard isFormValid else { return }
        
        // Haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        
        // Success animation
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            showSaveSuccess = true
            saveButtonScale = 1.1
        }
        
        // Generate success particles
        generateSuccessParticles()
        
        // Save task via ViewModel (SRP)
        viewModel.save(title: title, detail: detail, context: context)
        
        // Reset and dismiss
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                animateForm = false
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                dismiss()
            }
        }
    }
    
    // MARK: - Success Particles
    private func generateSuccessParticles() {
        particles = (0..<15).map { i in
            let angle = Double(i) * (360.0 / 15.0) * .pi / 180.0
            return SaveParticle(
                id: i,
                x: UIScreen.main.bounds.width / 2 + cos(angle) * 50,
                y: UIScreen.main.bounds.height / 2 + sin(angle) * 50,
                size: Double.random(in: 4...8),
                opacity: 1.0,
                scale: 1.0
            )
        }
        
        withAnimation(.easeOut(duration: 1.0)) {
            particles = particles.map { particle in
                var newParticle = particle
                newParticle.opacity = 0
                newParticle.scale = 2.0
                newParticle.x += cos(Double(particle.id) * 0.5) * 100
                newParticle.y += sin(Double(particle.id) * 0.5) * 100
                return newParticle
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            particles.removeAll()
        }
    }
}

// MARK: - Animated Text Field
struct AnimatedTextField: View {
    let title: String
    @Binding var text: String
    let icon: String
    let focused: Bool
    var isMultiline: Bool = false
    let onFocusChange: (Bool) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Field label with icon
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundStyle(focused ? .blue : .secondary)
                    .scaleEffect(focused ? 1.1 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: focused)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(focused ? .blue : .secondary)
            }
            
            // Text field
            Group {
                if isMultiline {
                    TextField(title, text: $text, axis: .vertical)
                        .lineLimit(3...6)
                } else {
                    TextField(title, text: $text)
                }
            }
            .textFieldStyle(.plain)
            .font(.body)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                focused ?
                                LinearGradient(
                                    colors: [.blue, .purple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ) :
                                LinearGradient(
                                    colors: [.clear],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: focused ? 2 : 1
                            )
                    )
            )
            .shadow(
                color: focused ? .blue.opacity(0.2) : .clear,
                radius: focused ? 10 : 0,
                x: 0,
                y: focused ? 5 : 0
            )
            .scaleEffect(focused ? 1.02 : 1.0)
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: focused)
            .onTapGesture {
                onFocusChange(true)
            }
        }
    }
}

// MARK: - Animated Background
struct AnimatedFormBackground: View {
    @State private var animateGradient = false
    
    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        .blue.opacity(0.3),
                        .purple.opacity(0.2),
                        .pink.opacity(0.1)
                    ],
                    startPoint: animateGradient ? .topLeading : .bottomTrailing,
                    endPoint: animateGradient ? .bottomTrailing : .topLeading
                )
            )
            .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: animateGradient)
            .onAppear {
                animateGradient = true
            }
    }
}

// MARK: - Particle Background
struct ParticleBackgroundView: View {
    @State private var particles: [BackgroundParticle] = []
    
    var body: some View {
        ZStack {
            ForEach(particles, id: \.id) { particle in
                Circle()
                    .fill(.white.opacity(0.1))
                    .frame(width: particle.size, height: particle.size)
                    .position(x: particle.x, y: particle.y)
            }
        }
        .onAppear {
            generateBackgroundParticles()
        }
    }
    
    private func generateBackgroundParticles() {
        particles = (0..<8).map { i in
            BackgroundParticle(
                id: i,
                x: Double.random(in: 0...UIScreen.main.bounds.width),
                y: Double.random(in: 0...UIScreen.main.bounds.height),
                size: Double.random(in: 20...40)
            )
        }
    }
}

// MARK: - Data Models
struct SaveParticle {
    let id: Int
    var x: Double
    var y: Double
    let size: Double
    var opacity: Double
    var scale: Double
}

struct BackgroundParticle {
    let id: Int
    let x: Double
    let y: Double
    let size: Double
}

#Preview {
    AddTaskView()
}
