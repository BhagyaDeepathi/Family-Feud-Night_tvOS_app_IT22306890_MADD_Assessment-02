//  PlayerSetupView.swift
//  Project: Family Feud Night (tvOS)
//  Author: Bhagya Deepathi - IT22306890
//  Created on: November 12, 2025
//
//  Description:
//  Presents the player setup screen where users select and add player names
//  before starting the quiz. Manages local validation feedback and triggers
//  navigation to category selection when ready.
//
//  ------------------------------------------------------------

import SwiftUI

struct PlayerSetupView: View {
    @EnvironmentObject var game: GameViewModel
    @State private var startQuiz = false
    @State private var selectedName: String? = nil
    @State private var currentPlayers: [String] = []
    @State private var warning: String? = nil
    @State private var animA = false
    @State private var animB = false
    @State private var animC = false

    private let suggestedNames = ["Player 1","Player 2","Player 3","Player 4","Guest"]

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x1C1C1E), Color(hex: 0x2C2C2E)], startPoint: .top, endPoint: .bottom).ignoresSafeArea()
            ZStack {
                Text("🎉").font(.system(size: 120)).opacity(0.08).scaleEffect(animA ? 1.05 : 0.95).rotationEffect(.degrees(animA ? 6 : -6)).offset(x: -420, y: -220)
                Text("⭐").font(.system(size: 100)).opacity(0.07).scaleEffect(animB ? 1.04 : 0.96).rotationEffect(.degrees(animB ? -5 : 5)).offset(x: 420, y: -120)
                Text("❓").font(.system(size: 110)).opacity(0.07).scaleEffect(animC ? 1.03 : 0.97).rotationEffect(.degrees(animC ? 8 : -8)).offset(x: -360, y: 160)
            }

            VStack(spacing: 36) {
                Text("Add Players")
                    .font(.system(size: 64, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(hex: 0xFFB84C))
                    .shadow(color: Color(hex: 0xFFB84C).opacity(0.4), radius: 12, x: 0, y: 0)

                VStack(spacing: 26) {
                    // Selectable names
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Select a Name")
                            .foregroundColor(.white.opacity(0.9))
                            .font(.title.bold())
                            .padding(.leading, 8)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 18) {
                                ForEach(suggestedNames, id: \.self) { item in
                                    SelectablePill(title: item, selected: selectedName == item) {
                                        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                            selectedName = item
                                            warning = nil
                                        }
                                    }
                                    .frame(width: 340, height: 90)
                                }
                            }
                            .padding(.horizontal, 8)
                        }
                    }

                    // Add player
                    TVFocusButton(title: "➕ Add Player", style: .outlined(Color(hex: 0xD4AF37), lineWidth: 3)) {
                        guard let name = selectedName else {
                            showWarning("Select a name first!")
                            return
                        }
                        if currentPlayers.contains(name) {
                            showWarning("Name already added!")
                            return
                        }
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                            currentPlayers.append(name)
                        }
                    }
                    .frame(width: 420, height: 90)

                    // Chips of added players
                    if !currentPlayers.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(currentPlayers, id: \.self) { name in
                                    HStack(spacing: 8) {
                                        Text(name).foregroundColor(.white).font(.headline)
                                    }
                                    .padding(.horizontal, 16).padding(.vertical, 10)
                                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.white.opacity(0.08)))
                                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color(hex: 0xFFB84C).opacity(0.5), lineWidth: 2))
                                    .transition(.scale)
                                }
                            }
                            .padding(.horizontal, 8)
                        }
                        .frame(height: 70)
                    }

                    // Primary action
                    TVFocusButton(title: "Start Quiz", style: .filled(Color(hex: 0xFF6F61))) {
                        guard !currentPlayers.isEmpty else {
                            showWarning("Please add at least one player!")
                            return
                        }
                        game.playerNames = currentPlayers
                        withAnimation(.easeInOut) {
                            game.path.append(.category)
                        }
                    }
                    .frame(width: 680, height: 110)

                    // Warning text
                    if let msg = warning {
                        Text(msg)
                            .foregroundColor(.red)
                            .font(.title3.bold())
                            .transition(.opacity)
                    }
                }

                Spacer()

                Spacer(minLength: 40)
            }
            .padding(.top, 60)
            .padding(.horizontal, 40)
        }
        // Navigation handled by NavigationStack in HomeView via game.path
        .onAppear {
            withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) { animA.toggle() }
            withAnimation(.easeInOut(duration: 3.8).repeatForever(autoreverses: true)) { animB.toggle() }
            withAnimation(.easeInOut(duration: 4.2).repeatForever(autoreverses: true)) { animC.toggle() }
        }
    }
}

// Helper to show and auto-hide warning messages at file scope
private extension PlayerSetupView {
    func showWarning(_ message: String) {
        withAnimation(.easeInOut) { warning = message }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation(.easeInOut) { warning = nil }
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

// Local selectable pill used on this screen
private struct SelectablePill: View {
    let title: String
    let selected: Bool
    let action: () -> Void
    @FocusState private var focused: Bool

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(selected ? Color(hex: 0xFFB84C).opacity(0.25) : Color(hex: 0x2A2A2E))
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(selected ? Color(hex: 0xFFB84C) : Color.white.opacity(0.12), lineWidth: selected ? 3 : 1)
                    )
                Text(title)
                    .font(.title2.bold())
                    .foregroundColor(.white)
            }
        }
        .buttonStyle(.plain)
        .focused($focused)
        .scaleEffect(focused ? 1.06 : 1.0)
        .shadow(color: Color(hex: 0xFFB84C).opacity(focused ? 0.45 : 0.0), radius: focused ? 18 : 0, x: 0, y: 0)
        .animation(.easeOut(duration: 0.12), value: focused)
    }
}

#Preview {
    PlayerSetupView()
}
