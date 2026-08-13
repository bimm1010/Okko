//
//  HeaderView.swift
//  okko
//

import SwiftUI

// Thành phần khu vực: tiêu đề app, mô tả ngắn và nút hồ sơ ở đầu trang.
struct HeaderView: View {
    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 6) {
                Text("OKKO Stay")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Review chỗ nghỉ thật, chọn nơi ở đỡ hụt hẫng.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 36))
                .foregroundStyle(Color(red: 0.12, green: 0.38, blue: 0.35))
        }
    }
}
