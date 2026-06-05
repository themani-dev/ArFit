import SwiftUI
import Charts

struct ActivityView: View {
    @State private var showLog = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                ScreenHeader(
                    title: "Activity",
                    subtitle: "Monitor your daily movement",
                    trailingButton: { AnyView(FabButton { showLog = true }) }
                )
                .padding(.top, 8)

                // Steps progress
                StepsProgressCard()

                // Activity rings
                ActivityRingsCard()

                // Weekly steps chart
                WeeklyStepsChart()

                // Health metrics grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(MockData.healthMetrics) { metric in
                        HealthMetricCard(metric: metric)
                    }
                }

                // Achievements
                AchievementsCard()

                Spacer().frame(height: 8)
            }
            .padding(.horizontal, 16)
        }
        .background(.clear)
        .sheet(isPresented: $showLog) { LogActivitySheet(isPresented: $showLog) }
    }
}

// MARK: - Steps Progress

private struct StepsProgressCard: View {
    let steps    = MockData.stepsToday
    let goal     = MockData.stepsGoal
    var progress: Double { Double(steps) / Double(goal) }
    var remaining: Int { goal - steps }

    var body: some View {
        FeatureCardView(
            accent: .arPrimary,
            bgColors: [Color(hex: "1a2030"), Color(hex: "121828"), Color(hex: "0e1220")]
        ) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "figure.walk").foregroundColor(.arPrimary)
                    Text("Steps Today").font(.arSubhead()).foregroundColor(.arText)
                    Spacer()
                    Text("Goal: \(goal.formatted())").font(.arCaption()).foregroundColor(.arTextSub)
                }

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(steps.formatted())
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.arText)
                    Text("steps")
                        .font(.arBody())
                        .foregroundColor(.arTextSub)
                }

                ArProgressBar(progress: progress, accent: .arPrimary, height: 8)

                Text("\(remaining.formatted()) steps to go!")
                    .font(.arCaption())
                    .foregroundColor(.arTextSub)
            }
            .padding(16)
        }
    }
}

// MARK: - Activity Rings

private struct ActivityRingsCard: View {
    var body: some View {
        AccentCardView(accent: .arPink) {
            VStack(alignment: .leading, spacing: 16) {
                Text("Activity Rings").font(.arSubhead()).foregroundColor(.arText)

                HStack(spacing: 0) {
                    RingTile(label: "Move",     current: "420", goal: "500", unit: "kcal", progress: 0.84, color: .arPink)
                    Divider().frame(height: 60).background(Color.white.opacity(0.08))
                    RingTile(label: "Exercise", current: "20",  goal: "30",  unit: "min",  progress: 0.67, color: .arSuccess)
                    Divider().frame(height: 60).background(Color.white.opacity(0.08))
                    RingTile(label: "Stand",    current: "11",  goal: "12",  unit: "hrs",  progress: 0.92, color: .arPrimary)
                }
            }
            .padding(16)
        }
    }
}

private struct RingTile: View {
    let label:    String
    let current:  String
    let goal:     String
    let unit:     String
    let progress: Double
    let color:    Color

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                ActivityRing(progress: progress, color: color, lineWidth: 8)
                Text("\(Int(progress * 100))%")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.arText)
            }
            .frame(width: 60, height: 60)

            VStack(spacing: 2) {
                Text(label).font(.arLabel()).foregroundColor(.arTextSub)
                Text("\(current)/\(goal)").font(.arMicro()).foregroundColor(.arText)
                Text(unit).font(.arMicro()).foregroundColor(.arTextMuted)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Weekly Steps Chart

private struct WeeklyStepsChart: View {
    var body: some View {
        AccentCardView(accent: .arPrimary) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Weekly Steps").font(.arSubhead()).foregroundColor(.arText)

                Chart(MockData.weeklySteps) { day in
                    AreaMark(
                        x: .value("Day", day.day),
                        y: .value("Steps", day.steps)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.arPrimary.opacity(0.5), Color.arPrimary.opacity(0.0)],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .interpolationMethod(.catmullRom)

                    LineMark(
                        x: .value("Day", day.day),
                        y: .value("Steps", day.steps)
                    )
                    .foregroundStyle(Color.arPrimary)
                    .lineStyle(StrokeStyle(lineWidth: 2))
                    .interpolationMethod(.catmullRom)

                    PointMark(
                        x: .value("Day", day.day),
                        y: .value("Steps", day.steps)
                    )
                    .foregroundStyle(Color.arPrimary)
                    .symbolSize(20)
                }
                .frame(height: 140)
                .chartXAxis {
                    AxisMarks(values: .automatic) {
                        AxisValueLabel()
                            .foregroundStyle(Color.arTextSub)
                            .font(.arMicro())
                    }
                }
                .chartYAxis {
                    AxisMarks(values: .automatic) {
                        AxisGridLine().foregroundStyle(Color.white.opacity(0.06))
                        AxisValueLabel().foregroundStyle(Color.arTextMuted).font(.arMicro())
                    }
                }
                .chartXScale(domain: MockData.weeklySteps.map(\.day))
            }
            .padding(16)
        }
    }
}

