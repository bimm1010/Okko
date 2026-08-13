//
//  LiquidBackgroundView.swift
//  okko
//

import SwiftUI

// Thành phần nền dùng chung: gradient nhiều lớp phía sau các card Liquid Glass.
struct LiquidBackgroundView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.82, green: 0.94, blue: 1.0),
                    Color(red: 0.94, green: 0.98, blue: 0.93),
                    Color(red: 0.98, green: 0.94, blue: 0.86)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(Color(red: 0.21, green: 0.58, blue: 0.72).opacity(0.34))
                .frame(width: 260, height: 260)
                .blur(radius: 28)
                .offset(x: -150, y: -280)

            Circle()
                .fill(Color(red: 0.96, green: 0.64, blue: 0.38).opacity(0.28))
                .frame(width: 230, height: 230)
                .blur(radius: 32)
                .offset(x: 150, y: 80)

            Circle()
                .fill(Color.white.opacity(0.42))
                .frame(width: 180, height: 180)
                .blur(radius: 18)
                .offset(x: -80, y: 310)
        }
        .ignoresSafeArea()
    }
}
