// ResultView.swift
// Add this file to your Xcode project

import SwiftUI

struct ResultView: View {

    @ObservedObject var viewModel: QuizViewModel
    let onMainMenu: () -> Void

    @State private var appear = false
    @State private var ringProgress: Double = 0
    @State private var scrollOffset: CGFloat = 0
        @AppStorage("themeMode") private var themeMode = "system"
    @Environment(\.colorScheme) private var systemColorScheme

    var isDarkMode: Bool {
        switch themeMode {
        case "dark":  return true
        case "light": return false
        default:      return systemColorScheme == .dark
        }
    }

    var bg: Color { isDarkMode ? Color(hex: "0D0D14") : Color(hex: "F2F2F7") }
    var primaryText: Color { isDarkMode ? .white : Color(hex: "1C1C1E") }
    var secondaryText: Color { isDarkMode ? Color.white.opacity(0.45) : Color(hex: "1C1C1E").opacity(0.55) }
    var surfaceBg: Color { isDarkMode ? Color.white.opacity(0.06) : Color(hex: "1C1C1E").opacity(0.06) }
    var surfaceBorder: Color { isDarkMode ? Color.white.opacity(0.1) : Color(hex: "1C1C1E").opacity(0.1) }

    private var percentage: Double {
        guard !viewModel.questions.isEmpty else { return 0 }
        return Double(viewModel.score) / Double(viewModel.questions.count)
    }

    private var grade: (label: String, color: Color, icon: String) {
        switch percentage {
        case 0.8...: return ("Kiváló!",     Color(hex: "34D399"), "trophy.fill")
        case 0.6...: return ("Szép munka!", Color(hex: "60A5FA"), "star.fill")
        case 0.3...: return ("Jó kezdés!",  Color(hex: "FBBF24"), "flame.fill")
        default:       return ("Tanulj még!", Color(hex: "F87171"), "book.fill")
        }
    }

    private var headerFade: Double {
        let fade = Double(-scrollOffset) / 160.0
        return max(0, min(1, fade))
    }

    private var headerSlide: CGFloat {
        return -min(CGFloat(headerFade) * 60, 60)
    }

