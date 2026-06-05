import SwiftUI
import PhotosUI

// MARK: - Supporting types

enum Gender: String, CaseIterable {
    case male       = "Male"
    case female     = "Female"
    case nonBinary  = "Non-binary"
    case preferNot  = "Prefer not to say"
}

enum WeightUnit: String, CaseIterable { case kg = "kg", lbs = "lbs" }
enum HeightUnit: String, CaseIterable { case cm = "cm", ft = "ft" }

enum FoodPref: String, CaseIterable, Identifiable {
    var id: Self { self }
    case noPreference = "No Preference"
    case vegetarian   = "Vegetarian"
    case vegan        = "Vegan"
    case keto         = "Keto"
    case paleo        = "Paleo"
    case glutenFree   = "Gluten-Free"
    case dairyFree    = "Dairy-Free"
    case halal        = "Halal"
}

enum Lifestyle: String, CaseIterable, Identifiable {
    var id: Self { self }
    case sedentary        = "Sedentary"
    case lightlyActive    = "Lightly Active"
    case moderatelyActive = "Moderately Active"
    case veryActive       = "Very Active"
    case extremelyActive  = "Extremely Active"

    var detail: String {
        switch self {
        case .sedentary:        return "Little or no exercise"
        case .lightlyActive:    return "Light exercise 1–3 days/week"
        case .moderatelyActive: return "Moderate exercise 3–5 days/week"
        case .veryActive:       return "Hard exercise 6–7 days/week"
        case .extremelyActive:  return "Very hard exercise or physical job"
        }
    }
}

// MARK: - Profile View

struct ProfileView: View {
    @State private var photoItem:    PhotosPickerItem?
    @State private var profileImage: Image?

    // Personal details
    @State private var name       = "Mani Reddy"
    @State private var age        = "27"
    @State private var gender     = Gender.male
    @State private var weight     = "75"
    @State private var weightUnit = WeightUnit.kg
    @State private var height     = "178"
    @State private var heightUnit = HeightUnit.cm
    @State private var foodPrefs  = Set<FoodPref>([.noPreference])
    @State private var lifestyle  = Lifestyle.moderatelyActive

    // Integrations
    @State private var healthKit = true
    @State private var abbott    = false
    @State private var whoop     = false
    @State private var fitbit    = false
    @State private var garmin    = false

    @State private var tab         = ProfileTab.personal
    @State private var showLogout  = false
    @State private var showDelete  = false

    enum ProfileTab { case personal, integrations }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                avatarSection.padding(.top, 12)
                tabSwitcher

                if tab == .personal {
                    personalDetails
                } else {
                    integrationsSection
                }

                // Logout
                DestructiveButton(
                    label: "Log Out",
                    icon: "rectangle.portrait.and.arrow.right",
                    color: .arWarning
                ) { showLogout = true }

                // Delete Account
                DestructiveButton(
                    label: "Delete Account",
                    icon: "trash",
                    color: .arDestructive
                ) { showDelete = true }

