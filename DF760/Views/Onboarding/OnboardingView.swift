//
//  OnboardingView.swift
//  DF760
//

import SwiftUI

struct OnboardingView: View {
    @Binding var hasSeenOnboarding: Bool
    @State private var currentPage = 0
    
    var body: some View {
        ZStack {
            AnimatedBackground()
            
            VStack(spacing: 0) {
                TabView(selection: $currentPage) {
                    OnboardingPage1()
                        .tag(0)
                    
                    OnboardingPage2()
                        .tag(1)
                    
                    OnboardingPage3(onStart: {
                        withAnimation {
                            hasSeenOnboarding = true
                        }
                    })
                        .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Page Indicator
                HStack(spacing: 10) {
                    ForEach(0..<3, id: \.self) { index in
                        Circle()
                            .fill(currentPage == index ? Color("AccentCyan") : Color.white.opacity(0.3))
                            .frame(width: 8, height: 8)
                            .scaleEffect(currentPage == index ? 1.2 : 1.0)
                            .animation(.easeInOut(duration: 0.2), value: currentPage)
                    }
                }
                .padding(.bottom, 20)
                
                // Navigation Buttons
                HStack(spacing: 16) {
                    if currentPage > 0 {
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                currentPage -= 1
                            }
                        }) {
                            Text("Back")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white.opacity(0.7))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                                )
                        }
                    }
                    
                    if currentPage < 2 {
                        AccentButton(title: "Next") {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                currentPage += 1
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
    }
}

// MARK: - Page 1
struct OnboardingPage1: View {
    @State private var particlesOffset: CGFloat = 0
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Animated particles panel
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.white.opacity(0.05))
                    .frame(height: 280)
                
                ParticlesFallingView()
                    .clipShape(RoundedRectangle(cornerRadius: 24))
            }
            .padding(.horizontal, 40)
            
            VStack(spacing: 16) {
                Text("Flow with gravity")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                Text("Guide glowing drops through shifting paths to sharpen your timing and precision.")
                    .font(.system(size: 17))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 32)
            
            Spacer()
            Spacer()
        }
    }
}

// MARK: - Particles Falling Animation
struct ParticlesFallingView: View {
    @State private var particles: [FallingParticle] = []
    
    var body: some View {
        TimelineView(.animation(minimumInterval: 0.05)) { timeline in
            Canvas { context, size in
                for particle in particles {
                    let rect = CGRect(
                        x: particle.x - particle.size / 2,
                        y: particle.y - particle.size / 2,
                        width: particle.size,
                        height: particle.size
                    )
                    
                    context.fill(
                        Circle().path(in: rect),
                        with: .color(particle.color.opacity(particle.opacity))
                    )
                }
            }
            .onChange(of: timeline.date) { _ in
                updateParticles()
            }
        }
        .onAppear {
            initializeParticles()
        }
    }
    
    private func initializeParticles() {
        particles = (0..<15).map { _ in
            FallingParticle(
                x: CGFloat.random(in: 20...280),
                y: CGFloat.random(in: -50...280),
                size: CGFloat.random(in: 6...14),
                speed: CGFloat.random(in: 1...3),
                color: [Color("AccentCyan"), Color("AccentYellow"), Color("AccentMagenta")].randomElement()!,
                opacity: Double.random(in: 0.4...0.9)
            )
        }
    }
    
    private func updateParticles() {
        for i in particles.indices {
            particles[i].y += particles[i].speed
            if particles[i].y > 300 {
                particles[i].y = -20
                particles[i].x = CGFloat.random(in: 20...280)
            }
        }
    }
}

struct FallingParticle {
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var speed: CGFloat
    var color: Color
    var opacity: Double
}

// MARK: - Page 2
struct OnboardingPage2: View {
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Mini-game cards
            VStack(spacing: 16) {
                ForEach(GameType.allCases) { game in
                    MiniGamePreviewCard(game: game)
                }
            }
            .padding(.horizontal, 32)
            
            VStack(spacing: 20) {
                VStack(spacing: 12) {
                    FeatureRow(icon: "music.note", text: "Pick your rhythm")
                    FeatureRow(icon: "flame", text: "Choose your challenge")
                    FeatureRow(icon: "arrow.up.forward", text: "Climb through levels")
                }
            }
            .padding(.horizontal, 32)
            
            Spacer()
            Spacer()
        }
    }
}

struct MiniGamePreviewCard: View {
    let game: GameType
    
    var body: some View {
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
                    .frame(width: 44, height: 44)
                
                Image(systemName: game.icon)
                    .font(.system(size: 18))
                    .foregroundColor(Color("AccentCyan"))
            }
            
            Text(game.rawValue)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
            
            Spacer()
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color("AccentCyan").opacity(0.15), lineWidth: 1)
                )
        )
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(Color("AccentYellow"))
                .frame(width: 24)
            
            Text(text)
                .font(.system(size: 16))
                .foregroundColor(.white.opacity(0.8))
            
            Spacer()
        }
    }
}

// MARK: - Page 3
struct OnboardingPage3: View {
    let onStart: () -> Void
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Glow Shard showcase
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color("AccentYellow").opacity(0.3), Color.clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 100
                        )
                    )
                    .frame(width: 200, height: 200)
                
                GlowShardIcon(size: 80)
            }
            
            VStack(spacing: 20) {
                VStack(spacing: 12) {
                    RewardRow(icon: "diamond.fill", text: "Earn Glow Shards", color: Color("AccentYellow"))
                    RewardRow(icon: "sparkles", text: "Unlock new cascades", color: Color("AccentCyan"))
                    RewardRow(icon: "flame.fill", text: "Track your streaks", color: Color("AccentMagenta"))
                }
            }
            .padding(.horizontal, 32)
            
            Spacer()
            
            AccentButton(title: "Start playing", action: onStart)
                .padding(.horizontal, 32)
            
            Spacer()
        }
    }
}

struct RewardRow: View {
    let icon: String
    let text: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(color)
                .frame(width: 28)
            
            Text(text)
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(.white)
            
            Spacer()
        }
        .padding(.vertical, 8)
    }
}

