//
//  ContentView.swift
//  Paletto
//
//  Created by Prathmesh Singh on 31/07/26.
//

import SwiftUI

struct ContentView: View {
    
    @Bindable var paletteStorage: PaletteStorage
    
    var body: some View {
        HomeView(
            paletteStorage: PaletteStorage()
        )
//        SplashView()
    }
}

#Preview {
    ContentView(
        paletteStorage: PaletteStorage()
    )
}
