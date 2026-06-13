import SwiftUI

struct NutritionView: View {
    @State private var showAdd    = false
    @State private var waterMl    = 750
    private let waterGoalMl       = 2500
    private let carbsConsumed     = 185;  private let carbsGoal  = 220
    private let fatsConsumed      = 58;   private let fatsGoal   = 65

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                // Header
                ScreenHeader(
                    title: "Nutrition",
                    subtitle: "Fuel your performance",
                    trailingButton: { AnyView(FabButton { showAdd = true }) }
                )
                .padding(.top, 8)

                // Calorie overview
                CalorieOverviewCard()

                // Macros
                MacrosCard(carbsConsumed: carbsConsumed, carbsGoal: carbsGoal,
                           fatsConsumed: fatsConsumed, fatsGoal: fatsGoal)

                // AI Insights
                AiNutritionCard()

                // Water tracker
                WaterTrackerCard(waterMl: $waterMl, goalMl: waterGoalMl)

                // Meals
                VStack(alignment: .leading, spacing: 12) {
                    Text("Today's Meals")
                        .font(.arSubhead())
                        .foregroundColor(.arText)

                    ForEach(MockData.meals) { meal in
                        MealCard(meal: meal)
                    }
                }

                // Weekly averages
                WeeklyAveragesCard()

                Spacer().frame(height: 8)
            }
            .padding(.horizontal, 16)
        }
        .background(.clear)
        .sheet(isPresented: $showAdd) { LogMealSheet(isPresented: $showAdd) }
    }
}

// MARK: - Calorie overview

private struct CalorieOverviewCard: View {
    let consumed = MockData.caloriesConsumed
    let goal     = MockData.caloriesGoal
    var remaining: Int { goal - consumed }
    var progress: Double { Double(consumed) / Double(goal) }

    var body: some View {
        AccentCardView(accent: .arSuccess) {
            VStack(spacing: 12) {
                VStack(spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(consumed.formatted())")
                            .font(.arNumLarge())
                            .foregroundColor(.arText)
                        Text("/ \(goal.formatted()) kcal")
                            .font(.arBody())
                            .foregroundColor(.arTextSub)
                    }
                    Text("\(remaining.formatted()) kcal remaining")
                        .font(.arCaption())
                        .foregroundColor(.arTextMuted)
                }

                ArProgressBar(progress: progress, accent: .arSuccess, height: 8)
            }
            .padding(16)
            .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Macros card

private struct MacrosCard: View {
    let carbsConsumed: Int; let carbsGoal: Int
    let fatsConsumed: Int;  let fatsGoal: Int

    var body: some View {
        AccentCardView(accent: .arPrimary) {
            VStack(alignment: .leading, spacing: 14) {
                Text("Macronutrients").font(.arSubhead()).foregroundColor(.arText)

                MacroRow(label: "Protein", current: MockData.proteinConsumed, goal: MockData.proteinGoal, unit: "g", accent: .arSuccess)
                MacroRow(label: "Carbs",   current: carbsConsumed, goal: carbsGoal, unit: "g", accent: .arWarning)
                MacroRow(label: "Fats",    current: fatsConsumed,  goal: fatsGoal,  unit: "g", accent: .arPurple)
            }
            .padding(16)
        }
    }
}

private struct MacroRow: View {
    let label: String
    let current: Int
    let goal: Int
    let unit: String
    let accent: Color

    var progress: Double { Double(current) / Double(goal) }

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                Text(label).font(.arBodyMed()).foregroundColor(.arText)
                Spacer()
                Text("\(current)\(unit)").font(.arBodyMed()).foregroundColor(accent)
                Text("/ \(goal)\(unit)").font(.arCaption()).foregroundColor(.arTextSub)
            }
            ArProgressBar(progress: progress, accent: accent, height: 6)
        }
    }
}

// MARK: - AI Nutrition Insights

private struct AiNutritionCard: View {
    var body: some View {
        FeatureCardView(
            accent: .arWarning,
            bgColors: [Color(hex: "2a2218"), Color(hex: "1e1a12"), Color(hex: "141210")]
        ) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "sparkles").foregroundColor(.arWarning)
                    Text("Nutrition Insights").font(.arSubhead()).foregroundColor(.arText)
                }

                HStack(spacing: 10) {
                    InsightBox(title: "Protein Timing", detail: "Add protein within 30 min post-workout", accent: .arSuccess)
                    InsightBox(title: "Evening Nutrition", detail: "Light dinner tonight — under 500 kcal", accent: .arWarning)
                    InsightBox(title: "Hydration", detail: "Aim for 2.5L of water today", accent: .arPrimary)
                }
            }
            .padding(16)
        }
    }
}

