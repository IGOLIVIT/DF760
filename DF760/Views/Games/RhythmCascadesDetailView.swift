//
//  RhythmCascadesDetailView.swift
//  DF760
//

import SwiftUI

struct RhythmCascadesDetailView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var progressStore: ProgressStore
    
    @State private var selectedDifficulty: Difficulty = .calm
    @State private var selectedLevel: Int = 1
    
    private var levels: [RhythmCascadesLevel] {
        LevelDefinitions.rhythmCascadesLevels(for: selectedDifficulty)
    }
    
    private var completedLevels: Set<Int> {
        var set = Set<Int>()
        for level in levels {
            if progressStore.isLevelCompleted(game: .rhythmCascades, difficulty: selectedDifficulty, level: level.id) {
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
                        
                        Text("Rhythm Cascades")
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
                                            colors: [Color("AccentMagenta").opacity(0.4), Color("AccentCyan").opacity(0.2)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 60, height: 60)
                                
                                Image(systemName: "waveform.path")
                                    .font(.system(size: 26))
                                    .foregroundColor(Color("AccentMagenta"))
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("How to Play")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                
                                Text("Tap in rhythm with the pulse")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.6))
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 10) {
                            RuleRow(number: 1, text: "Watch the glowing pulse move up and down")
                            RuleRow(number: 2, text: "Tap when the pulse enters a highlighted zone")
                            RuleRow(number: 3, text: "String hits together to grow your cascade streak")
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
                        RhythmLevelInfoCard(level: level, completed: completedLevels.contains(level.id))
                            .padding(.horizontal, 20)
                    }
                    
                    // Start Button
                    NavigationLink(destination: RhythmCascadesGameView(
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

struct RhythmLevelInfoCard: View {
    let level: RhythmCascadesLevel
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
                    InfoPill(icon: "speedometer", text: speedLabel)
                    InfoPill(icon: "circle.grid.2x1", text: "\(level.hitZoneCount) zones")
                    InfoPill(icon: "waveform", text: "\(level.totalPulses) pulses")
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
    
    private var speedLabel: String {
        if level.pulseSpeed >= 1.5 { return "Slow" }
        if level.pulseSpeed >= 1.0 { return "Medium" }
        if level.pulseSpeed >= 0.7 { return "Fast" }
        return "Intense"
    }
}

