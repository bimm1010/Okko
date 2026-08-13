//
//  ContentView.swift
//  okko
//
//  Created by Bimm on 7/5/26.
//

import SwiftUI

// Màn hình gốc: quyết định hiển thị màn hình chào hay màn hình chính.
struct ContentView: View {
    @State private var isShowingSplash = true

    var body: some View {
        ZStack {
            if isShowingSplash {
                SplashView()
                    .transition(.asymmetric(
                        insertion: .opacity,
                        removal: .opacity.combined(with: .scale(scale: 1.08))
                    ))
            } else {
                MainView()
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
        .animation(.easeInOut(duration: 0.8), value: isShowingSplash)
        .task {
            try? await Task.sleep(for: .seconds(2.2))
            withAnimation {
                isShowingSplash = false
            }
        }
    }
}

#Preview {
    ContentView()
}

