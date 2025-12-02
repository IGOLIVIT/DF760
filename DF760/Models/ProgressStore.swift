//
//  ProgressStore.swift
//  DF760
//

import Foundation
import SwiftUI
import Combine

// MARK: - Progress Store
class ProgressStore: ObservableObject {
    static let shared = ProgressStore()
    
    private let defaults = UserDefaults.standard
    
    // MARK: - Published Properties
    @Published var hasSeenOnboarding: Bool {
        didSet { defaults.set(hasSeenOnboarding, forKey: "hasSeenOnboarding") }
    }
    
    @Published var totalGlowShards: Int {
        didSet { defaults.set(totalGlowShards, forKey: "totalGlowShards") }
    }
    
    @Published var longestRhythmStreak: Int {
        didSet { defaults.set(longestRhythmStreak, forKey: "longestRhythmStreak") }
    }
    
    @Published var bestPrecisionAccuracy: Double {
        didSet { defaults.set(bestPrecisionAccuracy, forKey: "bestPrecisionAccuracy") }
    }
    
    @Published var bestPathAccuracy: Double {
        didSet { defaults.set(bestPathAccuracy, forKey: "bestPathAccuracy") }
    }
    
    // MARK: - Completed Levels Sets
    private var completedLevelsCache: [String: Set<Int>] = [:]
    
    private init() {
        self.hasSeenOnboarding = defaults.bool(forKey: "hasSeenOnboarding")
        self.totalGlowShards = defaults.integer(forKey: "totalGlowShards")
        self.longestRhythmStreak = defaults.integer(forKey: "longestRhythmStreak")
        self.bestPrecisionAccuracy = defaults.double(forKey: "bestPrecisionAccuracy")
        self.bestPathAccuracy = defaults.double(forKey: "bestPathAccuracy")
        
        loadAllCompletedLevels()
    }
    
    private func loadAllCompletedLevels() {
        for game in GameType.allCases {
            for difficulty in Difficulty.allCases {
                let k = key(for: game, difficulty: difficulty)
                completedLevelsCache[k] = loadSet(forKey: k)
            }
        }
    }
    
    private func loadSet(forKey key: String) -> Set<Int> {
        guard let data = defaults.data(forKey: key),
              let array = try? JSONDecoder().decode([Int].self, from: data) else {
            return []
        }
        return Set(array)
    }
    
    private func saveSet(_ set: Set<Int>, forKey key: String) {
        if let data = try? JSONEncoder().encode(Array(set)) {
            defaults.set(data, forKey: key)
        }
    }
    
    private func key(for game: GameType, difficulty: Difficulty) -> String {
        let gameKey: String
        switch game {
        case .precisionDrop: gameKey = "precisionDrop"
        case .rhythmCascades: gameKey = "rhythmCascades"
        case .pathSplitter: gameKey = "pathSplitter"
        }
        return "\(gameKey)_\(difficulty.rawValue.lowercased())"
    }
    
    // MARK: - Public Methods
    func isLevelCompleted(game: GameType, difficulty: Difficulty, level: Int) -> Bool {
        let k = key(for: game, difficulty: difficulty)
        return completedLevelsCache[k]?.contains(level) ?? false
    }
    
    func completeLevel(game: GameType, difficulty: Difficulty, level: Int, shards: Int) {
        let k = key(for: game, difficulty: difficulty)
        var set = completedLevelsCache[k] ?? []
        
        if !set.contains(level) {
            set.insert(level)
            completedLevelsCache[k] = set
            saveSet(set, forKey: k)
            totalGlowShards += shards
        }
    }
    
    func completedLevelsCount(game: GameType, difficulty: Difficulty) -> Int {
        let k = key(for: game, difficulty: difficulty)
        return completedLevelsCache[k]?.count ?? 0
    }
    
    func totalCompletedLevels() -> Int {
        var total = 0
        for game in GameType.allCases {
            for difficulty in Difficulty.allCases {
                total += completedLevelsCount(game: game, difficulty: difficulty)
            }
        }
        return total
    }
    
    func completedLevelsForGame(_ game: GameType) -> Int {
        var total = 0
        for difficulty in Difficulty.allCases {
            total += completedLevelsCount(game: game, difficulty: difficulty)
        }
        return total
    }
    
    func updateRhythmStreak(_ streak: Int) {
        if streak > longestRhythmStreak {
            longestRhythmStreak = streak
        }
    }
    
    func updatePrecisionAccuracy(_ accuracy: Double) {
        if accuracy > bestPrecisionAccuracy {
            bestPrecisionAccuracy = accuracy
        }
    }
    
    func updatePathAccuracy(_ accuracy: Double) {
        if accuracy > bestPathAccuracy {
            bestPathAccuracy = accuracy
        }
    }
    
    func chapterStatus(for chapter: Chapter) -> ChapterStatus {
        let levels = totalCompletedLevels()
        let shards = totalGlowShards
        
        if levels >= chapter.requiredLevels && shards >= chapter.requiredShards {
            if chapter.id == LevelDefinitions.chapters.count {
                return levels >= 60 ? .completed : .inProgress
            }
            let nextChapter = LevelDefinitions.chapters.first { $0.id == chapter.id + 1 }
            if let next = nextChapter {
                if levels >= next.requiredLevels && shards >= next.requiredShards {
                    return .completed
                }
            }
            return .inProgress
        }
        return .locked
    }
    
    func resetAllProgress() {
        hasSeenOnboarding = false
        totalGlowShards = 0
        longestRhythmStreak = 0
        bestPrecisionAccuracy = 0.0
        bestPathAccuracy = 0.0
        
        for game in GameType.allCases {
            for difficulty in Difficulty.allCases {
                let k = key(for: game, difficulty: difficulty)
                defaults.removeObject(forKey: k)
                completedLevelsCache[k] = []
            }
        }
    }
}

enum ChapterStatus {
    case locked
    case inProgress
    case completed
}
