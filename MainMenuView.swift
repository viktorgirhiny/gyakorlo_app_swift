// MainMenuView.swift
// Add this file to your Xcode project

import SwiftUI

struct MainMenuView: View {

    @StateObject private var viewModel = QuizViewModel()
    @State private var showQuiz = false
    @State private var showModeSheet = false
    @State private var pulse = false
    @State private var appear = false
    @State private var showMenu = false
    @State private var showInfo = false
    @State private var showStats = false
    @AppStorage("themeMode") private var themeMode = "system"
    @Environment(\.colorScheme) private var systemColorScheme

    var isDarkMode: Bool {
        switch themeMode {
        case "dark":  return true
        case "light": return false
        default:      return systemColorScheme == .dark
        }
    }

    var preferredScheme: ColorScheme? {
        switch themeMode {
        case "dark":  return .dark
        case "light": return .light
        default:      return nil
        }
    }

    // MARK: - Theme Colors
    var bg: Color { isDarkMode ? Color(hex: "0D0D14") : Color(hex: "F2F2F7") }
    var primaryText: Color { isDarkMode ? .white : Color(hex: "1C1C1E") }
    var secondaryText: Color { isDarkMode ? Color.white.opacity(0.45) : Color(hex: "1C1C1E").opacity(0.55) }
    var surfaceBg: Color { isDarkMode ? Color.white.opacity(0.06) : Color(hex: "1C1C1E").opacity(0.06) }
    var surfaceBorder: Color { isDarkMode ? Color.white.opacity(0.1) : Color(hex: "1C1C1E").opacity(0.1) }

