class Review {
  final String id;
  final String user;
  final String avatarInitials;
  final double rating;
  final String comment;
  final String date;

  // Tiêu chí cốt lõi từ Product Notes
  final double cleanlinessRating;
  final double safetyRating;
  final double photoAccuracyRating;
  final double hostRating;
  final bool noSurcharges;
  final bool neighborhoodSafe;

  Review({
    required this.id,
    required this.user,
    required this.avatarInitials,
    required this.rating,
    required this.comment,
    required this.date,
    required this.cleanlinessRating,
    required this.safetyRating,
    required this.photoAccuracyRating,
    required this.hostRating,
    required this.noSurcharges,
    required this.neighborhoodSafe,
  });
}
