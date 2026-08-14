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
    @State private var selectedItem: PhotosPickerItem?;
    @State private var selectedImage: UIImage?;
    @State private var avgColor: [UIColor]?;
    
    var body: some View {
        VStack(
            spacing: 30,
        ){
            Spacer()
            HStack(){
                Image(systemName: "paintpalette.fill").font(.system(size: 60))
                Text("Paletto")
            }
            
            Text("Transform any image to beautiful color palettes").font(.headline)
            
            PhotosPicker(selection: $selectedItem ) {
                Text("Select Image")
            }
            .onChange(of: selectedItem) {
                
                guard let item = selectedItem else {
                    return
                }
                
                Task {
                    do{
                        if let data = try await item.loadTransferable(type: Data.self),
                        let image = UIImage(data: data) {
                            selectedImage = image
                            if let colors = ColorExtractor.extract(from: image) {
                                avgColor = colors
                                paletteStorage.add(image: image, color: colors)
                                print(paletteStorage.items.count)
                            }
                        }
                        print(selectedImage as Any)
                    } catch {
                        print(error)
                    }
                    
                    
                }
            }
            
            if let image = selectedImage {
                Text("You have selected an Image")
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 200)
                HStack {
                    if let color = avgColor?.first{
                        Circle()
                            .fill(Color(uiColor: color))
                            .frame(width: 50, height: 50)
                    }
                    if let color = avgColor?[1] {
                        Circle()
                            .fill(Color(uiColor: color))
                            .frame(width: 50, height: 50)
                    }
                    if let color = avgColor?[2] {
                        Circle()
                            .fill(Color(uiColor: color))
                            .frame(width: 50, height: 50)
                    }
                    if let color = avgColor?[3] {
                        Circle()
                            .fill(Color(uiColor: color))
                            .frame(width: 50, height: 50)
                    }
                    if let color = avgColor?[4] {
                        Circle()
                            .fill(Color(uiColor: color))
                            .frame(width: 50, height: 50)
                    }
                }
            }else {
                Text("No Image selected")
            }
            
            ScrollView {
                ForEach(paletteStorage.items) { item in
                    Image(uiImage: item.image)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 150)
                    Text("\(item.createdAt)")
                    HStack {
                        ForEach(item.colors.indices, id: \.self) { index in
                            Circle()
                                .fill(Color(uiColor: item.colors[index]))
                                .frame(width: 30, height: 30)
                        }
                    }
                }
            }
            
            Spacer()
        }
    }
}

#Preview {
    HomeView(
        paletteStorage: PaletteStorage()
    )
}
