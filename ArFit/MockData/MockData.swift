import SwiftUI

enum MockData {

    // MARK: - Dashboard

    static let caloriesConsumed = 1847
    static let caloriesGoal     = 2200
    static let proteinConsumed  = 142
    static let proteinGoal      = 165
    static let stepsToday       = 8421
    static let stepsGoal        = 10000
    static let workoutsToday    = 1
    static let workoutsGoal     = 2

    static let recentActivity: [RecentActivityItem] = [
        RecentActivityItem(title: "Upper Body Strength", detail: "45 min • 320 kcal",  time: "2 hours ago",  icon: "dumbbell.fill",     accent: .arWarning),
        RecentActivityItem(title: "Breakfast Logged",   detail: "Morning • 485 kcal",  time: "5 hours ago",  icon: "fork.knife",        accent: .arSuccess),
        RecentActivityItem(title: "Morning Run",        detail: "30 min • 280 kcal",   time: "Yesterday",    icon: "figure.run",        accent: .arPrimary),
    ]

    // MARK: - Workouts

    static let workouts: [WorkoutSession] = [
        WorkoutSession(
            name: "Upper Body Strength", type: .strength, duration: 45, calories: 320,
            exercises: [
                ExerciseEntry(name: "Bench Press",      sets: 4, reps: 8,  weight: "80 kg"),
                ExerciseEntry(name: "Pull-Ups",         sets: 3, reps: 10, weight: "Bodyweight"),
                ExerciseEntry(name: "Shoulder Press",   sets: 3, reps: 10, weight: "22 kg"),
                ExerciseEntry(name: "Lat Pulldown",     sets: 3, reps: 12, weight: "60 kg"),
                ExerciseEntry(name: "Dumbbell Rows",    sets: 3, reps: 12, weight: "24 kg"),
                ExerciseEntry(name: "Cable Flyes",      sets: 3, reps: 15, weight: "12 kg"),
                ExerciseEntry(name: "Tricep Pushdown",  sets: 3, reps: 15, weight: "18 kg"),
                ExerciseEntry(name: "Bicep Curls",      sets: 3, reps: 12, weight: "14 kg"),
            ],
            daysAgo: 0
        ),
        WorkoutSession(
            name: "Morning Run", type: .cardio, duration: 30, calories: 280,
            exercises: [
                ExerciseEntry(name: "5K Run", sets: 1, reps: 1, weight: "30 min"),
            ],
            daysAgo: 1
        ),
        WorkoutSession(
            name: "Leg Day", type: .strength, duration: 60, calories: 420,
            exercises: [
                ExerciseEntry(name: "Back Squat",       sets: 5, reps: 5,  weight: "100 kg"),
                ExerciseEntry(name: "Romanian DL",      sets: 4, reps: 8,  weight: "80 kg"),
                ExerciseEntry(name: "Leg Press",        sets: 3, reps: 12, weight: "140 kg"),
                ExerciseEntry(name: "Walking Lunges",   sets: 3, reps: 12, weight: "20 kg"),
                ExerciseEntry(name: "Leg Curl",         sets: 3, reps: 15, weight: "40 kg"),
                ExerciseEntry(name: "Calf Raises",      sets: 4, reps: 20, weight: "60 kg"),
                ExerciseEntry(name: "Leg Extension",    sets: 3, reps: 15, weight: "45 kg"),
                ExerciseEntry(name: "Hip Thrust",       sets: 3, reps: 12, weight: "80 kg"),
                ExerciseEntry(name: "Box Jump",         sets: 3, reps: 10, weight: "Bodyweight"),
                ExerciseEntry(name: "Wall Sit",         sets: 3, reps: 1,  weight: "60 sec"),
            ],
            daysAgo: 2
        ),
        WorkoutSession(
            name: "HIIT Training", type: .hiit, duration: 25, calories: 315,
            exercises: [
                ExerciseEntry(name: "Burpees",           sets: 4, reps: 15, weight: "Bodyweight"),
                ExerciseEntry(name: "Jump Squats",       sets: 4, reps: 20, weight: "Bodyweight"),
                ExerciseEntry(name: "Mountain Climbers", sets: 4, reps: 30, weight: "Bodyweight"),
                ExerciseEntry(name: "High Knees",        sets: 4, reps: 40, weight: "Bodyweight"),
                ExerciseEntry(name: "Box Jumps",         sets: 3, reps: 12, weight: "Bodyweight"),
                ExerciseEntry(name: "Plank Jacks",       sets: 3, reps: 20, weight: "Bodyweight"),
            ],
            daysAgo: 3
        ),
    ]

