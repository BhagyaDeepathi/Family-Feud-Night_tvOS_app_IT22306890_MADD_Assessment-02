//  ResultView.swift
//  Project: Family Feud Night (tvOS)
//  Author: Bhagya Deepathi - IT22306890
//  Created on: November 12, 2025
//
//  Description:
//  Displays final scores, highlights the winner, and provides controls to
//  exit, replay, or share results. Presents a share overlay with feedback
//  animations suitable for tvOS interactions.
//
//  ------------------------------------------------------------

import SwiftUI
import UIKit

struct ResultView: View {
    @EnvironmentObject var game: GameViewModel
    @State private var animA = false
    @State private var animB = false
    @State private var animC = false
    @State private var showSharedSuccess = false
    @State private var confetti = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x1C1C1E), Color(hex: 0x2C2C2E)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            ZStack {
                Text("🎉").font(.system(size: 120)).opacity(0.10).scaleEffect(animA ? 1.05 : 0.95).rotationEffect(.degrees(animA ? 6 : -6)).offset(x: -420, y: -220)
                Text("⭐").font(.system(size: 100)).opacity(0.08).scaleEffect(animB ? 1.04 : 0.96).rotationEffect(.degrees(animB ? -5 : 5)).offset(x: 420, y: -120)
                Text("🏆").font(.system(size: 110)).opacity(0.09).scaleEffect(animC ? 1.03 : 0.97).rotationEffect(.degrees(animC ? 8 : -8)).offset(x: -360, y: 160)
            }

            VStack(spacing: 28) {
                Text("Final Scores")
                    .font(.system(size: 64, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(hex: 0xFFB84C))

                if sortedEntries.isEmpty {
                    Text("No players")
                        .foregroundColor(.white.opacity(0.8))
                } else {
                    VStack(spacing: 12) {
                        ForEach(sortedEntries.indices, id: \.self) { index in
                            let entry = sortedEntries[index]
                            ResultCard(
                                name: entry.name,
                                score: entry.score,
                                isWinner: index == 0
                            )
                            .frame(width: 900)
                        }
                    }
                }

                Spacer(minLength: 40)

                HStack(spacing: 28) {
                    TVFocusButton(title: "Play Again", style: .filled(Color(hex: 0xF1C40F))) {
                        game.playAgain()
                        withAnimation(.spring()) {
                            game.path = [.category, .question]
                        }
                    }
                    .frame(width: 520, height: 110)

                    TVFocusButton(title: "Exit", style: .outlined(Color(hex: 0xE74C3C), lineWidth: 3)) {
                        withAnimation(.easeInOut) {
                            game.exitToHome()
                        }
                    }
                    .frame(width: 520, height: 110)

                    TVFocusButton(title: "Share Score", style: .filled(Color(hex: 0x2ECC71))) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            game.showShareOverlay = true
                            confetti = true
                        }
                    }
                    .frame(width: 520, height: 110)
                }
                .padding(.bottom, 48)
            }
            .padding(.top, 60)
            .overlay(shareOverlay)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) { animA.toggle() }
            withAnimation(.easeInOut(duration: 3.8).repeatForever(autoreverses: true)) { animB.toggle() }
            withAnimation(.easeInOut(duration: 4.2).repeatForever(autoreverses: true)) { animC.toggle() }
        }
    }

    private var sortedEntries: [(name: String, score: Int)] {
        let pairs = Array(zip(game.playerNames, game.scores))
        return pairs.sorted { lhs, rhs in
            if lhs.1 == rhs.1 { return lhs.0 < rhs.0 }
            return lhs.1 > rhs.1
        }.map { (name: $0.0, score: $0.1) }
    }
}

#Preview {
    ResultView().environmentObject(GameViewModel())
}

// MARK: - Components
private struct ResultCard: View {
    let name: String
    let score: Int
    let isWinner: Bool
    @State private var pulse = false

    var body: some View {
        HStack(spacing: 16) {
            if isWinner {
                Image(systemName: "crown.fill")
                    .foregroundColor(Color(hex: 0xFFB84C))
                    .font(.system(size: 36))
                    .padding(.trailing, 6)
            } else {
                Spacer().frame(width: 0)
            }

            Text(name)
                .foregroundColor(.white)
                .font(.title.bold())
                .frame(maxWidth: .infinity, alignment: .leading)

            Text("\(score) pts")
                .foregroundColor(Color(hex: 0xFFB84C))
                .font(.title.bold())
        }
        .padding(22)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color(hex: 0x2A2A2E))
                .shadow(color: Color.black.opacity(0.5), radius: 20, x: 0, y: 12)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color(hex: 0xFFB84C).opacity(isWinner ? 0.35 : 0.0), lineWidth: 3)
        )
        .scaleEffect(isWinner && pulse ? 1.03 : 1.0)
        .onAppear {
            if isWinner {
                withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                    pulse = true
                }
            }
        }
    }
}

