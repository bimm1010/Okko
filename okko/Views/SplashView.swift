//
//  SplashView.swift
//  okko
//

import SwiftUI

// Màn hình: màn hình chào hiện đầu tiên khi mở app.
struct SplashView: View {
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0.0

    var body: some View {
        ZStack {
            // Gradient background matching the app identity
            LinearGradient(
                colors: [
                    Color(red: 0.08, green: 0.28, blue: 0.32),
                    Color(red: 0.12, green: 0.40, blue: 0.38)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Decorative background glowing bubbles
            VStack {
                Circle()
                    .fill(Color(red: 0.52, green: 0.84, blue: 0.74).opacity(0.18))
                    .frame(width: 300, height: 300)
                    .blur(radius: 40)
                    .offset(x: -80, y: -100)
                Spacer()
            }

            VStack(spacing: 20) {
                Spacer()

                // Animated App Logo
                ZStack {
                    Circle()
                        .fill(.white.opacity(0.12))
                        .frame(width: 110, height: 110)
                        .glassEffect(.regular.tint(.white.opacity(0.1)), in: .circle)
                        .shadow(color: .black.opacity(0.15), radius: 15)

                    Image(systemName: "house.lodge.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.52, green: 0.95, blue: 0.84),
                                    Color(red: 1.0, green: 1.0, blue: 1.0)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .scaleEffect(scale)
                .opacity(opacity)

                VStack(spacing: 10) {
                    Text("OKKO Stay")
                        .font(.system(size: 38, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .tracking(1.5)

                    Text("Đánh giá thật • Trải nghiệm chất")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.72))
                        .multilineTextAlignment(.center)
                }
                .opacity(opacity)
                .offset(y: opacity == 1.0 ? 0 : 20)

                Spacer()
                
                // Loader
                ProgressView()
                    .tint(.white.opacity(0.6))
                    .scaleEffect(1.2)
                    .padding(.bottom, 50)
                    .opacity(opacity)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.0)) {
                scale = 1.0
                opacity = 1.0
            }
        }
    }
}
