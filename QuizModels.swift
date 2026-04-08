// QuizModels.swift
// Add this file to your Xcode project

import Foundation
import Combine

// MARK: - Data Model

struct Question: Codable, Identifiable {
    let id: Int
    let question: String
    let answers: [String]
    let correctAnswer: String
}

// MARK: - Stats Manager

class StatsManager {
    static let shared = StatsManager()
    private let defaults = UserDefaults.standard

    // Keys
    private let totalQuizzesKey   = "stats_totalQuizzes"
    private let totalCorrectKey   = "stats_totalCorrect"
    private let totalQuestionsKey = "stats_totalQuestions"
    private let bestScoreKey      = "stats_bestScore"       // best % ever
    private let lastPlayedKey     = "stats_lastPlayed"
    private let streakKey         = "stats_streak"
    private let bestStreakKey     = "stats_bestStreak"
    private let mode10BestKey     = "stats_mode10best"
    private let mode25BestKey     = "stats_mode25best"
    private let mode50BestKey     = "stats_mode50best"
    private let mode100BestKey    = "stats_mode100best"

    var totalQuizzes: Int   { defaults.integer(forKey: totalQuizzesKey) }
    var totalCorrect: Int   { defaults.integer(forKey: totalCorrectKey) }
    var totalQuestions: Int { defaults.integer(forKey: totalQuestionsKey) }
    var currentStreak: Int  { defaults.integer(forKey: streakKey) }
    var bestStreak: Int     { defaults.integer(forKey: bestStreakKey) }

    var averageScore: Double {
        guard totalQuestions > 0 else { return 0 }
        return Double(totalCorrect) / Double(totalQuestions)
    }

    var bestScore: Double { defaults.double(forKey: bestScoreKey) }

    func bestScore(forMode mode: Int) -> Double {
        switch mode {
        case 10:  return defaults.double(forKey: mode10BestKey)
        case 25:  return defaults.double(forKey: mode25BestKey)
        case 50:  return defaults.double(forKey: mode50BestKey)
        case 100: return defaults.double(forKey: mode100BestKey)
        default:  return 0
        }
    }

    func saveResult(score: Int, total: Int) {
        // Basic stats
        defaults.set(totalQuizzes + 1, forKey: totalQuizzesKey)
        defaults.set(totalCorrect + score, forKey: totalCorrectKey)
        defaults.set(totalQuestions + total, forKey: totalQuestionsKey)

        // Best score
        let pct = total > 0 ? Double(score) / Double(total) : 0
        if pct > bestScore { defaults.set(pct, forKey: bestScoreKey) }

        // Best per mode
        let modeKey: String
        switch total {
        case 10:  modeKey = mode10BestKey
        case 25:  modeKey = mode25BestKey
        case 50:  modeKey = mode50BestKey
        case 100: modeKey = mode100BestKey
        default:  modeKey = ""
        }
        if !modeKey.isEmpty && pct > defaults.double(forKey: modeKey) {
            defaults.set(pct, forKey: modeKey)
        }

        // Streak — only if at least 30% correct
        if pct >= 0.0 {
            updateStreak()
        }
    }

    private func updateStreak() {
        let today = Calendar.current.startOfDay(for: Date())
        if let lastPlayed = defaults.object(forKey: lastPlayedKey) as? Date {
            let last = Calendar.current.startOfDay(for: lastPlayed)
            let diff = Calendar.current.dateComponents([.day], from: last, to: today).day ?? 0
            if diff == 0 {
                // already played today, no change
            } else if diff == 1 {
                // consecutive day
                let newStreak = currentStreak + 1
                defaults.set(newStreak, forKey: streakKey)
                if newStreak > bestStreak { defaults.set(newStreak, forKey: bestStreakKey) }
            } else {
                // streak broken
                defaults.set(1, forKey: streakKey)
            }
        } else {
            // first time ever
            defaults.set(1, forKey: streakKey)
            defaults.set(1, forKey: bestStreakKey)
        }
        defaults.set(Date(), forKey: lastPlayedKey)
    }

    func resetAll() {
        [totalQuizzesKey, totalCorrectKey, totalQuestionsKey,
         bestScoreKey, lastPlayedKey, streakKey, bestStreakKey,
         mode10BestKey, mode25BestKey, mode50BestKey, mode100BestKey
        ].forEach { defaults.removeObject(forKey: $0) }
    }
}


