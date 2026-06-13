import SwiftUI

struct GoalsView: View {
    @State private var showAdd = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                ScreenHeader(
                    title: "Goals",
                    subtitle: "Track your milestones",
                    trailingButton: { AnyView(FabButton { showAdd = true }) }
                )
                .padding(.top, 8)

                // Overall stats
                OverallStatsCard()

                // AI recommendations
                AiGoalsCard()

                // Active goals
                VStack(alignment: .leading, spacing: 12) {
                    Text("Active Goals").font(.arSubhead()).foregroundColor(.arText)
                    if MockData.goals.isEmpty {
                        EmptyStateView(
                            icon: "target",
                            title: "No active goals",
                            message: "Set a goal to track your fitness milestones and stay motivated.",
                            accent: .arWarning,
                            action: { showAdd = true },
                            actionLabel: "Set Goal"
                        )
                    } else {
                        ForEach(MockData.goals) { goal in
                            GoalCard(goal: goal)
                        }
                    }
                }

                // Recent milestones
                MilestonesCard()

                // Weekly performance
                WeeklyPerformanceCard()

                Spacer().frame(height: 8)
            }
            .padding(.horizontal, 16)
        }
        .background(.clear)
        .sheet(isPresented: $showAdd) { AddGoalSheet(isPresented: $showAdd) }
    }
}

// MARK: - Overall stats

private struct OverallStatsCard: View {
    private var activeCount: Int { MockData.goals.count }
    private var avgProgress: Int {
        guard !MockData.goals.isEmpty else { return 0 }
        let sum = MockData.goals.reduce(0.0) { $0 + $1.progress }
        return Int((sum / Double(MockData.goals.count)) * 100)
    }
    private var completedCount: Int { MockData.milestones.filter(\.completed).count }

    var body: some View {
        AccentCardView(accent: .arWarning) {
            HStack(spacing: 0) {
                GoalStat(value: "\(activeCount)",    label: "Active Goals")
                Divider().frame(height: 32).background(Color.white.opacity(0.08))
                GoalStat(value: "\(completedCount)", label: "Completed")
                Divider().frame(height: 32).background(Color.white.opacity(0.08))
                GoalStat(value: "\(avgProgress)%",   label: "Avg Progress")
            }
            .padding(.vertical, 6)
        }
    }
}

private struct GoalStat: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.arNumMed()).foregroundColor(.arText)
            Text(label).font(.arMicro()).foregroundColor(.arTextSub)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
    }
}

// MARK: - AI Goals Card

private struct AiGoalsCard: View {
    var body: some View {
        FeatureCardView(
            accent: .arPrimary,
            bgColors: [Color(hex: "1a2030"), Color(hex: "121828"), Color(hex: "0e1220")]
        ) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "sparkles").foregroundColor(.arPrimary)
                    Text("AI Recommendations").font(.arSubhead()).foregroundColor(.arText)
                }

                VStack(spacing: 8) {
                    AiGoalRec(title: "Weight Loss — On Track",    detail: "You've lost 6 lbs so far. Maintain current calorie deficit to reach goal by Aug 15.", accent: .arSuccess)
                    AiGoalRec(title: "Running Performance",       detail: "Your 5K time improved by 1.5 min this month. 2 more training runs to hit target.", accent: .arPrimary)
                    AiGoalRec(title: "Yoga Challenge — At Risk",  detail: "You need to complete 12 sessions in 27 days. Consider adding morning sessions.", accent: .arDestructive, isAtRisk: true)
                }
            }
            .padding(16)
        }
    }
}

private struct AiGoalRec: View {
    let title: String
    let detail: String
    let accent: Color
    var isAtRisk: Bool = false

    var body: some View {
        HStack(spacing: 0) {
            if isAtRisk {
                accent.frame(width: 3)
                    .clipShape(RoundedRectangle(cornerRadius: 2))
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.arBodyMed()).foregroundColor(accent)
                Text(detail).font(.arCaption()).foregroundColor(.arTextSub)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Goal card

private struct GoalCard: View {
    let goal: FitnessGoal

    var body: some View {
        AccentCardView(accent: goal.statusColor) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(goal.title).font(.arSubhead()).foregroundColor(.arText)
                        Text(goal.category).font(.arCaption()).foregroundColor(.arTextSub)
                    }
                    Spacer()
                    ArBadge(text: goal.statusLabel, color: goal.statusColor)
                }

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(goal.lowerIsBetter ? String(format: "%.1f", goal.current) : "\(Int(goal.current))")
                        .font(.arNumMed())
                        .foregroundColor(.arText)
                    Text("/ \(goal.lowerIsBetter ? String(format: "%.0f", goal.target) : "\(Int(goal.target))") \(goal.unit)")
                        .font(.arBody())
                        .foregroundColor(.arTextSub)
                }

                ArProgressBar(progress: goal.progress, accent: goal.statusColor, height: 7)

                HStack {
                    HStack(spacing: 4) {
                        Image(systemName: "calendar").font(.system(size: 11)).foregroundColor(.arTextMuted)
                        Text(goal.deadline).font(.arMicro()).foregroundColor(.arTextMuted)
                    }
                    Spacer()
                    Text("\(Int(goal.progress * 100))%")
                        .font(.arLabel())
                        .foregroundColor(goal.statusColor)
                }
            }
            .padding(16)
        }
    }
}