    var body: some View {
        ZStack(alignment: .top) {
            bg.ignoresSafeArea()

            // Background glow fades with scroll
            Circle()
                .fill(
                    RadialGradient(
                        colors: [grade.color.opacity(0.22 * (1 - headerFade)), .clear],
                        center: .center,
                        startRadius: 10,
                        endRadius: 200
                    )
                )
                .frame(width: 380, height: 380)
                .offset(y: -120 + headerSlide)
                .blur(radius: 4)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {

                    // Scroll tracker
                    GeometryReader { geo in
                        Color.clear.preference(
                            key: ScrollOffsetKey.self,
                            value: geo.frame(in: .named("scroll")).minY
                        )
                    }
                    .frame(height: 0)

                    // ── Header — slides up and fades on scroll ─────
                    VStack(spacing: 0) {

                        Spacer().frame(height: 52)

                        // Score ring
                        ZStack {
                            Circle()
                                .stroke(isDarkMode ? Color.white.opacity(0.07) : Color(hex: "1C1C1E").opacity(0.15), lineWidth: 14)
                                .frame(width: 170, height: 170)

                            Circle()
                                .trim(from: 0, to: ringProgress)
                                .stroke(
                                    LinearGradient(
                                        colors: [grade.color.opacity(0.7), grade.color],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    style: StrokeStyle(lineWidth: 14, lineCap: .round)
                                )
                                .frame(width: 170, height: 170)
                                .rotationEffect(.degrees(-90))
                                .animation(.easeOut(duration: 1.0).delay(0.2), value: ringProgress)

                            VStack(spacing: 4) {
                                Image(systemName: grade.icon)
                                    .font(.system(size: 30, weight: .bold))
                                    .foregroundColor(grade.color)
                                Text("\(viewModel.score)/\(viewModel.questions.count)")
                                    .font(.system(size: 28, weight: .heavy, design: .rounded))
                                    .foregroundColor(primaryText)
                            }
                        }
                        .opacity(appear ? 1 : 0)
                        .scaleEffect(appear ? 1 : 0.6)
                        .animation(.spring(response: 0.7, dampingFraction: 0.65).delay(0.1), value: appear)

                        Spacer().frame(height: 24)

                        // Grade + time
                        VStack(spacing: 6) {
                            Text(grade.label)
                                .font(.system(size: 32, weight: .heavy, design: .rounded))
                                .foregroundColor(grade.color)
                            Text("\(Int(percentage * 100))% helyes")
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                                .foregroundColor(secondaryText)

                            HStack(spacing: 6) {
                                Image(systemName: "clock.fill")
                                    .font(.system(size: 13))
                                    .foregroundColor(Color(hex: "9898FF"))
                                Text("Felhasznált idő \(viewModel.finalTimerText)")
                                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                                    .foregroundColor(Color(hex: "9898FF"))
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color(hex: "5B5BF6").opacity(0.12))
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(Color(hex: "5B5BF6").opacity(0.3), lineWidth: 1))
                            .padding(.top, 6)
                        }
                        .opacity(appear ? 1 : 0)
                        .offset(y: appear ? 0 : 12)
                        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.28), value: appear)

                        Spacer().frame(height: 28)

                        // Bouncing scroll hint
                        Image(systemName: "chevron.down")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(secondaryText)
                            .opacity(appear ? 1 : 0)
                            .animation(
                                .easeInOut(duration: 0.9).repeatForever(autoreverses: true).delay(1.5),
                                value: appear
                            )

                        Spacer().frame(height: 20)
                    }
                    .offset(y: headerSlide)
                    .opacity(1 - headerFade)

                    // ── Answers list ───────────────────────────────
                    VStack(spacing: 0) {
                        HStack {
                            Text("Válaszaid")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .tracking(1.5)
                                .foregroundColor(secondaryText)
                            Spacer()
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 12)

                        VStack(spacing: 10) {
                            ForEach(Array(viewModel.questions.enumerated()), id: \.element.id) { index, question in
                                ResultRow(index: index + 1, question: question, surfaceBg: surfaceBg, surfaceBorder: surfaceBorder, primaryText: primaryText, secondaryText: secondaryText)
                                    .opacity(appear ? 1 : 0)
                                    .offset(y: appear ? 0 : 20)
                                    .animation(
                                        .spring(response: 0.5, dampingFraction: 0.8)
                                            .delay(0.38 + Double(index) * 0.04),
                                        value: appear
                                    )
                            }
                        }
                        .padding(.horizontal, 20)
                    }

                    // Extra space so last row isn't hidden behind sticky buttons
                    Spacer().frame(height: 160)
                }
            }
            .coordinateSpace(name: "scroll")
            .onPreferenceChange(ScrollOffsetKey.self) { value in
                scrollOffset = value
            }

            // ── Sticky Bottom Buttons ───────────────────────────
            VStack {
                Spacer()
                VStack(spacing: 12) {
                    Button {
                        viewModel.restart()
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 16, weight: .bold))
                            Text("Újrakezdés")
                                .font(.system(size: 17, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                    }
                    .glassEffect(.regular.tint(Color(hex: "5B5BF6")).interactive())
                    .opacity(0.85)

                    Button {
                        onMainMenu()
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "house")
                                .font(.system(size: 15, weight: .semibold))
                            Text("Vissza a főmenübe")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                        }
                        .foregroundColor(primaryText.opacity(0.85))
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                    }
                    .glassEffect(.regular.interactive())
                    .opacity(0.85)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
                .padding(.top, 16)
                .background(
                    LinearGradient(
                        colors: [bg.opacity(0), bg],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea()
                )
                .opacity(appear ? 1 : 0)
                .offset(y: appear ? 0 : 20)
                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.5), value: appear)
            }
        }
        .onAppear {
            triggerAppear()
        }
    }

    private func triggerAppear() {
        appear = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            ringProgress = percentage
        }
    }
}

// MARK: - Scroll Offset Key

private struct ScrollOffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - Result Row

private struct ResultRow: View {
    let index: Int
    let question: Question
    let surfaceBg: Color
    let surfaceBorder: Color
    let primaryText: Color
    let secondaryText: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                ZStack {
                    Circle()
                        .fill(surfaceBg)
                        .frame(width: 26, height: 26)
                    Text("\(index)")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(secondaryText)
                }
                .padding(.top, 2)

                Text(question.question)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(primaryText)
                    .lineSpacing(3)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            HStack(spacing: 6) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 13))
                    .foregroundColor(Color(hex: "34D399"))
                Text(question.correctAnswer)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(Color(hex: "6EE7B7"))
            }
            .padding(.leading, 36)
        }
        .padding(16)
        .background(surfaceBg)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(surfaceBorder, lineWidth: 1)
        )
    }
}

#Preview {
    let vm = QuizViewModel()
    vm.loadQuestions()
    vm.score = 5
    vm.isFinished = true
    return ResultView(viewModel: vm, onMainMenu: {})
}
