//
//  PathSplitterGameView.swift
//  DF760
//

import SwiftUI

struct PathSplitterGameView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var progressStore: ProgressStore
    
    let difficulty: Difficulty
    let levelId: Int
    
    @State private var level: PathSplitterLevel?
    @State private var gamePhase: GamePhase = .showPattern
    @State private var currentGateIndex: Int = 0
    @State private var playerChoices: [PathDirection] = []
    @State private var correctChoices: Int = 0
    @State private var mistakes: Int = 0
    @State private var glowPosition: CGFloat = 0
    @State private var glowX: CGFloat = 0.5
    @State private var showResult = false
    @State private var gameWon = false
    @State private var patternOpacity: Double = 1.0
    @State private var fallTimer: Timer?
    
    enum GamePhase: Equatable {
        case showPattern
        case playing
        case finished
        
        nonisolated static func == (lhs: GamePhase, rhs: GamePhase) -> Bool {
            switch (lhs, rhs) {
            case (.showPattern, .showPattern), (.playing, .playing), (.finished, .finished):
                return true
            default:
                return false
            }
        }
    }
    
    private var levels: [PathSplitterLevel] {
        LevelDefinitions.pathSplitterLevels(for: difficulty)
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
                        StatPill(label: "Gate", value: "\(min(currentGateIndex + 1, level.gateCount))/\(level.gateCount)")
                        StatPill(label: "Correct", value: "\(correctChoices)")
                        StatPill(label: "Mistakes", value: "\(mistakes)")
                    }
                    .padding(.vertical, 12)
                    
                    if gamePhase == .showPattern {
                        // Pattern display
                        VStack(spacing: 24) {
                            Spacer()
                            
                            Text("Remember the pattern")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white.opacity(0.8))
                            
                            HStack(spacing: 12) {
                                ForEach(Array(level.pattern.enumerated()), id: \.offset) { index, direction in
                                    ZStack {
                                        Circle()
                                            .fill(Color("AccentYellow").opacity(0.2))
                                            .frame(width: 50, height: 50)
                                        
                                        Text(direction.symbol)
                                            .font(.system(size: 24, weight: .bold))
                                            .foregroundColor(Color("AccentYellow"))
                                    }
                                    .scaleEffect(patternOpacity)
                                }
                            }
                            .opacity(patternOpacity)
                            
                            Spacer()
                            
                            Text("Starting in 3...")
                                .font(.system(size: 16))
                                .foregroundColor(.white.opacity(0.5))
                                .padding(.bottom, 40)
                        }
                        .onAppear {
                            startPatternPhase()
                        }
                    } else {
                        // Game Area
                        GeometryReader { geo in
                            let fieldWidth = geo.size.width - 40
                            let fieldHeight = geo.size.height - 20
                            let gateHeight = fieldHeight / CGFloat(level.gateCount + 1)
                            
                            ZStack {
                                // Gates
                                ForEach(0..<level.gateCount, id: \.self) { gateIndex in
                                    let gateY = gateHeight * CGFloat(gateIndex + 1)
                                    let isCurrentGate = gateIndex == currentGateIndex
                                    let isPastGate = gateIndex < currentGateIndex
                                    let wasCorrect = gateIndex < playerChoices.count && playerChoices[gateIndex] == level.pattern[gateIndex]
                                    
                                    GateView(
                                        width: fieldWidth,
                                        isActive: isCurrentGate,
                                        isPast: isPastGate,
                                        wasCorrect: wasCorrect
                                    )
                                    .position(x: geo.size.width / 2, y: gateY)
                                }
                                
                                // Glow particle
                                Circle()
                                    .fill(
                                        RadialGradient(
                                            colors: [Color("AccentCyan"), Color("AccentCyan").opacity(0.3)],
                                            center: .center,
                                            startRadius: 0,
                                            endRadius: 15
                                        )
                                    )
                                    .frame(width: 30, height: 30)
                                    .shadow(color: Color("AccentCyan").opacity(0.8), radius: 10)
                                    .position(
                                        x: 20 + glowX * fieldWidth,
                                        y: 30 + glowPosition * (fieldHeight - 60)
                                    )
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.black.opacity(0.2))
                                    .padding(.horizontal, 20)
                            )
                            .gesture(
                                DragGesture(minimumDistance: 20)
                                    .onEnded { value in
                                        handleSwipe(value.translation.width)
                                    }
                            )
                        }
                        
                        // Swipe hint
                        HStack(spacing: 40) {
                            VStack {
                                Image(systemName: "arrow.left.circle.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(Color("AccentCyan").opacity(0.5))
                                Text("Swipe Left")
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.4))
                            }
                            
                            VStack {
                                Image(systemName: "arrow.right.circle.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(Color("AccentCyan").opacity(0.5))
                                Text("Swipe Right")
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.4))
                            }
                        }
                        .padding(.bottom, 30)
                    }
                }
            }
            
            if showResult {
                ResultOverlay(
                    title: gameWon ? "Level Cleared" : "Try Again",
                    subtitle: gameWon ? "Perfect path!" : "Study the pattern",
                    shardsEarned: gameWon ? shardsForLevel() : 0,
                    stats: [
                        ("Correct Steps", "\(correctChoices)"),
                        ("Mistakes", "\(mistakes)"),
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
        }
        .onDisappear {
            stopGame()
        }
    }
    
    private var accuracy: Double {
        guard let level = level else { return 0 }
        return Double(correctChoices) / Double(level.gateCount)
    }
    
    private func setupLevel() {
        level = levels.first { $0.id == levelId }
        gamePhase = .showPattern
        currentGateIndex = 0
        playerChoices = []
        correctChoices = 0
        mistakes = 0
        glowPosition = 0
        glowX = 0.5
        showResult = false
        gameWon = false
        patternOpacity = 1.0
    }
    
    private func startPatternPhase() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            withAnimation(.easeOut(duration: 0.5)) {
                patternOpacity = 0
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                gamePhase = .playing
                startFalling()
            }
        }
    }
    
    private func startFalling() {
        guard let level = level else { return }
        
        let interval = 0.016
        let speed = 0.3 / level.fallSpeed
        
        fallTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in
            guard gamePhase == .playing else { return }
            
            glowPosition += CGFloat(speed * interval)
            
            // Check if reached a gate
            let gateThreshold = CGFloat(currentGateIndex + 1) / CGFloat(level.gateCount + 1)
            
            if glowPosition >= gateThreshold && currentGateIndex < level.gateCount {
                // Need player input - pause until they swipe
                fallTimer?.invalidate()
            }
            
            if glowPosition >= 1.0 {
                finishGame()
            }
        }
    }
    
    private func handleSwipe(_ translation: CGFloat) {
        guard gamePhase == .playing, let level = level, currentGateIndex < level.gateCount else { return }
        
        let direction: PathDirection = translation < 0 ? .left : .right
        playerChoices.append(direction)
        
        let correctDirection = level.pattern[currentGateIndex]
        
        if direction == correctDirection {
            correctChoices += 1
            withAnimation(.easeInOut(duration: 0.2)) {
                glowX = direction == .left ? 0.3 : 0.7
            }
        } else {
            mistakes += 1
            withAnimation(.easeInOut(duration: 0.2)) {
                glowX = direction == .left ? 0.3 : 0.7
            }
        }
        
        currentGateIndex += 1
        
        if currentGateIndex >= level.gateCount {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                finishGame()
            }
        } else {
            // Continue falling
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.easeInOut(duration: 0.15)) {
                    glowX = 0.5
                }
                startFalling()
            }
        }
    }
    
    private func finishGame() {
        stopGame()
        gamePhase = .finished
        
        guard let level = level else { return }
        
        if correctChoices == level.gateCount {
            gameWon = true
            progressStore.completeLevel(game: .pathSplitter, difficulty: difficulty, level: levelId, shards: shardsForLevel())
            progressStore.updatePathAccuracy(accuracy)
        } else {
            gameWon = false
        }
        
        showResult = true
    }
    
    private func stopGame() {
        fallTimer?.invalidate()
        fallTimer = nil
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
    }
    
    private func goToNextLevel() {
        if levelId < 10 {
            let nextLevel = levels.first { $0.id == levelId + 1 }
            level = nextLevel
            gamePhase = .showPattern
            currentGateIndex = 0
            playerChoices = []
            correctChoices = 0
            mistakes = 0
            glowPosition = 0
            glowX = 0.5
            showResult = false
            gameWon = false
            patternOpacity = 1.0
        }
    }
}

struct GateView: View {
    let width: CGFloat
    let isActive: Bool
    let isPast: Bool
    let wasCorrect: Bool
    
    var body: some View {
        HStack(spacing: 0) {
            // Left path
            Rectangle()
                .fill(gateColor.opacity(0.3))
                .frame(width: width * 0.4, height: 8)
                .overlay(
                    Rectangle()
                        .stroke(gateColor, lineWidth: 2)
                )
            
            // Center gap
            Spacer()
                .frame(width: width * 0.2)
            
            // Right path
            Rectangle()
                .fill(gateColor.opacity(0.3))
                .frame(width: width * 0.4, height: 8)
                .overlay(
                    Rectangle()
                        .stroke(gateColor, lineWidth: 2)
                )
        }
        .frame(width: width)
    }
    
    private var gateColor: Color {
        if isPast {
            return wasCorrect ? Color("AccentYellow") : Color("AccentMagenta")
        }
        return isActive ? Color("AccentCyan") : Color.white.opacity(0.3)
    }
}

