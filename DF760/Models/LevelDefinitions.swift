//
//  LevelDefinitions.swift
//  DF760
//

import Foundation

// MARK: - Level Definitions
struct LevelDefinitions {
    
    // MARK: - Precision Drop Levels
    static func precisionDropLevels(for difficulty: Difficulty) -> [PrecisionDropLevel] {
        switch difficulty {
        case .calm:
            return [
                PrecisionDropLevel(id: 1, columns: 5, rows: 4, targetSlots: [2], blockedPegs: [], attempts: 5, requiredHits: 1),
                PrecisionDropLevel(id: 2, columns: 5, rows: 5, targetSlots: [1, 3], blockedPegs: [], attempts: 5, requiredHits: 1),
                PrecisionDropLevel(id: 3, columns: 5, rows: 5, targetSlots: [2], blockedPegs: [7], attempts: 5, requiredHits: 2),
                PrecisionDropLevel(id: 4, columns: 6, rows: 5, targetSlots: [2, 3], blockedPegs: [], attempts: 5, requiredHits: 2),
                PrecisionDropLevel(id: 5, columns: 6, rows: 6, targetSlots: [1, 4], blockedPegs: [8, 12], attempts: 5, requiredHits: 2),
                PrecisionDropLevel(id: 6, columns: 7, rows: 5, targetSlots: [3], blockedPegs: [10], attempts: 4, requiredHits: 2),
                PrecisionDropLevel(id: 7, columns: 7, rows: 6, targetSlots: [1, 5], blockedPegs: [14, 21], attempts: 4, requiredHits: 2),
                PrecisionDropLevel(id: 8, columns: 7, rows: 6, targetSlots: [2, 4], blockedPegs: [7, 15], attempts: 4, requiredHits: 3),
                PrecisionDropLevel(id: 9, columns: 7, rows: 7, targetSlots: [3], blockedPegs: [12, 20, 28], attempts: 4, requiredHits: 3),
                PrecisionDropLevel(id: 10, columns: 8, rows: 7, targetSlots: [2, 5], blockedPegs: [16, 24, 32], attempts: 4, requiredHits: 3)
            ]
        case .sharp:
            return [
                PrecisionDropLevel(id: 1, columns: 7, rows: 6, targetSlots: [3], blockedPegs: [10, 18], attempts: 4, requiredHits: 2),
                PrecisionDropLevel(id: 2, columns: 7, rows: 7, targetSlots: [2, 4], blockedPegs: [14, 21], attempts: 4, requiredHits: 2),
                PrecisionDropLevel(id: 3, columns: 8, rows: 6, targetSlots: [3], blockedPegs: [12, 20, 28], attempts: 4, requiredHits: 3),
                PrecisionDropLevel(id: 4, columns: 8, rows: 7, targetSlots: [1, 6], blockedPegs: [16, 24], attempts: 4, requiredHits: 3),
                PrecisionDropLevel(id: 5, columns: 8, rows: 7, targetSlots: [2, 5], blockedPegs: [8, 16, 32], attempts: 3, requiredHits: 2),
                PrecisionDropLevel(id: 6, columns: 9, rows: 7, targetSlots: [4], blockedPegs: [18, 27, 36], attempts: 3, requiredHits: 2),
                PrecisionDropLevel(id: 7, columns: 9, rows: 8, targetSlots: [2, 6], blockedPegs: [20, 30, 40], attempts: 3, requiredHits: 3),
                PrecisionDropLevel(id: 8, columns: 9, rows: 8, targetSlots: [3, 5], blockedPegs: [18, 27, 36, 45], attempts: 3, requiredHits: 3),
                PrecisionDropLevel(id: 9, columns: 10, rows: 8, targetSlots: [4], blockedPegs: [20, 30, 40, 50], attempts: 3, requiredHits: 3),
                PrecisionDropLevel(id: 10, columns: 10, rows: 9, targetSlots: [2, 7], blockedPegs: [25, 35, 45, 55], attempts: 3, requiredHits: 4)
            ]
        case .intense:
            return [
                PrecisionDropLevel(id: 1, columns: 9, rows: 8, targetSlots: [4], blockedPegs: [18, 27, 36, 45], attempts: 3, requiredHits: 2),
                PrecisionDropLevel(id: 2, columns: 9, rows: 8, targetSlots: [2, 6], blockedPegs: [20, 30, 40, 50], attempts: 3, requiredHits: 3),
                PrecisionDropLevel(id: 3, columns: 10, rows: 8, targetSlots: [4], blockedPegs: [25, 35, 45, 55, 65], attempts: 3, requiredHits: 3),
                PrecisionDropLevel(id: 4, columns: 10, rows: 9, targetSlots: [3, 6], blockedPegs: [20, 30, 50, 60], attempts: 2, requiredHits: 2),
                PrecisionDropLevel(id: 5, columns: 10, rows: 9, targetSlots: [4], blockedPegs: [25, 35, 45, 55, 65, 75], attempts: 2, requiredHits: 2),
                PrecisionDropLevel(id: 6, columns: 11, rows: 9, targetSlots: [5], blockedPegs: [22, 33, 44, 55, 66], attempts: 2, requiredHits: 2),
                PrecisionDropLevel(id: 7, columns: 11, rows: 10, targetSlots: [3, 7], blockedPegs: [28, 39, 50, 61, 72], attempts: 2, requiredHits: 2),
                PrecisionDropLevel(id: 8, columns: 11, rows: 10, targetSlots: [5], blockedPegs: [22, 33, 44, 55, 66, 77, 88], attempts: 2, requiredHits: 2),
                PrecisionDropLevel(id: 9, columns: 12, rows: 10, targetSlots: [4, 7], blockedPegs: [30, 42, 54, 66, 78, 90], attempts: 2, requiredHits: 2),
                PrecisionDropLevel(id: 10, columns: 12, rows: 11, targetSlots: [5], blockedPegs: [24, 36, 48, 60, 72, 84, 96, 108], attempts: 2, requiredHits: 2)
            ]
        }
    }
    
