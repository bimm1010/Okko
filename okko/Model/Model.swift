//
//  Model.swift
//  okko
//

import SwiftUI

// Model: chi tiết đánh giá từ cộng đồng
struct Review: Identifiable, Hashable {
    let id = UUID()
    let user: String
    let avatarInitials: String
    let rating: Double
    let comment: String
    let date: String
    
    // Tiêu chí cốt lõi theo Product Notes
    let cleanlinessRating: Double
    let safetyRating: Double
    let photoAccuracyRating: Double
    let hostRating: Double
    let noSurcharges: Bool
    let neighborhoodSafe: Bool
}

// Model: dữ liệu hiển thị cho một chỗ nghỉ.
struct Stay: Identifiable, Hashable {
    let id: UUID
    let name: String
    let location: String
    let type: String
    let price: String
    let rating: Double
    let note: String
    let iconName: String
    let color: Color
    var reviews: [Review]

    init(id: UUID = UUID(), name: String, location: String, type: String, price: String, rating: Double, note: String, iconName: String, color: Color, reviews: [Review] = []) {
        self.id = id
        self.name = name
        self.location = location
        self.type = type
        self.price = price
        self.rating = rating
        self.note = note
        self.iconName = iconName
        self.color = color
        self.reviews = reviews
    }

    static let sampleData = [
        Stay(
            name: "Mây Trắng Homestay",
            location: "Đà Lạt, Lâm Đồng",
            type: "Homestay",
            price: "850k/đêm",
            rating: 4.9,
            note: "Phòng sạch, view thông thoáng, chủ nhà phản hồi nhanh và khu bếp dùng chung rất ổn.",
            iconName: "mountain.2.fill",
            color: Color(red: 0.31, green: 0.56, blue: 0.48),
            reviews: [
                Review(
                    user: "Minh Tuấn",
                    avatarInitials: "MT",
                    rating: 5.0,
                    comment: "Đúng chất Đà Lạt. Phòng áp mái siêu sạch, chăn ấm thơm tho. Chủ nhà cực kỳ thân thiện còn chỉ cho tụi mình chỗ ăn lẩu gà ngon bổ rẻ. Không phụ thu gì thêm kể cả khi tụi mình check-out trễ 30 phút.",
                    date: "15/06/2026",
                    cleanlinessRating: 5.0,
                    safetyRating: 5.0,
                    photoAccuracyRating: 5.0,
                    hostRating: 5.0,
                    noSurcharges: true,
                    neighborhoodSafe: true
                ),
                Review(
                    user: "Phương Vy",
                    avatarInitials: "PV",
                    rating: 4.8,
                    comment: "View thung lũng rất đẹp đúng như ảnh chụp. Khu vực xung quanh yên tĩnh, an ninh tốt. Điểm trừ nhẹ là dốc lên homestay hơi cao, tay lái yếu nên cẩn thiện.",
                    date: "02/06/2026",
                    cleanlinessRating: 4.8,
                    safetyRating: 4.8,
                    photoAccuracyRating: 5.0,
                    hostRating: 4.8,
                    noSurcharges: true,
                    neighborhoodSafe: true
                )
            ]
        ),
        Stay(
            name: "Riverline Hotel",
            location: "Hội An, Quảng Nam",
            type: "Hotel",
            price: "1.2tr/đêm",
            rating: 4.8,
            note: "Gần phố cổ, cách âm tốt, bữa sáng gọn nhưng chất lượng.",
            iconName: "building.2.fill",
            color: Color(red: 0.16, green: 0.43, blue: 0.67),
            reviews: [
                Review(
                    user: "Hoàng Long",
                    avatarInitials: "HL",
                    rating: 4.8,
                    comment: "Khách sạn mới, phòng ốc cách âm cực tốt nên ngủ rất ngon giấc. Vị trí đi bộ ra phố cổ tầm 7 phút, vừa đủ xa để tránh ồn ào. Nhân viên lễ tân chu đáo.",
                    date: "10/06/2026",
                    cleanlinessRating: 4.9,
                    safetyRating: 5.0,
                    photoAccuracyRating: 4.8,
                    hostRating: 4.9,
                    noSurcharges: true,
                    neighborhoodSafe: true
                )
            ]
        ),
        Stay(
            name: "Bụi Motel",
            location: "Nha Trang, Khánh Hòa",
            type: "Motel",
            price: "420k/đêm",
            rating: 4.5,
            note: "Giá mềm, gửi xe tiện, hợp chuyến đi ngắn ngày.",
            iconName: "bed.double.fill",
            color: Color(red: 0.75, green: 0.42, blue: 0.28),
            reviews: [
                Review(
                    user: "Quốc Anh",
                    avatarInitials: "QA",
                    rating: 4.5,
                    comment: "Giá quá ổn cho một vị trí gần biển. Phòng đơn giản nhưng gọn gàng sạch sẽ. Bác bảo vệ trực 24/24 nên gửi xe máy rất an tâm. Đi bụi ngắn ngày cực hợp.",
                    date: "20/06/2026",
                    cleanlinessRating: 4.5,
                    safetyRating: 4.8,
                    photoAccuracyRating: 4.5,
                    hostRating: 4.7,
                    noSurcharges: true,
                    neighborhoodSafe: true
                )
            ]
        ),
        Stay(
            name: "Sương Sớm Lodge",
            location: "Sapa, Lào Cai",
            type: "Homestay",
            price: "990k/đêm",
            rating: 4.7,
            note: "Không gian yên tĩnh, nhân viên dễ thương, nên đặt phòng có ban công.",
            iconName: "leaf.fill",
            color: Color(red: 0.46, green: 0.52, blue: 0.29),
            reviews: [
                Review(
                    user: "Khánh Linh",
                    avatarInitials: "KL",
                    rating: 4.7,
                    comment: "Không gian hòa mình vào thiên nhiên, sáng ra mở cửa là thấy sương mù lượn lờ trước ban công. Phòng làm bằng gỗ nên rất ấm áp và sạch sẽ. Đội ngũ nhân viên hỗ trợ nhiệt tình.",
                    date: "18/06/2026",
                    cleanlinessRating: 4.7,
                    safetyRating: 4.7,
                    photoAccuracyRating: 4.8,
                    hostRating: 5.0,
                    noSurcharges: true,
                    neighborhoodSafe: true
                )
            ]
        )
    ]
}
