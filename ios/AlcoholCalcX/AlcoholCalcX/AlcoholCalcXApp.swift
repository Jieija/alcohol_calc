//
//  AlcoholCalcXApp.swift
//  AlcoholCalcX
//
//  Created by 榊原慈英 on 2026/05/05.
//

import SwiftUI

@main
struct AlcoholCalcXApp: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(store)
        }
    }
}
