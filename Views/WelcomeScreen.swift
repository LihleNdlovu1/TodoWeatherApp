//
//  WelcomeScreen.swift
//  TodoWeatherApp
//
//  Onboarding/Welcome screen with 3-page carousel
//

import SwiftUI

struct WelcomeScreen: View {
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome = false
    @State private var currentPage = 0
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Page Carousel
                TabView(selection: $currentPage) {
                    WelcomePage(
                        icon: "checkmark.circle.fill",
                        title: "Welcome to PersonaPulse",
                        description: "Your personal productivity companion that helps you manage tasks and stay organized",
                        color: Color(red: 0.8, green: 0.9, blue: 0.4)
                    )
                    .tag(0)
                    
                    WelcomePage(
                        icon: "list.bullet.clipboard.fill",
                        title: "Smart Task Management",
                        description: "Create tasks with priorities, categories, due dates, and reminders. Never miss a deadline again",
                        color: .blue
                    )
                    .tag(1)
                    
                    WelcomePage(
                        icon: "chart.bar.fill",
                        title: "Track Your Progress",
                        description: "Get insights into your productivity with detailed analytics and completion statistics",
                        color: .orange
                    )
                    .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Page Indicators
                HStack(spacing: 8) {
                    ForEach(0..<3) { index in
                        Circle()
                            .fill(currentPage == index ? Color(red: 0.8, green: 0.9, blue: 0.4) : Color.gray)
                            .frame(width: 8, height: 8)
                            .animation(.spring(), value: currentPage)
                    }
                }
                .padding(.bottom, 30)
                
                // Navigation Buttons
                HStack(spacing: 16) {
                    if currentPage > 0 {
                        Button(action: { withAnimation { currentPage -= 1 } }) {
                            Text("Back")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(white: 0.2))
                                .cornerRadius(16)
                        }
                    }
                    
                    Button(action: {
                        if currentPage < 2 {
                            withAnimation { currentPage += 1 }
                        } else {
                            hasSeenWelcome = true
                        }
                    }) {
                        Text(currentPage == 2 ? "Get Started" : "Next")
                            .font(.headline)
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(red: 0.8, green: 0.9, blue: 0.4))
                            .cornerRadius(16)
                    }
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 40)
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct WelcomePage: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Icon
            Image(systemName: icon)
                .font(.system(size: 100))
                .foregroundColor(color)
                .shadow(color: color.opacity(0.5), radius: 20)
            
            // Title
            Text(title)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            
            // Description
            Text(description)
                .font(.system(size: 18))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .lineSpacing(8)
            
            Spacer()
        }
    }
}

#Preview {
    WelcomeScreen()
}
