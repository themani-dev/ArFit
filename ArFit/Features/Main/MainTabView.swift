import SwiftUI

enum ArTab: Int, CaseIterable {
    case dashboard, workouts, nutrition, activity, goals

    var label: String {
        switch self {
        case .dashboard:  return "Home"
        case .workouts:   return "Workouts"
        case .nutrition:  return "Nutrition"
        case .activity:   return "Activity"
        case .goals:      return "Goals"
        }
    }

    var icon: String {
        switch self {
        case .dashboard:  return "house.fill"
        case .workouts:   return "dumbbell.fill"
        case .nutrition:  return "fork.knife"
        case .activity:   return "heart.fill"
        case .goals:      return "target"
        }
    }
}

// MARK: - Main Tab View

struct MainTabView: View {
    @State private var selection = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            LinearGradient.arBg.ignoresSafeArea()

            // Page-style TabView: swipe left/right switches tabs natively.
            // No ignoresSafeArea(.top) on pages — content stays below Dynamic Island.
            // safeAreaInset adds invisible bottom padding inside each ScrollView so
            // the last card isn't hidden behind the floating nav bar.
            TabView(selection: $selection) {
                ForEach(Array(ArTab.allCases.enumerated()), id: \.offset) { index, tab in
                    tabContent(for: tab)
                        .tag(index)
                        .safeAreaInset(edge: .bottom) {
                            Color.clear.frame(height: 100)
                        }
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea(edges: .bottom) // background bleeds to screen bottom only

            // Floating nav bar sits on the front layer — no reserved space below content
            FloatingTabBar(selection: $selection)
                .padding(.horizontal, 20)
                .padding(.bottom, 28)
        }
        .ignoresSafeArea(.keyboard)
    }

    @ViewBuilder
    private func tabContent(for tab: ArTab) -> some View {
        switch tab {
        case .dashboard:  DashboardView()
        case .workouts:   WorkoutsView()
        case .nutrition:  NutritionView()
        case .activity:   ActivityView()
        case .goals:      GoalsView()
        }
    }
}

// MARK: - Floating Tab Bar

struct FloatingTabBar: View {
    @Binding var selection: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(Array(ArTab.allCases.enumerated()), id: \.offset) { index, tab in
                FloatingTabItem(
                    tab: tab,
                    isSelected: selection == index
                ) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.72)) {
                        selection = index
                    }
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 36)
                .fill(.ultraThinMaterial)
                .overlay(
                    // Thin white rim gives the glass edge
                    RoundedRectangle(cornerRadius: 36)
                        .stroke(Color.white.opacity(0.18), lineWidth: 1)
                )
        )
        .shadow(color: Color.black.opacity(0.55), radius: 28, y: 10)
    }
}

// MARK: - Floating Tab Item

struct FloatingTabItem: View {
    let tab: ArTab
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: tab.icon)
                    .font(.system(size: 15, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? .white : Color(hex: "777777"))

                if isSelected {
                    Text(tab.label)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .fixedSize()
                        .transition(
                            .asymmetric(
                                insertion: .opacity.combined(with: .scale(scale: 0.8)),
                                removal:   .opacity.combined(with: .scale(scale: 0.8))
                            )
                        )
                }
            }
            .padding(.horizontal, isSelected ? 16 : 14)
            .padding(.vertical, 11)
            .background(
                Group {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 26)
                            .fill(Color.arPrimary)
                            .shadow(color: Color.black.opacity(0.35), radius: 6, y: 2)
                    }
                }
            )
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.35, dampingFraction: 0.72), value: isSelected)
    }
}

#Preview {
    MainTabView()
}
