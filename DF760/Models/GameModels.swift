//
//  GameModels.swift
//  DF760
//

import Foundation

// MARK: - Difficulty
enum Difficulty: String, CaseIterable, Codable {
    case calm = "Calm"
    case sharp = "Sharp"
    case intense = "Intense"
}

// MARK: - Game Type
enum GameType: String, CaseIterable, Identifiable {
    case precisionDrop = "Precision Drop"
    case rhythmCascades = "Rhythm Cascades"
    case pathSplitter = "Path Splitter"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .precisionDrop: return "circle.grid.3x3.fill"
        case .rhythmCascades: return "waveform.path"
        case .pathSplitter: return "arrow.triangle.branch"
        }
    }
    
    var description: String {
        switch self {
        case .precisionDrop:
            return "Release glowing particles through a field of pegs and guide them into target slots."
        case .rhythmCascades:
            return "Tap in rhythm as pulses fall through highlighted zones. Build your cascade streak."
        case .pathSplitter:
            return "Swipe to steer falling glow through branching gates following the shown pattern."
        }
    }
}

// MARK: - Precision Drop Level
struct PrecisionDropLevel: Identifiable {
    let id: Int
    let columns: Int
    let rows: Int
    let targetSlots: [Int]
    let blockedPegs: Set<Int>
    let attempts: Int
    let requiredHits: Int
}

// MARK: - Rhythm Cascades Level
struct RhythmCascadesLevel: Identifiable {
    let id: Int
    let pulseSpeed: Double
    let hitZoneCount: Int
    let hitZonePositions: [Double]
    let requiredHits: Int
    let totalPulses: Int
}

// MARK: - Path Splitter Level
struct PathSplitterLevel: Identifiable {
    let id: Int
    let gateCount: Int
    let pattern: [PathDirection]
    let fallSpeed: Double
}

enum PathDirection: String, Codable {
    case left = "left"
    case right = "right"
    
    var symbol: String {
        switch self {
        case .left: return "←"
        case .right: return "→"
        }
    }
}

// MARK: - Chapter
struct Chapter: Identifiable {
    let id: Int
    let name: String
    let description: String
    let requiredLevels: Int
    let requiredShards: Int
}

// MARK: - Game Result
struct GameResult {
    let success: Bool
    let shardsEarned: Int
    let hits: Int
    let misses: Int
    let streak: Int
    let accuracy: Double
}

