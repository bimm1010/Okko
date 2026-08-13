//
//  StayDetailView.swift
//  okko
//

import SwiftUI

struct StayDetailView: View {
    @Binding var stay: Stay
    @Environment(\.dismiss) private var dismiss
    
    // States for adding a new review
    @State private var reviewerName = ""
    @State private var rating: Double = 5.0
    @State private var commentText = ""
    
    // Sub-criteria states
    @State private var cleanlinessRating: Double = 5.0
    @State private var safetyRating: Double = 5.0
    @State private var photoAccuracyRating: Double = 5.0
    @State private var hostRating: Double = 5.0
    @State private var noSurcharges = true
    @State private var neighborhoodSafe = true
    
    @State private var isShowingForm = false
    @State private var showSuccessBanner = false

    var body: some View {
        ZStack {
            LiquidBackgroundView()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Header section
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title)
                                .foregroundStyle(Color(red: 0.12, green: 0.38, blue: 0.35))
                        }
                        Spacer()
                        Text(stay.type)
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundStyle(Color(red: 0.08, green: 0.31, blue: 0.32))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(.ultraThinMaterial, in: Capsule())
                            .overlay(
                                Capsule().stroke(Color.white.opacity(0.4), lineWidth: 1)
                            )
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    
                    // Main Stay Info
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(stay.name)
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundStyle(Color(red: 0.08, green: 0.22, blue: 0.22))
                                