private struct InsightBox: View {
    let title: String
    let detail: String
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(accent)
            Text(detail)
                .font(.arMicro())
                .foregroundColor(.arTextSub)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(accent.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(accent.opacity(0.2), lineWidth: 1))
    }
}

// MARK: - Meal card

private struct MealCard: View {
    let meal: MealEntry

    var body: some View {
        VStack(spacing: 0) {
            // Planned top border
            if meal.isPlanned {
                Color.arTextMuted.opacity(0.4).frame(height: 1)
            }

            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    HStack(spacing: 10) {
                        Image(systemName: meal.icon)
                            .font(.system(size: 14))
                            .foregroundColor(.arWarning)
                            .frame(width: 36, height: 36)
                            .background(Color.arWarning.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 10))

                        Text(meal.name).font(.arSubhead()).foregroundColor(.arText)
                    }
                    Spacer()
                    if meal.isPlanned { ArBadge(text: "Planned", color: .arTextSub) }
                    Text("\(meal.calories) kcal").font(.arBodyMed()).foregroundColor(.arText)
                }

                Text(meal.items.joined(separator: ", "))
                    .font(.arCaption())
                    .foregroundColor(.arTextSub)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 0) {
                    MacroTag(label: "P", value: "\(meal.protein)g", accent: .arSuccess)
                    MacroTag(label: "C", value: "\(meal.carbs)g",   accent: .arWarning)
                    MacroTag(label: "F", value: "\(meal.fat)g",     accent: .arPurple)
                }
            }
            .padding(14)
        }
        .background(
            LinearGradient(colors: [Color.arCardTop, Color.arCard, Color.arCardBot], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(
                    meal.isPlanned ? Color.white.opacity(0.18) : Color.white.opacity(0.07),
                    style: meal.isPlanned ? StrokeStyle(lineWidth: 1, dash: [5, 4]) : StrokeStyle(lineWidth: 1)
                )
        )
        .shadow(color: Color.black.opacity(0.4), radius: 8, y: 4)
    }
}

private struct MacroTag: View {
    let label: String
    let value: String
    let accent: Color

    var body: some View {
        HStack(spacing: 4) {
            Text(label).font(.arLabel()).foregroundColor(accent)
            Text(value).font(.arCaption()).foregroundColor(.arTextSub)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Weekly averages

private struct WeeklyAveragesCard: View {
    var body: some View {
        AccentCardView(accent: .arPrimary) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Weekly Averages").font(.arSubhead()).foregroundColor(.arText)

                HStack(spacing: 0) {
                    AvgStat(label: "Daily Cal", value: "2,045", unit: "kcal")
                    Divider().frame(height: 28).background(Color.white.opacity(0.08))
                    AvgStat(label: "Protein",   value: "152", unit: "g/day")
                    Divider().frame(height: 28).background(Color.white.opacity(0.08))
                    AvgStat(label: "Carbs",     value: "198", unit: "g/day")
                    Divider().frame(height: 28).background(Color.white.opacity(0.08))
                    AvgStat(label: "Fats",      value: "61", unit: "g/day")
                }
            }
            .padding(16)
        }
    }
}

private struct AvgStat: View {
    let label: String
    let value: String
    let unit: String

