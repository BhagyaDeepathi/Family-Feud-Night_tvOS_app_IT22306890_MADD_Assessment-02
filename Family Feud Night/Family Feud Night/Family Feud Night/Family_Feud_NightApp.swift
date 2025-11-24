//  Family_Feud_NightApp.swift
//  Project: Family Feud Night (tvOS)
//  Author: Bhagya Deepathi - IT22306890
//  Created on: November 10, 2025
//
//  Description:
//  Declares the application entry point for the tvOS app. Creates and injects
//  the shared GameViewModel into the view hierarchy starting at HomeView.
//
//  ------------------------------------------------------------

//
//  Family_Feud_NightApp.swift
//  Family Feud Night
//
//  Created by STUDENT on 2025-11-10.
//

import SwiftUI

@main
struct Family_Feud_NightApp: App {
    @StateObject private var game = GameViewModel()
    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(game)
        }
    }
}