                                Text(stay.location)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            RatingBadgeView(rating: stay.rating)
                        }
                        
                        Text(stay.note)
                            .font(.body)
                            .foregroundStyle(.primary.opacity(0.8))
                            .padding(.vertical, 8)
                        
                        HStack(spacing: 12) {
                            Label(stay.price, systemImage: "creditcard.fill")
                            Spacer()
                            Label("\(stay.reviews.count) đánh giá", systemImage: "bubble.left.and.bubble.right.fill")
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                    .padding(20)
                    .liquidGlass(cornerRadius: 28)
                    .padding(.horizontal, 20)
                    
                    // Core Ratings Summary (Detailed Specs from Product Notes)
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Chất lượng được kiểm chứng")
                            .font(.headline)
                            .foregroundStyle(Color(red: 0.08, green: 0.22, blue: 0.22))
                        
                        VStack(spacing: 12) {
                            RatingRow(title: "Mức độ sạch sẽ", value: averageCleanliness)
                            RatingRow(title: "Độ an toàn phòng nghỉ", value: averageSafety)
                            RatingRow(title: "Ảnh thực tế vs Quảng cáo", value: averagePhotoAccuracy)
                            RatingRow(title: "Thái độ chủ nhà & nhân viên", value: averageHostRating)
                        }
                        
                        Divider()
                            .background(Color.white.opacity(0.5))
                        
                        HStack(spacing: 16) {
                            HStack {
                                Image(systemName: percentNoSurcharges >= 0.8 ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                                    .foregroundStyle(percentNoSurcharges >= 0.8 ? .green : .orange)
                                Text("Không phụ thu ẩn")
                                    .font(.caption)
                                    .fontWeight(.medium)
                            }
                            Spacer()
                            HStack {
                                Image(systemName: percentSafeNeighborhood >= 0.8 ? "shield.checkered" : "exclamationmark.shield.fill")
                                    .foregroundStyle(percentSafeNeighborhood >= 0.8 ? .blue : .orange)
                                Text("An ninh xung quanh")
                                    .font(.caption)
                                    .fontWeight(.medium)
                            }
                        }
                    }
                    .padding(20)
                    .liquidGlass(cornerRadius: 28)
                    .padding(.horizontal, 20)
                    
                    // Community Reviews List
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("Đánh giá từ cộng đồng")
                                .font(.headline)
                                .foregroundStyle(Color(red: 0.08, green: 0.22, blue: 0.22))
                            Spacer()
                            Button(action: {
                                withAnimation(.spring()) {
                                    isShowingForm.toggle()
                                }
                            }) {
                                Label(isShowingForm ? "Đóng" : "Viết review", systemImage: isShowingForm ? "chevron.up" : "square.and.pencil")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundStyle(Color(red: 0.12, green: 0.38, blue: 0.35))
                            }
                        }
                        
                        if isShowingForm {
                            // Review Submission Form
                            VStack(alignment: .leading, spacing: 14) {
                                Text("Đóng góp đánh giá thực tế")
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                    .foregroundStyle(Color(red: 0.12, green: 0.38, blue: 0.35))
                                
                                TextField("Tên của bạn", text: $reviewerName)
                                    .textFieldStyle(.roundedBorder)
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Điểm số chung: \(String(format: "%.1f", rating)) / 5.0")
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                    Slider(value: $rating, in: 1...5, step: 0.5)
                                        .tint(Color(red: 0.12, green: 0.38, blue: 0.35))
                                }
                                
                                // Sub ratings slider
                                Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 8) {
                                    GridRow {
                                        Text("Sạch sẽ:")
                                        Slider(value: $cleanlinessRating, in: 1...5, step: 0.5)
                                    }
                                    GridRow {
                                        Text("An toàn:")
                                        Slider(value: $safetyRating, in: 1...5, step: 0.5)
                                    }
                                    GridRow {
                                        Text("Ảnh thực tế:")
                                        Slider(value: $photoAccuracyRating, in: 1...5, step: 0.5)
                                    }
                                    GridRow {
                                        Text("Chủ nhà/NV:")
                                        Slider(value: $hostRating, in: 1...5, step: 0.5)
                                    }
                                }
                                .font(.caption2)
                                
                                Toggle("Không có phụ thu ẩn/bất ngờ", isOn: $noSurcharges)
                                    .font(.caption)
                                    .toggleStyle(SwitchToggleStyle(tint: Color(red: 0.12, green: 0.38, blue: 0.35)))
                                
                                Toggle("Khu vực xung quanh an toàn", isOn: $neighborhoodSafe)
                                    .font(.caption)
                                    .toggleStyle(SwitchToggleStyle(tint: Color(red: 0.12, green: 0.38, blue: 0.35)))
                                
                                TextEditor(text: $commentText)
                                    .frame(height: 80)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                    )
                                    .overlay(
                                        VStack {
                                            if commentText.isEmpty {
                                                HStack {
                                                    Text("Nhập nhận xét chi tiết...")
                                                        .foregroundColor(.gray.opacity(0.6))
                                                        .font(.caption)
                                                        .padding(.leading, 5)
                                                        .padding(.top, 8)
                                                    Spacer()
                                                }
                                                Spacer()
                                            }
                                        }
                                    )
                                
                                Button(action: submitReview) {
                                    Text("Gửi Đánh Giá")
                                        .font(.subheadline)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(Color(red: 0.12, green: 0.38, blue: 0.35))
                                        .cornerRadius(12)
                                }
                                .disabled(reviewerName.isEmpty || commentText.isEmpty)
                                .opacity(reviewerName.isEmpty || commentText.isEmpty ? 0.6 : 1.0)
                            }
                            .padding(16)
                            .background(Color.white.opacity(0.4))
                            .cornerRadius(20)
                            .transition(.opacity.combined(with: .scale(scale: 0.95)))
                        }
                        
                        if showSuccessBanner {
                            Text("Cảm ơn bạn đã đóng góp đánh giá thực tế!")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.green)
                                .padding(.vertical, 8)
                                .frame(maxWidth: .infinity)
                                .background(Color.green.opacity(0.1))
                                .cornerRadius(10)
                        }
                        
                        if stay.reviews.isEmpty {
                            Text("Chưa có đánh giá nào cho địa điểm này. Hãy là người đầu tiên review!")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .padding(.vertical, 10)
                        } else {
                            VStack(spacing: 14) {
                                ForEach(stay.reviews) { review in
                                    VStack(alignment: .leading, spacing: 10) {
                                        HStack {
                                            Circle()
                                                .fill(Color(red: 0.12, green: 0.38, blue: 0.35).opacity(0.15))
                                                .frame(width: 36, height: 36)
                                                .overlay(
                                                    Text(review.avatarInitials)
                                                        .font(.caption)
                                                        .fontWeight(.bold)
                                                        .foregroundStyle(Color(red: 0.12, green: 0.38, blue: 0.35))
                                                )
                                            
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(review.user)
                                                    .font(.subheadline)
                                                    .fontWeight(.semibold)
                                                
                                                Text(review.date)
                                                    .font(.caption2)
                                                    .foregroundStyle(.secondary)
                                            }
                                            
                                            Spacer()
                                            
                                            HStack(spacing: 2) {
                                                Image(systemName: "star.fill")
                                                    .font(.caption2)
                                                    .foregroundStyle(.yellow)
                                                Text(String(format: "%.1f", review.rating))
                                                    .font(.caption)
                                                    .fontWeight(.bold)
                                            }
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(.ultraThinMaterial, in: Capsule())
                                        }
                                        
                                        Text(review.comment)
                                            .font(.footnote)
                                            .foregroundStyle(.primary.opacity(0.85))
                                            .lineSpacing(4)
                                    }
                                    .padding(14)
                                    .background(Color.white.opacity(0.3))
                                    .cornerRadius(18)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 18)
                                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                                    )
                                }
                            }
                        }
                    }
                    .padding(20)
                    .liquidGlass(cornerRadius: 28)
                    .padding(.horizontal, 20)
                }
                .padding(.bottom, 30)
            }
        }
    }
    
    // Core statistics formulas
    private var averageCleanliness: Double {
        guard !stay.reviews.isEmpty else { return 5.0 }
        return stay.reviews.map { $0.cleanlinessRating }.reduce(0, +) / Double(stay.reviews.count)
    }
    
    private var averageSafety: Double {
        guard !stay.reviews.isEmpty else { return 5.0 }
        return stay.reviews.map { $0.safetyRating }.reduce(0, +) / Double(stay.reviews.count)
    }
    
    private var averagePhotoAccuracy: Double {
        guard !stay.reviews.isEmpty else { return 5.0 }
        return stay.reviews.map { $0.photoAccuracyRating }.reduce(0, +) / Double(stay.reviews.count)
    }
    
    private var averageHostRating: Double {
        guard !stay.reviews.isEmpty else { return 5.0 }
        return stay.reviews.map { $0.hostRating }.reduce(0, +) / Double(stay.reviews.count)
    }
    
    private var percentNoSurcharges: Double {
        guard !stay.reviews.isEmpty else { return 1.0 }
        return Double(stay.reviews.filter { $0.noSurcharges }.count) / Double(stay.reviews.count)
    }
    
    private var percentSafeNeighborhood: Double {
        guard !stay.reviews.isEmpty else { return 1.0 }
        return Double(stay.reviews.filter { $0.neighborhoodSafe }.count) / Double(stay.reviews.count)
    }
    
    // Action when user submits their review
    private func submitReview() {
        let initials = String(reviewerName.split(separator: " ").compactMap { $0.first }.prefix(2))
        let newReview = Review(
            user: reviewerName,
            avatarInitials: initials.isEmpty ? "U" : initials.uppercased(),
            rating: rating,
            comment: commentText,
            date: currentFormattedDate(),
            cleanlinessRating: cleanlinessRating,
            safetyRating: safetyRating,
            photoAccuracyRating: photoAccuracyRating,
            hostRating: hostRating,
            noSurcharges: noSurcharges,
            neighborhoodSafe: neighborhoodSafe
        )
        
        // Append and recalculate
        var updatedReviews = stay.reviews
        updatedReviews.insert(newReview, at: 0)
        
        let newAvgRating = updatedReviews.map { $0.rating }.reduce(0, +) / Double(updatedReviews.count)
        
        // Update model binding
        stay.reviews = updatedReviews
        // Truncate to 1 decimal place
        stay = Stay(
            id: stay.id,
            name: stay.name,
            location: stay.location,
            type: stay.type,
            price: stay.price,
            rating: Double(round(10 * newAvgRating) / 10),
            note: stay.note,
            iconName: stay.iconName,
            color: stay.color,
            reviews: updatedReviews
        )
        
        // Clear inputs and show success banner
        reviewerName = ""
        commentText = ""
        rating = 5.0
        cleanlinessRating = 5.0
        safetyRating = 5.0
        photoAccuracyRating = 5.0
        hostRating = 5.0
        noSurcharges = true
        neighborhoodSafe = true
        
        withAnimation {
            isShowingForm = false
            showSuccessBanner = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            withAnimation {
                showSuccessBanner = false
            }
        }
    }
    
    private func currentFormattedDate() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        return formatter.string(from: Date())
    }
}

// Sub view for rating rows
struct RatingRow: View {
    let title: String
    let value: Double
    
    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(String(format: "%.1f / 5.0", value))
                    .font(.caption)
                    .fontWeight(.semibold)
            }
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.black.opacity(0.06))
                        .frame(height: 6)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.31, green: 0.56, blue: 0.48),
                                    Color(red: 0.52, green: 0.84, blue: 0.74)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * CGFloat(value / 5.0), height: 6)
                }
            }
            .frame(height: 6)
        }
    }
}

#Preview {
    @State var tempStay = Stay.sampleData[0]
    return StayDetailView(stay: $tempStay)
}
