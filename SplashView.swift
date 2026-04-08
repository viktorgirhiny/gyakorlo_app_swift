import SwiftUI
import Combine

struct SplashView: View {
    @State private var isActive = false
    @State private var scale: CGFloat = 0.7
    @State private var opacity: Double = 0
    @State private var isSpinning = false
        @AppStorage("themeMode") private var themeMode = "system"
    @Environment(\.colorScheme) private var systemColorScheme

    var isDarkMode: Bool {
        switch themeMode {
        case "dark":  return true
        case "light": return false
        default:      return systemColorScheme == .dark
        }
    }

    var body: some View {
        if isActive {
            MainMenuView()
        } else {
            ZStack {
                (isDarkMode ? Color(hex: "0D0D14") : Color(hex: "F2F2F7")).ignoresSafeArea()

                Circle()
                    .fill(RadialGradient(
                        colors: [Color(hex: "5B5BF6").opacity(0.35), .clear],
                        center: .center,
                        startRadius: 10,
                        endRadius: 220
                    ))
                    .frame(width: 420, height: 420)
                    .blur(radius: 2)

                VStack(spacing: 24) {
                    ZStack {
                        // Track (background ring)
                        Circle()
                            .stroke(Color(hex: "5B5BF6").opacity(0.15), lineWidth: 5)
                            .frame(width: 80, height: 80)

                        // Spinning arc
                        Circle()
                            .trim(from: 0, to: 0.7)
                            .stroke(
                                LinearGradient(
                                    colors: [Color(hex: "9898FF"), Color(hex: "5B5BF6")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                style: StrokeStyle(lineWidth: 5, lineCap: .round)
                            )
                            .frame(width: 80, height: 80)
                            .rotationEffect(.degrees(isSpinning ? 360 : 0))
                            .animation(
                                .linear(duration: 0.9).repeatForever(autoreverses: false),
                                value: isSpinning
                            )
                    }

                    VStack(spacing: 6) {
                        Text("QUIZ")
                            .font(.system(size: 48, weight: .heavy, design: .rounded))
                            .tracking(12)
                            .foregroundStyle(LinearGradient(
                                colors: [.white, Color(hex: "ADADFF")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                        Text("MASTER")
                            .font(.system(size: 48, weight: .heavy, design: .rounded))
                            .tracking(8)
                            .foregroundStyle(LinearGradient(
                                colors: [Color(hex: "5B5BF6"), Color(hex: "9898FF")],
                                startPoint: .leading,
                                endPoint: .trailing
                            ))
                    }
                }
                .scaleEffect(scale)
                .opacity(opacity)
            }
            .onAppear {
                // Animate in
                withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                    scale = 1.0
                    opacity = 1.0
                    isSpinning = true
                }
                // Animate out and switch to main menu after 2 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        opacity = 0
                        scale = 1.1
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        isActive = true
                    }
                }
            }
        }
    }
}

#Preview {
    SplashView()
}