                Spacer().frame(height: 8)
            }
            .padding(.horizontal, 16)
        }
        .background(.clear)
        .confirmationDialog("Log out of Arfit?",
            isPresented: $showLogout, titleVisibility: .visible) {
            Button("Log Out", role: .destructive) {}
            Button("Cancel", role: .cancel) {}
        }
        .confirmationDialog("Delete your account? This cannot be undone.",
            isPresented: $showDelete, titleVisibility: .visible) {
            Button("Delete Account", role: .destructive) {}
            Button("Cancel", role: .cancel) {}
        }
        .onChange(of: photoItem) { _, item in
            Task {
                if let data = try? await item?.loadTransferable(type: Data.self),
                   let ui = UIImage(data: data) {
                    profileImage = Image(uiImage: ui)
                }
            }
        }
    }

    // MARK: - Avatar

    private var avatarSection: some View {
        VStack(spacing: 12) {
            ZStack(alignment: .bottomTrailing) {
                Group {
                    if let img = profileImage {
                        img.resizable().scaledToFill()
                    } else {
                        Image(systemName: "person.fill")
                            .font(.system(size: 42))
                            .foregroundColor(.arTextSub)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(Color(hex: "1e1e1e"))
                    }
                }
                .frame(width: 96, height: 96)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.white.opacity(0.1), lineWidth: 1.5))
                .shadow(color: Color.black.opacity(0.5), radius: 10, y: 4)

                PhotosPicker(selection: $photoItem, matching: .images) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 28, height: 28)
                        .background(Color.arPrimary)
                        .clipShape(Circle())
                        .shadow(color: Color.black.opacity(0.4), radius: 4, y: 2)
                }
                .offset(x: 2, y: 2)
            }

            VStack(spacing: 3) {
                Text(name.isEmpty ? "Your Name" : name)
                    .font(.arTitle())
                    .foregroundColor(.arText)
                Text("Member since 2026")
                    .font(.arCaption())
                    .foregroundColor(.arTextSub)
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Tab switcher

    private var tabSwitcher: some View {
        HStack(spacing: 0) {
            ForEach([(ProfileTab.personal, "Personal Details"),
                     (ProfileTab.integrations, "Integrations")], id: \.0.hashValue) { (t, label) in
                let selected = tab == t
                Button { withAnimation(.easeInOut(duration: 0.2)) { tab = t } } label: {
                    Text(label)
                        .font(.arBodyMed())
                        .foregroundColor(selected ? .arText : .arTextSub)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            selected
                            ? RoundedRectangle(cornerRadius: 11)
                                .fill(Color(hex: "2a2a2a"))
                                .shadow(color: Color.black.opacity(0.35), radius: 4, y: 2)
                            : nil
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(Color(hex: "1a1a1a"))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.07), lineWidth: 1))
    }

    // MARK: - Personal Details

    private var personalDetails: some View {
        VStack(spacing: 14) {
            // Full name
            ProfileCard(title: "Full Name", icon: "person", accent: .arPrimary) {
                ProfileTextField(placeholder: "Your name", text: $name)
            }

            // Age + Gender
            ProfileCard(title: "Age & Gender", icon: "calendar", accent: .arSuccess) {
                VStack(spacing: 12) {
                    ProfileTextField(placeholder: "Age", text: $age, keyboard: .numberPad)
                    ProfileDivider()
                    GenderGrid(selection: $gender)
                }
            }

            // Body metrics
            ProfileCard(title: "Body Metrics", icon: "figure.stand", accent: .arWarning) {
                VStack(spacing: 14) {
                    UnitRow(label: "Weight", value: $weight,
                            unitRaw: Binding(get: { weightUnit.rawValue },
                                            set: { weightUnit = WeightUnit(rawValue: $0) ?? .kg }),
                            units: WeightUnit.allCases.map(\.rawValue))
                    ProfileDivider()
                    UnitRow(label: "Height", value: $height,
                            unitRaw: Binding(get: { heightUnit.rawValue },
                                            set: { heightUnit = HeightUnit(rawValue: $0) ?? .cm }),
                            units: HeightUnit.allCases.map(\.rawValue))
                }
            }

            // Food preferences
            ProfileCard(title: "Food Preferences", icon: "fork.knife", accent: .arPurple) {
                FlowChips(options: FoodPref.allCases, selected: $foodPrefs)
            }

            // Lifestyle
            ProfileCard(title: "Lifestyle", icon: "bolt", accent: .arPink) {
                VStack(spacing: 0) {
                    ForEach(Array(Lifestyle.allCases.enumerated()), id: \.offset) { idx, opt in
                        LifestyleRow(option: opt, selected: lifestyle == opt) { lifestyle = opt }
                        if idx < Lifestyle.allCases.count - 1 { ProfileDivider() }
                    }
                }
            }
        }
    }

    // MARK: - Integrations

    private var integrationsSection: some View {
        VStack(spacing: 14) {
            ProfileCard(title: "Apple Health", icon: "heart.fill", accent: .arPink) {
                IntegrationRow(
                    icon: "heart.fill", iconColor: .arPink,
                    title: "HealthKit",
                    detail: "Sync workouts, steps & vitals",
                    isOn: $healthKit
                )
            }

            ProfileCard(title: "Wearables & Apps", icon: "antenna.radiowaves.left.and.right", accent: .arPrimary) {
                VStack(spacing: 0) {
                    IntegrationRow(icon: "drop.fill",          iconColor: Color(hex: "00AEEF"),
                                   title: "Abbott LibreLink",  detail: "Continuous glucose monitor",    isOn: $abbott)
                    ProfileDivider()
                    IntegrationRow(icon: "waveform.path.ecg",  iconColor: Color(hex: "CCFF00"),
                                   title: "Whoop",             detail: "Recovery & strain data",         isOn: $whoop)
                    ProfileDivider()
                    IntegrationRow(icon: "figure.walk",        iconColor: Color(hex: "00B0FE"),
                                   title: "Fitbit",            detail: "Activity & sleep tracking",      isOn: $fitbit)
                    ProfileDivider()
                    IntegrationRow(icon: "map.fill",           iconColor: Color(hex: "009CDE"),
                                   title: "Garmin Connect",    detail: "GPS & performance metrics",      isOn: $garmin)
                }
            }
        }
    }
}

