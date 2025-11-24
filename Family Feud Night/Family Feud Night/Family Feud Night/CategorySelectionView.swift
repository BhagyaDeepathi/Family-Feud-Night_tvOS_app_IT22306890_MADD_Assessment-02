//  CategorySelectionView.swift
//  Project: Family Feud Night (tvOS)
//  Author: Bhagya Deepathi - IT22306890
//  Created on: November 12, 2025
//
//  Description:
//  Presents category and age range selection for the quiz. Displays available
//  options with tvOS focus interactions and starts the game by preparing up to
//  five randomized questions filtered by the selected parameters.
//
//  ------------------------------------------------------------

import SwiftUI

struct CategorySelectionView: View {
    @EnvironmentObject var game: GameViewModel

    @State private var selectedCategory: String? = nil
    @State private var selectedAgeRange: String? = nil
    @State private var showWarning: Bool = false
    @State private var animA = false
    @State private var animB = false
    @State private var animC = false

    private let categories = ["Movies", "Sports", "Science", "Geography", "Technology", "General Knowledge"]
    private let ages = ["Kids", "Teens", "Adults", "All Ages"]

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x1C1C1E), Color(hex: 0x2C2C2E)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
                .overlay(backgroundStickers)

            VStack(spacing: 32) {
                Text("Choose Your Quiz Settings")
                    .font(.system(size: 60, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(hex: 0xFFB84C))
                    .shadow(color: Color(hex: 0xFFB84C).opacity(0.4), radius: 12, x: 0, y: 0)
                    .padding(.top, 40)

                // Selections
                VStack(spacing: 32) {
                    selectionSection(title: "Category", items: categories, itemSize: CGSize(width: 250, height: 100), selection: $selectedCategory, showIcons: true)
                    selectionSection(title: "Age Range", items: ages, itemSize: CGSize(width: 200, height: 80), selection: $selectedAgeRange, showIcons: false)
                }
                .padding(.horizontal, 40)

                // Optional preview count
                if let ctg = selectedCategory, let age = selectedAgeRange {
                    let count = filteredQuestions(category: ctg, ageRange: age).count
                    Text("Questions available: \(count)")
                        .foregroundColor(.white.opacity(0.8))
                        .font(.title3)
                }

                // Start button
                TVFocusButton(title: "Start Quiz", style: .filled(Color(hex: 0xFF6F61))) {
                    if selectedCategory == nil || selectedAgeRange == nil {
                        withAnimation(.easeInOut) { showWarning = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                            withAnimation(.easeInOut) { showWarning = false }
                        }
                        return
                    }
                    guard let ctg = selectedCategory, let age = selectedAgeRange else { return }

                    // Persist selections
                    game.selectedCategory = ctg
                    game.selectedAgeRange = age

                    // Filter and set up to 5 questions via view model
                    if !game.prepareGameFor(category: ctg, ageRange: age) {
                        withAnimation(.easeInOut) { showWarning = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                            withAnimation(.easeInOut) { showWarning = false }
                        }
                        return
                    }
                    withAnimation(.easeInOut) { game.path.append(.question) }
                }
                .frame(width: 700, height: 110)
                .padding(.top, 8)

                if showWarning {
                    Text("Please select a category and age range first!")
                        .foregroundColor(.red)
                        .font(.title3.bold())
                        .transition(.opacity)
                }

                Spacer(minLength: 40)
            }
        }
        .onAppear {
            // Restore previous selections if available
            selectedCategory = game.selectedCategory
            selectedAgeRange = game.selectedAgeRange
            withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) { animA.toggle() }
            withAnimation(.easeInOut(duration: 3.8).repeatForever(autoreverses: true)) { animB.toggle() }
            withAnimation(.easeInOut(duration: 4.2).repeatForever(autoreverses: true)) { animC.toggle() }
        }
    }

    private func filteredQuestions(category: String, ageRange: String) -> [Question] {
        game.originalQuestions.filter { q in
            let matchCategory = q.category == category
            let matchAge = ageRange == "All Ages" ? true : q.ageRange == ageRange
            return matchCategory && matchAge
        }
    }

    private var backgroundStickers: some View {
        ZStack {
            Text("🎉").font(.system(size: 100)).opacity(0.10).scaleEffect(animA ? 1.05 : 0.95).rotationEffect(.degrees(animA ? 6 : -6)).offset(x: -420, y: -220)
            Text("💡").font(.system(size: 90)).opacity(0.10).scaleEffect(animB ? 1.04 : 0.96).rotationEffect(.degrees(animB ? -5 : 5)).offset(x: 380, y: -160)
            Text("⭐").font(.system(size: 110)).opacity(0.08).scaleEffect(animC ? 1.03 : 0.97).rotationEffect(.degrees(animC ? 8 : -8)).offset(x: -360, y: 120)
            Text("🎉").font(.system(size: 90)).opacity(0.08).scaleEffect(animB ? 1.03 : 0.97).rotationEffect(.degrees(animB ? 7 : -7)).offset(x: 420, y: 220)
        }
    }

    private func selectionSection(title: String, items: [String], itemSize: CGSize, selection: Binding<String?>, showIcons: Bool) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .foregroundColor(.white.opacity(0.9))
                .font(.title.bold())
                .padding(.leading, 8)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 18) {
                    ForEach(items, id: \.self) { item in
                        SelectablePill(
                            title: item,
                            icon: showIcons ? icon(for: item) : nil,
                            selected: selection.wrappedValue == item,
                            size: itemSize
                        ) {
                            withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                selection.wrappedValue = item
                                showWarning = false
                            }
                        }
                    }
                }
                .padding(.horizontal, 8)
            }
        }
    }

    private func icon(for item: String) -> String? {
        switch item {
        case "Movies": return "🎬"
        case "Sports": return "⚽"
        case "Science": return "🔬"
        case "Geography": return "🌍"
        case "Technology": return "💻"
        case "General Knowledge": return "❓"
        default: return nil
        }
    }
}

private struct SelectablePill: View {
    let title: String
    let icon: String?
    let selected: Bool
    let size: CGSize
    let action: () -> Void
    @FocusState private var focused: Bool

    var body: some View {
        Button(action: action) {
            ZStack {
                // Background: gradient default, coral when selected
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(selected
                          ? AnyShapeStyle(Color(hex: 0xFF6F61))
                          : AnyShapeStyle(LinearGradient(
                                colors: [Color(hex: 0x2C2C2E), Color(hex: 0x3A3A3C)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(focused ? Color(hex: 0xFFB84C) : Color.white.opacity(0.12), lineWidth: focused ? 3 : 1)
                    )

                HStack(spacing: 12) {
                    if let icon { Text(icon).font(.title) }
                    Text(title)
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundColor(selected ? .white : .white)
                        .lineLimit(1)
                }
                .padding(.horizontal, 12)
            }
            .frame(width: size.width, height: size.height)
        }
        .buttonStyle(.plain)
        .focused($focused)
        .scaleEffect(focused ? 1.10 : (selected ? 1.04 : 1.0))
        .shadow(color: Color(hex: 0xFFB84C).opacity(focused ? 0.5 : 0.0), radius: focused ? 22 : 0, x: 0, y: 0)
        .animation(.easeOut(duration: 0.12), value: focused)
        .animation(.spring(response: 0.25, dampingFraction: 0.8), value: selected)
    }
}

#if DEBUG
#Preview {
    CategorySelectionView().environmentObject(GameViewModel())
}
#endif

// Local focusable button for this screen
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
