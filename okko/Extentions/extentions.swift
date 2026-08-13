//
//  extentions.swift
//  okko
//

import SwiftUI

// Helper giao diện: hiệu ứng Liquid Glass dùng chung cho card và control bo góc.
extension View {
    func liquidGlass(cornerRadius: CGFloat, tint: Color = .white.opacity(0.16)) -> some View {
        self
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(.white.opacity(0.42), lineWidth: 1)
            }
            .glassEffect(.regular.tint(tint).interactive(), in: .rect(cornerRadius: cornerRadius))
            .shadow(color: .black.opacity(0.08), radius: 18, y: 10)
    }
}
