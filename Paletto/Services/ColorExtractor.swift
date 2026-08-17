//
//  ColourExtractor.swift
//  Paletto
//
//  Created by Prathmesh Singh on 02/08/26.
//

import UIKit

struct RGBPixel{
    let red: UInt8
    let green: UInt8
    let blue: UInt8
    
    nonisolated func distance(to other: RGBPixel) -> Double {
        let redDistance = Double(self.red) - Double(other.red)
        let greenDistance = Double(self.green) - Double(other.green)
        let blueDistance = Double(self.blue) - Double(other.blue)
        
        let squaredDistance = (redDistance*redDistance)+(greenDistance*greenDistance)+(blueDistance*blueDistance)
        return sqrt(squaredDistance)
    }
    
    
    nonisolated func squaredDistance(to other: Centroid) -> Double {
        let redDistance = Double(self.red) - Double(other.red)
        let greenDistance = Double(self.green) - Double(other.green)
        let blueDistance = Double(self.blue) - Double(other.blue)
        
        let squaredDistance = (redDistance*redDistance)+(greenDistance*greenDistance)+(blueDistance*blueDistance)
        return squaredDistance
    }
}

struct Centroid: Equatable {
    var red: Double
    var green: Double
    var blue: Double
    
    nonisolated init(pixel: RGBPixel) {
        self.red = Double(pixel.red)
        self.green = Double(pixel.green)
        self.blue = Double(pixel.blue)
    }
    
    nonisolated init(
        red: Double,
        green: Double,
        blue: Double
    ){
        self.red = red
        self.green = green
        self.blue = blue
    }
    
    nonisolated static func nextCentroid(
        from pixels: [RGBPixel],
        currentCentroids: [Centroid]
    ) -> Centroid {
        
        var weights: [Double] = []
        var totalWeight = 0.0
        for pixel in pixels {
            var minDistance = Double.infinity
            for centroid in currentCentroids {
                minDistance = min(minDistance, pixel.squaredDistance(to: centroid))
            }
            weights.append(minDistance)
            totalWeight += minDistance
        }
        guard totalWeight > 0 else {
            return Centroid(pixel: pixels.randomElement()!)
        }
        
        var randnum = Double.random(in: 0..<totalWeight)
        
        for i in 0..<pixels.count {
            if( randnum-weights[i] <= 0 ){
                return Centroid(pixel: pixels[i])
            }
            randnum -= weights[i]
        }
        
        return Centroid(pixel: pixels.last!)
    }
    
    nonisolated static func initialCentroids(
        from pixels: [RGBPixel],
        count: Int
    ) -> [Centroid] {
        
        guard !pixels.isEmpty else {
            print("Pixels is empyt to form any Centroid")
            return []
        }
        
        var centroids: [Centroid] = []
        var attempt = 0
        let maxAttempt = count*10
        let pixel = pixels.randomElement()!
        centroids.append(Centroid(pixel: pixel))
    
        while( centroids.count < count && attempt < maxAttempt ) {
            let next = nextCentroid(from: pixels, currentCentroids: centroids)
            if( !centroids.contains(next) ){
                centroids.append(next)
                attempt = 0
            } else {
                attempt += 1
            }
        }
        
        return centroids
    }
    
    nonisolated static func assignPixels(
        pixels: [RGBPixel],
        to centroids: [Centroid]
    ) -> [[RGBPixel]] {
        var cluster: [[RGBPixel]] = Array(repeating: [], count: centroids.count)
        for pixel in pixels {
            let index = nearestCentroid(pixel: pixel, centroids: centroids)
            cluster[index].append(pixel)
        }
        return cluster
    }
    
    nonisolated static func nearestCentroid(
        pixel: RGBPixel,
        centroids: [Centroid]
    ) -> Int {
        var minimumDistance = Double.infinity
        var nearestIndex = 0
        
        for i in 0..<centroids.count {
            if minimumDistance > pixel.squaredDistance(to: centroids[i]) {
                minimumDistance = pixel.squaredDistance(to: centroids[i])
                nearestIndex = i
            }
        }
        
        return nearestIndex
    }
    
    nonisolated static func recomputeCentroids (
        from clusters: [[RGBPixel]]
    ) -> [Centroid] {
        var newCentroids: [Centroid] = []
        for cluster in clusters {
            if(cluster.isEmpty) {
                continue
            }
            var totalRed = 0.0
            var totalGreen = 0.0
            var totalBlue = 0.0
            for pixel in cluster {
                totalRed += Double(pixel.red)
                totalGreen += Double(pixel.green)
                totalBlue += Double(pixel.blue)
            }
            let count = Double(cluster.count)
            let avgRed = totalRed/count
            let avgGreen = totalGreen/count
            let avgBlue = totalBlue/count
            
            newCentroids.append(
                Centroid(red: avgRed, green: avgGreen, blue: avgBlue)
            )
        }
        return newCentroids
    }
    
    nonisolated static func run (
        on pixels: [RGBPixel],
        count: Int,
        iterations: Int = 10
    ) -> [Centroid] {
        var centroids = initialCentroids(from: pixels, count: count)
        
        for _ in 0..<iterations {
            let clusters = assignPixels(pixels: pixels, to: centroids)
            centroids = recomputeCentroids(from: clusters)
        }
        return centroids
    }
}


struct ColorExtractor {
    
    nonisolated static func resize(
        from image: UIImage,
        maximumDimension: CGFloat
    ) -> UIImage {
        let height = image.size.height
        let width = image.size.width
        let longestSide = max(height,width)
        if( longestSide <= maximumDimension ){
            return image
        }
        let scale = maximumDimension / longestSide
        let newHeight = height*scale
        let newWidth = width*scale
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: newWidth, height: newHeight))
        return renderer.image { _ in
            image.draw(in: CGRect(
                x: 0,
                y: 0,
                width: newWidth,
                height: newHeight
            ))
        }
    }
    
    nonisolated static func extract(from image: UIImage) -> [UIColor]? {
        let image = resize(from: image, maximumDimension: 500)
        guard let cgImage = image.cgImage else{
            print("Not able to convert to CGIImage")
            return nil
        }
        let height = cgImage.height
        let width = cgImage.width
        let bytesPerPixel = 4
        let bytesPerRow = width*bytesPerPixel
        let colorspace = CGColorSpaceCreateDeviceRGB()
        
        let pointer = UnsafeMutablePointer<UInt8>.allocate(capacity: bytesPerRow*height)
        defer{
            print("Cleaning up the space")
            pointer.deallocate()
        }
        
        
        guard let context = CGContext(
            data: pointer,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: colorspace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )else {
            print("Not Able to make the context")
            return nil;
        }
        
        context.draw(
            cgImage,
            in: CGRect(
                x: 0,
                y: 0,
                width: width,
                height: height
            )
        )
        
        var pixels: [RGBPixel] = []
        
        for y in 0..<height {
            for x in 0..<width{
                let offset = y*bytesPerRow+x*bytesPerPixel
                let pixel = RGBPixel(
                    red: pointer[offset],
                    green: pointer[offset+1],
                    blue: pointer[offset+2]
                )
                pixels.append(pixel)
            }
        }
        
        let centroids = Centroid.run(on: pixels, count: 5)
        for centroid in centroids {
            print(
                centroid.red,
                centroid.green,
                centroid.blue
            )
        }
        var colors: [UIColor] = []
        for centroid in centroids {
            colors.append(UIColor(
                red: centroid.red/255.0,
                green: centroid.green/255.0,
                blue: centroid.blue/255.0,
                alpha: 1.0)
            )
        }
        
        return colors
    }
}
