//
//  PrecisionDropGameView.swift
//  DF760
//

import SwiftUI

struct PrecisionDropGameView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var progressStore: ProgressStore
    
    let difficulty: Difficulty
    let levelId: Int
    
    @State private var level: PrecisionDropLevel?
    @State private var attemptsRemaining: Int = 0
    @State private var hits: Int = 0
    @State private var misses: Int = 0
    @State private var showResult = false
    @State private var gameWon = false
    @State private var bestStreak: Int = 0
    @State private var currentStreak: Int = 0
    
    // Particle physics state
    @State private var particleX: CGFloat = 0
    @State private var particleY: CGFloat = 0
    @State private var velocityX: CGFloat = 0
    @State private var velocityY: CGFloat = 0
    @State private var isParticleVisible = false
    @State private var isAnimating = false
    @State private var lastHitResult: Bool? = nil
    @State private var displayLink: Timer?
    
    // Field dimensions (stored for physics calculations)
    @State private var fieldWidth: CGFloat = 300
    @State private var fieldHeight: CGFloat = 400
    
    private var levels: [PrecisionDropLevel] {
        LevelDefinitions.precisionDropLevels(for: difficulty)
    }
    
    var body: some View {
        ZStack {
            Color("AppBackgroundDeep")
                .ignoresSafeArea()
            
            if let level = level {
                VStack(spacing: 0) {
                    GameTopBar(
                        difficulty: difficulty,
                        level: levelId,
                        shards: progressStore.totalGlowShards,
                        onBack: {
                            stopAnimation()
                            dismiss()
                        }
                    )
                    
                    // Game Status
                    HStack(spacing: 16) {
                        StatPill(label: "Drops", value: "\(attemptsRemaining)")
                        StatPill(label: "Hits", value: "\(hits)/\(level.requiredHits)")
                        StatPill(label: "Streak", value: "\(currentStreak)")
                    }
                    .padding(.vertical, 12)
                    
                    // Last result indicator
                    if let result = lastHitResult {
                        Text(result ? "HIT!" : "MISS")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(result ? Color("AccentYellow") : Color("AccentMagenta"))
                            .padding(.bottom, 8)
                            .transition(.scale.combined(with: .opacity))
                    }
                    
                    // Game Area
                    GeometryReader { geo in
                        let fw = min(geo.size.width - 32, 340)
                        let fh = min(geo.size.height - 16, 420)
                        
                        ZStack {
                            // Background
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.black.opacity(0.3))
                            
                            // Peg Field
                            PegFieldView(
                                level: level,
                                width: fw,
                                height: fh
                            )
                            
                            // Particle with glow trail
                            if isParticleVisible {
                                // Trail effect
                                Circle()
                                    .fill(Color("AccentCyan").opacity(0.2))
                                    .frame(width: 32, height: 32)
                                    .blur(radius: 8)
                                    .position(x: particleX, y: particleY)
                                
                                // Main particle
                                Circle()
                                    .fill(
                                        RadialGradient(
                                            colors: [
                                                Color.white,
                                                Color("AccentCyan"),
                                                Color("AccentCyan").opacity(0.5)
                                            ],
                                            center: .center,
                                            startRadius: 0,
                                            endRadius: 14
                                        )
                                    )
                                    .frame(width: 28, height: 28)
                                    .shadow(color: Color("AccentCyan"), radius: 12)
                                    .position(x: particleX, y: particleY)
                            }
                            
                            // Tap instruction
                            if !isAnimating && attemptsRemaining > 0 && !isParticleVisible {
                                VStack(spacing: 8) {
                                    Image(systemName: "hand.tap.fill")
                                        .font(.system(size: 36))
                                        .foregroundColor(.white.opacity(0.3))
                                    Text("Tap to drop")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.white.opacity(0.3))
                                }
                            }
                        }
                        .frame(width: fw, height: fh)
                        .position(x: geo.size.width / 2, y: geo.size.height / 2)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if !isAnimating && attemptsRemaining > 0 {
                                fieldWidth = fw
                                fieldHeight = fh
                                dropParticle(level: level)
                            }
                        }
                    }
                    
                    Spacer(minLength: 20)
                }
            }
            
            if showResult {
                ResultOverlay(
                    title: gameWon ? "Level Cleared" : "Try Again",
                    subtitle: gameWon ? "Great precision!" : "Keep practicing",
                    shardsEarned: gameWon ? shardsForLevel() : 0,
                    stats: [
                        ("Hits", "\(hits)"),
                        ("Misses", "\(misses)"),
                        ("Best Streak", "\(bestStreak)"),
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
            stopAnimation()
        }
    }
    
    private var accuracy: Double {
        let total = hits + misses
        return total > 0 ? Double(hits) / Double(total) : 0
    }
    
    private func setupLevel() {
        level = levels.first { $0.id == levelId }
        attemptsRemaining = level?.attempts ?? 0
        hits = 0
        misses = 0
        currentStreak = 0
        bestStreak = 0
        isParticleVisible = false
        isAnimating = false
        showResult = false
        gameWon = false
        lastHitResult = nil
    }
    
    private func stopAnimation() {
        displayLink?.invalidate()
        displayLink = nil
    }
    
    private func dropParticle(level: PrecisionDropLevel) {
        guard !isAnimating else { return }
        
        isAnimating = true
        attemptsRemaining -= 1
        lastHitResult = nil
        
        // Start position - top center
        particleX = fieldWidth / 2
        particleY = 20
        
        // Initial velocity - slight random horizontal, no vertical
        velocityX = CGFloat.random(in: -0.5...0.5)
        velocityY = 0
        
        isParticleVisible = true
        
        // Physics constants
        let gravity: CGFloat = 0.35
        let friction: CGFloat = 0.98
        let bounceDamping: CGFloat = 0.6
        let pegRadius: CGFloat = 8
        let particleRadius: CGFloat = 14
        
        // Peg positions
        let pegSpacingX = fieldWidth / CGFloat(level.columns + 1)
        let pegSpacingY = (fieldHeight - 100) / CGFloat(level.rows + 1)
        
        var pegPositions: [(x: CGFloat, y: CGFloat)] = []
        for row in 0..<level.rows {
            for col in 0..<level.columns {
                let pegIndex = row * level.columns + col
                if !level.blockedPegs.contains(pegIndex) {
                    pegPositions.append((
                        x: pegSpacingX + CGFloat(col) * pegSpacingX,
                        y: 50 + CGFloat(row) * pegSpacingY
                    ))
                }
            }
        }
        
        let bottomY = fieldHeight - 50
        
        // Physics simulation loop
        displayLink = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { timer in
            // Apply gravity
            velocityY += gravity
            
            // Apply friction
            velocityX *= friction
            
            // Update position
            particleX += velocityX
            particleY += velocityY
            
            // Wall collisions
            let margin: CGFloat = 20
            if particleX < margin {
                particleX = margin
                velocityX = abs(velocityX) * bounceDamping
            } else if particleX > fieldWidth - margin {
                particleX = fieldWidth - margin
                velocityX = -abs(velocityX) * bounceDamping
            }
            
            // Peg collisions
            for peg in pegPositions {
                let dx = particleX - peg.x
                let dy = particleY - peg.y
                let distance = sqrt(dx * dx + dy * dy)
                let minDistance = pegRadius + particleRadius
                
                if distance < minDistance && distance > 0 {
                    // Collision detected - bounce off peg
                    let normalX = dx / distance
                    let normalY = dy / distance
                    
                    // Move particle outside peg
                    particleX = peg.x + normalX * minDistance
                    particleY = peg.y + normalY * minDistance
                    
                    // Reflect velocity
                    let dotProduct = velocityX * normalX + velocityY * normalY
                    velocityX = (velocityX - 2 * dotProduct * normalX) * bounceDamping
                    velocityY = (velocityY - 2 * dotProduct * normalY) * bounceDamping
                    
                    // Add some randomness to make it more interesting
                    velocityX += CGFloat.random(in: -1...1)
                }
            }
            
            // Check if reached bottom
            if particleY >= bottomY {
                timer.invalidate()
                displayLink = nil
                
                // Determine landing slot
                let slotWidth = fieldWidth / CGFloat(level.columns)
                var landingSlot = Int(particleX / slotWidth)
                landingSlot = max(0, min(level.columns - 1, landingSlot))
                
                let isHit = level.targetSlots.contains(landingSlot)
                
                withAnimation(.easeOut(duration: 0.2)) {
                    lastHitResult = isHit
                }
                
                if isHit {
                    hits += 1
                    currentStreak += 1
                    bestStreak = max(bestStreak, currentStreak)
                } else {
                    misses += 1
                    currentStreak = 0
                }
                
                // Hide particle after delay
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    isParticleVisible = false
                    isAnimating = false
                    checkGameEnd()
                }
            }
        }
    }
    
    private func checkGameEnd() {
        guard let level = level else { return }
        
        if hits >= level.requiredHits {
            gameWon = true
            showResult = true
            progressStore.completeLevel(game: .precisionDrop, difficulty: difficulty, level: levelId, shards: shardsForLevel())
            progressStore.updatePrecisionAccuracy(accuracy)
        } else if attemptsRemaining == 0 {
            gameWon = false
            showResult = true
        }
    }
    
    private func shardsForLevel() -> Int {
        switch difficulty {
        case .calm: return 5 + levelId
        case .sharp: return 10 + levelId * 2
        case .intense: return 20 + levelId * 3
        }
    }
    
    private func resetGame() {
        stopAnimation()
        setupLevel()
    }
    
    private func goToNextLevel() {
        stopAnimation()
        if levelId < 10 {
            let nextLevel = levels.first { $0.id == levelId + 1 }
            level = nextLevel
            attemptsRemaining = nextLevel?.attempts ?? 0
            hits = 0
            misses = 0
            currentStreak = 0
            bestStreak = 0
            isParticleVisible = false
            isAnimating = false
            showResult = false
            gameWon = false
            lastHitResult = nil
        }
    }
}

