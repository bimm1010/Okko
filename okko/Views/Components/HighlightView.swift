//
//  HighlightView.swift
//  okko
//

import SwiftUI

// Thành phần khu vực: card chỗ nghỉ nổi bật ở gần đầu trang chính.
struct HighlightView: View {
    let stay: Stay

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Nổi bật hôm nay")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(Color(red: 0.12, green: 0.38, blue: 0.35))

                    Text(stay.name)
                        .font(.title2)
                        .fontWeight(.bold)

                    Text(stay.location)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                RatingBadgeView(rating: stay.rating)
            }

            HStack(spacing: 10) {
                Label(stay.type, systemImage: "house.fill")
                Label(stay.price, systemImage: "creditcard.fill")
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            Text(stay.note)
                .font(.subheadline)
                .foregroundStyle(.primary.opacity(0.75))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [
                    Color.white.opacity(0.38),
                    Color(red: 0.84, green: 0.94, blue: 0.9).opacity(0.24)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .liquidGlass(cornerRadius: 28, tint: Color(red: 0.52, green: 0.84, blue: 0.74).opacity(0.18))
    }
}
