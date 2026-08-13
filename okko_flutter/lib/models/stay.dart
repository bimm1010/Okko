import 'package:flutter/material.dart';
import 'review.dart';

class Stay {
  final String id;
  final String name;
  final String location;
  final String type;
  final String price;
  final double rating;
  final String note;
  final String iconName;
  final Color color;
  final double latitude;
  final double longitude;
  final List<Review> reviews;

  Stay({
    required this.id,
    required this.name,
    required this.location,
    required this.type,
    required this.price,
    required this.rating,
    required this.note,
    required this.iconName,
    required this.color,
    required this.latitude,
    required this.longitude,
    required this.reviews,
  });

  static List<Stay> get sampleData => [
        Stay(
          id: '1',
          name: "Mây Trắng Homestay",
          location: "Đà Lạt, Lâm Đồng",
          type: "Homestay",
          price: "850k/đêm",
          rating: 4.9,
          note: "Phòng sạch, view thông thoáng, chủ nhà phản hồi nhanh và khu bếp dùng chung rất ổn.",
          iconName: "terrain",
          color: const Color(0xFF4F8F7A),
          latitude: 11.9404,
          longitude: 108.4583,
          reviews: [
            Review(
              id: 'r1',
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
              neighborhoodSafe: true,
            ),
            Review(
              id: 'r2',
              user: "Phương Vy",
              avatarInitials: "PV",
              rating: 4.8,
              comment: "View thung lũng rất đẹp đúng như ảnh chụp. Khu vực xung quanh yên tĩnh, an ninh tốt. Điểm trừ nhẹ là dốc lên homestay hơi cao, tay lái yếu nên cẩn thận.",
              date: "02/06/2026",
              cleanlinessRating: 4.8,
              safetyRating: 4.8,
              photoAccuracyRating: 5.0,
              hostRating: 4.8,
              noSurcharges: true,
              neighborhoodSafe: true,
            ),
          ],
        ),
        Stay(
          id: '2',
          name: "Riverline Hotel",
          location: "Hội An, Quảng Nam",
          type: "Hotel",
          price: "1.2tr/đêm",
          rating: 4.8,
          note: "Gần phố cổ, cách âm tốt, bữa sáng gọn nhưng chất lượng.",
          iconName: "business",
          color: const Color(0xFF296EAB),
          latitude: 15.8801,
          longitude: 108.3380,
          reviews: [
            Review(
              id: 'r3',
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
              neighborhoodSafe: true,
            ),
          ],
        ),
        Stay(
          id: '3',
          name: "Bụi Motel",
          location: "Nha Trang, Khánh Hòa",
          type: "Motel",
          price: "420k/đêm",
          rating: 4.5,
          note: "Giá mềm, gửi xe tiện, hợp chuyến đi ngắn ngày.",
          iconName: "hotel",
          color: const Color(0xFFBF6B47),
          latitude: 12.2388,
          longitude: 109.1967,
          reviews: [
            Review(
              id: 'r4',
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
              neighborhoodSafe: true,
            ),
          ],
        ),
        Stay(
          id: '4',
          name: "Sương Sớm Lodge",
          location: "Sapa, Lào Cai",
          type: "Homestay",
          price: "990k/đêm",
          rating: 4.7,
          note: "Không gian yên tĩnh, nhân viên dễ thương, nên đặt phòng có ban công.",
          iconName: "spa",
          color: const Color(0xFF75854A),
          latitude: 22.3364,
          longitude: 103.8438,
          reviews: [
            Review(
              id: 'r5',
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
              neighborhoodSafe: true,
            ),
          ],
        ),
      ];
}