    // MARK: - Rhythm Cascades Levels
    static func rhythmCascadesLevels(for difficulty: Difficulty) -> [RhythmCascadesLevel] {
        switch difficulty {
        case .calm:
            return [
                RhythmCascadesLevel(id: 1, pulseSpeed: 2.0, hitZoneCount: 2, hitZonePositions: [0.3, 0.7], requiredHits: 4, totalPulses: 6),
                RhythmCascadesLevel(id: 2, pulseSpeed: 2.0, hitZoneCount: 2, hitZonePositions: [0.25, 0.75], requiredHits: 5, totalPulses: 7),
                RhythmCascadesLevel(id: 3, pulseSpeed: 1.8, hitZoneCount: 2, hitZonePositions: [0.35, 0.65], requiredHits: 5, totalPulses: 7),
                RhythmCascadesLevel(id: 4, pulseSpeed: 1.8, hitZoneCount: 3, hitZonePositions: [0.2, 0.5, 0.8], requiredHits: 6, totalPulses: 8),
                RhythmCascadesLevel(id: 5, pulseSpeed: 1.6, hitZoneCount: 3, hitZonePositions: [0.25, 0.5, 0.75], requiredHits: 6, totalPulses: 8),
                RhythmCascadesLevel(id: 6, pulseSpeed: 1.6, hitZoneCount: 3, hitZonePositions: [0.3, 0.55, 0.8], requiredHits: 7, totalPulses: 9),
                RhythmCascadesLevel(id: 7, pulseSpeed: 1.5, hitZoneCount: 3, hitZonePositions: [0.2, 0.45, 0.7], requiredHits: 7, totalPulses: 9),
                RhythmCascadesLevel(id: 8, pulseSpeed: 1.5, hitZoneCount: 4, hitZonePositions: [0.15, 0.4, 0.6, 0.85], requiredHits: 8, totalPulses: 10),
                RhythmCascadesLevel(id: 9, pulseSpeed: 1.4, hitZoneCount: 4, hitZonePositions: [0.2, 0.4, 0.6, 0.8], requiredHits: 8, totalPulses: 10),
                RhythmCascadesLevel(id: 10, pulseSpeed: 1.4, hitZoneCount: 4, hitZonePositions: [0.15, 0.35, 0.55, 0.85], requiredHits: 9, totalPulses: 11)
            ]
        case .sharp:
            return [
                RhythmCascadesLevel(id: 1, pulseSpeed: 1.4, hitZoneCount: 3, hitZonePositions: [0.25, 0.5, 0.75], requiredHits: 6, totalPulses: 8),
                RhythmCascadesLevel(id: 2, pulseSpeed: 1.3, hitZoneCount: 3, hitZonePositions: [0.2, 0.5, 0.8], requiredHits: 7, totalPulses: 9),
                RhythmCascadesLevel(id: 3, pulseSpeed: 1.3, hitZoneCount: 4, hitZonePositions: [0.2, 0.4, 0.6, 0.8], requiredHits: 7, totalPulses: 9),
                RhythmCascadesLevel(id: 4, pulseSpeed: 1.2, hitZoneCount: 4, hitZonePositions: [0.15, 0.4, 0.6, 0.85], requiredHits: 8, totalPulses: 10),
                RhythmCascadesLevel(id: 5, pulseSpeed: 1.2, hitZoneCount: 4, hitZonePositions: [0.2, 0.45, 0.55, 0.8], requiredHits: 8, totalPulses: 10),
                RhythmCascadesLevel(id: 6, pulseSpeed: 1.1, hitZoneCount: 4, hitZonePositions: [0.15, 0.35, 0.65, 0.85], requiredHits: 9, totalPulses: 11),
                RhythmCascadesLevel(id: 7, pulseSpeed: 1.1, hitZoneCount: 4, hitZonePositions: [0.2, 0.4, 0.6, 0.8], requiredHits: 9, totalPulses: 11),
                RhythmCascadesLevel(id: 8, pulseSpeed: 1.0, hitZoneCount: 4, hitZonePositions: [0.15, 0.38, 0.62, 0.85], requiredHits: 10, totalPulses: 12),
                RhythmCascadesLevel(id: 9, pulseSpeed: 1.0, hitZoneCount: 4, hitZonePositions: [0.2, 0.4, 0.6, 0.8], requiredHits: 10, totalPulses: 12),
                RhythmCascadesLevel(id: 10, pulseSpeed: 0.95, hitZoneCount: 4, hitZonePositions: [0.18, 0.38, 0.58, 0.82], requiredHits: 11, totalPulses: 13)
            ]
        case .intense:
            return [
                RhythmCascadesLevel(id: 1, pulseSpeed: 1.0, hitZoneCount: 4, hitZonePositions: [0.2, 0.4, 0.6, 0.8], requiredHits: 8, totalPulses: 10),
                RhythmCascadesLevel(id: 2, pulseSpeed: 0.95, hitZoneCount: 4, hitZonePositions: [0.15, 0.4, 0.6, 0.85], requiredHits: 9, totalPulses: 11),
                RhythmCascadesLevel(id: 3, pulseSpeed: 0.9, hitZoneCount: 4, hitZonePositions: [0.2, 0.4, 0.6, 0.8], requiredHits: 9, totalPulses: 11),
                RhythmCascadesLevel(id: 4, pulseSpeed: 0.9, hitZoneCount: 4, hitZonePositions: [0.18, 0.38, 0.62, 0.82], requiredHits: 10, totalPulses: 12),
                RhythmCascadesLevel(id: 5, pulseSpeed: 0.85, hitZoneCount: 4, hitZonePositions: [0.15, 0.4, 0.6, 0.85], requiredHits: 10, totalPulses: 12),
                RhythmCascadesLevel(id: 6, pulseSpeed: 0.85, hitZoneCount: 4, hitZonePositions: [0.2, 0.4, 0.6, 0.8], requiredHits: 11, totalPulses: 13),
                RhythmCascadesLevel(id: 7, pulseSpeed: 0.8, hitZoneCount: 4, hitZonePositions: [0.18, 0.38, 0.62, 0.82], requiredHits: 11, totalPulses: 13),
                RhythmCascadesLevel(id: 8, pulseSpeed: 0.8, hitZoneCount: 4, hitZonePositions: [0.15, 0.38, 0.62, 0.85], requiredHits: 12, totalPulses: 14),
                RhythmCascadesLevel(id: 9, pulseSpeed: 0.75, hitZoneCount: 4, hitZonePositions: [0.2, 0.4, 0.6, 0.8], requiredHits: 12, totalPulses: 14),
                RhythmCascadesLevel(id: 10, pulseSpeed: 0.7, hitZoneCount: 4, hitZonePositions: [0.18, 0.38, 0.62, 0.82], requiredHits: 13, totalPulses: 15)
            ]
        }
    }
    
