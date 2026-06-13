import SwiftUI

// MARK: - Supporting types

enum PrimaryGoal: String, CaseIterable, Identifiable {
    var id: Self { self }
    case loseWeight    = "Lose Weight"
    case buildMuscle   = "Build Muscle"
    case improveCardio = "Improve Endurance"
    case stayHealthy   = "Stay Healthy"

    var apiValue: String {
        switch self {
        case .loseWeight:    return "lose_weight"
        case .buildMuscle:   return "build_muscle"
        case .improveCardio: return "improve_cardio"
        case .stayHealthy:   return "stay_healthy"
        }
    }

    var icon: String {
        switch self {
        case .loseWeight:    return "flame.fill"
        case .buildMuscle:   return "dumbbell.fill"
        case .improveCardio: return "figure.run"
        case .stayHealthy:   return "heart.fill"
        }
    }

    var description: String {
        switch self {
        case .loseWeight:    return "Burn fat, track calories, and hit your target weight"
        case .buildMuscle:   return "Progressive overload, protein targets & strength gains"
        case .improveCardio: return "Boost stamina, track cardio sessions & step goals"
        case .stayHealthy:   return "Balanced nutrition, consistent workouts, better sleep"
        }
    }

    var accent: Color {
        switch self {
        case .loseWeight:    return .arWarning
        case .buildMuscle:   return .arPrimary
        case .improveCardio: return .arPink
        case .stayHealthy:   return .arSuccess
        }
    }
}

enum ActivityLevel: String, CaseIterable, Identifiable {
    var id: Self { self }
    case sedentary        = "Sedentary"
    case lightlyActive    = "Lightly Active"
    case moderatelyActive = "Moderately Active"
    case veryActive       = "Very Active"
    case extremelyActive  = "Extremely Active"

    var apiValue: String {
        switch self {
        case .sedentary:        return "sedentary"
        case .lightlyActive:    return "lightly_active"
        case .moderatelyActive: return "moderately_active"
        case .veryActive:       return "very_active"
        case .extremelyActive:  return "extremely_active"
        }
    }

    var detail: String {
        switch self {
        case .sedentary:        return "Desk job, little to no exercise"
        case .lightlyActive:    return "Light exercise 1–3 days a week"
        case .moderatelyActive: return "Moderate exercise 3–5 days a week"
        case .veryActive:       return "Hard training 6–7 days a week"
        case .extremelyActive:  return "Physical job + daily intense training"
        }
    }

    var icon: String {
        switch self {
        case .sedentary:        return "chair.fill"
        case .lightlyActive:    return "figure.walk"
        case .moderatelyActive: return "figure.run"
        case .veryActive:       return "figure.strengthtraining.traditional"
        case .extremelyActive:  return "bolt.fill"
        }
    }

    var multiplier: String {
        switch self {
        case .sedentary:        return "×1.2"
        case .lightlyActive:    return "×1.375"
        case .moderatelyActive: return "×1.55"
        case .veryActive:       return "×1.725"
        case .extremelyActive:  return "×1.9"
        }
    }
}

// MARK: - API types (reuse UserProfileData for the PATCH response)

private struct OnboardingBody: Encodable {
    let primary_goal:   String
    let activity_level: String
    let body:           OnboardingBodyMetrics
}

private struct OnboardingBodyMetrics: Encodable {
    let weight_kg:  Double?
    let height_cm:  Double?
    let age:        Int?
    let gender:     String?
}

// MARK: - Onboarding View

struct OnboardingView: View {
    @EnvironmentObject private var auth: AuthManager

    // Step state
    @State private var step          = 0
    private let totalSteps           = 5   // 0..4

