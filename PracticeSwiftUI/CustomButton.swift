//
//  ContentView.swift
//  PracticeSwiftUI
//
//  Created by Surya Rayala on 3/18/26.
//

import SwiftUI

struct ContentView: View {
    @State private var isNavigating = false
    @State private var username = "John Doe"

    var body: some View {
        NavigationStack{
            VStack{
                Text("Login")
                    .font(.largeTitle)
                
                CustomButton(text: "Login", value: username, action: handleLogin)
                    
            }
            .navigationDestination(isPresented: $isNavigating)
            {
                NextPageView(username: username)
            }
        }
    }
    
    func handleLogin(username: String) {
        self.username = username
        isNavigating = true
        print("Logging in with: \(username)")
        // Add any other login logic here
    }
}

// Next page view
struct NextPageView: View {
    let username: String
    
    var body: some View {
        VStack {
            Text("Welcome to the next page!")
                .font(.title)
                .padding()
            
            Text("Hello, \(username)!")
                .font(.headline)
                .padding()
        }
        .navigationTitle("Next Page")
    }
}

struct CustomButton<T> : View {
    let text: String
    let value: T
    let action: (T) -> Void
    
    var body: some View {
        Button(action: { action(value) }){
            Text(text)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.black)
                .foregroundColor(.white)
                .cornerRadius(10)
                .shadow(radius: 5)
        }
    }
}

// add capitalization..

#Preview {
    ContentView()
}
