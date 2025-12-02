//
//  RhythmCascadesGameView.swift
//  DF760
//

import SwiftUI

struct RhythmCascadesGameView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var progressStore: ProgressStore
    
    let difficulty: Difficulty
    let levelId: Int
    
    @State private var level: RhythmCascadesLevel?
    @State private var pulsePosition: CGFloat = 0
    @State private var movingDown = true
    @State private var hits: Int = 0
    @State private var misses: Int = 0
    @State private var currentStreak: Int = 0
    @State private var longestStreak: Int = 0
    @State private var pulsesRemaining: Int = 0
    @State private var showResult = false
    @State private var gameWon = false
    @State private var isPlaying = false
    @State private var lastTapTime: Date = Date()
    @State private var showHitFeedback = false
    @State private var showMissFeedback = false
    @State private var pulseTimer: Timer?
    
    private var levels: [RhythmCascadesLevel] {
        LevelDefinitions.rhythmCascadesLevels(for: difficulty)
    }
    
    var body: some View {
        ZStack {
            AnimatedBackground()
            
            if let level = level {
                VStack(spacing: 0) {
                    GameTopBar(
                        difficulty: difficulty,
                        level: levelId,
                        shards: progressStore.totalGlowShards,
                        onBack: {
                            stopGame()
                            dismiss()
                        }
                    )
                    
                    // Game Status
                    HStack(spacing: 20) {
                        StatPill(label: "Pulses", value: "\(pulsesRemaining)")
                        StatPill(label: "Hits", value: "\(hits)/\(level.requiredHits)")
                        StatPill(label: "Streak", value: "\(currentStreak)")
                    }
                    .padding(.vertical, 12)
                    
                    // Game Area
                    GeometryReader { geo in
                        let laneWidth: CGFloat = 80
                        let laneHeight = geo.size.height - 100
                        
                        ZStack {
                            // Lane background
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.black.opacity(0.3))
                                .frame(width: laneWidth, height: laneHeight)
                            
                            // Hit zones
                            ForEach(Array(level.hitZonePositions.enumerated()), id: \.offset) { index, position in
                                let zoneY = laneHeight * CGFloat(position)
                                
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color("AccentCyan").opacity(0.25))
                                    .frame(width: laneWidth - 10, height: 50)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(Color("AccentCyan").opacity(0.6), lineWidth: 2)
                                    )
                                    .position(x: geo.size.width / 2, y: 50 + zoneY)
                            }
                            
                            // Pulse
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [Color("AccentMagenta"), Color("AccentMagenta").opacity(0.3)],
                                        center: .center,
                                        startRadius: 0,
                                        endRadius: 20
                                    )
                                )
                                .frame(width: 40, height: 40)
                                .shadow(color: Color("AccentMagenta").opacity(0.8), radius: 12)
                                .position(x: geo.size.width / 2, y: 50 + pulsePosition * laneHeight)
                            
                            // Hit feedback
                            if showHitFeedback {
                                Circle()
                                    .stroke(Color("AccentYellow"), lineWidth: 4)
                                    .frame(width: 60, height: 60)
                                    .position(x: geo.size.width / 2, y: 50 + pulsePosition * laneHeight)
                                    .transition(.scale.combined(with: .opacity))
                            }
                            
                            // Miss feedback
                            if showMissFeedback {
                                Image(systemName: "xmark")
                                    .font(.system(size: 30, weight: .bold))
                                    .foregroundColor(Color("AccentMagenta"))
                                    .position(x: geo.size.width / 2, y: 50 + pulsePosition * laneHeight)
                                    .transition(.scale.combined(with: .opacity))
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    
                    // Tap Button
                    Button(action: handleTap) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color("AccentCyan"), Color("AccentCyan").opacity(0.7)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(width: 100, height: 100)
                                .shadow(color: Color("AccentCyan").opacity(0.5), radius: 15)
                            
                            Text("TAP")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(Color("AppBackgroundDeep"))
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
            
            if showResult {
                ResultOverlay(
                    title: gameWon ? "Level Cleared" : "Try Again",
                    subtitle: gameWon ? "Perfect rhythm!" : "Keep the beat going",
                    shardsEarned: gameWon ? shardsForLevel() : 0,
                    stats: [
                        ("Hits", "\(hits)"),
                        ("Misses", "\(misses)"),
                        ("Longest Streak", "\(longestStreak)"),
                        ("Accuracy", "\(Int(accuracy * 100))%")
                    ],
                    showNextLevel: gameWon && levelId < 10,
                    onNextLevel: {
                        goToNextLevel()
                    },
                    onReplay: {
                        resetGame()
                    },
                    onBack: {
                        dismiss()
                    }
                )
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            setupLevel()
            startGame()
        }
        .onDisappear {
            stopGame()
        }
    }
    
    private var accuracy: Double {
        let total = hits + misses
        return total > 0 ? Double(hits) / Double(total) : 0
    }
    
    private func setupLevel() {
        level = levels.first { $0.id == levelId }
        pulsesRemaining = level?.totalPulses ?? 0
        hits = 0
        misses = 0
        currentStreak = 0
        longestStreak = 0
        pulsePosition = 0
        movingDown = true
        showResult = false
        gameWon = false
    }
    
    private func startGame() {
        guard let level = level else { return }
        isPlaying = true
        
        let interval = 0.016 // ~60fps
        let speed = 0.5 / level.pulseSpeed
        
        pulseTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in
            guard isPlaying else { return }
            
            if movingDown {
                pulsePosition += CGFloat(speed * interval)
                if pulsePosition >= 1.0 {
                    pulsePosition = 1.0
                    movingDown = false
                    completePulse()
                }
            } else {
                pulsePosition -= CGFloat(speed * interval)
                if pulsePosition <= 0 {
                    pulsePosition = 0
                    movingDown = true
                    completePulse()
                }
            }
        }
    }
    
    private func stopGame() {
        isPlaying = false
        pulseTimer?.invalidate()
        pulseTimer = nil
    }
    
    private func completePulse() {
        pulsesRemaining -= 1
        
        if pulsesRemaining <= 0 {
            checkGameEnd()
        }
    }
    
    private func handleTap() {
        guard isPlaying, let level = level else { return }
        
        // Check if pulse is in any hit zone
        let hitZoneSize: CGFloat = 0.08
        var isInZone = false
        
        for zonePosition in level.hitZonePositions {
            if abs(pulsePosition - CGFloat(zonePosition)) < hitZoneSize {
                isInZone = true
                break
            }
        }
        
        if isInZone {
            hits += 1
            currentStreak += 1
            longestStreak = max(longestStreak, currentStreak)
            
            withAnimation(.easeOut(duration: 0.2)) {
                showHitFeedback = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                showHitFeedback = false
            }
            
            if hits >= level.requiredHits {
                checkGameEnd()
            }
        } else {
            misses += 1
            currentStreak = 0
            
            withAnimation(.easeOut(duration: 0.2)) {
                showMissFeedback = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                showMissFeedback = false
            }
        }
    }
    
    private func checkGameEnd() {
        guard let level = level else { return }
        
        stopGame()
        
        if hits >= level.requiredHits {
            gameWon = true
            progressStore.completeLevel(game: .rhythmCascades, difficulty: difficulty, level: levelId, shards: shardsForLevel())
            progressStore.updateRhythmStreak(longestStreak)
        } else {
            gameWon = false
        }
        
        showResult = true
    }
    
    private func shardsForLevel() -> Int {
        switch difficulty {
        case .calm: return 5 + levelId
        case .sharp: return 10 + levelId * 2
        case .intense: return 20 + levelId * 3
        }
    }
    
    private func resetGame() {
        setupLevel()
        startGame()
    }
    
    private func goToNextLevel() {
        if levelId < 10 {
            let nextLevel = levels.first { $0.id == levelId + 1 }
            level = nextLevel
            pulsesRemaining = nextLevel?.totalPulses ?? 0
            hits = 0
            misses = 0
            currentStreak = 0
            longestStreak = 0
            pulsePosition = 0
            movingDown = true
            showResult = false
            gameWon = false
            startGame()
        }
    }
}

