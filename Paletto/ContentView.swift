//
//  ContentView.swift
//  Paletto
//
//  Created by Prathmesh Singh on 31/07/26.
//

import SwiftUI

enum AppScreen {
    case splash
    case home
}

struct ContentView: View {
    
    @Bindable var paletteStorage: PaletteStorage
    @State private var currentScreen: AppScreen = .splash
    
    
    var body: some View {
        ZStack {
            if currentScreen == .splash{
                SplashView{
                    withAnimation(.easeInOut(duration: 0.6)){
                        currentScreen = .home
                    }
                    
                }
                .transition(.opacity)
            }else{
                HomeView(
                    paletteStorage: paletteStorage
                )
                .transition(.opacity)
            }
        }
    }
}

#Preview {
    ContentView(
        paletteStorage: PaletteStorage()
    )
}
