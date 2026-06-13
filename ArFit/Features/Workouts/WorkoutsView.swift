import SwiftUI

struct WorkoutsView: View {
    @State private var selectedType: WorkoutSession.WorkoutType? = nil
    @State private var showAdd = false
    @State private var tappedWorkout: WorkoutSession? = nil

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
                if filtered.isEmpty {
                    EmptyStateView(
                        icon: "dumbbell",
                        title: "No workouts found",
                        message: selectedType == nil
                            ? "Log your first workout to get started."
                            : "No \(selectedType!.rawValue.lowercased()) sessions yet. Log one to track your progress.",
                        accent: selectedType?.color ?? .arPrimary,
                        action: { showAdd = true },
                        actionLabel: "Log Workout"
                    )
                } else {
                    VStack(spacing: 12) {
                        ForEach(filtered) { workout in
                            Button { tappedWorkout = workout } label: {
                                WorkoutCard(workout: workout)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                // AI recommendations
                AiWorkoutCard()

                Spacer().frame(height: 8)
            }
            .padding(.horizontal, 16)
        }
        .background(.clear)
        .sheet(isPresented: $showAdd) { LogWorkoutSheet(isPresented: $showAdd) }
        .sheet(item: $tappedWorkout) { workout in WorkoutDetailSheet(workout: workout) }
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
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.arTextMuted)
                        .padding(.leading, 8)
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

// MARK: - Log Workout Sheet

struct LogWorkoutSheet: View {
    @Binding var isPresented: Bool
    @State private var name      = ""
    @State private var type      = WorkoutSession.WorkoutType.strength
    @State private var duration  = ""
    @State private var calories  = ""
    @State private var notes     = ""
    @State private var didSubmit = false

    private var canSubmit: Bool { !name.isEmpty && !duration.isEmpty }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.arBg.ignoresSafeArea()
                if didSubmit {
                    // Success state
                    VStack(spacing: 16) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 56))
                            .foregroundColor(.arSuccess)
                            .transition(.scale.combined(with: .opacity))
                        Text("Workout Logged!")
                            .font(.arTitle()).foregroundColor(.arText)
                        Text("\(name) • \(duration) min")
                            .font(.arBody()).foregroundColor(.arTextSub)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .transition(.opacity)
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 16) {
                            LogField(label: "WORKOUT NAME", placeholder: "e.g. Upper Body Strength", text: $name)

                            VStack(alignment: .leading, spacing: 8) {
                                Text("TYPE")
                                    .font(.arLabel()).foregroundColor(.arTextSub).kerning(0.5)
                                HStack(spacing: 8) {
                                    ForEach(WorkoutSession.WorkoutType.allCases, id: \.self) { t in
                                        let on = type == t
                                        Button { type = t } label: {
                                            Text(t.rawValue)
                                                .font(.arCaption())
                                                .foregroundColor(on ? .white : .arTextSub)
                                                .padding(.horizontal, 14).padding(.vertical, 8)
                                                .background(on ? t.color : Color.white.opacity(0.05))
                                                .clipShape(Capsule())
                                                .overlay(Capsule().stroke(on ? t.color : Color.white.opacity(0.1), lineWidth: 1))
                                        }
                                        .buttonStyle(.plain)
                                        .animation(.easeInOut(duration: 0.15), value: on)
                                    }
                                }
                            }

                            HStack(spacing: 12) {
                                LogField(label: "DURATION (min)", placeholder: "45", text: $duration, keyboard: .numberPad)
                                LogField(label: "CALORIES (kcal)", placeholder: "320", text: $calories, keyboard: .numberPad)
                            }

                            LogField(label: "NOTES (optional)", placeholder: "How did it feel?", text: $notes)

                            Button {
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                    didSubmit = true
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                                    isPresented = false
                                }
                            } label: {
                                Text("Log Workout")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity).padding(.vertical, 15)
                                    .background(canSubmit ? Color.arPrimary : Color.arPrimary.opacity(0.4))
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                            .buttonStyle(.plain)
                            .disabled(!canSubmit)
                        }
                        .padding(20)
                    }
                }
            }
            .navigationTitle("Log Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color(hex: "161616"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }.foregroundColor(.arTextSub)
                }
            }
        }
    }
}

// MARK: - Workout Detail Sheet

private struct WorkoutDetailSheet: View {
    let workout: WorkoutSession

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.arBg.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        // Header stats
                        AccentCardView(accent: workout.type.color) {
                            VStack(spacing: 16) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(workout.name).font(.arTitle()).foregroundColor(.arText)
                                        Text(workout.dateLabel).font(.arCaption()).foregroundColor(.arTextSub)
                                    }
                                    Spacer()
                                    ArBadge(text: workout.type.rawValue, color: workout.type.color)
                                }
                                HStack(spacing: 0) {
                                    DetailStat(icon: "clock.fill",  value: "\(workout.duration)", unit: "min",       accent: workout.type.color)
                                    Divider().frame(height: 32).background(Color.white.opacity(0.08))
                                    DetailStat(icon: "flame.fill",  value: "\(workout.calories)", unit: "kcal",      accent: .arWarning)
                                    Divider().frame(height: 32).background(Color.white.opacity(0.08))
                                    DetailStat(icon: "list.bullet", value: "\(workout.exerciseCount)", unit: "exercises", accent: .arPrimary)
                                }
                            }
                            .padding(16)
                        }

                        // Exercise breakdown
                        AccentCardView(accent: workout.type.color) {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("EXERCISES")
                                    .font(.arLabel()).foregroundColor(.arTextSub).kerning(0.5)
                                ForEach(Array(workout.exercises.enumerated()), id: \.element.id) { i, ex in
                                    HStack {
                                        Text("\(i + 1)")
                                            .font(.arMicro())
                                            .foregroundColor(.arTextMuted)
                                            .frame(width: 18)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(ex.name)
                                                .font(.arBodyMed()).foregroundColor(.arText)
                                            Text(ex.weight)
                                                .font(.arMicro()).foregroundColor(.arTextSub)
                                        }
                                        Spacer()
                                        Text("\(ex.sets) × \(ex.reps)")
                                            .font(.arCaption())
                                            .foregroundColor(workout.type.color)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 4)
                                            .background(workout.type.color.opacity(0.12))
                                            .clipShape(Capsule())
                                    }
                                    if i < workout.exercises.count - 1 {
                                        Rectangle().fill(Color.white.opacity(0.05)).frame(height: 1)
                                    }
                                }
                            }
                            .padding(16)
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Workout Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color(hex: "161616"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }
}

private struct DetailStat: View {
    let icon: String; let value: String; let unit: String; let accent: Color
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 13)).foregroundColor(accent)
            Text(value).font(.arSubhead()).foregroundColor(.arText)
            Text(unit).font(.arMicro()).foregroundColor(.arTextMuted)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 8)
    }
}

// MARK: - Shared log field

struct LogField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.arLabel()).foregroundColor(.arTextSub).kerning(0.5)
            TextField(placeholder, text: $text)
                .font(.arBody()).foregroundColor(.arText)
                .keyboardType(keyboard)
                .padding(.horizontal, 14).padding(.vertical, 12)
                .background(Color.white.opacity(0.04))
                .clipShape(RoundedRectangle(cornerRadius: 11))
                .overlay(RoundedRectangle(cornerRadius: 11).stroke(Color.white.opacity(0.08), lineWidth: 1))
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    WorkoutsView()
}
