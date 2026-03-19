//
//  Cashing.swift
//  PracticeSwiftUI
//
//  Created by Surya Rayala on 3/18/26.
//

import SwiftUI

struct ImageTestView: View {
    @State private var image: UIImage?
    @State private var errorMessage: String?
    @State private var isLoading = false
    
    let imageManager = ImageManager()
    
    var body: some View {
        VStack(spacing: 20) {
            if isLoading {
                ProgressView("Loading...")
            } else if let image = image {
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
                fetchImage()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
    
    func fetchImage() {
        isLoading = true
        errorMessage = nil
        image = nil
        
        let url = URL(string: "https://fastly.picsum.photos/id/1077/200/200.jpg?hmac=hiq7UCoz9ZFgr9HcMCpbnKhV-IMyOJqsQtVFyqmqohQ")!
        
        imageManager.fetchImage(for: url) { result in
            DispatchQueue.main.async {
                isLoading = false
                
                switch result {
                case .success(let fetchedImage):
                    self.image = fetchedImage
                    print("✅ Image loaded successfully!")
                    
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                    print("❌ Error: \(error.localizedDescription)")
                }
            }
        }
    }
}

#Preview {
    ImageTestView()
}

import UIKit

public class ImageManager {
 
    /// Fetches an image from a remote source.
    ///
    /// - Parameters:
    ///   - url: The URL of the image.
    ///   - completionHandler: The result of the fetch.
    
    // Define our custom error types (UPDATED from NSError approach)
    // Previously used NSError like this:
    //   let noDataError = NSError(domain: "ImageManager", code: -1, 
    //                            userInfo: [NSLocalizedDescriptionKey: "No data returned from the server."])
    // NSError is Objective-C style error handling that requires:
    //   - domain: A string identifying the error category (e.g., "ImageManager")
    //   - code: An integer error code (e.g., -1, -2)
    //   - userInfo: A dictionary with additional info like localized descriptions
    // Swift enums are cleaner, type-safe, and more idiomatic!
    enum ImageError: Error {
        case noData
        case invalidImageData
        case networkError(Error)
        
        var localizedDescription: String {
            switch self {
            case .noData:
                return "No data returned from the server."
            case .invalidImageData:
                return "Data returned from the server was not a valid image."
            case .networkError(let error):
                return error.localizedDescription
            }
        }
    }
    
    // STEP 1: Create a cache to store images we've downloaded
    // Key = URL (as a string), Value = the UIImage
    private var imageCache: [String: UIImage] = [:]
    
    /* What each part means:
        • for url: ​URL - The web address of the image we want to fetch
        • completion​Handler: - A function that will be called when we're done
        • @escaping - This means the completion handler will be called AFTER this function returns (because downloading takes time)
        • Result​<​UIImage34èwrror> - This is either a success with a UIImage or a failure with an Error
        • -> ​Void - The completion handler doesn't return anything
     */
    public func fetchImage(for url: URL, completionHandler: @escaping (Result<UIImage, Error>) -> Void)   {

        // STEP 2: Check if we already have this image in our cache
        let urlString = url.absoluteString   // Convert URL to String to use as dictionary key
        // We convert URL to String because dictionaries require their keys to conform to the Hashable protocol, and while URL is technically Hashable, using String is more reliable and predictable for caching purposes.

        if let cachedImage = imageCache[urlString] {
            completionHandler(.success(cachedImage))
            return
        }
        
        // STEP 3: Not in cache, so we need to download it
        // Create a task to download data from the URL

        // URLSession starts in suspended/paused state
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            
            // STEP 4: Check if there was an error downloading
            if let error = error {
                completionHandler(.failure(ImageError.networkError(error)))
                return
            }
            
            // STEP 5: Check if we got data back
            guard let data = data else {
                // no data and no error? Something weird happened
                // OLD NSError way: NSError(domain: "ImageManager", code: -1, 
                //                         userInfo: [NSLocalizedDescriptionKey: "No data returned from the server."])
                completionHandler(.failure(ImageError.noData))
                return
            }
            
            // STEP 6: Try to turn the data into a UIImage
            guard let fetchedImage = UIImage(data: data) else {
                // OLD NSError way: NSError(domain: "ImageManager", code: -2,
                //                         userInfo: [NSLocalizedDescriptionKey: "Data returned from the server was not an image."])
                completionHandler(.failure(ImageError.invalidImageData))
                return
            }
            
            // STEP 7: Success! Save it to our cache
            self.imageCache[urlString] = fetchedImage
            
            // STEP 8: Return the image via the completion handler
            completionHandler(.success(fetchedImage))
        }
        
        // STEP 9: Start the download task
        task.resume()
    }
}


/*
 Time 0ms:    You call fetchImage(for: url, ...)
 Time 1ms:    Code creates the task
 Time 2ms:    Code calls task.resume() - DOWNLOAD STARTS
 Time 3ms:    fetchImage() function returns (it's done!)
              Your app continues doing other things...
              
 Time 500ms:  Download is in progress...
 Time 800ms:  Download completes!
 Time 801ms:  The closure { data, response, error in ... } RUNS
 Time 802ms:  Image is decoded and cached
 Time 803ms:  completionHandler(.success(image)) is called
 */
