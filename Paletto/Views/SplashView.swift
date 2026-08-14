//
//  SplashView.swift
//  Paletto
//
//  Created by Prathmesh Singh on 04/08/26.
//

import SwiftUI

struct SplashView: View {
    var body: some View {
        VStack ( spacing: 35 ) {
            Spacer()
            
            VStack {
                Image(systemName: "circle.hexagongrid")
                    .font(.system(size: 120))
            }
            
            VStack (spacing: 10) {
                Text("PALETTO")
                    .font(.system(size: 52, weight: .bold))
                    .tracking(8)
                
                Rectangle()
                    .frame(width: 60,height: 2)
            }
            
            VStack(spacing: 4) {
                Text("Extracting beauty")
                Text("from every image.")
            }
            
            VStack ( spacing: 12) {
                Text("Analysing Colors")
                RoundedRectangle(cornerRadius: 10 )
                    .frame(width: 300, height: 6)
            }
            
            Spacer()
        }
    }
}

#Preview {
    SplashView()
}
