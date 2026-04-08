// QuizView.swift
// Add this file to your Xcode project

import SwiftUI
import Combine
import AudioToolbox

struct QuizView: View {

    @ObservedObject var viewModel: QuizViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var cardScale: CGFloat = 0.96
    @State private var cardOpacity: Double = 0
    @State private var isTransitioning = false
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

    var body: some View {
        ZStack {
            bg.ignoresSafeArea()

            if viewModel.isFinished {
                ResultView(viewModel: viewModel, onMainMenu: { dismiss() })
                    .id(viewModel.restartCount)
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .opacity
                    ))
            } else if let question = viewModel.currentQuestion {
                VStack(spacing: 0) {

                    // ── Header ──────────────────────────────────────
                    headerBar

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 24) {

                            // ── Progress ─────────────────────────────
                            progressSection

                            // ── Question Card ─────────────────────────
                            questionCard(question.question)

                            // ── Answers ───────────────────────────────
                            answersGrid

                            // ── Action Buttons ────────────────────────
                            actionButtons

                            Spacer().frame(height: 16)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    }
                }
                .scaleEffect(cardScale)
                .opacity(cardOpacity)
                .animation(.spring(response: 0.5, dampingFraction: 0.8), value: cardScale)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                cardScale = 1.0
                cardOpacity = 1.0
            }
        }
        .animation(.easeInOut(duration: 0.35), value: viewModel.isFinished)
    }

    // MARK: - Header Bar

    private var headerBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .semibold))
                    Text("Menü")
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                }
                .foregroundColor(secondaryText)
            }

            Spacer()

            // Timer badge
            HStack(spacing: 5) {
                Image(systemName: "clock")
                    .font(.system(size: 11))
                    .foregroundColor(Color(hex: "9898FF"))
                Text(viewModel.timerText)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(primaryText)
                    .monospacedDigit()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(surfaceBg)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(surfaceBorder, lineWidth: 1))
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    // MARK: - Progress Section

    private var progressSection: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Kérdések")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(secondaryText)
                Spacer()
                Text(viewModel.progressText)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(hex: "9898FF"))
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(surfaceBg)
                        .frame(height: 6)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "5B5BF6"), Color(hex: "8B5CF6")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * viewModel.progress, height: 6)
                        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: viewModel.progress)
                }
            }
            .frame(height: 6)
        }
    }

    // MARK: - Question Card

    private func questionCard(_ text: String) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(surfaceBg)
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(surfaceBorder, lineWidth: 1)
                )

            VStack(spacing: 0) {
                Text("Kérdés  \(viewModel.currentIndex + 1)")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: "9898FF").opacity(0.7))
                    .frame(maxWidth: .infinity, alignment: .leading)

                Spacer().frame(height: 12)

                Text(text)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(primaryText)
                    .lineSpacing(6)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(24)
        }
    }

    // MARK: - Answers Grid

    private var answersGrid: some View {
        VStack(spacing: 12) {
            ForEach(viewModel.shuffledAnswers, id: \.self) { answer in
                AnswerButton(
                    text: answer,
                    state: viewModel.answerColor(for: answer),
                    isChecked: viewModel.isChecked || isTransitioning,
                    isDarkMode: isDarkMode
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        viewModel.selectAnswer(answer)
                    }
                }
            }
        }
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        HStack(spacing: 12) {
            // Check Answer
            Button {
                guard !isTransitioning else { return }
                withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                    viewModel.checkAnswer()
                }
                if viewModel.selectedAnswer == viewModel.currentQuestion?.correctAnswer {
                    AudioServicesPlaySystemSound(1407)
                } else {
                    AudioServicesPlaySystemSound(0)
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: viewModel.isChecked ? "checkmark.seal.fill" : "checkmark.seal")
                        .font(.system(size: 16, weight: .semibold))
                    Text("Ellenőrzés")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                }
                .foregroundColor(viewModel.isChecked ? Color(hex: "0D0D14") : (viewModel.selectedAnswer != nil ? .white : primaryText))
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    Group {
                        if viewModel.isChecked {
                            AnyView(Color(hex: "34D399"))
                        } else if viewModel.selectedAnswer != nil {
                            AnyView(LinearGradient(
                                colors: [Color(hex: "5B5BF6"), Color(hex: "8B5CF6")],
                                startPoint: .leading,
                                endPoint: .trailing
                            ))
                        } else {
                            AnyView(surfaceBg)
                        }
                    }
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(surfaceBorder.opacity(viewModel.selectedAnswer == nil ? 1 : 0), lineWidth: 1)
                )
                .opacity(viewModel.selectedAnswer == nil ? 0.45 : 1.0)
            }
            .disabled(viewModel.selectedAnswer == nil || viewModel.isChecked || isTransitioning)

            // Next
            Button {
                guard !isTransitioning else { return }
                isTransitioning = true
                withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                    viewModel.nextQuestion()
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    isTransitioning = false
                }
            } label: {
                HStack(spacing: 8) {
                    Text(viewModel.currentIndex + 1 >= viewModel.questions.count ? "Befejezés" : "Következő")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                    Image(systemName: viewModel.currentIndex + 1 >= viewModel.questions.count ? "flag.fill" : "arrow.right")
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundColor(viewModel.selectedAnswer != nil ? .white : secondaryText)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    Group {
                        if viewModel.selectedAnswer != nil {
                            AnyView(LinearGradient(
                                colors: [Color(hex: "5B5BF6"), Color(hex: "8B5CF6")],
                                startPoint: .leading,
                                endPoint: .trailing
                            ))
                        } else {
                            AnyView(surfaceBg)
                        }
                    }
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: Color(hex: "5B5BF6").opacity(viewModel.selectedAnswer != nil ? 0.4 : 0), radius: 16, y: 6)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(surfaceBorder.opacity(viewModel.selectedAnswer != nil ? 0 : 1), lineWidth: 1)
                )
            }
            .disabled((viewModel.selectedAnswer == nil && !viewModel.isChecked) || isTransitioning)
        }
    }
}

