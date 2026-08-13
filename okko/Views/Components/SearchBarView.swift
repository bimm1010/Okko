//
//  SearchBarView.swift
//  okko
//

import SwiftUI

// Thành phần: thanh tìm kiếm và nút lọc.
struct SearchBarView: View {
    @Binding var searchText: String
    @Binding var isFocused: Bool

    @FocusState private var isTextFieldFocused: Bool
    private let cornerRadius: CGFloat = 28

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(isFocused ? Color(red: 0.18, green: 0.34, blue: 0.42) : .secondary)

            TextField("Tìm Đà Lạt, Hội An, Sapa...", text: $searchText)
                .font(.subheadline)
                .textFieldStyle(.plain)
                .foregroundStyle(.primary)
                .focused($isTextFieldFocused)
                .onSubmit {
                    isTextFieldFocused = false
                }

            Spacer()

            if !searchText.isEmpty {
                Button(action: {
                    searchText = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
            } else {
                Circle()
                    .fill(isFocused ? Color(red: 0.68, green: 0.56, blue: 0.86).opacity(0.26) : Color.clear)
                    .frame(width: 18, height: 18)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .background {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(Color.white.opacity(isFocused ? 0.38 : 0.16))
                }
        }
        .overlay {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(Color.white.opacity(0.72), lineWidth: 1)
        }
        .overlay {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(searchGlowGradient.opacity(isFocused ? 0.95 : 0.0), lineWidth: 2.2)
                .blur(radius: 0.2)
        }
        .background {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(searchGlowGradient.opacity(isFocused ? 0.95 : 0.0), lineWidth: 8)
                .blur(radius: 12)
        }
        .shadow(color: Color(red: 0.92, green: 0.56, blue: 0.92).opacity(isFocused ? 0.30 : 0.0), radius: 18, y: 4)
        .shadow(color: Color(red: 0.34, green: 0.86, blue: 0.95).opacity(isFocused ? 0.22 : 0.0), radius: 18, y: 8)
        .scaleEffect(isFocused ? 1.01 : 1.0)
        .contentShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .onTapGesture {
            isTextFieldFocused = true
        }
        .onChange(of: isTextFieldFocused) { _, newValue in
            withAnimation(.easeInOut(duration: 0.24)) {
                isFocused = newValue
            }
        }
        .onChange(of: isFocused) { _, newValue in
            if newValue != isTextFieldFocused {
                isTextFieldFocused = newValue
            }
        }
        .animation(.easeInOut(duration: 0.24), value: isFocused)
    }

    private var searchGlowGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 1.0, green: 0.82, blue: 0.42),
                Color(red: 0.55, green: 0.90, blue: 0.98),
                Color(red: 0.80, green: 0.62, blue: 1.0),
                Color(red: 1.0, green: 0.68, blue: 0.86)
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}