    // MARK: - Nutrition

    static let meals: [MealEntry] = [
        MealEntry(name: "Breakfast", icon: "cup.and.saucer.fill", items: ["Oatmeal with berries", "Protein shake", "Banana"],           calories: 485, protein: 32, carbs: 68, fat: 12, isPlanned: false),
        MealEntry(name: "Lunch",     icon: "fork.knife",          items: ["Grilled chicken salad", "Brown rice", "Avocado"],            calories: 620, protein: 48, carbs: 52, fat: 24, isPlanned: false),
        MealEntry(name: "Snack",     icon: "leaf.fill",           items: ["Greek yogurt", "Almonds"],                                   calories: 280, protein: 22, carbs: 18, fat: 14, isPlanned: false),
        MealEntry(name: "Dinner",    icon: "moon.fill",           items: ["Salmon", "Sweet potato", "Broccoli"],                        calories: 462, protein: 40, carbs: 47, fat: 8,  isPlanned: true),
    ]

    // MARK: - Activity

    static let weeklySteps: [ActivityDay] = [
        ActivityDay(day: "Mon", steps: 8234),
        ActivityDay(day: "Tue", steps: 9421),
        ActivityDay(day: "Wed", steps: 7856),
        ActivityDay(day: "Thu", steps: 10234),
        ActivityDay(day: "Fri", steps: 9876),
        ActivityDay(day: "Sat", steps: 11245),
        ActivityDay(day: "Sun", steps: 8421),
    ]

    static let healthMetrics: [HealthMetric] = [
        HealthMetric(title: "Avg Heart Rate",  value: "72 bpm",   subtitle: "Resting: 58 bpm", accent: .arPink,    icon: "heart.fill"),
        HealthMetric(title: "Active Energy",   value: "420 kcal", subtitle: "Goal: 500 kcal",  accent: .arPurple,  icon: "flame.fill"),
        HealthMetric(title: "Sleep",           value: "7.5 hrs",  subtitle: "Last night",      accent: .arPrimary, icon: "moon.fill"),
        HealthMetric(title: "Streak",          value: "15 days",  subtitle: "Personal best!",  accent: .arSuccess, icon: "bolt.fill"),
    ]

    static let achievements: [Achievement] = [
        Achievement(title: "Weekend Warrior",   subtitle: "11,245 steps on Saturday",    accent: .arPurple),
        Achievement(title: "Consistency King",  subtitle: "15-day activity streak",      accent: .arSuccess),
        Achievement(title: "Cardio Champion",   subtitle: "Burned 500+ kcal this week",  accent: .arWarning),
    ]

    // MARK: - Goals

    static let goals: [FitnessGoal] = [
        FitnessGoal(title: "Lose 10 lbs",                   category: "Weight Loss",  current: 6,    target: 10,  unit: "lbs",  deadline: "Aug 15, 2026", isOnTrack: true,  lowerIsBetter: false),
        FitnessGoal(title: "Run 5K under 25 min",           category: "Performance",  current: 26.5, target: 25,  unit: "min",  deadline: "Jul 30, 2026", isOnTrack: true,  lowerIsBetter: true),
        FitnessGoal(title: "Bench Press 185 lbs",           category: "Strength",     current: 165,  target: 185, unit: "lbs",  deadline: "Sep 1, 2026",  isOnTrack: true,  lowerIsBetter: false),
        FitnessGoal(title: "30-Day Yoga Challenge",         category: "Habit",        current: 18,   target: 30,  unit: "days", deadline: "Jun 30, 2026", isOnTrack: false, lowerIsBetter: false),
    ]

    static let milestones: [Milestone] = [
        Milestone(title: "Lost first 5 lbs",              date: "May 15, 2026", completed: true),
        Milestone(title: "Ran first sub-30min 5K",        date: "May 22, 2026", completed: true),
        Milestone(title: "Hit 10,000 steps for 7 days",   date: "May 28, 2026", completed: true),
        Milestone(title: "Completed 100 workouts",        date: "Jun 5, 2026",  completed: false),
    ]
}
