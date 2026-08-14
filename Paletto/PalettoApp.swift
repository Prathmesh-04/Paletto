//
//  PalettoApp.swift
//  Paletto
//
//  Created by Prathmesh Singh on 31/07/26.
//

import SwiftUI

@main
struct PalettoApp: App {
    
    @State
    private var paletteStorage = PaletteStorage()
    
    var body: some Scene {
        WindowGroup {
            ContentView(
                paletteStorage: paletteStorage
            )
        }
    }
}
