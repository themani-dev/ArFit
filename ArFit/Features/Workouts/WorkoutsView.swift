import SwiftUI

struct WorkoutsView: View {
    @State private var selectedType: WorkoutSession.WorkoutType? = nil
    @State private var showAdd = false

    private var filtered: [WorkoutSession] {
        guard let t = selectedType else { return MockData.workouts }
        return MockData.workouts.filter { $0.type == t }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                // Header
                ScreenHeader(
                    title: "Workouts",
                    subtitle: "Track your fitness journey",
                    trailingButton: { AnyView(FabButton { showAdd = true }) }
                )
                .padding(.top, 8)

                // Stats row
                HStack(spacing: 0) {
                    WorkoutStat(label: "This Week", value: "12", unit: "sessions")
                    Divider().frame(height: 32).background(Color.white.opacity(0.08))
                    WorkoutStat(label: "Total Time", value: "8.5", unit: "hours")
                    Divider().frame(height: 32).background(Color.white.opacity(0.08))
                    WorkoutStat(label: "Calories", value: "3.2k", unit: "kcal")
                }
                .arCard()
                .padding(.vertical, 4)

                // Filter tabs
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(label: "All", isSelected: selectedType == nil) { selectedType = nil }
                        ForEach(WorkoutSession.WorkoutType.allCases, id: \.self) { t in
                            FilterChip(label: t.rawValue, color: t.color, isSelected: selectedType == t) {
                                selectedType = selectedType == t ? nil : t
                            }
                        }
                    }
                    .padding(.horizontal, 2)
                }

                // Workout cards
                VStack(spacing: 12) {
                    ForEach(filtered) { workout in
                        WorkoutCard(workout: workout)
                    }
                }

                // AI recommendations
                AiWorkoutCard()

                Spacer().frame(height: 8)
            }
            .padding(.horizontal, 16)
        }
        .background(.clear)
    }
}

// MARK: - Sub-views

private struct WorkoutStat: View {
    let label: String
    let value: String
    let unit: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.arNumMed()).foregroundColor(.arText)
            Text(unit).font(.arMicro()).foregroundColor(.arTextMuted)
            Text(label).font(.arLabel()).foregroundColor(.arTextSub)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
    }
}

struct FilterChip: View {
    let label: String
    var color: Color = .arPrimary
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.arLabel())
                .foregroundColor(isSelected ? .white : .arTextSub)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? color : Color(hex: "2a2a2a"))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(isSelected ? color : Color.white.opacity(0.08), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }
}

private struct WorkoutCard: View {
    let workout: WorkoutSession

    var body: some View {
        AccentCardView(accent: workout.type.color) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(workout.name).font(.arSubhead()).foregroundColor(.arText)
                        Text(workout.dateLabel).font(.arCaption()).foregroundColor(.arTextSub)
                    }
                    Spacer()
                    ArBadge(text: workout.type.rawValue, color: workout.type.color)
                }

                HStack(spacing: 0) {
                    WorkoutDetail(icon: "clock.fill", value: "\(workout.duration)", unit: "min")
                    Divider().frame(height: 24).background(Color.white.opacity(0.08))
                    WorkoutDetail(icon: "flame.fill",  value: "\(workout.calories)", unit: "kcal")
                    Divider().frame(height: 24).background(Color.white.opacity(0.08))
                    WorkoutDetail(icon: "list.bullet", value: "\(workout.exerciseCount)", unit: "exercises")
                }
            }
            .padding(16)
        }
    }
}

private struct WorkoutDetail: View {
    let icon: String
    let value: String
    let unit: String

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 11)).foregroundColor(.arTextSub)
            Text(value).font(.arBodyMed()).foregroundColor(.arText)
            Text(unit).font(.arMicro()).foregroundColor(.arTextMuted)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct AiWorkoutCard: View {
    var body: some View {
        FeatureCardView(
            accent: .arPurple,
            bgColors: [Color(hex: "1e1a28"), Color(hex: "18141e"), Color(hex: "120f16")]
        ) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "sparkles").foregroundColor(.arPurple)
                    Text("AI Recommendations").font(.arSubhead()).foregroundColor(.arText)
                }

                VStack(spacing: 8) {
                    AiWorkoutRec(title: "Rest Day Tomorrow", detail: "3 consecutive strength days detected. Recovery will improve performance.")
                    AiWorkoutRec(title: "Add Cardio", detail: "You're ahead on strength — add a 20 min cardio session to balance the week.")
                }
            }
            .padding(16)
        }
    }
}

private struct AiWorkoutRec: View {
    let title: String
    let detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.arBodyMed()).foregroundColor(.arText)
            Text(detail).font(.arCaption()).foregroundColor(.arTextSub)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

#Preview {
    WorkoutsView()
}