    // Form data
    @State private var goal:          PrimaryGoal    = .loseWeight
    @State private var goalSelected                  = false
    @State private var weight:        String         = ""
    @State private var weightUnit:    WeightUnit     = .kg
    @State private var height:        String         = ""
    @State private var heightUnit:    HeightUnit     = .cm
    @State private var age:           String         = ""
    @State private var gender:        Gender         = .male
    @State private var activityLevel: ActivityLevel  = .moderatelyActive
    @State private var activitySelected              = false
    @State private var isSaving      = false
    @State private var saveError:     String?

    var body: some View {
        ZStack(alignment: .bottom) {
            LinearGradient.arBg.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top bar
                topBar
                    .padding(.horizontal, 24)
                    .padding(.top, 56)

                // Steps
                TabView(selection: $step) {
                    stepWelcome.tag(0)
                    stepGoal.tag(1)
                    stepBody.tag(2)
                    stepPersonal.tag(3)
                    stepActivity.tag(4)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }

            // Bottom action
            bottomAction
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
        }
        .ignoresSafeArea(edges: .bottom)
    }

    // MARK: - Top bar

    private var topBar: some View {
        HStack(spacing: 12) {
            // Back
            if step > 0 {
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { step -= 1 }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.arTextSub)
                        .frame(width: 36, height: 36)
                        .background(Color.white.opacity(0.06))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            } else {
                Spacer().frame(width: 36)
            }

            // Progress dots
            HStack(spacing: 6) {
                ForEach(1..<totalSteps, id: \.self) { i in  // skip welcome dot
                    Capsule()
                        .fill(i == step ? Color.arPrimary : Color.white.opacity(0.15))
                        .frame(width: i == step ? 20 : 6, height: 6)
                        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: step)
                }
            }
            .frame(maxWidth: .infinity)

