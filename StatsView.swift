// StatsView.swift
// Add this file to your Xcode project

import SwiftUI

struct StatsView: View {

    @AppStorage("themeMode") private var themeMode = "system"
    @Environment(\.colorScheme) private var systemColorScheme
    @Environment(\.dismiss) private var dismiss
    @State private var appear = false
    @State private var showResetConfirm = false

    private let stats = StatsManager.shared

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
        ZStack(alignment: .top) {
            bg.ignoresSafeArea()

            // Background glow
            Circle()
                .fill(RadialGradient(
                    colors: [Color(hex: "5B5BF6").opacity(0.18), .clear],
                    center: .center,
                    startRadius: 10,
                    endRadius: 220
                ))
                .frame(width: 420, height: 420)
                .offset(y: -160)
                .blur(radius: 4)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    Spacer().frame(height: 60)

                    // ── Streak Section ─────────────────────────────
                    VStack(spacing: 16) {
                        sectionHeader("🔥 Napi Sorozat")

                        HStack(spacing: 12) {
                            streakCard(
                                value: "\(stats.currentStreak)",
                                label: "Jelenlegi\nsorozat",
                                color: Color(hex: "F97316"),
                                icon: "flame.fill",
                                delay: 0.1
                            )
                            streakCard(
                                value: "\(stats.bestStreak)",
                                label: "Leghosszabb\nsorozat",
                                color: Color(hex: "FBBF24"),
                                icon: "trophy.fill",
                                delay: 0.2
                            )
                        }
                    }

                    // ── Overall Stats ──────────────────────────────
                    VStack(spacing: 16) {
                        sectionHeader("📊 Összesített")

                        VStack(spacing: 10) {
                            HStack(spacing: 10) {
                                statCard(value: "\(stats.totalQuizzes)", label: "Elvégzett\nteszt", color: Color(hex: "9898FF"), icon: "checkmark.circle.fill", delay: 0.15)
                                statCard(value: "\(stats.totalQuestions)", label: "Összes\nkérdés", color: Color(hex: "60A5FA"), icon: "questionmark.circle.fill", delay: 0.2)
                            }
                            HStack(spacing: 10) {
                                statCard(value: "\(Int(stats.averageScore * 100))%", label: "Átlagos\nteljesítmény", color: Color(hex: "34D399"), icon: "chart.line.uptrend.xyaxis", delay: 0.25)
                                statCard(value: "\(Int(stats.bestScore * 100))%", label: "Legjobb\neredmény", color: Color(hex: "F87171"), icon: "star.fill", delay: 0.3)
                            }
                        }
                    }

                    // ── Best Per Mode ──────────────────────────────
                    VStack(spacing: 16) {
                        sectionHeader("🏆 Legjobb eredmény módok szerint")

                        VStack(spacing: 10) {
                            modeRow(label: "10 Kérdés",  icon: "figure.run",         color: Color(hex: "FF6B6B"), best: stats.bestScore(forMode: 10),  delay: 0.2)
                            modeRow(label: "25 Kérdés",  icon: "hare.fill",           color: Color(hex: "34D399"), best: stats.bestScore(forMode: 25),  delay: 0.25)
                            modeRow(label: "50 Kérdés",  icon: "figure.walk",         color: Color(hex: "60A5FA"), best: stats.bestScore(forMode: 50),  delay: 0.3)
                            modeRow(label: "100 Kérdés", icon: "graduationcap.fill",  color: Color(hex: "9898FF"), best: stats.bestScore(forMode: 100), delay: 0.35)
                        }
                    }

                    // ── Reset Button ───────────────────────────────
                    Button {
                        showResetConfirm = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "trash")
                                .font(.system(size: 14, weight: .semibold))
                            Text("Statisztikák törlése")
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                        }
                        .foregroundColor(Color(hex: "F87171"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color(hex: "F87171").opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color(hex: "F87171").opacity(0.2), lineWidth: 1))
                    }
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 20)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.4), value: appear)

                    Spacer().frame(height: 40)
                }
                .padding(.horizontal, 20)
            }

            // ── Top Bar ────────────────────────────────────────
            VStack {
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(secondaryText)
                            .frame(width: 36, height: 36)
                            .background(surfaceBg)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(surfaceBorder, lineWidth: 1))
                    }
                    Spacer()
                    Text("Statisztikák")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(primaryText)
                    Spacer()
                    // Balance
                    Color.clear.frame(width: 36, height: 36)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                Spacer()
            }
        }
        .onAppear { appear = true }
        .alert("Statisztikák törlése", isPresented: $showResetConfirm) {
            Button("Törlés", role: .destructive) {
                StatsManager.shared.resetAll()
            }
            Button("Mégsem", role: .cancel) {}
        } message: {
            Text("Biztosan törlöd az összes statisztikát?")
        }
    }

    // MARK: - Components

    private func sectionHeader(_ title: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .tracking(1)
                .foregroundColor(secondaryText)
            Spacer()
        }
        .opacity(appear ? 1 : 0)
        .animation(.easeOut(duration: 0.4).delay(0.1), value: appear)
    }

    private func streakCard(value: String, label: String, color: Color, icon: String, delay: Double) -> some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 56, height: 56)
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(color)
            }
            Text(value)
                .font(.system(size: 36, weight: .heavy, design: .rounded))
                .foregroundColor(primaryText)
            Text(label)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(surfaceBg)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(surfaceBorder, lineWidth: 1))
        .opacity(appear ? 1 : 0)
        .offset(y: appear ? 0 : 20)
        .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(delay), value: appear)
    }

    private func statCard(value: String, label: String, color: Color, icon: String, delay: Double) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(color.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(color)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .foregroundColor(primaryText)
                Text(label)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(secondaryText)
                    .lineLimit(2)
            }
            Spacer()
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(surfaceBg)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(surfaceBorder, lineWidth: 1))
        .opacity(appear ? 1 : 0)
        .offset(y: appear ? 0 : 20)
        .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(delay), value: appear)
    }

    private func modeRow(label: String, icon: String, color: Color, best: Double, delay: Double) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(color.opacity(0.15))
                    .frame(width: 38, height: 38)
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(color)
            }
            Text(label)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(primaryText)
            Spacer()
            if best > 0 {
                Text("\(Int(best * 100))%")
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundColor(color)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(color.opacity(0.12))
                    .clipShape(Capsule())
            } else {
                Text("–")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(secondaryText)
            }
        }
        .padding(14)
        .background(surfaceBg)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(surfaceBorder, lineWidth: 1))
        .opacity(appear ? 1 : 0)
        .offset(y: appear ? 0 : 20)
        .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(delay), value: appear)
    }
}


#Preview {
    StatsView()
}
