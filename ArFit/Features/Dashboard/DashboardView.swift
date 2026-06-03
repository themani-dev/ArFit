import SwiftUI

struct DashboardView: View {
    private let today = Date().formatted(.dateTime.weekday(.wide).month(.wide).day())

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                // Header
                ScreenHeader(title: "Welcome Back!", subtitle: today)
                    .padding(.top, 8)

                // 2×2 stat grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    StatCard(
                        title: "Calories",
                        current: "\(MockData.caloriesConsumed)",
                        goal: "\(MockData.caloriesGoal)",
                        unit: "kcal",
                        progress: Double(MockData.caloriesConsumed) / Double(MockData.caloriesGoal),
                        accent: .arWarning
                    )
                    StatCard(
                        title: "Protein",
                        current: "\(MockData.proteinConsumed)",
                        goal: "\(MockData.proteinGoal)",
                        unit: "g",
                        progress: Double(MockData.proteinConsumed) / Double(MockData.proteinGoal),
                        accent: .arSuccess
                    )
                    StatCard(
                        title: "Steps",
                        current: "\(MockData.stepsToday.formatted())",
                        goal: "10k",
                        unit: "",
                        progress: Double(MockData.stepsToday) / Double(MockData.stepsGoal),
                        accent: .arPrimary
                    )
                    StatCard(
                        title: "Workouts",
                        current: "\(MockData.workoutsToday)",
                        goal: "\(MockData.workoutsGoal)",
                        unit: "sessions",
                        progress: Double(MockData.workoutsToday) / Double(MockData.workoutsGoal),
                        accent: .arPurple
                    )
                }

                // AI Coach card
                AiCoachCard()

                // Weekly progress
                WeeklyProgressCard()

                // Recent activity
                RecentActivityCard()

                Spacer().frame(height: 8)
            }
            .padding(.horizontal, 16)
        }
        .background(.clear)
    }
}

// MARK: - AI Coach Card

private struct AiCoachCard: View {
    var body: some View {
        FeatureCardView(
            accent: .arWarning,
            bgColors: [Color(hex: "2a2218"), Color(hex: "1e1a12"), Color(hex: "141210")]
        ) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "sparkles")
                        .foregroundColor(.arWarning)
                    Text("AI Coach Suggestions")
                        .font(.arSubhead())
                        .foregroundColor(.arText)
                }

                VStack(alignment: .leading, spacing: 8) {
                    AiSuggestion(dot: .arWarning, text: "You're 353 kcal short of your goal — consider a protein-rich snack.")
                    AiSuggestion(dot: .arSuccess, text: "Great protein intake today! You're 86% to your goal.")
                    AiSuggestion(dot: .arPrimary, text: "1,579 more steps will complete your daily step goal.")
                }
            }
            .padding(16)
        }
    }
}

private struct AiSuggestion: View {
    let dot: Color
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Circle().fill(dot).frame(width: 6, height: 6).padding(.top, 5)
            Text(text)
                .font(.arCaption())
                .foregroundColor(Color(hex: "cccccc"))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Weekly Progress Card

private struct WeeklyProgressCard: View {
    var body: some View {
        AccentCardView(accent: .arPrimary) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Weekly Progress")
                        .font(.arSubhead())
                        .foregroundColor(.arText)
                    Spacer()
                    ArBadge(text: "5 / 7 days", color: .arPrimary)
                }

                VStack(spacing: 6) {
                    WeeklyRow(label: "Workout Streak",  value: "5 days",    accent: .arSuccess)
                    WeeklyRow(label: "Avg Calories",    value: "2,045 kcal", accent: .arWarning)
                    WeeklyRow(label: "Avg Steps",       value: "9,234",      accent: .arPrimary)
                }
            }
            .padding(16)
        }
    }
}

private struct WeeklyRow: View {
    let label: String
    let value: String
    let accent: Color

    var body: some View {
        HStack {
            Circle().fill(accent).frame(width: 6, height: 6)
            Text(label).font(.arCaption()).foregroundColor(.arTextSub)
            Spacer()
            Text(value).font(.arCaption()).fontWeight(.semibold).foregroundColor(.arText)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.03))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Recent Activity Card

private struct RecentActivityCard: View {
    var body: some View {
        AccentCardView(accent: .arPurple) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Recent Activity")
                    .font(.arSubhead())
                    .foregroundColor(.arText)

                VStack(spacing: 8) {
                    ForEach(MockData.recentActivity) { item in
                        RecentRow(item: item)
                    }
                }
            }
            .padding(16)
        }
    }
}

private struct RecentRow: View {
    let item: RecentActivityItem

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: item.icon)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(item.accent)
                .frame(width: 34, height: 34)
                .background(item.accent.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 2) {
                Text(item.title).font(.arBodyMed()).foregroundColor(.arText)
                Text(item.detail).font(.arMicro()).foregroundColor(.arTextSub)
            }
            Spacer()
            Text(item.time)
                .font(.arMicro())
                .foregroundColor(.arTextMuted)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            LinearGradient(colors: [Color(hex: "282828"), Color(hex: "1c1c1c")], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.06), lineWidth: 1))
    }
}

#Preview {
    DashboardView()
}