            // Skip
            if step < totalSteps - 1 && step > 0 {
                Button("Skip") { Task { await finish() } }
                    .font(.arCaption())
                    .foregroundColor(.arTextMuted)
                    .buttonStyle(.plain)
            } else {
                Spacer().frame(width: 36)
            }
        }
    }

    // MARK: - Bottom action button

    private var bottomAction: some View {
        VStack(spacing: 12) {
            if let err = saveError {
                Text(err)
                    .font(.system(size: 12, weight: .light))
                    .foregroundColor(Color(hex: "ff6b6b"))
                    .multilineTextAlignment(.center)
            }

            Button(action: advance) {
                HStack(spacing: 8) {
                    if isSaving {
                        ProgressView()
                            .tint(.white)
                            .scaleEffect(0.85)
                    } else {
                        Text(buttonTitle)
                            .font(.system(size: 16, weight: .semibold))
                        if step < totalSteps - 1 {
                            Image(systemName: "arrow.right")
                                .font(.system(size: 14, weight: .semibold))
                        }
                    }
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(canAdvance && !isSaving ? Color.arPrimary : Color.arPrimary.opacity(0.3))
                )
            }
            .buttonStyle(.plain)
            .disabled(!canAdvance || isSaving)
            .animation(.easeInOut(duration: 0.2), value: canAdvance)
        }
    }

    private var buttonTitle: String {
        switch step {
        case 0: return "Let's Go"
        case totalSteps - 1: return "Get Started"
        default: return "Continue"
        }
    }

    // MARK: - Step 0: Welcome

    private var stepWelcome: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 28) {
                // Animated icon
                ZStack {
                    Circle()
                        .fill(Color.arPrimary.opacity(0.1))
                        .frame(width: 120, height: 120)
                    Circle()
                        .fill(Color.arPrimary.opacity(0.06))
                        .frame(width: 160, height: 160)
                    Image(systemName: "figure.strengthtraining.traditional")
                        .font(.system(size: 52, weight: .semibold))
                        .foregroundColor(.arPrimary)
                }

                VStack(spacing: 12) {
                    Text("Welcome, \(firstName)! 👋")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.arText)
                        .multilineTextAlignment(.center)

                    Text("Let's build your personalized fitness plan.\nTakes less than 2 minutes.")
                        .font(.arBody())
                        .foregroundColor(.arTextSub)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }

                // Feature preview pills
                HStack(spacing: 10) {
                    FeaturePill(icon: "flame.fill",      label: "Nutrition",  color: .arWarning)
                    FeaturePill(icon: "dumbbell.fill",   label: "Workouts",   color: .arPrimary)
                    FeaturePill(icon: "chart.line.uptrend.xyaxis", label: "Progress", color: .arSuccess)
                }
            }

            Spacer()
            Spacer()
        }
        .padding(.horizontal, 32)
    }

    // MARK: - Step 1: Primary goal

    private var stepGoal: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                StepHeader(
                    title: "What's your\nmain goal?",
                    subtitle: "We'll personalise your plan around this"
                )
                .padding(.top, 32)

                VStack(spacing: 12) {
                    ForEach(PrimaryGoal.allCases) { g in
                        GoalCard(
                            goal: g,
                            isSelected: goal == g && goalSelected
                        ) {
                            goal = g
                            goalSelected = true
                        }
                    }
                }

                Spacer().frame(height: 120)
            }
            .padding(.horizontal, 24)
        }
    }

    // MARK: - Step 2: Body metrics

    private var stepBody: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 32) {
                StepHeader(
                    title: "Your body\nmetrics",
                    subtitle: "Used to calculate your daily calorie target"
                )
                .padding(.top, 32)

                // Height — big number input
                BigMetricInput(
                    label: "HEIGHT",
                    value: $height,
                    unitRaw: Binding(
                        get: { heightUnit.rawValue },
                        set: { heightUnit = HeightUnit(rawValue: $0) ?? .cm }
                    ),
                    units: HeightUnit.allCases.map(\.rawValue),
                    placeholder: heightUnit == .cm ? "175" : "5.9",
                    accent: .arPrimary
                )

                // Weight — big number input
                BigMetricInput(
                    label: "WEIGHT",
                    value: $weight,
                    unitRaw: Binding(
                        get: { weightUnit.rawValue },
                        set: { weightUnit = WeightUnit(rawValue: $0) ?? .kg }
                    ),
                    units: WeightUnit.allCases.map(\.rawValue),
                    placeholder: weightUnit == .kg ? "70" : "154",
                    accent: .arWarning
                )

                Spacer().frame(height: 120)
            }
            .padding(.horizontal, 24)
        }
    }

    // MARK: - Step 3: Personal

    private var stepPersonal: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 28) {
                StepHeader(
                    title: "A bit about\nyou",
                    subtitle: "Helps us fine-tune your recommendations"
                )
                .padding(.top, 32)

                // Age
                VStack(alignment: .leading, spacing: 10) {
                    Text("AGE")
                        .font(.arLabel()).foregroundColor(.arTextSub).kerning(0.5)
                    TextField("e.g. 27", text: $age)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.arText)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .frame(height: 72)
                        .background(Color(hex: "252525"))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .overlay(RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1))
                }

                // Gender
                VStack(alignment: .leading, spacing: 10) {
                    Text("GENDER")
                        .font(.arLabel()).foregroundColor(.arTextSub).kerning(0.5)
                    HStack(spacing: 10) {
                        ForEach([Gender.male, .female, .nonBinary, .preferNot], id: \.self) { g in
                            let on = gender == g
                            Button { gender = g } label: {
                                Text(g == .nonBinary ? "Non-binary" : g == .preferNot ? "Other" : g.rawValue)
                                    .font(.arCaption()).fontWeight(.semibold)
                                    .foregroundColor(on ? .white : .arTextSub)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(on ? Color.arSuccess : Color(hex: "252525"))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                    .overlay(RoundedRectangle(cornerRadius: 12)
                                        .stroke(on ? Color.arSuccess : Color.white.opacity(0.08), lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                            .animation(.easeInOut(duration: 0.15), value: on)
                        }
                    }
                }

                Spacer().frame(height: 120)
            }
            .padding(.horizontal, 24)
        }
    }

    // MARK: - Step 4: Activity level

    private var stepActivity: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                StepHeader(
                    title: "How active\nare you?",
                    subtitle: "Determines your daily calorie burn"
                )
                .padding(.top, 32)

                VStack(spacing: 10) {
                    ForEach(ActivityLevel.allCases) { level in
                        ActivityCard(
                            level: level,
                            isSelected: activityLevel == level && activitySelected
                        ) {
                            activityLevel = level
                            activitySelected = true
                        }
                    }
                }

                Spacer().frame(height: 120)
            }
            .padding(.horizontal, 24)
        }
    }

    // MARK: - Helpers

    private var firstName: String {
        auth.displayName.components(separatedBy: " ").first ?? auth.displayName
    }

    private var canAdvance: Bool {
        switch step {
        case 0: return true
        case 1: return goalSelected
        case 2: return !weight.isEmpty && !height.isEmpty
        case 3: return !age.isEmpty
        case 4: return activitySelected
        default: return true
        }
    }

    private func advance() {
        if step < totalSteps - 1 {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.82)) { step += 1 }
        } else {
            Task { await finish() }
        }
    }

    private func finish() async {
        saveError = nil
        isSaving = true
        defer { isSaving = false }

        let weightKg:  Double? = Double(weight).map { weightUnit == .lbs ? $0 / 2.20462 : $0 }
        let heightCm:  Double? = Double(height).map { heightUnit == .ft  ? $0 * 30.48   : $0 }
        let ageInt:    Int?    = Int(age)
        let genderApi: String? = {
            switch gender {
            case .male:      return "male"
            case .female:    return "female"
            case .nonBinary: return "other"
            case .preferNot: return "prefer_not_to_say"
            }
        }()

        let payload = OnboardingBody(
            primary_goal:   goal.apiValue,
            activity_level: activityLevel.apiValue,
            body: OnboardingBodyMetrics(
                weight_kg: weightKg,
                height_cm: heightCm,
                age:       ageInt,
                gender:    genderApi
            )
        )

        do {
            let savedProfile: UserProfileData = try await APIClient.shared.authPatch("/users/me/onboarding", body: payload)
            auth.completeOnboarding(with: savedProfile)
        } catch {
            saveError = (error as? APIError)?.errorDescription ?? "Failed to save. Please try again."
            return
        }

        // Persist locally for offline access
        let d = UserDefaults.standard
        d.set(goal.rawValue,           forKey: "arfit.goal")
        d.set(weight,                  forKey: "arfit.weight")
        d.set(weightUnit.rawValue,     forKey: "arfit.weightUnit")
        d.set(height,                  forKey: "arfit.height")
        d.set(heightUnit.rawValue,     forKey: "arfit.heightUnit")
        d.set(age,                     forKey: "arfit.age")
        d.set(gender.rawValue,         forKey: "arfit.gender")
        d.set(activityLevel.rawValue,  forKey: "arfit.activityLevel")
    }
}