// MARK: - ViewModel

class QuizViewModel: ObservableObject {

    // MARK: - Published State
    @Published var questions: [Question] = []
    @Published var currentIndex: Int = 0
    @Published var selectedAnswer: String? = nil
    @Published var isChecked: Bool = false
    @Published var score: Int = 0
    @Published var isFinished: Bool = false
    @Published var shuffledAnswers: [String] = []

    // MARK: - Timer
    @Published var elapsedSeconds: Int = 0
    var finalTime: Int = 0
    private var timerCancellable: AnyCancellable?
    @Published var restartCount: Int = 0

    // MARK: - All questions pool
    private var allQuestions: [Question] = []
    private var lastLimit: Int? = nil

    // MARK: - Computed Properties

    var currentQuestion: Question? {
        guard currentIndex < questions.count else { return nil }
        return questions[currentIndex]
    }

    var progress: Double {
        guard !questions.isEmpty else { return 0 }
        return Double(currentIndex) / Double(questions.count)
    }

    var progressText: String {
        "\(currentIndex + 1) / \(questions.count)"
    }

    var timerText: String { formatTime(elapsedSeconds) }
    var finalTimerText: String { formatTime(finalTime) }

    private func formatTime(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }

    // MARK: - Answer State Helpers

    func answerColor(for answer: String) -> AnswerState {
        guard isChecked, let question = currentQuestion else {
            return selectedAnswer == answer ? .selected : .idle
        }
        if answer == question.correctAnswer { return .correct }
        else if answer == selectedAnswer    { return .wrong }
        else                                { return .idle }
    }

    // MARK: - Actions

    func loadQuestions() {
        guard let url = Bundle.main.url(forResource: "questions", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([Question].self, from: data)
        else {
            print("⚠️ Failed to load questions.json – using fallback questions.")
            allQuestions = fallbackQuestions()
            questions = allQuestions.shuffled()
            refreshShuffledAnswers()
            return
        }
        allQuestions = decoded
        questions = allQuestions.shuffled()
        refreshShuffledAnswers()
    }

    func selectAnswer(_ answer: String) {
        guard !isChecked else { return }
        selectedAnswer = answer
    }

    func checkAnswer() {
        guard selectedAnswer != nil else { return }
        isChecked = true
        if selectedAnswer == currentQuestion?.correctAnswer { score += 1 }
    }

    func nextQuestion() {
        if currentIndex + 1 >= questions.count {
            stopTimer()
            finalTime = elapsedSeconds
            isFinished = true
            StatsManager.shared.saveResult(score: score, total: questions.count)
        } else {
            currentIndex += 1
            selectedAnswer = nil
            isChecked = false
            refreshShuffledAnswers()
        }
    }

    /// Call with desired question count (25, 50, 100) before starting
    func restart(limit: Int? = nil) {
        let resolvedLimit = limit ?? lastLimit  // ← reuse last if none given
        lastLimit = resolvedLimit               // ← save it
        let pool = allQuestions.shuffled()
        if let resolvedLimit = resolvedLimit {
            questions = Array(pool.prefix(resolvedLimit))
        } else {
            questions = pool
        }
        restartCount += 1
        currentIndex = 0
        selectedAnswer = nil
        isChecked = false
        score = 0
        isFinished = false
        elapsedSeconds = 0
        finalTime = 0
        refreshShuffledAnswers()
        startTimer()
    }

    func startTimer() {
        stopTimer()
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.elapsedSeconds += 1 }
    }

    func stopTimer() {
        timerCancellable?.cancel()
        timerCancellable = nil
    }

    // MARK: - Private

    private func refreshShuffledAnswers() {
        shuffledAnswers = currentQuestion?.answers.shuffled() ?? []
    }

    private func fallbackQuestions() -> [Question] {
        [
            Question(id: 1, question: "What is 2 + 2?", answers: ["3", "4", "5", "6"], correctAnswer: "4"),
            Question(id: 2, question: "What color is the sky?", answers: ["Green", "Red", "Blue", "Yellow"], correctAnswer: "Blue"),
            Question(id: 3, question: "How many days in a week?", answers: ["5", "6", "7", "8"], correctAnswer: "7")
        ]
    }
}

// MARK: - Answer Visual State

enum AnswerState {
    case idle, selected, correct, wrong
}
