//
//  StatsView.swift
//  DF760
//

import SwiftUI

struct StatsView: View {
    @EnvironmentObject var progressStore: ProgressStore
    @State private var showResetAlert = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                AnimatedBackground()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        Text("Statistics")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.top, 16)
                        
                        // Overall Stats
                        VStack(spacing: 16) {
                            OverallStatCard(
                                icon: "checkmark.circle.fill",
                                title: "Total Levels Completed",
                                value: "\(progressStore.totalCompletedLevels())",
                                color: Color("AccentCyan")
                            )
                            
                            OverallStatCard(
                                icon: "diamond.fill",
                                title: "Total Glow Shards",
                                value: "\(progressStore.totalGlowShards)",
                                color: Color("AccentYellow")
                            )
                        }
                        .padding(.horizontal, 20)
                        
                        // Per-Game Stats
                        VStack(spacing: 16) {
                            Text("Game Progress")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white.opacity(0.8))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 20)
                            
                            ForEach(GameType.allCases) { game in
                                GameStatCard(game: game, progressStore: progressStore)
                            }
                            .padding(.horizontal, 20)
                        }
                        
                        // Best Records
                        VStack(spacing: 16) {
                            Text("Best Records")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white.opacity(0.8))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 20)
                            
                            HStack(spacing: 12) {
                                RecordCard(
                                    title: "Longest Streak",
                                    value: "\(progressStore.longestRhythmStreak)",
                                    subtitle: "Rhythm Cascades",
                                    color: Color("AccentMagenta")
                                )
                                
                                RecordCard(
                                    title: "Best Accuracy",
                                    value: "\(Int(progressStore.bestPrecisionAccuracy * 100))%",
                                    subtitle: "Precision Drop",
                                    color: Color("AccentCyan")
                                )
                            }
                            .padding(.horizontal, 20)
                            
                            RecordCard(
                                title: "Path Accuracy",
                                value: "\(Int(progressStore.bestPathAccuracy * 100))%",
                                subtitle: "Path Splitter",
                                color: Color("AccentYellow")
                            )
                            .padding(.horizontal, 20)
                        }
                        
                        // Reset Button
                        Button(action: {
                            showResetAlert = true
                        }) {
                            HStack {
                                Image(systemName: "arrow.counterclockwise")
                                Text("Reset Progress")
                            }
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(Color("AccentMagenta"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color("AccentMagenta").opacity(0.4), lineWidth: 1)
                            )
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 100)
                    }
                }
            }
            .navigationBarHidden(true)
            .alert("Reset all progress?", isPresented: $showResetAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Confirm", role: .destructive) {
                    progressStore.resetAllProgress()
                }
            } message: {
                Text("This will reset all completed levels, Glow Shards, and statistics. This action cannot be undone.")
            }
        }
    }
}

struct OverallStatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.6))
                
                Text(value)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
            }
            
            Spacer()
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
        )
    }
}

struct GameStatCard: View {
    let game: GameType
    let progressStore: ProgressStore
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: game.icon)
                    .font(.system(size: 18))
                    .foregroundColor(Color("AccentCyan"))
                
                Text(game.rawValue)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Text("\(progressStore.completedLevelsForGame(game))/30")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
            }
            
            HStack(spacing: 12) {
                DifficultyProgress(
                    difficulty: .calm,
                    completed: progressStore.completedLevelsCount(game: game, difficulty: .calm)
                )
                
                DifficultyProgress(
                    difficulty: .sharp,
                    completed: progressStore.completedLevelsCount(game: game, difficulty: .sharp)
                )
                
                DifficultyProgress(
                    difficulty: .intense,
                    completed: progressStore.completedLevelsCount(game: game, difficulty: .intense)
                )
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.04))
        )
    }
}

struct DifficultyProgress: View {
    let difficulty: Difficulty
    let completed: Int
    
    var body: some View {
        VStack(spacing: 4) {
            Text(difficulty.rawValue)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(difficultyColor.opacity(0.8))
            
            Text("\(completed)/10")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(difficultyColor.opacity(0.1))
        )
    }
    
    private var difficultyColor: Color {
        switch difficulty {
        case .calm: return Color("AccentCyan")
        case .sharp: return Color("AccentYellow")
        case .intense: return Color("AccentMagenta")
        }
    }
}

struct RecordCard: View {
    let title: String
    let value: String
    let subtitle: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.5))
            
            Text(value)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(color)
            
            Text(subtitle)
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.4))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.04))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(color.opacity(0.2), lineWidth: 1)
                )
        )
    }
}