// MARK: - Milestones

private struct MilestonesCard: View {
    var body: some View {
        AccentCardView(accent: .arPurple) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "calendar").foregroundColor(.arPurple)
                    Text("Recent Milestones").font(.arSubhead()).foregroundColor(.arText)
                }

                VStack(spacing: 8) {
                    ForEach(MockData.milestones) { milestone in
                        MilestoneRow(milestone: milestone)
                    }
                }
            }
            .padding(16)
        }
    }
}

private struct MilestoneRow: View {
    let milestone: Milestone

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: milestone.completed ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 18))
                .foregroundColor(milestone.completed ? .arSuccess : .arTextMuted)

            VStack(alignment: .leading, spacing: 1) {
                Text(milestone.title)
                    .font(.arBodyMed())
                    .foregroundColor(milestone.completed ? .arText : .arTextSub)
                Text(milestone.date)
                    .font(.arMicro())
                    .foregroundColor(.arTextMuted)
            }
            Spacer()
        }
    }
}

// MARK: - Weekly Performance

private struct WeeklyPerformanceCard: View {
    var body: some View {
        AccentCardView(accent: .arWarning) {
            VStack(alignment: .leading, spacing: 14) {
                Text("Weekly Performance").font(.arSubhead()).foregroundColor(.arText)

                PerfRow(label: "Calorie Goal Adherence",  percent: 0.92, accent: .arSuccess)
                PerfRow(label: "Workout Consistency",     percent: 0.85, accent: .arPrimary)
                PerfRow(label: "Step Goal Achievement",   percent: 0.78, accent: .arWarning)
            }
            .padding(16)
        }
    }
}

private struct PerfRow: View {
    let label:   String
    let percent: Double
    let accent:  Color

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                Text(label).font(.arCaption()).foregroundColor(.arTextSub)
                Spacer()
                Text("\(Int(percent * 100))%").font(.arLabel()).fontWeight(.semibold).foregroundColor(accent)
            }
            ArProgressBar(progress: percent, accent: accent, height: 6)
        }
    }
}

// MARK: - Add Goal Sheet

private struct AddGoalSheet: View {
    @Binding var isPresented: Bool
    @State private var title      = ""
    @State private var category   = "Weight Loss"
    @State private var target     = ""
    @State private var unit       = ""
    @State private var deadline   = Date().addingTimeInterval(60 * 60 * 24 * 60)

    private let categories = ["Weight Loss", "Strength", "Performance", "Habit", "Nutrition", "Cardio"]

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.arBg.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        LogField(label: "GOAL TITLE", placeholder: "e.g. Run 5K under 25 min", text: $title)

                        // Category picker
                        VStack(alignment: .leading, spacing: 8) {
                            Text("CATEGORY").font(.arLabel()).foregroundColor(.arTextSub).kerning(0.5)
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                                ForEach(categories, id: \.self) { cat in
                                    let on = category == cat
                                    Button { category = cat } label: {
                                        Text(cat)
                                            .font(.arMicro()).fontWeight(.medium)
                                            .foregroundColor(on ? .white : .arTextSub)
                                            .lineLimit(1).minimumScaleFactor(0.8)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 9)
                                            .background(on ? Color.arPrimary : Color.white.opacity(0.05))
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
                                            .overlay(RoundedRectangle(cornerRadius: 8)
                                                .stroke(on ? Color.arPrimary : Color.white.opacity(0.08), lineWidth: 1))
                                    }
                                    .buttonStyle(.plain)
                                    .animation(.easeInOut(duration: 0.15), value: on)
                                }
                            }
                        }

                        HStack(spacing: 12) {
                            LogField(label: "TARGET VALUE", placeholder: "10", text: $target, keyboard: .decimalPad)
                            LogField(label: "UNIT", placeholder: "lbs / min / days", text: $unit)
                        }

                        // Deadline picker
                        VStack(alignment: .leading, spacing: 8) {
                            Text("DEADLINE").font(.arLabel()).foregroundColor(.arTextSub).kerning(0.5)
                            DatePicker("", selection: $deadline, in: Date()..., displayedComponents: .date)
                                .datePickerStyle(.compact)
                                .colorScheme(.dark)
                                .tint(Color.arPrimary)
                                .padding(.horizontal, 14).padding(.vertical, 10)
                                .background(Color.white.opacity(0.04))
                                .clipShape(RoundedRectangle(cornerRadius: 11))
                                .overlay(RoundedRectangle(cornerRadius: 11)
                                    .stroke(Color.white.opacity(0.08), lineWidth: 1))
                        }

                        Button {
                            isPresented = false
                        } label: {
                            Text("Create Goal")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity).padding(.vertical, 15)
                                .background(Color.arWarning)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .buttonStyle(.plain)
                        .disabled(title.isEmpty || target.isEmpty)
                        .opacity(title.isEmpty || target.isEmpty ? 0.4 : 1)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("New Goal")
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
    GoalsView()
}
