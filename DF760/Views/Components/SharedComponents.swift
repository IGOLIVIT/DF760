//
//  SharedComponents.swift
//  DF760
//

import SwiftUI

// MARK: - Animated Background
struct AnimatedBackground: View {
    var body: some View {
        ZStack {
            Color("AppBackgroundDeep")
                .ignoresSafeArea()
            
            Circle()
                .fill(Color("AccentCyan").opacity(0.15))
                .frame(width: 300, height: 300)
                .blur(radius: 60)
                .offset(x: 0, y: -120)
            
            Circle()
                .fill(Color("AccentMagenta").opacity(0.12))
                .frame(width: 250, height: 250)
                .blur(radius: 50)
                .offset(x: 50, y: 180)
            
            Circle()
                .fill(Color("AccentYellow").opacity(0.08))
                .frame(width: 200, height: 200)
                .blur(radius: 40)
                .offset(x: -80, y: 80)
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Glow Shard Icon
struct GlowShardIcon: View {
    var size: CGFloat = 20
    
    var body: some View {
        Image(systemName: "diamond.fill")
            .font(.system(size: size))
            .foregroundStyle(
                LinearGradient(
                    colors: [Color("AccentYellow"), Color("AccentCyan")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .shadow(color: Color("AccentYellow").opacity(0.5), radius: 4)
    }
}

// MARK: - Accent Button
struct AccentButton: View {
    let title: String
    let action: () -> Void
    var style: ButtonStyleType = .primary
    
    enum ButtonStyleType {
        case primary
        case secondary
        case small
    }
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            action()
        }) {
            Text(title)
                .font(.system(size: style == .small ? 14 : 17, weight: .semibold))
                .foregroundColor(style == .secondary ? Color("AccentCyan") : Color("AppBackgroundDeep"))
                .frame(maxWidth: style == .small ? nil : .infinity)
                .padding(.horizontal, style == .small ? 20 : 24)
                .padding(.vertical, style == .small ? 10 : 16)
                .background(
                    Group {
                        if style == .secondary {
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color("AccentCyan"), lineWidth: 2)
                        } else {
                            LinearGradient(
                                colors: [Color("AccentCyan"), Color("AccentCyan").opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                )
                .shadow(color: Color("AccentCyan").opacity(0.3), radius: isPressed ? 2 : 8)
                .scaleEffect(isPressed ? 0.97 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = true
                    }
                }
                .onEnded { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = false
                    }
                }
        )
    }
}

// MARK: - Game Card
struct GameCard: View {
    let game: GameType
    let onOpen: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color("AccentCyan").opacity(0.3), Color("AccentMagenta").opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 56, height: 56)
                    
                    Image(systemName: game.icon)
                        .font(.system(size: 24))
                        .foregroundColor(Color("AccentCyan"))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(game.rawValue)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    
                    HStack(spacing: 6) {
                        ForEach(Difficulty.allCases, id: \.self) { diff in
                            Text(diff.rawValue)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(difficultyColor(diff).opacity(0.9))
                        }
                    }
                }
                
                Spacer()
            }
            
            Text(game.description)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.7))
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            
            AccentButton(title: "Open", action: onOpen, style: .small)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color("AccentCyan").opacity(0.2), lineWidth: 1)
                )
        )
    }
    
    private func difficultyColor(_ diff: Difficulty) -> Color {
        switch diff {
        case .calm: return Color("AccentCyan")
        case .sharp: return Color("AccentYellow")
        case .intense: return Color("AccentMagenta")
        }
    }
}

// MARK: - Difficulty Selector
struct DifficultySelector: View {
    @Binding var selected: Difficulty
    
    var body: some View {
        HStack(spacing: 2) {
            ForEach(Difficulty.allCases, id: \.self) { diff in
                Button {
                    selected = diff
                } label: {
                    Text(diff.rawValue)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(selected == diff ? Color("AppBackgroundDeep") : .white.opacity(0.7))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(selected == diff ? difficultyColor(diff) : Color.clear)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(Color.white.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
    
    private func difficultyColor(_ diff: Difficulty) -> Color {
        switch diff {
        case .calm: return Color("AccentCyan")
        case .sharp: return Color("AccentYellow")
        case .intense: return Color("AccentMagenta")
        }
    }
}

// MARK: - Level Selector
struct LevelSelector: View {
    let levels: [Int]
    @Binding var selected: Int
    let completedLevels: Set<Int>
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(levels, id: \.self) { level in
                    Button {
                        selected = level
                    } label: {
                        ZStack {
                            Circle()
                                .fill(
                                    selected == level ?
                                    Color("AccentCyan") :
                                    (completedLevels.contains(level) ?
                                     Color("AccentYellow").opacity(0.3) :
                                     Color.white.opacity(0.15))
                                )
                                .frame(width: 48, height: 48)
                            
                            if completedLevels.contains(level) && selected != level {
                                Circle()
                                    .stroke(Color("AccentYellow"), lineWidth: 2)
                                    .frame(width: 48, height: 48)
                            }
                            
                            Text("\(level)")
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(selected == level ? Color("AppBackgroundDeep") : .white)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
        }
    }
}

// MARK: - Result Overlay
struct ResultOverlay: View {
    let title: String
    let subtitle: String
    let shardsEarned: Int
    let stats: [(String, String)]
    let showNextLevel: Bool
    let onNextLevel: () -> Void
    let onReplay: () -> Void
    let onBack: () -> Void
    
    @State private var appear = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
                .onTapGesture { }
            
            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Text(title)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(subtitle)
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                HStack(spacing: 8) {
                    GlowShardIcon(size: 24)
                    Text("+\(shardsEarned)")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(Color("AccentYellow"))
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 24)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color("AccentYellow").opacity(0.15))
                )
                
                VStack(spacing: 12) {
                    ForEach(stats, id: \.0) { stat in
                        HStack {
                            Text(stat.0)
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.6))
                            Spacer()
                            Text(stat.1)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                        }
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.05))
                )
                
                VStack(spacing: 12) {
                    if showNextLevel {
                        AccentButton(title: "Next Level", action: onNextLevel)
                    }
                    
                    HStack(spacing: 12) {
                        Button(action: onReplay) {
                            Text("Replay")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white.opacity(0.1))
                                )
                        }
                        
                        Button(action: onBack) {
                            Text("Back")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.white.opacity(0.7))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                                )
                        }
                    }
                }
            }
            .padding(28)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color("AppBackgroundDeep"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(Color("AccentCyan").opacity(0.3), lineWidth: 1)
                    )
            )
            .padding(.horizontal, 32)
            .scaleEffect(appear ? 1 : 0.8)
            .opacity(appear ? 1 : 0)
        }
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                appear = true
            }
        }
    }
}

// MARK: - Top Bar
struct GameTopBar: View {
    let difficulty: Difficulty
    let level: Int
    let shards: Int
    let onBack: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Color.white.opacity(0.1)))
            }
            
            Spacer()
            
            VStack(spacing: 2) {
                Text(difficulty.rawValue)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(difficultyColor(difficulty))
                Text("Level \(level)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            HStack(spacing: 6) {
                GlowShardIcon(size: 16)
                Text("\(shards)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                Capsule().fill(Color.white.opacity(0.1))
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
    
    private func difficultyColor(_ diff: Difficulty) -> Color {
        switch diff {
        case .calm: return Color("AccentCyan")
        case .sharp: return Color("AccentYellow")
        case .intense: return Color("AccentMagenta")
        }
    }
}

