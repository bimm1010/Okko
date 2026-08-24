import 'package:flutter/material.dart';
import '../models/stay.dart';
import '../models/review.dart';
import 'components/liquid_background.dart';
import 'components/glass_card.dart';
import 'components/rating_badge.dart';

class StayDetailView extends StatefulWidget {
  final Stay stay;
  final ValueChanged<Stay> onStayUpdated;

  const StayDetailView({
    super.key,
    required this.stay,
    required this.onStayUpdated,
  });

  @override
  State<StayDetailView> createState() => _StayDetailViewState();
}

class _StayDetailViewState extends State<StayDetailView> {
  late Stay _currentStay;

  // States for adding a new review
  bool _isShowingForm = false;
  bool _showSuccessBanner = false;

  final _nameController = TextEditingController();
  final _commentController = TextEditingController();

  double _rating = 5.0;
  double _cleanlinessRating = 5.0;
  double _safetyRating = 5.0;
  double _photoAccuracyRating = 5.0;
  double _hostRating = 5.0;
  bool _noSurcharges = true;
  bool _neighborhoodSafe = true;

  @override
  void initState() {
    super.initState();
    _currentStay = widget.stay;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  // Core stats calculation helper properties
  double get _averageCleanliness {
    if (_currentStay.reviews.isEmpty) return 5.0;
    return _currentStay.reviews.map((r) => r.cleanlinessRating).reduce((a, b) => a + b) /
        _currentStay.reviews.length;
  }

  double get _averageSafety {
    if (_currentStay.reviews.isEmpty) return 5.0;
    return _currentStay.reviews.map((r) => r.safetyRating).reduce((a, b) => a + b) /
        _currentStay.reviews.length;
  }

  double get _averagePhotoAccuracy {
    if (_currentStay.reviews.isEmpty) return 5.0;
    return _currentStay.reviews.map((r) => r.photoAccuracyRating).reduce((a, b) => a + b) /
        _currentStay.reviews.length;
  }

  double get _averageHostRating {
    if (_currentStay.reviews.isEmpty) return 5.0;
    return _currentStay.reviews.map((r) => r.hostRating).reduce((a, b) => a + b) /
        _currentStay.reviews.length;
  }

  double get _percentNoSurcharges {
    if (_currentStay.reviews.isEmpty) return 1.0;
    return _currentStay.reviews.where((r) => r.noSurcharges).length / _currentStay.reviews.length;
  }

  double get _percentSafeNeighborhood {
    if (_currentStay.reviews.isEmpty) return 1.0;
    return _currentStay.reviews.where((r) => r.neighborhoodSafe).length / _currentStay.reviews.length;
  }

  void _submitReview() {
    if (_nameController.text.trim().isEmpty || _commentController.text.trim().isEmpty) return;

    final name = _nameController.text.trim();
    final comment = _commentController.text.trim();
    final initials = _getInitials(name);

    final newReview = Review(
      id: DateTime.now().toString(),
      user: name,
      avatarInitials: initials,
      rating: _rating,
      comment: comment,
      date: _currentFormattedDate(),
      cleanlinessRating: _cleanlinessRating,
      safetyRating: _safetyRating,
      photoAccuracyRating: _photoAccuracyRating,
      hostRating: _hostRating,
      noSurcharges: _noSurcharges,
      neighborhoodSafe: _neighborhoodSafe,
    );

    // Reconstruct list
    final List<Review> updatedReviews = List.from(_currentStay.reviews)..insert(0, newReview);

    // Recalculate average rating
    final double totalRating = updatedReviews.map((r) => r.rating).reduce((a, b) => a + b);
    final double newAvgRating = double.parse((totalRating / updatedReviews.length).toStringAsFixed(1));

    final updatedStay = Stay(
      id: _currentStay.id,
      name: _currentStay.name,
      location: _currentStay.location,
      type: _currentStay.type,
      price: _currentStay.price,
      rating: newAvgRating,
      note: _currentStay.note,
      iconName: _currentStay.iconName,
      color: _currentStay.color,
      latitude: _currentStay.latitude,
      longitude: _currentStay.longitude,
      reviews: updatedReviews,
    );

    setState(() {
      _currentStay = updatedStay;
      _isShowingForm = false;
      _showSuccessBanner = true;

      // Clear input fields
      _nameController.clear();
      _commentController.clear();
      _rating = 5.0;
      _cleanlinessRating = 5.0;
      _safetyRating = 5.0;
      _photoAccuracyRating = 5.0;
      _hostRating = 5.0;
      _noSurcharges = true;
      _neighborhoodSafe = true;
    });

    // Notify parent view
    widget.onStayUpdated(updatedStay);

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showSuccessBanner = false;
        });
      }
    });
  }

  String _getInitials(String name) {
    final nameParts = name.split(' ').where((s) => s.isNotEmpty).toList();
    if (nameParts.isEmpty) return "U";
    if (nameParts.length > 1) {
      return (nameParts.first[0] + nameParts.last[0]).toUpperCase();
    }
    return nameParts.first[0].toUpperCase();
  }

  String _currentFormattedDate() {
    final now = DateTime.now();
    return "${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const LiquidBackground(),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // Top action bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.cancel_rounded, size: 30),
                          color: const Color(0xFF1E6059),
                          onPressed: () => Navigator.pop(context),
                        ),
                        GlassCard(
                          borderRadius: 100.0,
                          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                          tint: Colors.white.withValues(alpha: 0.2),
                          child: Text(
                            _currentStay.type,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF144F52),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Main Stay Info
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                    child: GlassCard(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _currentStay.name,
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF102D2D),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      _currentStay.location,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.black.withValues(alpha: 0.55),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              RatingBadge(rating: _currentStay.rating),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _currentStay.note,
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.black.withValues(alpha: 0.8),
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.credit_card, size: 16, color: Colors.black54),
                                  const SizedBox(width: 6),
                                  Text(
                                    _currentStay.price,
                                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  const Icon(Icons.chat_bubble_outline_rounded, size: 16, color: Colors.black54),
                                  const SizedBox(width: 6),
                                  Text(
                                    "${_currentStay.reviews.length} đánh giá",
                                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Ratings summary
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                    child: GlassCard(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Chất lượng được kiểm chứng",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF102D2D),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _RatingRow(title: "Mức độ sạch sẽ", value: _averageCleanliness),
                          const SizedBox(height: 12),
                          _RatingRow(title: "Độ an toàn phòng nghỉ", value: _averageSafety),
                          const SizedBox(height: 12),
                          _RatingRow(title: "Ảnh thực tế vs Quảng cáo", value: _averagePhotoAccuracy),
                          const SizedBox(height: 12),
                          _RatingRow(title: "Thái độ chủ nhà & nhân viên", value: _averageHostRating),
                          const SizedBox(height: 16),
                          const Divider(color: Colors.white24),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Icon(
                                      _percentNoSurcharges >= 0.8
                                          ? Icons.verified_user_rounded
                                          : Icons.warning_amber_rounded,
                                      color: _percentNoSurcharges >= 0.8 ? Colors.green : Colors.orange,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 6),
                                    const Expanded(
                                      child: Text(
                                        "Không phụ thu ẩn",
                                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Row(
                                  children: [
                                    Icon(
                                      _percentSafeNeighborhood >= 0.8
                                          ? Icons.security_rounded
                                          : Icons.warning_amber_rounded,
                                      color: _percentSafeNeighborhood >= 0.8 ? Colors.blue : Colors.orange,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 6),
                                    const Expanded(
                                      child: Text(
                                        "An ninh xung quanh",
                                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Reviews List & Adding form
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                    child: GlassCard(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Đánh giá từ cộng đồng",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF102D2D),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () {
                                  setState(() {
                                    _isShowingForm = !_isShowingForm;
                                  });
                                },
                                icon: Icon(
                                  _isShowingForm ? Icons.expand_less : Icons.edit_note,
                                  color: const Color(0xFF1E6059),
                                  size: 16,
                                ),
                                label: Text(
                                  _isShowingForm ? "Đóng" : "Viết review",
                                  style: const TextStyle(
                                    color: Color(0xFF1E6059),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          if (_isShowingForm) ...[
                            Container(
                              padding: const EdgeInsets.all(16.0),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.4),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Đóng góp đánh giá thực tế",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1E6059),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: _nameController,
                                    decoration: const InputDecoration(
                                      hintText: "Tên của bạn",
                                      border: OutlineInputBorder(),
                                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    ),
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    "Điểm số chung: ${_rating.toStringAsFixed(1)} / 5.0",
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                  Slider(
                                    value: _rating,
                                    min: 1.0,
                                    max: 5.0,
                                    divisions: 8,
                                    label: _rating.toStringAsFixed(1),
                                    activeColor: const Color(0xFF1E6059),
                                    onChanged: (val) => setState(() => _rating = val),
                                  ),
                                  _buildSubRatingSlider("Sạch sẽ", _cleanlinessRating, (v) => setState(() => _cleanlinessRating = v)),
                                  _buildSubRatingSlider("An toàn", _safetyRating, (v) => setState(() => _safetyRating = v)),
                                  _buildSubRatingSlider("Ảnh thực tế", _photoAccuracyRating, (v) => setState(() => _photoAccuracyRating = v)),
                                  _buildSubRatingSlider("Chủ nhà / NV", _hostRating, (v) => setState(() => _hostRating = v)),
                                  
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text("Không có phụ thu ẩn", style: TextStyle(fontSize: 12)),
                                        Switch.adaptive(
                                          value: _noSurcharges,
                                          activeTrackColor: const Color(0xFF1E6059),
                                          onChanged: (val) => setState(() => _noSurcharges = val),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text("Khu vực xung quanh an toàn", style: TextStyle(fontSize: 12)),
                                        Switch.adaptive(
                                          value: _neighborhoodSafe,
                                          activeTrackColor: const Color(0xFF1E6059),
                                          onChanged: (val) => setState(() => _neighborhoodSafe = val),
                                        ),
                                      ],
                                    ),
                                  ),
                                  
                                  TextField(
                                    controller: _commentController,
                                    maxLines: 3,
                                    decoration: const InputDecoration(
                                      hintText: "Nhập nhận xét chi tiết...",
                                      border: OutlineInputBorder(),
                                      contentPadding: EdgeInsets.all(10),
                                    ),
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  const SizedBox(height: 14),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: _submitReview,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF1E6059),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                      child: const Text("Gửi Đánh Giá", style: TextStyle(color: Colors.white)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],

                          if (_showSuccessBanner) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Center(
                                child: Text(
                                  "Cảm ơn bạn đã đóng góp đánh giá thực tế!",
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],

                          if (_currentStay.reviews.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10.0),
                              child: Text(
                                "Chưa có đánh giá nào cho địa điểm này. Hãy là người đầu tiên review!",
                                style: TextStyle(fontSize: 14, color: Colors.black.withValues(alpha: 0.5)),
                              ),
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _currentStay.reviews.length,
                              separatorBuilder: (c, i) => const SizedBox(height: 12),
                              itemBuilder: (context, idx) {
                                final r = _currentStay.reviews[idx];
                                return Container(
                                  padding: const EdgeInsets.all(14.0),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.3),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 18,
                                            backgroundColor: const Color(0xFF1E6059).withValues(alpha: 0.15),
                                            child: Text(
                                              r.avatarInitials,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF1E6059),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  r.user,
                                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  r.date,
                                                  style: const TextStyle(fontSize: 10, color: Colors.black54),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.white24,
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(Icons.star, color: Colors.amber, size: 12),
                                                const SizedBox(width: 2),
                                                Text(
                                                  r.rating.toStringAsFixed(1),
                                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        r.comment,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.black.withValues(alpha: 0.85),
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubRatingSlider(String title, double currentVal, ValueChanged<double> onChg) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(title, style: const TextStyle(fontSize: 11)),
          ),
          Expanded(
            child: Slider(
              value: currentVal,
              min: 1.0,
              max: 5.0,
              divisions: 8,
              activeColor: const Color(0xFF1E6059).withValues(alpha: 0.7),
              onChanged: onChg,
            ),
          ),
          Text(currentVal.toStringAsFixed(1), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _RatingRow extends StatelessWidget {
  final String title;
  final double value;

  const _RatingRow({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
            Text(
              "${value.toStringAsFixed(1)} / 5.0",
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Container(
            height: 6,
            width: double.infinity,
            color: Colors.black.withValues(alpha: 0.06),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: (value / 5.0).clamp(0.0, 1.0),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF4F8F7A),
                      Color(0xFF85D7BD),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