    var body: some View {
        ZStack {
            // ── Background ──────────────────────────────────────────
            bg.ignoresSafeArea()

            // Glowing orb behind title
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(hex: "5B5BF6").opacity(0.35), .clear],
                        center: .center,
                        startRadius: 10,
                        endRadius: 220
                    )
                )
                .frame(width: 420, height: 420)
                .offset(y: -80)
                .blur(radius: 2)

            // ── Content ──────────────────────────────────────────────
            VStack(spacing: 0) {

                Spacer()

                // Icon
                ZStack {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(Color(hex: "5B5BF6").opacity(0.18))
                        .frame(width: 100, height: 100)
                        .overlay(
                            RoundedRectangle(cornerRadius: 28, style: .continuous)
                                .stroke(Color(hex: "5B5BF6").opacity(0.5), lineWidth: 1.5)
                        )
                        .scaleEffect(pulse ? 1.3 : 1.1)
                        .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: pulse)

                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 44, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: "9898FF"), Color(hex: "5B5BF6")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .opacity(appear ? 1 : 0)
                .offset(y: appear ? 0 : 0)
                .animation(.spring(response: 0.7, dampingFraction: 0.75).delay(0.1), value: appear)

                Spacer().frame(height: 36)

                // Title
                VStack(spacing: 8) {
                    Text("QUIZ")
                        .font(.system(size: 56, weight: .heavy, design: .rounded))
                        .tracking(12)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [primaryText, Color(hex: "ADADFF")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    Text("MASTER")
                        .font(.system(size: 56, weight: .heavy, design: .rounded))
                        .tracking(8)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: "5B5BF6"), Color(hex: "9898FF")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                }
                .opacity(appear ? 1 : 0)
                .offset(y: appear ? 0 : 24)
                .animation(.spring(response: 0.7, dampingFraction: 0.75).delay(0.22), value: appear)

                Spacer().frame(height: 16)

                (Text("Vágj bele a kérdésekbe és \n légy ")
                    .foregroundColor(secondaryText) +
                Text("TE")
                    .foregroundColor(Color(hex: "9898FF"))
                    .fontWeight(.bold) +
                Text(" a szakma legjobbja!")
                    .foregroundColor(secondaryText))
                    .font(.system(size: 18, weight: .regular, design: .rounded))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 16)
                    .animation(.spring(response: 0.7, dampingFraction: 0.75).delay(0.34), value: appear)

                Spacer()

                // Stats pills
                HStack(spacing: 12) {
                    StatPill(icon: "questionmark.circle.fill", label: "\(viewModel.questions.count) \n kérdés", surfaceBg: surfaceBg, surfaceBorder: surfaceBorder)
                    StatPill(icon: "bolt.fill", label: "Véletlenszerű \n sorrend", surfaceBg: surfaceBg, surfaceBorder: surfaceBorder)
                    StatPill(icon: "star.fill", label: "Válaszaid \n ellenőrizheted", surfaceBg: surfaceBg, surfaceBorder: surfaceBorder)
                }
                .opacity(appear ? 1 : 0)
                .offset(y: appear ? 0 : 16)
                .animation(.spring(response: 0.7, dampingFraction: 0.75).delay(0.44), value: appear)

                Spacer().frame(height: 40)

                // Start Button — opens mode picker
                Button {
                    showModeSheet = true
                } label: {
                    HStack(spacing: 12) {
                        Text("Quiz indítása")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 18, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 64)
                    .background(
                        LinearGradient(
                            colors: [Color(hex: "5B5BF6"), Color(hex: "8B5CF6")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .shadow(color: Color(hex: "5B5BF6").opacity(0.55), radius: 20, y: 8)
                }
                .opacity(appear ? 1 : 0)
                .offset(y: appear ? 0 : 20)
                .animation(.spring(response: 0.7, dampingFraction: 0.75).delay(0.54), value: appear)

                Spacer().frame(height: 52)
            }
            .padding(.horizontal, 28)

            // ── Hamburger Button ────────────────────────────────────
            VStack {
                HStack {
                    Spacer()
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            showMenu = true
                        }
                    } label: {
                        VStack(spacing: 5) {
                            ForEach(0..<3, id: \.self) { _ in
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(primaryText.opacity(0.7))
                                    .frame(width: 22, height: 2.5)
                            }
                        }
                        .padding(12)
                        .background(surfaceBg)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(surfaceBorder, lineWidth: 1)
                        )
                    }
                    .opacity(appear ? 1 : 0)
                    .animation(.spring(response: 0.7, dampingFraction: 0.75).delay(0.6), value: appear)
                }
                .padding(.horizontal, 28)
                .padding(.top, 56)
                Spacer()
            }

            // ── Side Menu Overlay ───────────────────────────────────
            if showMenu {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            showMenu = false
                        }
                    }
                    .transition(.opacity)

                HStack {
                    Spacer()
                    SideMenuView(
                        themeMode: $themeMode,
                        showInfo: $showInfo,
                        showStats: $showStats,
                        showMenu: $showMenu,
                        bg: isDarkMode ? Color(hex: "13131F") : Color(hex: "FFFFFF"),
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        surfaceBg: surfaceBg,
                        surfaceBorder: surfaceBorder
                    )
                    .frame(width: 280)
                    .transition(.move(edge: .trailing))
                }
                .ignoresSafeArea()
            }
        }
        .preferredColorScheme(preferredScheme)
        .onAppear {
            viewModel.loadQuestions()
            appear = true
            pulse = true
        }
        .sheet(isPresented: $showModeSheet) {
            ModePickerSheet(viewModel: viewModel, showQuiz: $showQuiz, primaryText: primaryText, secondaryText: secondaryText)
                .presentationDetents([.height(500)])
                .presentationCornerRadius(28)
                .presentationBackground(isDarkMode ? Color(hex: "13131F") : Color(hex: "F2F2F7"))
        }
        .sheet(isPresented: $showInfo) {
            InfoSheet(
                primaryText: primaryText,
                secondaryText: secondaryText
            )
            .presentationDetents([.medium])
            .presentationCornerRadius(28)
            .presentationBackground(isDarkMode ? Color(hex: "13131F") : Color(hex: "F2F2F7"))
        }
        .sheet(isPresented: $showStats) {
            StatsView()
                .presentationCornerRadius(28)
                .presentationBackground(isDarkMode ? Color(hex: "0D0D14") : Color(hex: "F2F2F7"))
        }
        .fullScreenCover(isPresented: $showQuiz) {
            QuizView(viewModel: viewModel)
        }
        .animation(.easeInOut(duration: 0.3), value: isDarkMode)
    }
}

// MARK: - Side Menu View

private struct SideMenuView: View {
    @Binding var themeMode: String
    @Binding var showInfo: Bool
    @Binding var showStats: Bool
    @Binding var showMenu: Bool
    let bg: Color
    let primaryText: Color
    let secondaryText: Color
    let surfaceBg: Color
    let surfaceBorder: Color

    var body: some View {
        ZStack {
            bg.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {

                // Close button
                HStack {
                    Spacer()
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            showMenu = false
                        }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(primaryText.opacity(0.5))
                            .padding(10)
                            .background(surfaceBg)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(surfaceBorder, lineWidth: 1))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 60)

                Spacer().frame(height: 32)

                // Creator section
                VStack(alignment: .leading, spacing: 4) {
                    Text("Készítette")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .tracking(1.5)
                        .foregroundColor(secondaryText.opacity(0.7))
                    Text("Girhiny Viktor")
                        .font(.system(size: 18, weight: .heavy, design: .rounded))
                        .foregroundColor(primaryText)
                }
                .padding(.horizontal, 24)

                

                Rectangle()
                    .fill(surfaceBorder)
                    .frame(height: 1)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 24)

