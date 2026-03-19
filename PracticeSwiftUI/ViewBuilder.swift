//
//  ViewBuilder.swift
//  PracticeSwiftUI
//
//  Created by Surya Rayala on 3/19/26.
//

import SwiftUI

enum ViewType: Hashable {
    case loginView
    case signUpView
    case loading
    case emptyView
}

struct ViewBuilderView : View {
    
    var body : some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Select a View")
                    .font(.title)
                    .padding()
                
                NavigationLink("Show Empty View", value: ViewType.emptyView)
                    .buttonStyle(.borderedProminent)
                
                NavigationLink("Show Login View", value: ViewType.loginView)
                    .buttonStyle(.borderedProminent)
                
                NavigationLink("Show SignUp View", value: ViewType.signUpView)
                    .buttonStyle(.borderedProminent)
                
                NavigationLink("Show Loading View", value: ViewType.loading)
                    .buttonStyle(.borderedProminent)
            }
            .navigationDestination(for: ViewType.self) { viewType in
                destinationView(for: viewType)
            }
        }
    }
    
    @ViewBuilder
    func destinationView(for viewType: ViewType) -> some View {
        switch viewType {
            case .loginView:
                LoginView()
            case .signUpView:
                SignUpView()
            case .loading:
                VStack {
                    ProgressView()
                        .scaleEffect(2)
                    Text("Loading...")
                        .padding()
                }
            case .emptyView:
                EmptyView()
        }
    }
    
    func makeViews() -> some View {
        VStack {  // Need a container
            Text("Hello")
            Text("World")
        }
    }
}

struct LoginView: View {
    var body: some View {
        Text("Login View")
    }
}

struct SignUpView: View {
    var body: some View {
        Text("SignUp View")
    }
}

#Preview {
    ViewBuilderView()
}
