//
//  CashingSwift.swift
//  PracticeSwiftUI
//
//  Created by Surya Rayala on 3/18/26.
//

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
