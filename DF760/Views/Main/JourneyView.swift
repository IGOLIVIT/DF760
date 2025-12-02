//
//  JourneyView.swift
//  DF760
//

import SwiftUI

struct JourneyView: View {
    @EnvironmentObject var progressStore: ProgressStore
    
    var body: some View {
        NavigationStack {
            ZStack {
                AnimatedBackground()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Header
                        VStack(spacing: 8) {
                            Text("Your Journey")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.white)
                            
                            HStack(spacing: 20) {
                                StatBadge(
                                    icon: "checkmark.circle.fill",
                                    value: "\(progressStore.totalCompletedLevels())",
                                    label: "Levels"
                                )
                                
                                StatBadge(
                                    icon: "diamond.fill",
                                    value: "\(progressStore.totalGlowShards)",
                                    label: "Shards"
                                )
                            }
                        }
                        .padding(.top, 16)
                        
                        // Chapters Timeline
                        VStack(spacing: 0) {
                            ForEach(LevelDefinitions.chapters) { chapter in
                                ChapterCard(
                                    chapter: chapter,
                                    status: progressStore.chapterStatus(for: chapter),
                                    currentLevels: progressStore.totalCompletedLevels(),
                                    currentShards: progressStore.totalGlowShards
                                )
                                
                                if chapter.id < LevelDefinitions.chapters.count {
                                    TimelineConnector()
                                }
                            }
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

struct StatBadge: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(Color("AccentYellow"))
                Text(value)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
            }
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.5))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.08))
        )
    }
}

struct ChapterCard: View {
    let chapter: Chapter
    let status: ChapterStatus
    let currentLevels: Int
    let currentShards: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(chapter.name)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(status == .locked ? .white.opacity(0.4) : .white)
                
                Spacer()
                
                StatusBadge(status: status)
            }
            
            Text(chapter.description)
                .font(.system(size: 14))
                .foregroundColor(status == .locked ? .white.opacity(0.3) : .white.opacity(0.7))
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            
            if status == .locked {
                HStack(spacing: 16) {
                    ProgressIndicator(
                        icon: "checkmark.circle",
                        current: currentLevels,
                        required: chapter.requiredLevels,
                        label: "levels"
                    )
                    
                    ProgressIndicator(
                        icon: "diamond",
                        current: currentShards,
                        required: chapter.requiredShards,
                        label: "shards"
                    )
                }
            } else if status == .inProgress {
                ProgressBar(
                    progress: calculateProgress()
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(status == .locked ? 0.03 : 0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(statusBorderColor(), lineWidth: 1)
                )
        )
    }
    
    private func calculateProgress() -> Double {
        let nextChapter = LevelDefinitions.chapters.first { $0.id == chapter.id + 1 }
        guard let next = nextChapter else { return 1.0 }
        
        let levelProgress = Double(currentLevels - chapter.requiredLevels) / Double(next.requiredLevels - chapter.requiredLevels)
        let shardProgress = Double(currentShards - chapter.requiredShards) / Double(next.requiredShards - chapter.requiredShards)
        
        return min(1.0, (levelProgress + shardProgress) / 2)
    }
    
    private func statusBorderColor() -> Color {
        switch status {
        case .locked: return Color.white.opacity(0.05)
        case .inProgress: return Color("AccentCyan").opacity(0.3)
        case .completed: return Color("AccentYellow").opacity(0.4)
        }
    }
}

struct StatusBadge: View {
    let status: ChapterStatus
    
    var body: some View {
        Text(statusText)
            .font(.system(size: 11, weight: .semibold))
            .foregroundColor(statusColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                Capsule()
                    .fill(statusColor.opacity(0.15))
            )
    }
    
    private var statusText: String {
        switch status {
        case .locked: return "Locked"
        case .inProgress: return "In Progress"
        case .completed: return "Completed"
        }
    }
    
    private var statusColor: Color {
        switch status {
        case .locked: return .white.opacity(0.4)
        case .inProgress: return Color("AccentCyan")
        case .completed: return Color("AccentYellow")
        }
    }
}

struct ProgressIndicator: View {
    let icon: String
    let current: Int
    let required: Int
    let label: String
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.5))
            
            Text("\(current)/\(required)")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white.opacity(0.5))
            
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.3))
        }
    }
}

struct ProgressBar: View {
    let progress: Double
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white.opacity(0.1))
                
                RoundedRectangle(cornerRadius: 4)
                    .fill(
                        LinearGradient(
                            colors: [Color("AccentCyan"), Color("AccentYellow")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geo.size.width * CGFloat(progress))
            }
        }
        .frame(height: 6)
    }
}

struct TimelineConnector: View {
    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [Color("AccentCyan").opacity(0.3), Color("AccentMagenta").opacity(0.2)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: 2, height: 30)
            .padding(.leading, 30)
    }
}

