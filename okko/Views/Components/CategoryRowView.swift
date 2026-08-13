//
//  CategoryRowView.swift
//  okko
//

import SwiftUI

// Thành phần khu vực: danh sách bộ lọc loại chỗ nghỉ theo chiều ngang.
struct CategoryRowView: View {
    let categories: [String]
    @Binding var selectedCategory: String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(categories, id: \.self) { category in
                    CategoryChipView(title: category, isSelected: category == selectedCategory)
                        .contentShape(Capsule())
                        .onTapGesture {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                selectedCategory = category
                            }
                        }
                }
            }
            .padding(.horizontal, 2)
        }
    }
}
