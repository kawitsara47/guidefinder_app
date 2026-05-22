class BookingRequest {
  final int userId;
  final int guideId;
  final int locationId;
  final String startDate;
  final String endDate;
  final int numberOfPeople;
  final double totalPrice;
  final String status; // เช่น 'pending', 'accepted', 'rejected'

  BookingRequest({
    required this.userId,
    required this.guideId,
    required this.locationId,
    required this.startDate,
    required this.endDate,
    required this.numberOfPeople,
    required this.totalPrice,
    this.status = 'pending',
  });

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'guide_id': guideId,
      'location_id': locationId,
      'date_start': startDate,
      'date_end': endDate,
      'number_of_people': numberOfPeople,
      'total_price': totalPrice,
      'status': status,
    };
  }
}