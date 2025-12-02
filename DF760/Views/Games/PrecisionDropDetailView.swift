//
//  PrecisionDropDetailView.swift
//  DF760
//

import SwiftUI

struct PrecisionDropDetailView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var progressStore: ProgressStore
    
    @State private var selectedDifficulty: Difficulty = .calm
    @State private var selectedLevel: Int = 1
    
    private var levels: [PrecisionDropLevel] {
        LevelDefinitions.precisionDropLevels(for: selectedDifficulty)
    }
    
    private var completedLevels: Set<Int> {
        var set = Set<Int>()
        for level in levels {
            if progressStore.isLevelCompleted(game: .precisionDrop, difficulty: selectedDifficulty, level: level.id) {
                set.insert(level.id)
            }
        }
        return set
    }
    
    var body: some View {
        ZStack {
            AnimatedBackground()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 40, height: 40)
                                .background(Circle().fill(Color.white.opacity(0.1)))
                        }
                        
                        Spacer()
                        
                        Text("Precision Drop")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Color.clear.frame(width: 40, height: 40)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    
                    // Game Info Card
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color("AccentCyan").opacity(0.4), Color("AccentMagenta").opacity(0.2)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 60, height: 60)
                                
                                Image(systemName: "circle.grid.3x3.fill")
                                    .font(.system(size: 26))
                                    .foregroundColor(Color("AccentCyan"))
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("How to Play")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                
                                Text("Tap to release glowing particles")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.6))
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 10) {
                            RuleRow(number: 1, text: "Tap anywhere to drop a particle from the top")
                            RuleRow(number: 2, text: "The particle bounces through pegs as it falls")
                            RuleRow(number: 3, text: "Land in highlighted target slots to score")
                            RuleRow(number: 4, text: "Reach the required hits to clear the level")
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.white.opacity(0.05))
                    )
                    .padding(.horizontal, 20)
                    
                    // Difficulty Selector
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Difficulty")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white.opacity(0.8))
                        
                        DifficultySelector(selected: $selectedDifficulty)
                    }
                    .padding(.horizontal, 20)
                    .onChange(of: selectedDifficulty) { _ in
                        selectedLevel = 1
                    }
                    
                    // Level Selector
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Select Level")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white.opacity(0.8))
                        
                        LevelSelector(
                            levels: levels.map { $0.id },
                            selected: $selectedLevel,
                            completedLevels: completedLevels
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    // Level Info
                    if let level = levels.first(where: { $0.id == selectedLevel }) {
                        LevelInfoCard(level: level, completed: completedLevels.contains(level.id))
                            .padding(.horizontal, 20)
                    }
                    
                    // Start Button
                    NavigationLink(destination: PrecisionDropGameView(
                        difficulty: selectedDifficulty,
                        levelId: selectedLevel
                    )) {
                        Text("Start Level")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(Color("AppBackgroundDeep"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(
                                    colors: [Color("AccentCyan"), Color("AccentCyan").opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            )
                            .shadow(color: Color("AccentCyan").opacity(0.3), radius: 8)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

struct RuleRow: View {
    let number: Int
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(Color("AppBackgroundDeep"))
                .frame(width: 22, height: 22)
                .background(Circle().fill(Color("AccentCyan")))
            
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.7))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct LevelInfoCard: View {
    let level: PrecisionDropLevel
    let completed: Bool
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Level \(level.id)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                    
                    if completed {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(Color("AccentYellow"))
                    }
                }
                
                HStack(spacing: 16) {
                    InfoPill(icon: "square.grid.3x3", text: "\(level.columns)×\(level.rows)")
                    InfoPill(icon: "target", text: "\(level.targetSlots.count) targets")
                    InfoPill(icon: "arrow.down.circle", text: "\(level.attempts) drops")
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("Goal")
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.5))
                Text("\(level.requiredHits) hits")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color("AccentYellow"))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.04))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(completed ? Color("AccentYellow").opacity(0.3) : Color.clear, lineWidth: 1)
                )
        )
    }
}

struct InfoPill: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 10))
            Text(text)
                .font(.system(size: 11, weight: .medium))
        }
        .foregroundColor(.white.opacity(0.6))
    }
}

