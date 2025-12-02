//
//  PathSplitterDetailView.swift
//  DF760
//

import SwiftUI

struct PathSplitterDetailView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var progressStore: ProgressStore
    
    @State private var selectedDifficulty: Difficulty = .calm
    @State private var selectedLevel: Int = 1
    
    private var levels: [PathSplitterLevel] {
        LevelDefinitions.pathSplitterLevels(for: selectedDifficulty)
    }
    
    private var completedLevels: Set<Int> {
        var set = Set<Int>()
        for level in levels {
            if progressStore.isLevelCompleted(game: .pathSplitter, difficulty: selectedDifficulty, level: level.id) {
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
                        
                        Text("Path Splitter")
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
                                            colors: [Color("AccentYellow").opacity(0.4), Color("AccentCyan").opacity(0.2)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 60, height: 60)
                                
                                Image(systemName: "arrow.triangle.branch")
                                    .font(.system(size: 26))
                                    .foregroundColor(Color("AccentYellow"))
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("How to Play")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                
                                Text("Follow the pattern through gates")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.6))
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 10) {
                            RuleRow(number: 1, text: "Study the arrow pattern shown before each level")
                            RuleRow(number: 2, text: "Swipe left or right to steer the falling glow")
                            RuleRow(number: 3, text: "Match each gate with the correct direction")
                            RuleRow(number: 4, text: "Complete the full sequence to clear the level")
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
                        PathLevelInfoCard(level: level, completed: completedLevels.contains(level.id))
                            .padding(.horizontal, 20)
                    }
                    
                    // Start Button
                    NavigationLink(destination: PathSplitterGameView(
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

struct PathLevelInfoCard: View {
    let level: PathSplitterLevel
    let completed: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Level \(level.id)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                
                if completed {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(Color("AccentYellow"))
                }
                
                Spacer()
                
                HStack(spacing: 16) {
                    InfoPill(icon: "arrow.triangle.branch", text: "\(level.gateCount) gates")
                    InfoPill(icon: "speedometer", text: speedLabel)
                }
            }
            
            // Pattern preview
            HStack(spacing: 8) {
                Text("Pattern:")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.5))
                
                HStack(spacing: 4) {
                    ForEach(Array(level.pattern.enumerated()), id: \.offset) { _, direction in
                        Text(direction.symbol)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Color("AccentYellow"))
                    }
                }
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
    
    private var speedLabel: String {
        if level.fallSpeed >= 1.3 { return "Slow" }
        if level.fallSpeed >= 0.9 { return "Medium" }
        if level.fallSpeed >= 0.6 { return "Fast" }
        return "Intense"
    }
}