private struct TVFocusButton: View {
    enum Style { case filled(Color); case outlined(Color, lineWidth: CGFloat) }
    let title: String
    let style: Style
    let action: () -> Void
    @FocusState private var isFocusedNow: Bool

    var body: some View {
        Button(action: action) {
            ZStack {
                switch style {
                case .filled(let color):
                    RoundedRectangle(cornerRadius: 24, style: .continuous).fill(color)
                case .outlined(let color, let lw):
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(Color.clear)
                        .overlay(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .stroke(color, lineWidth: lw)
                        )
                }
                Text(title)
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(textColor)
            }
        }
        .buttonStyle(.plain)
        .focused($isFocusedNow)
        .animation(.easeOut(duration: 0.15), value: isFocusedNow)
        .scaleEffect(isFocusedNow ? 1.08 : 1.0)
        .shadow(color: glowColor.opacity(isFocusedNow ? 0.7 : 0.0), radius: isFocusedNow ? 24 : 0, x: 0, y: 0)
    }

    private var textColor: Color { switch style { case .filled: return .white; case .outlined(let c, _): return c } }
    private var glowColor: Color { switch style { case .filled(let c): return c; case .outlined(let c, _): return c } }
}

private extension ResultView {
    var shareOverlay: some View {
        Group {
            if game.showShareOverlay {
                ZStack {
                    Color.black.opacity(0.45).ignoresSafeArea()
                        .transition(.opacity)

                    VStack(spacing: 18) {
                        Text("Share Your Score")
                            .font(.system(size: 44, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                        VStack(spacing: 10) {
                            ForEach(sortedEntries, id: \.0) { entry in
                                HStack {
                                    Text(entry.0).foregroundColor(.white).font(.title3.bold())
                                    Spacer()
                                    Text("\(entry.1) pts").foregroundColor(Color(hex: 0xFFB84C)).font(.title3.bold())
                                }
                                .padding(.horizontal, 12)
                            }
                        }
                        .frame(width: 600)
                        .padding(18)
                        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color(hex: 0x2A2A2E)))
                        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.white.opacity(0.08), lineWidth: 1))

                        if showSharedSuccess {
                            Text("Shared Successfully!")
                                .foregroundColor(Color(hex: 0x2ECC71))
                                .font(.title3.bold())
                                .transition(.scale)
                        }

                        HStack(spacing: 18) {
                            TVFocusButton(title: "Copy to Clipboard", style: .filled(Color(hex: 0x2ECC71))) {
                                #if os(iOS) || targetEnvironment(macCatalyst)
                                UIPasteboard.general.string = shareText
                                #endif
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                                    showSharedSuccess = true
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                                    withAnimation(.easeInOut) { showSharedSuccess = false; game.showShareOverlay = false }
                                }
                            }
                            .frame(width: 360, height: 80)

                            TVFocusButton(title: "Close", style: .outlined(.white, lineWidth: 2)) {
                                withAnimation(.easeInOut) { game.showShareOverlay = false }
                            }
                            .frame(width: 260, height: 80)
                        }
                        .padding(.top, 6)
                    }
                    .padding(24)
                    .background(
                        RoundedRectangle(cornerRadius: 26, style: .continuous)
                            .fill(Color.black.opacity(0.25))
                    )
                    .overlay(confettiBurst)
                    .scaleEffect(game.showShareOverlay ? 1.0 : 0.9)
                    .animation(.spring(response: 0.28, dampingFraction: 0.8), value: game.showShareOverlay)
                    .frame(maxWidth: 760)
                }
            }
        }
    }

    var shareText: String {
        let lines = sortedEntries.map { "\($0.name): \($0.score) pts" }
        return (["Family Feud Night — Final Scores:"] + lines).joined(separator: "\n")
    }

    var confettiBurst: some View {
        ZStack {
            ForEach(0..<16, id: \.self) { i in
                let delay = Double(i) * 0.02
                let x = CGFloat(Int.random(in: -180...180))
                let y = CGFloat(Int.random(in: -80...80))
                Text(["🎉","✨","⭐️","🎊"].randomElement()!)
                    .opacity(confetti ? 1 : 0)
                    .scaleEffect(confetti ? 1.0 : 0.6)
                    .offset(x: confetti ? x : 0, y: confetti ? y : 0)
                    .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(delay), value: confetti)
            }
        }
        .onAppear {
            if confetti {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    withAnimation(.easeInOut) { confetti = false }
                }
            }
        }
    }
}
