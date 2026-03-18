//
//  CashingSwift.swift
//  PracticeSwiftUI
//
//  Created by Surya Rayala on 3/18/26.
//

/*
import SwiftUI

public class ImageManagerSwift {
    private var imageCache: [String: UIImage] = [:]
    
    // Modern async/await version
    public func fetchImage(for url: URL) async throws -> UIImage {
        let urlString = url.absoluteString
        
        // Check cache first
        if let cachedImage = imageCache[urlString] {
            return cachedImage
        }
        
        // Download the image
        let (data, _) = try await URLSession.shared.data(from: url)
        
        // Decode the image
        guard let image = UIImage(data: data) else {
            throw NSError(domain: "ImageManager", code: -2,
                         userInfo: [NSLocalizedDescriptionKey: "Could not decode image"])
        }
        
        // Cache it
        imageCache[urlString] = image
        
        return image
    }
}
 
Problem with Dictionary ([​String: ​UIImage])
private var imageCache: [String: UIImage] = [:]

Issues:
1. No Memory Management - The dictionary never removes items, even if you're running out of memory
2. Memory Pressure - If you cache 100 large images, your app could use 100+ MB and potentially crash
3. Manual Cleanup - You'd have to manually decide when to remove old images
4. Not Thread-Safe - If multiple threads access it simultaneously, you could get crashes


Benefits of NSCache:
private let imageCache = NSCache<NSString, UIImage>()

Advantages:
1. Automatic Memory Management - Removes items automatically when memory is low
2. Thread-Safe - Can be accessed from multiple threads safely
3. Cost & Count Limits - You can set limits on how many items or how much memory to use
4. System Integration - Responds to memory warnings from iOS

*/

import SwiftUI

public class ImageManagerSwift {
    // ✅ Use NSCache instead of Dictionary
    private let imageCache = NSCache<NSString, UIImage>()
    
    public init() {
        // Optional: Configure cache limits
        imageCache.countLimit = 100  // Max 100 images
        imageCache.totalCostLimit = 50 * 1024 * 1024  // Max 50 MB
    }
    
    // Modern async/await version
    public func fetchImage(for url: URL) async throws -> UIImage {
        let urlString = url.absoluteString as NSString  // NSCache needs NSString as key
        
        // Check cache first
        if let cachedImage = imageCache.object(forKey: urlString) {
            print("📦 Cache hit for: \(urlString)")
            return cachedImage
        }
        
        print("🌐 Downloading image from: \(urlString)")
        
        // Download the image
        let (data, _) = try await URLSession.shared.data(from: url)
        
        // Decode the image
        guard let image = UIImage(data: data) else {
            throw NSError(domain: "ImageManager", code: -2,
                          userInfo: [NSLocalizedDescriptionKey: "Could not decode image"])
        }
        
        // Cache it with a cost (size of the image in bytes)
        let cost = data.count
        imageCache.setObject(image, forKey: urlString, cost: cost)
        
        print("💾 Cached image: \(urlString) (\(cost / 1024) KB)")
        
        return image
    }
    
    // Optional: Method to clear cache
    public func clearCache() {
        imageCache.removeAllObjects()
        print("🗑️ Cache cleared")
    }
}


// SwiftUI View to use it
struct ImageTestSwiftView: View {
    @State private var image: UIImage?
    @State private var errorMessage: String?
    
    let imageManager = ImageManagerSwift()
    
    var body: some View {
        VStack(spacing: 20) {
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 200)
            } else if let errorMessage = errorMessage {
                Text("Error: \(errorMessage)")
                    .foregroundColor(.red)
            } else {
                Text("Tap button to load image")
            }
            
            Button("Fetch Image") {
                Task {
                    await loadImage()
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
    
    func loadImage() async {
        let url = URL(string: "https://fastly.picsum.photos/id/1077/200/200.jpg?hmac=hiq7UCoz9ZFgr9HcMCpbnKhV-IMyOJqsQtVFyqmqohQ")!
        
        do {
            image = try await imageManager.fetchImage(for: url)
            print("✅ Image loaded!")
        } catch {
            errorMessage = error.localizedDescription
            print("❌ Error: \(error)")
        }
    }
}

#Preview {
    ImageTestSwiftView()
}
