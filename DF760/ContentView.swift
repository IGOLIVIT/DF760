//
//  ContentView.swift
//  DF760
//

import SwiftUI

struct ContentView: View {
    @StateObject private var progressStore = ProgressStore.shared
    
    var body: some View {
        Group {
            if !progressStore.hasSeenOnboarding {
                OnboardingView(hasSeenOnboarding: $progressStore.hasSeenOnboarding)
                    .environmentObject(progressStore)
            } else {
                MainTabView()
                    .environmentObject(progressStore)
            }
        }
    }
}

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack {
            Color("AppBackgroundDeep")
                .ignoresSafeArea()
            
            TabView(selection: $selectedTab) {
                PlayView()
                    .tabItem {
                        Image(systemName: "gamecontroller.fill")
                        Text("Play")
                    }
                    .tag(0)
                
                JourneyView()
                    .tabItem {
                        Image(systemName: "sparkles")
                        Text("Journey")
                    }
                    .tag(1)
                
                StatsView()
                    .tabItem {
                        Image(systemName: "chart.bar.fill")
                        Text("Stats")
                    }
                    .tag(2)
            }
            .tint(Color("AccentCyan"))
        }
    }
}

#Preview {
    ContentView()
}