    var body: some View {
        VStack(spacing: 2) {
            Text(value).font(.arSubhead()).foregroundColor(.arText)
            Text(unit).font(.arMicro()).foregroundColor(.arTextMuted)
            Text(label).font(.arLabel()).foregroundColor(.arTextSub)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Water Tracker

private struct WaterTrackerCard: View {
    @Binding var waterMl: Int
    let goalMl: Int
    var progress: Double { min(Double(waterMl) / Double(goalMl), 1.0) }
    var remaining: Int { max(goalMl - waterMl, 0) }

    var body: some View {
        AccentCardView(accent: .arPrimary) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    HStack(spacing: 6) {
                        Image(systemName: "drop.fill").foregroundColor(.arPrimary)
                        Text("Water").font(.arSubhead()).foregroundColor(.arText)
                    }
                    Spacer()
                    Text("\(remaining > 0 ? "\(remaining)ml to go" : "Goal reached! 🎉")")
                        .font(.arMicro()).foregroundColor(.arTextSub)
                }

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(waterMl)")
                        .font(.arNumMed()).foregroundColor(.arText)
                    Text("/ \(goalMl) ml")
                        .font(.arCaption()).foregroundColor(.arTextSub)
                }

                ArProgressBar(progress: progress, accent: .arPrimary, height: 6)

                // Quick-add buttons
                HStack(spacing: 8) {
                    ForEach([250, 500, 750], id: \.self) { amount in
                        Button { waterMl = min(waterMl + amount, goalMl + 500) } label: {
                            Text("+\(amount)ml")
                                .font(.arCaption())
                                .foregroundColor(.arPrimary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(Color.arPrimary.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .overlay(RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.arPrimary.opacity(0.25), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    Button {
                        if waterMl > 0 { waterMl = max(waterMl - 250, 0) }
                    } label: {
                        Image(systemName: "minus")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.arTextMuted)
                            .frame(width: 36, height: 34)
                            .background(Color.white.opacity(0.05))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .overlay(RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.white.opacity(0.08), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
        }
    }
}

// MARK: - Log Meal Sheet

struct LogMealSheet: View {
    @Binding var isPresented: Bool
    @State private var mealType  = "Breakfast"
    @State private var items     = ""
    @State private var calories  = ""
    @State private var protein   = ""
    @State private var carbs     = ""
    @State private var fats      = ""
    @State private var didSubmit = false

    private let mealTypes = ["Breakfast", "Lunch", "Dinner", "Snack", "Pre-Workout", "Post-Workout"]
    private var canSubmit: Bool { !items.isEmpty && !calories.isEmpty }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.arBg.ignoresSafeArea()
                if didSubmit {
                    VStack(spacing: 16) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 56))
                            .foregroundColor(.arSuccess)
                            .transition(.scale.combined(with: .opacity))
                        Text("Meal Logged!")
                            .font(.arTitle()).foregroundColor(.arText)
                        Text("\(mealType) • \(calories) kcal")
                            .font(.arBody()).foregroundColor(.arTextSub)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .transition(.opacity)
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 16) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("MEAL TYPE").font(.arLabel()).foregroundColor(.arTextSub).kerning(0.5)
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(mealTypes, id: \.self) { mt in
                                            let on = mealType == mt
                                            Button { mealType = mt } label: {
                                                Text(mt)
                                                    .font(.arCaption())
                                                    .foregroundColor(on ? .white : .arTextSub)
                                                    .padding(.horizontal, 14).padding(.vertical, 8)
                                                    .background(on ? Color.arSuccess : Color.white.opacity(0.05))
                                                    .clipShape(Capsule())
                                                    .overlay(Capsule().stroke(on ? Color.arSuccess : Color.white.opacity(0.1), lineWidth: 1))
                                            }
                                            .buttonStyle(.plain)
                                            .animation(.easeInOut(duration: 0.15), value: on)
                                        }
                                    }
                                }
                            }

                            LogField(label: "FOOD ITEMS", placeholder: "e.g. Oatmeal, Protein shake, Banana", text: $items)
                            LogField(label: "CALORIES (kcal)", placeholder: "485", text: $calories, keyboard: .numberPad)

                            HStack(spacing: 12) {
                                LogField(label: "PROTEIN (g)", placeholder: "32", text: $protein, keyboard: .numberPad)
                                LogField(label: "CARBS (g)",   placeholder: "68", text: $carbs,   keyboard: .numberPad)
                                LogField(label: "FATS (g)",    placeholder: "12", text: $fats,    keyboard: .numberPad)
                            }

                            Button {
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                    didSubmit = true
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                                    isPresented = false
                                }
                            } label: {
                                Text("Log Meal")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity).padding(.vertical, 15)
                                    .background(canSubmit ? Color.arSuccess : Color.arSuccess.opacity(0.4))
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                            .buttonStyle(.plain)
                            .disabled(!canSubmit)
                        }
                        .padding(20)
                    }
                }
            }
            .navigationTitle("Log Meal")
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
    NutritionView()
}
