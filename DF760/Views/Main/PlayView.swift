//
//  PlayView.swift
//  DF760
//

import SwiftUI

struct PlayGameCard: View {
    let game: GameType
    
    private func difficultyColor(_ diff: Difficulty) -> Color {
        switch diff {
        case .calm: return Color("AccentCyan")
        case .sharp: return Color("AccentYellow")
        case .intense: return Color("AccentMagenta")
        }
    }
    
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
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color("AccentCyan").opacity(0.6))
            }
            
            Text(game.description)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.7))
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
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
}

struct PlayView: View {
    @EnvironmentObject var progressStore: ProgressStore
    
    var body: some View {
        NavigationStack {
            ZStack {
                AnimatedBackground()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Header
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Choose Your Path")
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(.white)
                                
                                Text("Master the flow of gravity")
                                    .font(.system(size: 15))
                                    .foregroundColor(.white.opacity(0.6))
                            }
                            
                            Spacer()
                            
                            HStack(spacing: 6) {
                                GlowShardIcon(size: 18)
                                Text("\(progressStore.totalGlowShards)")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(
                                Capsule()
                                    .fill(Color.white.opacity(0.1))
                            )
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        
                        // Game Cards
                        VStack(spacing: 16) {
                            NavigationLink(destination: PrecisionDropDetailView()) {
                                PlayGameCard(game: .precisionDrop)
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            NavigationLink(destination: RhythmCascadesDetailView()) {
                                PlayGameCard(game: .rhythmCascades)
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            NavigationLink(destination: PathSplitterDetailView()) {
                                PlayGameCard(game: .pathSplitter)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 100)
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }
}

