import SwiftUI
import UIKit

// MARK: - Dismiss keyboard on tap anywhere

extension View {
    func hideKeyboardOnTap() -> some View {
        self.simultaneousGesture(
            TapGesture().onEnded {
                UIApplication.shared.sendAction(
                    #selector(UIResponder.resignFirstResponder),
                    to: nil, from: nil, for: nil
                )
            }
        )
    }
}

// MARK: - Card style (3D dark gradient + border + shadow)

struct ArCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                LinearGradient(
                    colors: [Color.arCardTop, Color.arCard, Color.arCardBot],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.07), lineWidth: 1))
            .shadow(color: Color.black.opacity(0.5), radius: 10, x: 4, y: 8)
            .shadow(color: Color.black.opacity(0.4), radius: 4, x: 0, y: 2)
    }
}

extension View {
    func arCard() -> some View { modifier(ArCardModifier()) }
}

// MARK: - Accent card (colored top border + tinted bg)

struct AccentCardView<Content: View>: View {
    let accent: Color
    let content: () -> Content

    init(accent: Color, @ViewBuilder content: @escaping () -> Content) {
        self.accent = accent
        self.content = content
    }

    var body: some View {
        VStack(spacing: 0) {
            accent.opacity(0.85).frame(height: 2)
            content()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(
            LinearGradient(
                colors: [Color.arCardTop, Color.arCard, Color.arCardBot],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.07), lineWidth: 1))
        .shadow(color: Color.black.opacity(0.5), radius: 10, x: 4, y: 8)
    }
}

// MARK: - Feature card (gradient bg tinted by accent color)

struct FeatureCardView<Content: View>: View {
    let accent: Color
    let bgColors: [Color]
    let content: () -> Content

    init(accent: Color, bgColors: [Color], @ViewBuilder content: @escaping () -> Content) {
        self.accent = accent
        self.bgColors = bgColors
        self.content = content
    }

    var body: some View {
        VStack(spacing: 0) {
            accent.opacity(0.85).frame(height: 2)
            content().frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(LinearGradient(colors: bgColors, startPoint: .topLeading, endPoint: .bottomTrailing))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(accent.opacity(0.2), lineWidth: 1))
        .shadow(color: Color.black.opacity(0.5), radius: 10, x: 4, y: 8)
    }
}

// MARK: - Glow progress bar

struct ArProgressBar: View {
    let progress: Double
    let accent: Color
    var height: CGFloat = 6
    @State private var animated: Double = 0

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(accent.opacity(0.15))
                    .frame(height: height)
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(
                        LinearGradient(
                            colors: [accent.opacity(0.8), accent],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geo.size.width * CGFloat(min(animated, 1.0)), height: height)
            }
        }
        .frame(height: height)
        .onAppear {
            withAnimation(.spring(response: 0.9, dampingFraction: 0.75).delay(0.15)) {
                animated = progress
            }
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                animated = newValue
            }
        }
    }
}

// MARK: - Stat card (2x2 grid tile)

struct StatCard: View {
    let title: String
    let current: String
    let goal: String
    let unit: String
    let progress: Double
    let accent: Color

    var body: some View {
        AccentCardView(accent: accent) {
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(.arLabel())
                    .foregroundColor(.arTextSub)
                    .kerning(0.5)
                    .textCase(.uppercase)

                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text(current)
                        .font(.arNumMed())
                        .foregroundColor(.arText)
                    Text(unit)
                        .font(.arCaption())
                        .foregroundColor(.arTextSub)
                }

                ArProgressBar(progress: progress, accent: accent)

                Text("Goal: \(goal) \(unit)")
                    .font(.arMicro())
                    .foregroundColor(.arTextMuted)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
        }
    }
}

// MARK: - Screen header

struct ScreenHeader: View {
    let title: String
    let subtitle: String
    var trailingButton: (() -> AnyView)? = nil

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.arTitle())
                    .foregroundColor(.arText)
                Text(subtitle)
                    .font(.arCaption())
                    .foregroundColor(.arTextSub)
            }
            Spacer()
            trailingButton?()
        }
    }
}

// MARK: - FAB (floating action button)

struct FabButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 44, height: 44)
                .background(
                    LinearGradient(
                        colors: [Color(hex: "1a8cff"), Color.arPrimary, Color(hex: "005fe0")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(Circle())
                .shadow(color: Color.black.opacity(0.4), radius: 6, y: 3)
        }
    }
}

// MARK: - Badge

struct ArBadge: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.arMicro())
            .fontWeight(.semibold)
            .foregroundColor(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(color.opacity(0.3), lineWidth: 1))
    }
}

// MARK: - Section row (inside card)

struct CardRow<Content: View>: View {
    let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        content()
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color.white.opacity(0.03))
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Circular progress ring

struct ActivityRing: View {
    let progress: Double
    let color: Color
    let lineWidth: CGFloat
    @State private var animated: Double = 0

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.2), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(min(animated, 1.0)))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.9, dampingFraction: 0.75).delay(0.2), value: animated)
        }
        .onAppear {
            animated = progress
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                animated = newValue
            }
        }
    }
}

// MARK: - Empty state

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    var accent: Color = .arPrimary
    var action: (() -> Void)? = nil
    var actionLabel: String = "Add"

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 40, weight: .light))
                .foregroundColor(accent.opacity(0.6))
                .padding(.bottom, 4)
            Text(title)
                .font(.arSubhead())
                .foregroundColor(.arText)
            Text(message)
                .font(.arCaption())
                .foregroundColor(.arTextSub)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            if let action {
                Button(action: action) {
                    Label(actionLabel, systemImage: "plus")
                        .font(.arBodyMed())
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(accent)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .padding(.horizontal, 24)
        .background(Color.white.opacity(0.03))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.06), lineWidth: 1))
    }
}
