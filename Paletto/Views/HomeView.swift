//
//  HomeView.swift
//  Paletto
//
//  Created by Prathmesh Singh on 01/08/26.
//

import SwiftUI
import PhotosUI
import CoreTransferable

struct HomeView: View {
    
    @Bindable var paletteStorage: PaletteStorage
    
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var avgColor: [UIColor]?
    @State private var isProcessing = false
    
    var body: some View {
        ZStack {
            Color.paletteBackground
                .ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    
                    HStack {
                        Text("PALETTO")
                            .font(.system(size: 26, weight: .bold))
                            .tracking(7)
                            .foregroundStyle(Color.paletteGreen)
                        
                        Spacer()
                        
                        Image(systemName: "gearshape")
                            .font(.system(size: 24))
                            .foregroundStyle(Color.paletteGreen)
                    }
                    
                    // MARK: - Hero Section
                    
                    ZStack(alignment: .topTrailing) {
                        
                        VStack(alignment: .leading, spacing: 1) {
                            
                            VStack(alignment: .leading, spacing: 1) {
                                    Text("Discover the")
                                        .font(.system(size: 34, weight: .regular))

                                    Text("colors within")
                                        .font(.system(size: 34, weight: .regular))
                                        .foregroundStyle(Color.paletteGreen)

                                    Text("your image")
                                        .font(.system(size: 34, weight: .regular))
                                }
                            
                            Spacer()
                                    .frame(height: 24)

                                Text("Pick an image and let\nPaletto create its palette.")
                                    .font(.system(size: 14))
                                    .foregroundStyle(Color.paletteGreen)
                                    .lineSpacing(3)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Image("HomePage")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 180, height: 210)
                            .offset(x: 5, y: 10)
                    }
                    .frame(height:190)
                    
                    // MARK: - Select Image Card
                    
                    PhotosPicker(selection: $selectedItem) {
                        VStack(spacing: 20) {
                            
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(
                                    Color.white.opacity(0.8),
                                    style: StrokeStyle(
                                        lineWidth: 1.5,
                                        dash: [7]
                                    )
                                )
                                .frame(width: 120, height: 120)
                                .overlay {
                                    Image(systemName: "photo")
                                        .font(.system(size: 42))
                                        .foregroundStyle(.white)
                                }
                            
                            Text("Choose Image")
                                .font(.system(size: 25, weight: .medium))
                                .foregroundStyle(.white)
                            
                            Text("Select an image from your gallery")
                                .font(.system(size: 15))
                                .foregroundStyle(.white.opacity(0.8))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 300)
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.paletteGreen)
                    )
                    
                    
                    if let image = selectedImage {
                        
                        VStack(alignment: .leading, spacing: 15) {
                            
                            Text("Current Selection")
                                .font(.system(size: 22, weight: .medium))
                                .foregroundStyle(Color.paletteGreen)
                            
                            VStack(spacing: 18) {
                                
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(height: 180)
                                    .frame(maxWidth: .infinity)
                                    .clipShape(
                                        RoundedRectangle(cornerRadius: 16)
                                    )
                                
                                HStack {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 24))
                                        .foregroundStyle(Color.paletteGreen)
                                    
                                    Text("Image Selected")
                                        .font(.system(size: 18, weight: .medium))
                                    
                                    Spacer()
                                }
                                
                                if let colors = avgColor {
                                    HStack(spacing: 14) {
                                        ForEach(
                                            colors.indices,
                                            id: \.self
                                        ) { index in
                                            
                                            Circle()
                                                .fill(
                                                    Color(
                                                        uiColor: colors[index]
                                                    )
                                                )
                                                .frame(
                                                    width: 42,
                                                    height: 42
                                                )
                                        }
                                    }
                                }
                            }
                            .padding(18)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.white.opacity(0.35))
                            )
                        }
                        .overlay {
                            if isProcessing {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 19)
                                        .fill(.ultraThinMaterial)
                                    
                                    VStack(spacing: 12) {
                                        ProgressView()
                                            .scaleEffect(1.3)
                                        
                                        Text("Extracting colors...")
                                            .font(.system(size: 16, weight: .medium))
                                            .foregroundStyle(Color.paletteGreen)
                                    }
                                }
                            }
                        }
                    }
                    
                    
                    if !paletteStorage.items.isEmpty {
                        
                        HStack {
                            Text("Saved Palettes")
                                .font(.system(size: 23, weight: .medium))
                                .foregroundStyle(Color.paletteGreen)
                            
                            Spacer()
                            
                            Text("View All")
                                .font(.system(size: 16))
                                .foregroundStyle(.orange)
                            
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13))
                                .foregroundStyle(.orange)
                        }
                        
                        LazyVStack(spacing: 14) {
                            ForEach(paletteStorage.items) { item in
                                PaletteCard(item: item)
                            }
                        }
                    }
                    
                    Spacer(minLength: 30)
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
            }
        }
        .onChange(of: selectedItem) {
            guard let item = selectedItem else {
                return
            }
            
            isProcessing = true
            avgColor = nil
            
            Task {
                defer {
                    isProcessing = false
                }
                
                do {
                    guard let data = try await item.loadTransferable(
                        type: Data.self
                    ),
                          let image = UIImage(data: data) else {
                        return
                    }
                    
                    selectedImage = image
                    
                    let colors = await Task.detached(priority: .userInitiated) {
                        ColorExtractor.extract(from: image)
                    }.value
                    
                    guard let colors else {
                        return
                    }
                    
                    avgColor = colors
                    paletteStorage.add(
                        image: image,
                        color: colors
                    )
                    
                    print(paletteStorage.items.count)
                } catch {
                    print(error)
                }
            }
        }
    }
}


#Preview {
    HomeView(
        paletteStorage: PaletteStorage()
    )
}