                // Menu buttons
                VStack(spacing: 12) {

                    // Stats button
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            showMenu = false
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                            showStats = true
                        }
                    } label: {
                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(Color(hex: "34D399").opacity(0.15))
                                    .frame(width: 40, height: 40)
                                Image(systemName: "chart.bar.fill")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(Color(hex: "34D399"))
                            }
                            Text("Statisztikák")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(primaryText)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(secondaryText)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(surfaceBg)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(surfaceBorder, lineWidth: 1))
                    }
                    .buttonStyle(PlainButtonStyle())

                    // Info button
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            showMenu = false
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                            showInfo = true
                        }
                    } label: {
                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(Color(hex: "60A5FA").opacity(0.15))
                                    .frame(width: 40, height: 40)
                                Image(systemName: "info.circle.fill")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(Color(hex: "60A5FA"))
                            }
                            Text("Az alkalmazásról")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(primaryText)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(secondaryText)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(surfaceBg)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(surfaceBorder, lineWidth: 1)
                        )
                    }
                    .buttonStyle(PlainButtonStyle())

                    // Theme picker
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(Color(hex: "FBBF24").opacity(0.15))
                                    .frame(width: 40, height: 40)
                                Image(systemName: "circle.lefthalf.filled")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(Color(hex: "FBBF24"))
                            }
                            Text("Megjelenés")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(primaryText)
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 14)

                        HStack(spacing: 0) {
                            ForEach([("system", "iPhone", "iphone"), ("light", "Világos", "sun.max.fill"), ("dark", "Sötét", "moon.fill")], id: \.0) { value, label, icon in
                                Button {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        themeMode = value
                                    }
                                } label: {
                                    VStack(spacing: 4) {
                                        Image(systemName: icon)
                                            .font(.system(size: 14, weight: .semibold))
                                        Text(label)
                                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                                    }
                                    .foregroundColor(themeMode == value ? .white : secondaryText)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 48)
                                    .background(themeMode == value ? Color(hex: "5B5BF6") : Color.clear)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(4)
                        .background(surfaceBg)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(surfaceBorder, lineWidth: 1))
                        .padding(.horizontal, 16)
                        .padding(.bottom, 14)
                    }
                    .background(surfaceBg)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(surfaceBorder, lineWidth: 1))
                }
                .padding(.horizontal, 20)

                Spacer()
            }
        }
    }
}

// MARK: - Info Sheet