// MARK: - Sub-components

private struct ProfileCard<Content: View>: View {
    let title: String; let icon: String; let accent: Color
    let content: () -> Content

    init(title: String, icon: String, accent: Color, @ViewBuilder content: @escaping () -> Content) {
        self.title = title; self.icon = icon; self.accent = accent; self.content = content
    }

    var body: some View {
        AccentCardView(accent: accent) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 7) {
                    Image(systemName: icon)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(accent)
                    Text(title)
                        .font(.arLabel())
                        .foregroundColor(.arTextSub)
                        .kerning(0.5)
                        .textCase(.uppercase)
                }
                content()
            }
            .padding(16)
        }
    }
}

private struct ProfileTextField: View {
    let placeholder: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default

    var body: some View {
        TextField(placeholder, text: $text)
            .font(.arBody())
            .foregroundColor(.arText)
            .keyboardType(keyboard)
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .background(Color.white.opacity(0.04))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10)
                .stroke(Color.white.opacity(0.08), lineWidth: 1))
    }
}

private struct ProfileDivider: View {
    var body: some View {
        Rectangle().fill(Color.white.opacity(0.06)).frame(height: 1)
    }
}

private struct GenderGrid: View {
    @Binding var selection: Gender

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
            ForEach(Gender.allCases, id: \.self) { g in
                let on = selection == g
                Button { selection = g } label: {
                    Text(g.rawValue)
                        .font(.arCaption())
                        .foregroundColor(on ? .white : .arTextSub)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(on ? Color.arSuccess : Color.white.opacity(0.04))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(RoundedRectangle(cornerRadius: 8)
                            .stroke(on ? Color.arSuccess : Color.white.opacity(0.08), lineWidth: 1))
                }
                .buttonStyle(.plain)
                .animation(.easeInOut(duration: 0.15), value: on)
            }
        }
    }
}

private struct UnitRow: View {
    let label:    String
    @Binding var value:   String
    @Binding var unitRaw: String
    let units:    [String]

