//  HowToPlayView.swift
//  Project: Family Feud Night (tvOS)
//  Author: Bhagya Deepathi - IT22306890
//  Created on: November 12, 2025
//
//  Description:
//  Presents a modal instruction overlay explaining gameplay and controls.
//  Provides a tvOS-friendly focusable close button and dismisses on tap
//  or exit command.
//
//  ------------------------------------------------------------

import SwiftUI

struct HowToPlayView: View {
    @Binding var isPresented: Bool

    var body: some View {
        ZStack {
            // Dimmed background
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture { isPresented = false }

            VStack(spacing: 20) {
                Text("How to Play")
                    .font(.largeTitle.bold())
                    .foregroundColor(Color(hex: 0xFFB84C))

                VStack(alignment: .leading, spacing: 12) {
                    Bullet(text: "Enter player names and start the game.")
                    Bullet(text: "Use the remote to select answers.")
                    Bullet(text: "Earn points for correct answers.")
                    Bullet(text: "Highest score wins!")
                }
                .frame(maxWidth: 700, alignment: .leading)
                .foregroundColor(.white)
                .font(.title3)

                FocusButton(title: "Close", fill: Color(hex: 0xFF6F61)) {
                    isPresented = false
                }
                .frame(width: 380, height: 90)
                .padding(.top, 8)
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(Color(hex: 0x2A2A2E))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(Color(hex: 0xD4AF37).opacity(0.6), lineWidth: 2)
            )
            .shadow(color: .black.opacity(0.6), radius: 30, x: 0, y: 12)
            .frame(maxWidth: 860)
        }
        .onExitCommand { isPresented = false }
    }
}

private struct Bullet: View {
    let text: String
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text("•").foregroundColor(.white)
            Text(text)
        }
    }
}

// Local focusable button for tvOS
private struct FocusButton: View {
    let title: String
    let fill: Color
    let action: () -> Void
    @FocusState private var focused: Bool

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous).fill(fill)
                Text(title)
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
        }
        .buttonStyle(.plain)
        .focused($focused)
        .animation(.easeOut(duration: 0.15), value: focused)
        .scaleEffect(focused ? 1.08 : 1.0)
        .shadow(color: fill.opacity(focused ? 0.7 : 0.0), radius: focused ? 24 : 0, x: 0, y: 0)
    }
}

#Preview {
    StatefulPreviewWrapper(true) { HowToPlayView(isPresented: $0) }
}

// Helper for previews of binding views
struct StatefulPreviewWrapper<Value, Content: View>: View {
    @State private var value: Value
    private let content: (Binding<Value>) -> Content

    init(_ initialValue: Value, @ViewBuilder content: @escaping (Binding<Value>) -> Content) {
        _value = State(initialValue: initialValue)
        self.content = content
    }

    var body: some View { content($value) }
}
