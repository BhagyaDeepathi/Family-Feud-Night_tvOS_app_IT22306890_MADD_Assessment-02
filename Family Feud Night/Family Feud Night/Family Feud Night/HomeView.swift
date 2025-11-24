//  HomeView.swift
//  Project: Family Feud Night (tvOS)
//  Author: Bhagya Deepathi - IT22306890
//  Created on: November 12, 2025
//
//  Description:
//  Defines the HomeView, the application's landing screen. Presents primary
//  entry points to start the game or view instructions, and hosts the shared
//  NavigationStack using the GameViewModel's route path.
//
//  ------------------------------------------------------------

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var game: GameViewModel
    @State private var showHowToPlay = false
    @State private var startFocused = false
    
    @State private var animA = false
    @State private var animB = false
    @State private var animC = false

    var body: some View {
        NavigationStack(path: $game.path) {

            ZStack {
                LinearGradient(colors: [Color(hex: 0x1C1C1E), Color(hex: 0x2C2C2E)], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                ZStack {
                    Text("🎉").font(.system(size: 120)).opacity(0.08).scaleEffect(animA ? 1.05 : 0.95).rotationEffect(.degrees(animA ? 6 : -6)).offset(x: -420, y: -220)
                    Text("⭐").font(.system(size: 100)).opacity(0.07).scaleEffect(animB ? 1.04 : 0.96).rotationEffect(.degrees(animB ? -5 : 5)).offset(x: 420, y: -120)
                    Text("💡").font(.system(size: 110)).opacity(0.07).scaleEffect(animC ? 1.03 : 0.97).rotationEffect(.degrees(animC ? 8 : -8)).offset(x: -360, y: 160)
                }

                VStack(spacing: 48) {
                    Spacer().frame(height: 60)

                    Text("Family Feud Night")
                        .font(.system(size: 80, weight: .heavy, design: .rounded))
                        .foregroundColor(Color(hex: 0xFFB84C))
                        .shadow(color: Color(hex: 0xFFB84C).opacity(0.5), radius: 20, x: 0, y: 0)
                        .shadow(color: Color(hex: 0xFFB84C).opacity(0.3), radius: 40, x: 0, y: 0)

                    VStack(spacing: 28) {
                        TVFocusButton(title: "Start Game",
                                      style: .filled(Color(hex: 0xFF6F61))) {
                            withAnimation(.easeInOut) {
                                game.path.append(.playerSetup)
                            }
                        }
                        .onFocusChanged { focused in startFocused = focused }
                        .frame(width: 680, height: 120)

                        TVFocusButton(title: "How to Play",
                                      style: .outlined(Color(hex: 0xD4AF37), lineWidth: 4)) {
                            showHowToPlay = true
                        }
                        .frame(width: 680, height: 120)
                    }

                    Spacer()

                    Text("© 2025 Family Feud Night")
                        .font(.footnote)
                        .foregroundColor(.white.opacity(0.6))
                        .padding(.bottom, 40)
                }

                
            }
            .onPlayPauseCommand {
                if startFocused { withAnimation(.easeInOut) { game.path.append(.playerSetup) } }
            }
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .playerSetup:
                    PlayerSetupView().environmentObject(game)
                case .category:
                    CategorySelectionView().environmentObject(game)
                case .question:
                    QuestionView().environmentObject(game)
                case .result:
                    ResultView().environmentObject(game)
                }
            }
            .fullScreenCover(isPresented: $showHowToPlay) {
                HowToPlayView(isPresented: $showHowToPlay)
                    .transition(.opacity)
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) { animA.toggle() }
                withAnimation(.easeInOut(duration: 3.8).repeatForever(autoreverses: true)) { animB.toggle() }
                withAnimation(.easeInOut(duration: 4.2).repeatForever(autoreverses: true)) { animC.toggle() }
            }
        }
    }
}

// Add a focus change callback to TVFocusButton for external focus tracking
private extension TVFocusButton {
    func onFocusChanged(_ perform: @escaping (Bool) -> Void) -> some View {
        modifier(TVFocusCallbackModifier(onChange: perform))
    }
}

private struct TVFocusCallbackModifier: ViewModifier {
    let onChange: (Bool) -> Void

    @FocusState private var isFocusedNow: Bool

    func body(content: Content) -> some View {
        content
            .focused($isFocusedNow)
            .onChange(of: isFocusedNow) { _, newValue in
                onChange(newValue)
            }
    }
}


private struct TVFocusButton: View {
    enum Style {
        case filled(Color)
        case outlined(Color, lineWidth: CGFloat)
    }

    let title: String
    let style: Style
    let action: () -> Void

    @FocusState private var isFocusedNow: Bool

    var body: some View {
        Button(action: action) {
            ZStack {
                switch style {
                case .filled(let color):
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(color)
                case .outlined(let color, let lw):
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(Color.clear)
                        .overlay(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .stroke(color, lineWidth: lw)
                        )
                }

                Text(title)
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundColor(textColor)
            }
        }
        .buttonStyle(.plain)
        .focused($isFocusedNow)
        .animation(.easeOut(duration: 0.15), value: isFocusedNow)
        .scaleEffect(isFocusedNow ? 1.08 : 1.0)
        .shadow(color: glowColor.opacity(isFocusedNow ? 0.7 : 0.0), radius: isFocusedNow ? 24 : 0, x: 0, y: 0)
    }

    private var textColor: Color {
        switch style {
        case .filled:
            return .white
        case .outlined(let c, _):
            return c
        }
    }

    private var glowColor: Color {
        switch style {
        case .filled(let c):
            return c
        case .outlined(let c, _):
            return c
        }
    }
}

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self = Color(red: r, green: g, blue: b, opacity: alpha)
    }
}

#Preview {
    HomeView().environmentObject(GameViewModel())
}