    var body: some View {
        HStack(spacing: 10) {
            Text(label)
                .font(.arBodyMed())
                .foregroundColor(.arText)
                .frame(width: 56, alignment: .leading)

            TextField("0", text: $value)
                .font(.arBody())
                .foregroundColor(.arText)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity)

            // kg/lbs or cm/ft toggle
            HStack(spacing: 2) {
                ForEach(units, id: \.self) { u in
                    let on = unitRaw == u
                    Button { unitRaw = u } label: {
                        Text(u)
                            .font(.arLabel())
                            .foregroundColor(on ? .white : .arTextMuted)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(on ? Color.arPrimary : Color.clear)
                            .clipShape(RoundedRectangle(cornerRadius: 7))
                    }
                    .buttonStyle(.plain)
                    .animation(.easeInOut(duration: 0.15), value: on)
                }
            }
            .padding(3)
            .background(Color.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 9))
            .overlay(RoundedRectangle(cornerRadius: 9)
                .stroke(Color.white.opacity(0.08), lineWidth: 1))
        }
    }
}

private struct FlowChips: View {
    let options:  [FoodPref]
    @Binding var selected: Set<FoodPref>

    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(options) { pref in
                let on = selected.contains(pref)
                Button {
                    if on { selected.remove(pref) } else { selected.insert(pref) }
                } label: {
                    Text(pref.rawValue)
                        .font(.arCaption())
                        .foregroundColor(on ? .white : .arTextSub)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(on ? Color.arPurple : Color.white.opacity(0.05))
                        .clipShape(Capsule())
                        .overlay(Capsule()
                            .stroke(on ? Color.arPurple : Color.white.opacity(0.1), lineWidth: 1))
                }
                .buttonStyle(.plain)
                .animation(.easeInOut(duration: 0.15), value: on)
            }
        }
    }
}

private struct LifestyleRow: View {
    let option:   Lifestyle
    let selected: Bool
    let action:   () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .stroke(selected ? Color.arPink : Color.white.opacity(0.2), lineWidth: 2)
                        .frame(width: 20, height: 20)
                    if selected {
                        Circle().fill(Color.arPink).frame(width: 10, height: 10)
                    }
                }
                .animation(.easeInOut(duration: 0.15), value: selected)

                VStack(alignment: .leading, spacing: 2) {
                    Text(option.rawValue)
                        .font(.arBodyMed())
                        .foregroundColor(selected ? .arText : .arTextSub)
                    Text(option.detail)
                        .font(.arMicro())
                        .foregroundColor(.arTextMuted)
                }
                Spacer()
            }
            .padding(.vertical, 10)
        }
        .buttonStyle(.plain)
    }
}

private struct IntegrationRow: View {
    let icon:      String
    let iconColor: Color
    let title:     String
    let detail:    String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(iconColor)
                .frame(width: 38, height: 38)
                .background(iconColor.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.arBodyMed()).foregroundColor(.arText)
                Text(detail).font(.arMicro()).foregroundColor(.arTextSub)
            }
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(Color.arPrimary)
        }
        .padding(.vertical, 10)
    }
}

private struct DestructiveButton: View {
    let label:  String
    let icon:   String
    let color:  Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(label, systemImage: icon)
                .font(.arBodyMed())
                .foregroundColor(color)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(color.opacity(0.07))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14)
                    .stroke(color.opacity(0.25), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Flow layout (wrapping tags)

private struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        layout(subviews: subviews, width: proposal.width ?? 0).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(subviews: subviews, width: bounds.width)
        for (i, frame) in result.frames.enumerated() {
            subviews[i].place(
                at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                proposal: ProposedViewSize(frame.size)
            )
        }
    }

    private struct LayoutResult { var frames: [CGRect] = []; var size: CGSize = .zero }

    private func layout(subviews: Subviews, width: CGFloat) -> LayoutResult {
        var result = LayoutResult()
        var x: CGFloat = 0; var y: CGFloat = 0; var rowH: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x + s.width > width && x > 0 { y += rowH + spacing; x = 0; rowH = 0 }
            result.frames.append(CGRect(origin: CGPoint(x: x, y: y), size: s))
            rowH = max(rowH, s.height); x += s.width + spacing
        }
        result.size = CGSize(width: width, height: y + rowH)
        return result
    }
}

#Preview {
    ZStack {
        LinearGradient.arBg.ignoresSafeArea()
        ProfileView()
    }
}