struct PegFieldView: View {
    let level: PrecisionDropLevel
    let width: CGFloat
    let height: CGFloat
    
    var body: some View {
        let pegSpacingX = width / CGFloat(level.columns + 1)
        let pegSpacingY = (height - 100) / CGFloat(level.rows + 1)
        let slotWidth = width / CGFloat(level.columns)
        
        ZStack {
            // Pegs
            ForEach(0..<level.rows, id: \.self) { row in
                ForEach(0..<level.columns, id: \.self) { col in
                    let pegIndex = row * level.columns + col
                    let isBlocked = level.blockedPegs.contains(pegIndex)
                    
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: isBlocked ? 
                                    [Color("AccentMagenta"), Color("AccentMagenta").opacity(0.5)] :
                                    [Color("AccentCyan").opacity(0.8), Color("AccentCyan").opacity(0.3)],
                                center: .center,
                                startRadius: 0,
                                endRadius: 6
                            )
                        )
                        .frame(width: 14, height: 14)
                        .shadow(color: isBlocked ? Color("AccentMagenta").opacity(0.5) : Color("AccentCyan").opacity(0.5), radius: 4)
                        .position(
                            x: pegSpacingX + CGFloat(col) * pegSpacingX,
                            y: 50 + CGFloat(row) * pegSpacingY
                        )
                }
            }
            
            // Target slots at bottom
            ForEach(0..<level.columns, id: \.self) { slot in
                let isTarget = level.targetSlots.contains(slot)
                
                RoundedRectangle(cornerRadius: 8)
                    .fill(isTarget ? Color("AccentYellow").opacity(0.5) : Color.white.opacity(0.08))
                    .frame(width: slotWidth - 6, height: 40)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(isTarget ? Color("AccentYellow") : Color.white.opacity(0.15), lineWidth: isTarget ? 2 : 1)
                    )
                    .shadow(color: isTarget ? Color("AccentYellow").opacity(0.3) : Color.clear, radius: 8)
                    .position(
                        x: slotWidth / 2 + CGFloat(slot) * slotWidth,
                        y: height - 30
                    )
            }
        }
    }
}

struct StatPill: View {
    let label: String
    let value: String
    
    var body: some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.5))
            Text(value)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .background(
            Capsule().fill(Color.white.opacity(0.1))
        )
    }
}