private struct InfoSheet: View {
    let primaryText: Color
    let secondaryText: Color
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 3)
                .fill(Color.white.opacity(0.15))
                .frame(width: 36, height: 4)
                .padding(.top, 14)
                .padding(.bottom, 28)

            ZStack {
                Circle()
                    .fill(Color(hex: "5B5BF6").opacity(0.15))
                    .frame(width: 64, height: 64)
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hex: "9898FF"), Color(hex: "5B5BF6")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }

            Spacer().frame(height: 20)

            Text("Az alkalmazásról")
                .font(.system(size: 22, weight: .heavy, design: .rounded))
                .foregroundColor(primaryText)

            Spacer().frame(height: 16)

            Text("Ez az app egy csapat lelkes diák számára készült, akik szeretnének az évvégi vizsgájukon a lehető legjobb eredményt elérni. Ha úgy érzed, hogy te közéjük tartozol, akkor üdvözöllek az appomon.")
                .font(.system(size: 16, weight: .regular, design: .rounded))
                .foregroundColor(secondaryText)
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .padding(.horizontal, 32)

            Spacer().frame(height: 32)

            Button {
                dismiss()
            } label: {
                Text("Bezárás")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(
                        LinearGradient(
                            colors: [Color(hex: "5B5BF6"), Color(hex: "8B5CF6")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .padding(.horizontal, 28)

            Spacer().frame(height: 32)
        }
    }
}

// MARK: - Mode Picker Sheet

private struct ModePickerSheet: View {

    @ObservedObject var viewModel: QuizViewModel
    @Binding var showQuiz: Bool
    let primaryText: Color
    let secondaryText: Color
    @Environment(\.dismiss) private var dismiss
    @State private var selected: Int? = nil
    @State private var appear = false

    private let modes: [(count: Int, label: String, sublabel: String, icon: String, color: String)] = [
        (10,  "10 kérdés",  "Szuper gyors teszt", "figure.run",        "FF0000"),
        (25,  "25 Kérdés",  "Gyors teszt",   "hare.fill",         "34D399"),
        (50,  "50 Kérdés",  "Közepes teszt", "figure.walk",       "60A5FA"),
        (100, "100 Kérdés", "Teljes vizsga", "graduationcap.fill", "9898FF"),
    ]

    var body: some View {
        VStack(spacing: 0) {

            RoundedRectangle(cornerRadius: 3)
                .fill(Color.white.opacity(0.15))
                .frame(width: 36, height: 4)
                .padding(.top, 14)
                .padding(.bottom, 24)

            VStack(spacing: 4) {
                Text("Teszt kiválasztása")
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .foregroundColor(primaryText)
                Text("Válaszd ki hány kérdést szeretnél!")
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundColor(secondaryText)
            }
            .opacity(appear ? 1 : 0)
            .animation(.spring(response: 0.5).delay(0.05), value: appear)

            Spacer().frame(height: 24)

            VStack(spacing: 10) {
                ForEach(Array(modes.enumerated()), id: \.element.count) { i, mode in
                    ModeCard(mode: mode, isSelected: selected == mode.count, primaryText: primaryText, secondaryText: secondaryText) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selected = mode.count
                        }
                    }
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 16)
                    .animation(.spring(response: 0.5).delay(0.1 + Double(i) * 0.07), value: appear)
                }
            }
            .padding(.horizontal, 20)

            Spacer().frame(height: 24)

            Button {
                guard let count = selected else { return }
                dismiss()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    viewModel.restart(limit: count)
                    showQuiz = true
                }
            } label: {
                Text(selected == nil ? "Válassz egy módot" : "Kezdés →")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(selected == nil ? secondaryText : .white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(
                        Group {
                            if selected != nil {
                                AnyView(LinearGradient(
                                    colors: [Color(hex: "5B5BF6"), Color(hex: "8B5CF6")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ))
                            } else {
                                AnyView(Color.white.opacity(0.06))
                            }
                        }
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(color: Color(hex: "5B5BF6").opacity(selected != nil ? 0.45 : 0), radius: 16, y: 6)
            }
            .disabled(selected == nil)
            .padding(.horizontal, 20)
            .opacity(appear ? 1 : 0)
            .animation(.spring(response: 0.5).delay(0.35), value: appear)

            Spacer().frame(height: 32)
        }
        .onAppear { appear = true }
    }
}

// MARK: - Mode Card

private struct ModeCard: View {
    let mode: (count: Int, label: String, sublabel: String, icon: String, color: String)
    let isSelected: Bool
    let primaryText: Color
    let secondaryText: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color(hex: mode.color).opacity(isSelected ? 0.25 : 0.1))
                        .frame(width: 46, height: 46)
                    Image(systemName: mode.icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(Color(hex: mode.color))
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(mode.label)
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(primaryText)
                    Text(mode.sublabel)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(secondaryText)
                }

                Spacer()

                ZStack {
                    Circle()
                        .stroke(isSelected ? Color(hex: mode.color) : primaryText.opacity(0.15), lineWidth: 2)
                        .frame(width: 24, height: 24)
                    if isSelected {
                        Circle()
                            .fill(Color(hex: mode.color))
                            .frame(width: 14, height: 14)
                    }
                }
                .animation(.spring(response: 0.3), value: isSelected)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(isSelected ? Color(hex: mode.color).opacity(0.08) : primaryText.opacity(0.04))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(isSelected ? Color(hex: mode.color).opacity(0.5) : primaryText.opacity(0.08), lineWidth: 1.5)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .animation(.spring(response: 0.3, dampingFraction: 0.75), value: isSelected)
    }
}

// MARK: - Stat Pill

private struct StatPill: View {
    let icon: String
    let label: String
    let surfaceBg: Color
    let surfaceBorder: Color

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(Color(hex: "9898FF"))
            Text(label)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(Color(hex: "9898FF").opacity(0.8))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(surfaceBg)
        .clipShape(Capsule())
        .overlay(Capsule().stroke(surfaceBorder, lineWidth: 1))
    }
}

// MARK: - Hex Color Extension (shared across views)

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB,
                  red: Double(r) / 255,
                  green: Double(g) / 255,
                  blue: Double(b) / 255,
                  opacity: Double(a) / 255)
    }
}

#Preview {
    MainMenuView()
}
