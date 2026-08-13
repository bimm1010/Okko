//
//  StayCardView.swift
//  okko
//

import SwiftUI

// Thành phần: card nhỏ dùng trong danh sách chỗ nghỉ được đánh giá cao.
struct StayCardView: View {
    let stay: Stay

    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(stay.color)
                .frame(width: 76, height: 76)
                .overlay(
                    Image(systemName: stay.iconName)
                        .font(.system(size: 30))
                        .foregroundStyle(.white)
                )

            VStack(alignment: .leading, spacing: 6) {
                Text(stay.name)
                    .font(.headline)
                    .lineLimit(1)

                Text(stay.location)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                HStack(spacing: 8) {
                    Text(stay.type)
                    Text("•")
                    Text(stay.price)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer()

            RatingBadgeView(rating: stay.rating)
        }
        .padding(12)
        .liquidGlass(cornerRadius: 24)
    }
}