    // MARK: - Path Splitter Levels
    static func pathSplitterLevels(for difficulty: Difficulty) -> [PathSplitterLevel] {
        switch difficulty {
        case .calm:
            return [
                PathSplitterLevel(id: 1, gateCount: 3, pattern: [.left, .right, .left], fallSpeed: 1.5),
                PathSplitterLevel(id: 2, gateCount: 3, pattern: [.right, .left, .right], fallSpeed: 1.5),
                PathSplitterLevel(id: 3, gateCount: 4, pattern: [.left, .left, .right, .right], fallSpeed: 1.4),
                PathSplitterLevel(id: 4, gateCount: 4, pattern: [.right, .left, .left, .right], fallSpeed: 1.4),
                PathSplitterLevel(id: 5, gateCount: 4, pattern: [.left, .right, .right, .left], fallSpeed: 1.3),
                PathSplitterLevel(id: 6, gateCount: 5, pattern: [.left, .right, .left, .right, .left], fallSpeed: 1.3),
                PathSplitterLevel(id: 7, gateCount: 5, pattern: [.right, .right, .left, .left, .right], fallSpeed: 1.2),
                PathSplitterLevel(id: 8, gateCount: 5, pattern: [.left, .left, .right, .left, .right], fallSpeed: 1.2),
                PathSplitterLevel(id: 9, gateCount: 6, pattern: [.right, .left, .right, .left, .right, .left], fallSpeed: 1.1),
                PathSplitterLevel(id: 10, gateCount: 6, pattern: [.left, .right, .right, .left, .left, .right], fallSpeed: 1.1)
            ]
        case .sharp:
            return [
                PathSplitterLevel(id: 1, gateCount: 5, pattern: [.left, .right, .left, .right, .left], fallSpeed: 1.0),
                PathSplitterLevel(id: 2, gateCount: 5, pattern: [.right, .left, .left, .right, .right], fallSpeed: 1.0),
                PathSplitterLevel(id: 3, gateCount: 6, pattern: [.left, .left, .right, .right, .left, .right], fallSpeed: 0.95),
                PathSplitterLevel(id: 4, gateCount: 6, pattern: [.right, .left, .right, .left, .left, .right], fallSpeed: 0.95),
                PathSplitterLevel(id: 5, gateCount: 6, pattern: [.left, .right, .left, .left, .right, .right], fallSpeed: 0.9),
                PathSplitterLevel(id: 6, gateCount: 7, pattern: [.right, .right, .left, .right, .left, .left, .right], fallSpeed: 0.9),
                PathSplitterLevel(id: 7, gateCount: 7, pattern: [.left, .right, .right, .left, .left, .right, .left], fallSpeed: 0.85),
                PathSplitterLevel(id: 8, gateCount: 7, pattern: [.right, .left, .left, .right, .right, .left, .right], fallSpeed: 0.85),
                PathSplitterLevel(id: 9, gateCount: 8, pattern: [.left, .left, .right, .left, .right, .right, .left, .right], fallSpeed: 0.8),
                PathSplitterLevel(id: 10, gateCount: 8, pattern: [.right, .left, .right, .right, .left, .left, .right, .left], fallSpeed: 0.8)
            ]
        case .intense:
            return [
                PathSplitterLevel(id: 1, gateCount: 7, pattern: [.left, .right, .left, .right, .left, .right, .left], fallSpeed: 0.75),
                PathSplitterLevel(id: 2, gateCount: 7, pattern: [.right, .left, .left, .right, .right, .left, .right], fallSpeed: 0.75),
                PathSplitterLevel(id: 3, gateCount: 8, pattern: [.left, .left, .right, .right, .left, .left, .right, .right], fallSpeed: 0.7),
                PathSplitterLevel(id: 4, gateCount: 8, pattern: [.right, .left, .right, .left, .left, .right, .left, .right], fallSpeed: 0.7),
                PathSplitterLevel(id: 5, gateCount: 8, pattern: [.left, .right, .left, .left, .right, .right, .left, .right], fallSpeed: 0.65),
                PathSplitterLevel(id: 6, gateCount: 9, pattern: [.right, .right, .left, .right, .left, .left, .right, .left, .right], fallSpeed: 0.65),
                PathSplitterLevel(id: 7, gateCount: 9, pattern: [.left, .right, .right, .left, .left, .right, .left, .right, .left], fallSpeed: 0.6),
                PathSplitterLevel(id: 8, gateCount: 9, pattern: [.right, .left, .left, .right, .right, .left, .right, .left, .right], fallSpeed: 0.6),
                PathSplitterLevel(id: 9, gateCount: 10, pattern: [.left, .left, .right, .left, .right, .right, .left, .right, .left, .right], fallSpeed: 0.55),
                PathSplitterLevel(id: 10, gateCount: 10, pattern: [.right, .left, .right, .right, .left, .left, .right, .left, .right, .left], fallSpeed: 0.55)
            ]
        }
    }
    
    // MARK: - Chapters
    static let chapters: [Chapter] = [
        Chapter(id: 1, name: "First Sparks", description: "Begin your journey through the neon cascades. Learn the basics of flow and timing.", requiredLevels: 0, requiredShards: 0),
        Chapter(id: 2, name: "Balanced Flow", description: "Find your rhythm as the paths become more complex. Precision starts to matter.", requiredLevels: 5, requiredShards: 50),
        Chapter(id: 3, name: "Sharp Paths", description: "The cascades quicken. Your reflexes will be tested at every turn.", requiredLevels: 15, requiredShards: 150),
        Chapter(id: 4, name: "Cascading Focus", description: "Master the art of concentration. Multiple challenges await the focused mind.", requiredLevels: 30, requiredShards: 300),
        Chapter(id: 5, name: "Neon Mastery", description: "Only the most dedicated reach this level. You have become one with the flow.", requiredLevels: 50, requiredShards: 500)
    ]
}