// MARK: - Answer Button

struct AnswerButton: View {
    let text: String
    let state: AnswerState
    let isChecked: Bool
    let isDarkMode: Bool
    let action: () -> Void

    @State private var pressed = false

    private var idleBg: Color { isDarkMode ? Color.white.opacity(0.05) : Color(hex: "1C1C1E").opacity(0.04) }
    private var idleBorder: Color { isDarkMode ? Color.white.opacity(0.1) : Color(hex: "1C1C1E").opacity(0.12) }
    private var idleText: Color { isDarkMode ? Color.white.opacity(0.75) : Color(hex: "1C1C1E").opacity(0.85) }

    private var backgroundColor: Color {
        switch state {
        case .idle:      return idleBg
        case .selected:  return Color(hex: "FBBF24").opacity(0.15)
        case .correct:   return Color(hex: "34D399").opacity(0.18)
        case .wrong:     return Color(hex: "F87171").opacity(0.18)
        }
    }

    private var borderColor: Color {
        switch state {
        case .idle:      return idleBorder
        case .selected:  return Color(hex: "FBBF24").opacity(0.8)
        case .correct:   return Color(hex: "34D399")
        case .wrong:     return Color(hex: "F87171")
        }
    }

    private var textColor: Color {
        switch state {
        case .idle:      return idleText
        case .selected:  return isDarkMode ? Color(hex: "FDE68A") : Color(hex: "B45309")
        case .correct:   return isDarkMode ? Color(hex: "6EE7B7") : Color(hex: "065F46")
        case .wrong:     return isDarkMode ? Color(hex: "FCA5A5") : Color(hex: "991B1B")
        }
    }

    private var trailingIcon: String? {
        switch state {
        case .correct: return "checkmark.circle.fill"
        case .wrong:   return "xmark.circle.fill"
        default:       return nil
        }
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(backgroundColor.opacity(2))
                        .frame(width: 32, height: 32)
                        .overlay(Circle().stroke(borderColor.opacity(0.6), lineWidth: 1))
                }

                Text(text)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(textColor)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if let icon = trailingIcon {
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(state == .correct ? Color(hex: "34D399") : Color(hex: "F87171"))
                }
            }
            .padding(.horizontal, 16)
            .frame(height: 60)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(borderColor, lineWidth: state == .idle ? 1 : 2)
            )
            .scaleEffect(pressed ? 0.97 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(isChecked)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    withAnimation(.easeInOut(duration: 0.1)) { pressed = true }
                }
                .onEnded { _ in
                    withAnimation(.spring(response: 0.3)) { pressed = false }
                }
        )
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: state)
    }
}

#Preview {
    let vm = QuizViewModel()
    vm.loadQuestions()
    return QuizView(viewModel: vm)
}
