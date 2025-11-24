//  QuestionView.swift
//  Project: Family Feud Night (tvOS)
//  Author: Bhagya Deepathi - IT22306890
//  Created on: November 12, 2025
//
//  Description:
//  Defines the QuestionView which presents the active question, answer options,
//  and turn progress. Handles answer selection, scoring, and navigation to the
//  result screen at the end of a round.
//
//  ------------------------------------------------------------

import SwiftUI

struct QuestionView: View {
    @EnvironmentObject var game: GameViewModel

    // Local UI state
    @State private var selectedOptionIndex: Int? = nil
    @State private var isProcessing: Bool = false
    @State private var animA = false
    @State private var animB = false
    @State private var animC = false
    @State private var showFeedback = false
    @State private var wasCorrect = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x1C1C1E), Color(hex: 0x2C2C2E)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            ZStack {
                Text("💡").font(.system(size: 120)).opacity(0.08).scaleEffect(animA ? 1.05 : 0.95).rotationEffect(.degrees(animA ? 6 : -6)).offset(x: -420, y: -220)
                Text("❓").font(.system(size: 100)).opacity(0.07).scaleEffect(animB ? 1.04 : 0.96).rotationEffect(.degrees(animB ? -5 : 5)).offset(x: 420, y: -120)
                Text("⭐").font(.system(size: 110)).opacity(0.07).scaleEffect(animC ? 1.03 : 0.97).rotationEffect(.degrees(animC ? 8 : -8)).offset(x: -360, y: 160)
            }

            VStack(spacing: 32) {
                // Current player label
                Text("\(currentPlayerName)’s Turn")
                    .font(.title.bold())
                    .foregroundColor(Color(hex: 0xFFB84C))

                // Card with question and options
                VStack(spacing: 28) {
                    Text(activeQuestion.text)
                        .font(.system(size: 48, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)

                    VStack(spacing: 18) {
                        ForEach(activeQuestion.options.indices, id: \.self) { idx in
                            ChoiceButton(
                                title: activeQuestion.options[idx],
                                highlighted: selectedOptionIndex == idx
                            ) {
                                handleSelection(idx)
                            }
                            .frame(width: 980, height: 90)
                        }
                    }
                    .padding(.bottom, 8)
                    .padding(32)
                    .background(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .fill(Color(hex: 0x2A2A2E))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.55), radius: 30, x: 0, y: 12)
                    .frame(maxWidth: 1200)

                    // Progress bar
                    ProgressBar(progress: progress)
                        .frame(width: 1000, height: 10)
                        .padding(.top, 8)

                    Spacer(minLength: 20)
                }
                .padding(.top, 60)
            }
            if showFeedback {
                Text(wasCorrect ? "✅" : "❌")
                    .font(.system(size: 150))
                    .scaleEffect(showFeedback ? 1.0 : 0.8)
                    .transition(.scale)
                    .shadow(color: (wasCorrect ? Color.green : Color.red).opacity(0.6), radius: 18)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) { animA.toggle() }
            withAnimation(.easeInOut(duration: 3.8).repeatForever(autoreverses: true)) { animB.toggle() }
            withAnimation(.easeInOut(duration: 4.2).repeatForever(autoreverses: true)) { animC.toggle() }
        }
    }

    private var activeQuestion: Question {
        game.currentQuestionForTurn ?? (game.currentQuestions.first ?? Question(text: "", options: ["","","",""], correctAnswer: 0, category: "", ageRange: ""))
    }
    private var currentPlayerName: String { game.playerNames.isEmpty ? "Player" : game.playerNames[game.currentPlayerIndex] }
    private var isLastTurn: Bool { game.isLastTurn }
    private var progress: CGFloat {
        let total = max(1, game.totalTurns)
        return CGFloat(min(game.currentTurnIndex + 1, total)) / CGFloat(total)
    }

    private func handleSelection(_ index: Int) {
        guard !isProcessing else { return }
        isProcessing = true
        selectedOptionIndex = index

        // Score update
        if index == activeQuestion.correctAnswer, !game.scores.isEmpty {
            game.scores[game.currentPlayerIndex] += 1
        }
        wasCorrect = (index == activeQuestion.correctAnswer)
        withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) { showFeedback = true }

        // Delay before moving on
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            withAnimation(.easeInOut(duration: 0.2)) { showFeedback = false }
            if isLastTurn {
                withAnimation(.easeInOut) { game.path.append(.result) }
                isProcessing = false
            } else {
                game.advanceTurn()
                selectedOptionIndex = nil
                isProcessing = false
            }
        }
    }
}

// MARK: - Choice Button
private struct ChoiceButton: View {
    let title: String
    let highlighted: Bool
    let action: () -> Void
    @FocusState private var focused: Bool

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color(hex: 0xFF6F61))

                Text(title)
                    .font(.title2.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
            }
        }
        .buttonStyle(.plain)
        .focused($focused)
        .animation(.easeOut(duration: 0.12), value: focused)
        .scaleEffect(focused || highlighted ? 1.06 : 1.0)
        .shadow(color: Color(hex: 0xFF6F61).opacity(focused || highlighted ? 0.6 : 0.0), radius: focused || highlighted ? 20 : 0, x: 0, y: 0)
    }
}

// MARK: - Progress Bar
private struct ProgressBar: View {
    let progress: CGFloat // 0...1

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.12))
                Capsule().fill(Color(hex: 0xFF6F61))
                    .frame(width: geo.size.width * max(0, min(1, progress)))
            }
        }
    }
}

#Preview {
    QuestionView().environmentObject(GameViewModel())
}