// MARK: - Sub-components

private struct StepHeader: View {
    let title:    String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.arText)
                .lineSpacing(2)
            Text(subtitle)
                .font(.arBody())
                .foregroundColor(.arTextSub)
        }
    }
}

private struct FeaturePill: View {
    let icon:  String
    let label: String
    let color: Color

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.arTextSub)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(color.opacity(0.08))
        .clipShape(Capsule())
        .overlay(Capsule().stroke(color.opacity(0.2), lineWidth: 1))
    }
}

private struct GoalCard: View {
    let goal:       PrimaryGoal
    let isSelected: Bool
    let action:     () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Icon box
                Image(systemName: goal.icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(isSelected ? goal.accent : .arTextSub)
                    .frame(width: 48, height: 48)
                    .background(isSelected ? goal.accent.opacity(0.15) : Color.white.opacity(0.05))
                    .clipShape(RoundedRectangle(cornerRadius: 13))

                // Text
                VStack(alignment: .leading, spacing: 4) {
                    Text(goal.rawValue)
                        .font(.arSubhead())
                        .foregroundColor(isSelected ? .arText : .arTextSub)
                    Text(goal.description)
                        .font(.arMicro())
                        .foregroundColor(.arTextMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                // Check
                ZStack {
                    Circle()
                        .stroke(isSelected ? goal.accent : Color.white.opacity(0.15), lineWidth: 2)
                        .frame(width: 22, height: 22)
                    if isSelected {
                        Circle()
                            .fill(goal.accent)
                            .frame(width: 12, height: 12)
                    }
                }
                .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isSelected)
            }
            .padding(16)
            .background(isSelected ? Color(hex: "1e1e1e") : Color(hex: "161616"))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? goal.accent.opacity(0.5) : Color.white.opacity(0.07), lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isSelected)
    }
}

