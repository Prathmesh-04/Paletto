//
//  SplashView.swift
//  Paletto
//
//  Created by Prathmesh Singh on 04/08/26.
//

import SwiftUI

extension Color {
    static let paletteBackground = Color(
        red: 0.96,
        green: 0.95,
        blue: 0.90
    )

    static let paletteGreen = Color(
        red: 0.06,
        green: 0.25,
        blue: 0.19
    )
}

struct SplashView: View {
    var onFinished: () -> Void
    
    @State private var progress: CGFloat = 0
    var body: some View {
        VStack ( spacing: 35 ) {
            Spacer()
            
            Image("PalettoLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 300, height: 300)
            
            VStack (spacing: 10) {
                Text("PALETTO")
                    .font(.system(size: 46, weight: .bold))
                    .tracking(8)
                    .foregroundStyle(Color.paletteGreen)
                
                Rectangle()
                    .fill(Color.paletteGreen)
                    .frame(width: 60,height: 2)
            }
            
            VStack(spacing: 4) {
                Text("Extracting beauty")
                    .foregroundStyle(Color.paletteGreen)
                Text("from every image.")
                    .foregroundStyle(Color.paletteGreen)
            }
            
            VStack ( spacing: 12) {
                Text("Analysing Colors")
                GeometryReader {geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.gray.opacity(0.3))
                        
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.paletteGreen)
                            .frame(width: geometry.size.width*progress)
                    }
                }
                .frame(width: 300, height: 6)
                
                LoadingDots()
            }
            .onAppear{
                withAnimation(.easeOut(duration: 2.5)) {
                    progress = 1
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now()+2.5 ){
                    onFinished()
                }
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.paletteBackground)
    }
}

#Preview {
    SplashView(onFinished: {})
}

struct LoadingDots: View {
    @State private var activeDot = 0
    var body: some View {
        HStack(spacing: 22){
            ForEach(0..<5) { index in
                Circle()
                    .frame(width: 10, height: 10)
                    .foregroundStyle(
                        index == activeDot ? Color.paletteGreen : Color.gray.opacity(0.3)
                    )
            }
        }
        .onAppear{
            Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
                activeDot = (activeDot+1)%5
            }
        }
    }
}
