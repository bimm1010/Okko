//
//  RatingBadgeView.swift
//  okko
//

import SwiftUI

// Thành phần: nhãn điểm đánh giá có icon sao và số điểm.
struct RatingBadgeView: View {
    let rating: Double

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill")
                .font(.caption)
                .foregroundStyle(.yellow)

            Text(String(format: "%.1f", rating))
                .font(.subheadline)
                .fontWeight(.bold)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .foregroundStyle(Color(red: 0.16, green: 0.22, blue: 0.22))
        .background(.ultraThinMaterial, in: Capsule())
        .overlay {
            Capsule()
                .fill(Color.white.opacity(0.22))
        }
        .overlay {
            Capsule()
                .stroke(Color.white.opacity(0.64), lineWidth: 1)
        }
        .glassEffect(.regular.tint(Color.white.opacity(0.14)), in: .capsule)
        .shadow(color: .black.opacity(0.06), radius: 10, y: 5)
    }
}
