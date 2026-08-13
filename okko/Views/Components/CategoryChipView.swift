//
//  CategoryChipView.swift
//  okko
//

import SwiftUI

// Thành phần: chip chọn từng loại chỗ nghỉ trong hàng bộ lọc.
struct CategoryChipView: View {
    let title: String
    let isSelected: Bool

    var body: some View {
        Text(title)
            .font(.subheadline)
            .fontWeight(isSelected ? .semibold : .regular)
            .foregroundStyle(isSelected ? Color(red: 0.08, green: 0.31, blue: 0.32) : .primary.opacity(0.72))
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay {
                Capsule()
                    .fill(isSelected ? Color.white.opacity(0.28) : Color.white.opacity(0.08))
            }
            .overlay {
                Capsule()
                    .stroke(isSelected ? Color.white.opacity(0.75) : Color.white.opacity(0.34), lineWidth: 1)
            }
            .glassEffect(
                .regular.tint(isSelected ? Color(red: 0.52, green: 0.84, blue: 0.78).opacity(0.24) : .white.opacity(0.10)).interactive(),
                in: .capsule
            )
            .shadow(color: .black.opacity(isSelected ? 0.09 : 0.04), radius: isSelected ? 12 : 8, y: isSelected ? 7 : 4)
    }
}
