import SwiftUI

// MARK: - Workout

struct ExerciseEntry: Identifiable {
    let id = UUID()
    let name: String
    let sets: Int
    let reps: Int
    let weight: String
}

struct WorkoutSession: Identifiable {
    let id = UUID()
    let name: String
    let type: WorkoutType
    let duration: Int
    let calories: Int
    let exercises: [ExerciseEntry]
    let daysAgo: Int

    var exerciseCount: Int { exercises.count }

    enum WorkoutType: String, CaseIterable {
        case strength = "Strength"
        case cardio   = "Cardio"
        case hiit     = "HIIT"
        case yoga     = "Yoga"

        var color: Color {
            switch self {
            case .strength: .arWarning
            case .cardio:   .arSuccess
            case .hiit:     .arPink
            case .yoga:     .arPurple
            }
        }
    }

    var dateLabel: String {
        switch daysAgo {
        case 0:  return "Today"
        case 1:  return "Yesterday"
        default: return "\(daysAgo) days ago"
        }
    }
}

// MARK: - Nutrition

struct MealEntry: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let items: [String]
    let calories: Int
    let protein: Int
    let carbs: Int
    let fat: Int
    let isPlanned: Bool
}

// MARK: - Activity

struct ActivityDay: Identifiable {
    let id = UUID()
    let day: String
    let steps: Int
}

struct HealthMetric: Identifiable {
    let id = UUID()
    let title: String
    let value: String
    let subtitle: String
    let accent: Color
    let icon: String
}

struct Achievement: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let accent: Color
}

// MARK: - Goals

struct FitnessGoal: Identifiable {
    let id = UUID()
    let title: String
    let category: String
    let current: Double
    let target: Double
    let unit: String
    let deadline: String
    let isOnTrack: Bool
    let lowerIsBetter: Bool

    var progress: Double {
        let raw = lowerIsBetter ? (target / current) : (current / target)
        return min(max(raw, 0), 1.0)
    }

    var statusColor: Color { isOnTrack ? .arSuccess : .arDestructive }
    var statusLabel: String { isOnTrack ? "On Track" : "At Risk" }
}

struct Milestone: Identifiable {
    let id = UUID()
    let title: String
    let date: String
    let completed: Bool
}

// MARK: - Dashboard

struct RecentActivityItem: Identifiable {
    let id = UUID()
    let title: String
    let detail: String
    let time: String
    let icon: String
    let accent: Color
}