// MARK: - Health Metric card

private struct HealthMetricCard: View {
    let metric: HealthMetric

    var body: some View {
        AccentCardView(accent: metric.accent) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: metric.icon)
                        .font(.system(size: 14))
                        .foregroundColor(metric.accent)
                        .frame(width: 32, height: 32)
                        .background(metric.accent.opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    Spacer()
                }

                Text(metric.value)
                    .font(.arNumMed())
                    .foregroundColor(.arText)

                VStack(alignment: .leading, spacing: 1) {
                    Text(metric.title).font(.arLabel()).foregroundColor(.arTextSub)
                    Text(metric.subtitle).font(.arMicro()).foregroundColor(.arTextMuted)
                }
            }
            .padding(14)
        }
    }
}

// MARK: - Achievements

private struct AchievementsCard: View {
    var body: some View {
        AccentCardView(accent: .arPurple) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Recent Achievements").font(.arSubhead()).foregroundColor(.arText)
                    Spacer()
                    ArBadge(text: "3 this week", color: .arPurple)
                }

                VStack(spacing: 8) {
                    ForEach(MockData.achievements) { ach in
                        AchievementRow(achievement: ach)
                    }
                }
            }
            .padding(16)
        }
    }
}

private struct AchievementRow: View {
    let achievement: Achievement

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 16))
                .foregroundColor(achievement.accent)
                .frame(width: 36, height: 36)
                .background(achievement.accent.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 2) {
                Text(achievement.title).font(.arBodyMed()).foregroundColor(.arText)
                Text(achievement.subtitle).font(.arMicro()).foregroundColor(.arTextSub)
            }
            Spacer()
        }
        .padding(12)
        .background(achievement.accent.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(achievement.accent.opacity(0.15), lineWidth: 1))
    }
}

// MARK: - Log Activity Sheet

private struct LogActivitySheet: View {
    @Binding var isPresented: Bool
    @State private var activityName = ""
    @State private var duration     = ""
    @State private var calories     = ""
    @State private var steps        = ""
    @State private var notes        = ""

    private let suggestions = ["Walking", "Running", "Cycling", "Swimming", "Yoga", "Hiking", "Jump Rope"]

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.arBg.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        // Quick suggestions
                        VStack(alignment: .leading, spacing: 8) {
                            Text("QUICK SELECT").font(.arLabel()).foregroundColor(.arTextSub).kerning(0.5)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(suggestions, id: \.self) { s in
                                        Button { activityName = s } label: {
                                            Text(s)
                                                .font(.arCaption())
                                                .foregroundColor(activityName == s ? .white : .arTextSub)
                                                .padding(.horizontal, 14).padding(.vertical, 8)
                                                .background(activityName == s ? Color.arPrimary : Color.white.opacity(0.05))
                                                .clipShape(Capsule())
                                                .overlay(Capsule().stroke(activityName == s ? Color.arPrimary : Color.white.opacity(0.1), lineWidth: 1))
                                        }
                                        .buttonStyle(.plain)
                                        .animation(.easeInOut(duration: 0.15), value: activityName == s)
                                    }
                                }
                            }
                        }

                        LogField(label: "ACTIVITY NAME", placeholder: "e.g. Morning Walk", text: $activityName)

                        HStack(spacing: 12) {
                            LogField(label: "DURATION (min)", placeholder: "30",  text: $duration, keyboard: .numberPad)
                            LogField(label: "CALORIES (kcal)", placeholder: "180", text: $calories, keyboard: .numberPad)
                        }

                        LogField(label: "STEPS (optional)", placeholder: "3,500", text: $steps, keyboard: .numberPad)
                        LogField(label: "NOTES (optional)", placeholder: "How did it feel?", text: $notes)

                        Button {
                            isPresented = false
                        } label: {
                            Text("Log Activity")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity).padding(.vertical, 15)
                                .background(Color.arPrimary)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .buttonStyle(.plain)
                        .disabled(activityName.isEmpty || duration.isEmpty)
                        .opacity(activityName.isEmpty || duration.isEmpty ? 0.4 : 1)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Log Activity")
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

#Preview {
    ActivityView()
}
