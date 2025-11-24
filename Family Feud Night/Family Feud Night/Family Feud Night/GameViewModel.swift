//  GameViewModel.swift
//  Project: Family Feud Night (tvOS)
//  Author: Bhagya Deepathi - IT22306890
//  Created on: November 12, 2025
//
//  Description:
//  Defines the GameViewModel and core data models for players and questions.
//  Manages game state, navigation routes, question selection, scoring,
//  and session control (play again, exit) for the application.
//
//  ------------------------------------------------------------

import SwiftUI

struct Player: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var score: Int
}

struct Question: Identifiable, Hashable {
    let id = UUID()
    var text: String
    var options: [String]
    var correctAnswer: Int // index into options
    var category: String
    var ageRange: String
}

enum Route: Hashable {
    case playerSetup
    case category
    case question
    case result
}

final class GameViewModel: ObservableObject {
    @Published var playerNames: [String] = []
    @Published var scores: [Int] = []
    @Published var questions: [Question] = []
    @Published var originalQuestions: [Question] = []
    @Published var currentQuestions: [Question] = []
    @Published var currentQuestionIndex: Int = 0
    @Published var currentPlayerIndex: Int = 0
    @Published var currentTurnIndex: Int = 0
    @Published var path: [Route] = []
    @Published var selectedCategory: String? = nil
    @Published var selectedAgeRange: String? = nil
    @Published var showShareOverlay: Bool = false

    init() {
        loadSampleQuestions()
    }

    func resetForNewGame() {
        scores = Array(repeating: 0, count: max(1, playerNames.count))
        currentQuestionIndex = 0
        currentPlayerIndex = 0
        currentTurnIndex = 0
    }

    func resetGame() {
        // Keep player names; just reset scores and indices
        scores = Array(repeating: 0, count: max(1, playerNames.count))
        currentQuestions = []
        currentQuestionIndex = 0
        currentPlayerIndex = 0
        currentTurnIndex = 0
        selectedCategory = nil
        selectedAgeRange = nil
    }

    func loadSampleQuestions() {
        // Prefer loading from questionsData (external file) if present, else fall back to baked-in minimal set
        originalQuestions = questionsData.map { qd in
            let options = qd.answerOptions
            let answerIndex = options.firstIndex(of: qd.correctAnswer) ?? 0
            return Question(text: qd.questionText, options: options, correctAnswer: answerIndex, category: qd.category, ageRange: qd.ageGroup)
        }
        questions = originalQuestions.shuffled()
    }

    // Prepare a new game given a category and age range.
    // Returns false if no questions match.
    func prepareGameFor(category: String, ageRange: String) -> Bool {
        // Filter by category and age range; "All Ages" matches any age
        let filtered = originalQuestions.filter { q in
            let catMatch = q.category == category
            let ageMatch = (ageRange == "All Ages") ? true : (q.ageRange == ageRange)
            return catMatch && ageMatch
        }

        // Limit to max 5 questions in random order
        currentQuestions = Array(filtered.shuffled().prefix(5))

        // Initialize scores/indices if we have players and questions
        if !currentQuestions.isEmpty {
            resetForNewGame()
            return true
        }
        return false
    }

    // Computed total number of turns to ensure each player gets a turn and all questions are used at least once
    var totalTurns: Int { currentQuestions.count }

    // End only when required number of turns is completed
    var isLastTurn: Bool {
        currentTurnIndex >= max(totalTurns - 1, 0)
    }

    // Helper to get the current question using modulo over the selected set
    var currentQuestionForTurn: Question? {
        guard !currentQuestions.isEmpty else { return nil }
        let qIndex = currentTurnIndex % currentQuestions.count
        return currentQuestions[qIndex]
    }

    // Advance both player and question indices fairly per turn
    func advanceTurn() {
        guard !currentQuestions.isEmpty else { return }
        currentTurnIndex += 1
        currentPlayerIndex = (currentPlayerIndex + 1) % max(1, playerNames.count)
        // keep question index within bounds but align with turn progress
        currentQuestionIndex = min(currentTurnIndex, max(0, currentQuestions.count - 1))
    }

    var isLastQuestion: Bool { currentQuestionIndex >= max(questions.count - 1, 0) }

    func playAgain() {
        guard let ctg = selectedCategory, let age = selectedAgeRange else { return }
        _ = prepareGameFor(category: ctg, ageRange: age)
        // Stay with same players but reset scores
        scores = Array(repeating: 0, count: max(1, playerNames.count))
    }

    func exitToHome() {
        playerNames = []
        scores = []
        currentQuestions = []
        currentQuestionIndex = 0
        currentPlayerIndex = 0
        currentTurnIndex = 0
        selectedCategory = nil
        selectedAgeRange = nil
        showShareOverlay = false
        path = []
    }
}
