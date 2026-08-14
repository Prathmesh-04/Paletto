//
//  PaletteStorage.swift
//  Paletto
//
//  Created by Prathmesh Singh on 04/08/26.
//
import SwiftUI

@Observable
final class PaletteStorage {
    var items: [PaletteItem] = []
    
    func add (
        image: UIImage,
        color: [UIColor]
    ) {
        items.append(PaletteItem(
            id: UUID(),
            image: image,
            colors: color,
            createdAt: Date())
        )
    }
}
