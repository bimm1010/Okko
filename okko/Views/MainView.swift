//
//  MainView.swift
//  okko
//

import SwiftUI

// Màn hình: trang chính OKKO Stay sau khi màn hình chào biến mất.
struct MainView: View {
    @State private var stays = Stay.sampleData
    @State private var selectedCategory = "Tất cả"
    @State private var searchText = ""
    @State private var isSearchFocused = false
    @State private var selectedStay: Stay? = nil

    private let categories = ["Tất cả", "Homestay", "Hotel", "Motel"]

    private var filteredStays: [Stay] {
        stays.filter { stay in
            let matchesCategory = selectedCategory == "Tất cả" || stay.type.lowercased() == selectedCategory.lowercased()
            let matchesSearch = searchText.isEmpty ||
                stay.name.localizedCaseInsensitiveContains(searchText) ||
                stay.location.localizedCaseInsensitiveContains(searchText) ||
                stay.note.localizedCaseInsensitiveContains(searchText)
            return matchesCategory && matchesSearch
        }
    }

    var body: some View {
        ZStack {
            LiquidBackgroundView()
                .contentShape(Rectangle())
                .onTapGesture {
                    dismissSearchFocus()
                }

            ScrollView(showsIndicators: false) {
                GlassEffectContainer(spacing: 18) {
                    VStack(alignment: .leading, spacing: 24) {
                        HeaderView()
                            .contentShape(Rectangle())
                            .onTapGesture {
                                dismissSearchFocus()
                            }

                        SearchBarView(searchText: $searchText, isFocused: $isSearchFocused)

                        CategoryRowView(categories: categories, selectedCategory: $selectedCategory)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                dismissSearchFocus()
                            }

                        if filteredStays.isEmpty {
                            VStack(spacing: 20) {
                                Image(systemName: "house.slash.fill")
                                    .font(.system(size: 40))
                                    .foregroundStyle(Color(red: 0.12, green: 0.38, blue: 0.35).opacity(0.6))
                                Text("Không tìm thấy địa điểm nào phù hợp.")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 60)
                            .liquidGlass(cornerRadius: 28)
                        } else {
                            HighlightView(stay: filteredStays[0])
                                .onTapGesture {
                                    dismissSearchFocus()
                                    selectedStay = filteredStays[0]
                                }

                            if filteredStays.count > 1 {
                                VStack(alignment: .leading, spacing: 14) {
                                    Text("Được đánh giá cao")
                                        .font(.title3)
                                        .fontWeight(.bold)

                                    ForEach(filteredStays.dropFirst()) { stay in
                                        StayCardView(stay: stay)
                                            .onTapGesture {
                                                dismissSearchFocus()
                                                selectedStay = stay
                                            }
                                    }
                                }
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    dismissSearchFocus()
                                }
                            }
                        }
                    }
                    .padding(20)
                }
            }
        }
        .sheet(item: $selectedStay) { stay in
            if let index = stays.firstIndex(where: { $0.id == stay.id }) {
                StayDetailView(stay: $stays[index])
            }
        }
    }

    private func dismissSearchFocus() {
        guard isSearchFocused else { return }

        withAnimation(.easeInOut(duration: 0.24)) {
            isSearchFocused = false
        }
    }
}