private struct BigMetricInput: View {
    let label:       String
    @Binding var value:   String
    @Binding var unitRaw: String
    let units:       [String]
    let placeholder: String
    let accent:      Color
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(label)
                .font(.arLabel())
                .foregroundColor(.arTextSub)
                .kerning(0.5)

            HStack(alignment: .center, spacing: 12) {
                // Big number field
                TextField(placeholder, text: $value)
                    .font(.system(size: 42, weight: .bold))
                    .foregroundColor(.arText)
                    .keyboardType(.decimalPad)
                    .focused($focused)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
                    .frame(height: 80)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(hex: "252525"))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(focused ? accent.opacity(0.5) : Color.white.opacity(0.08), lineWidth: 1)
                            )
                    )

                // Unit toggle
                VStack(spacing: 6) {
                    ForEach(units, id: \.self) { u in
                        let on = unitRaw == u
                        Button { unitRaw = u } label: {
                            Text(u)
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(on ? .white : .arTextMuted)
                                .frame(width: 52, height: 34)
                                .background(on ? accent : Color(hex: "252525"))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .overlay(RoundedRectangle(cornerRadius: 10)
                                    .stroke(on ? accent : Color.white.opacity(0.08), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                        .animation(.easeInOut(duration: 0.15), value: on)
                    }
                }
            }
        }
    }
}

private struct ActivityCard: View {
    let level:      ActivityLevel
    let isSelected: Bool
    let action:     () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: level.icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(isSelected ? .arPrimary : .arTextSub)
                    .frame(width: 42, height: 42)
                    .background(isSelected ? Color.arPrimary.opacity(0.12) : Color.white.opacity(0.04))
                    .clipShape(RoundedRectangle(cornerRadius: 11))

                VStack(alignment: .leading, spacing: 3) {
                    HStack {
                        Text(level.rawValue)
                            .font(.arBodyMed())
                            .foregroundColor(isSelected ? .arText : .arTextSub)
                        Spacer()
                        Text(level.multiplier)
                            .font(.arLabel())
                            .foregroundColor(isSelected ? .arPrimary : .arTextMuted)
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(isSelected ? Color.arPrimary.opacity(0.1) : Color.white.opacity(0.04))
                            .clipShape(Capsule())
                    }
                    Text(level.detail)
                        .font(.arMicro())
                        .foregroundColor(.arTextMuted)
                }

                ZStack {
                    Circle()
                        .stroke(isSelected ? Color.arPrimary : Color.white.opacity(0.15), lineWidth: 2)
                        .frame(width: 20, height: 20)
                    if isSelected {
                        Circle().fill(Color.arPrimary).frame(width: 10, height: 10)
                    }
                }
                .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isSelected)
            }
            .padding(14)
            .background(isSelected ? Color(hex: "1e1e1e") : Color(hex: "161616"))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isSelected ? Color.arPrimary.opacity(0.5) : Color.white.opacity(0.07), lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isSelected)
    }
}
