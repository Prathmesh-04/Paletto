//
//  PaletteItems.swift
//  Paletto
//
//  Created by Prathmesh Singh on 04/08/26.
//
import UIKit

struct PaletteItem: Identifiable {
    let id: UUID
    let image: UIImage
    let colors: [UIColor]
    let createdAt: Date
}
