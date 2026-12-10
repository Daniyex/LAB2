class Trip {
  const Trip({
    required this.id,
    required this.countryName,
    required this.countryCode,
    required this.startDate,
    required this.endDate,
    required this.budget,
    required this.notes,
    required this.rating,
    required this.status,
  });

  final String id;
  final String countryName;
  final String countryCode;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final String notes;
  final int rating;
  final String status;

  factory Trip.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final countryName = json['countryName'];
    final countryCode = json['countryCode'];
    final start = json['startDate'];
    final end = json['endDate'];
    final budget = json['budget'];
    final notes = json['notes'];
    final rating = json['rating'];
    final status = json['status'];
    if (id is! String ||
        countryName is! String ||
        countryCode is! String ||
        start is! String ||
        end is! String ||
        budget is! num ||
        notes is! String ||
        rating is! num ||
        status is! String) {
      throw const FormatException('Trip: invalid field type');
    }
    return Trip(
      id: id,
      countryName: countryName,
      countryCode: countryCode,
      startDate: DateTime.parse(start),
      endDate: DateTime.parse(end),
      budget: budget.toDouble(),
      notes: notes,
      rating: rating.toInt(),
      status: status,
    );
  }

  Map<String, dynamic> toJson() => {
        'countryName': countryName,
        'countryCode': countryCode,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'budget': budget,
        'notes': notes,
        'rating': rating,
        'status': status,
      };

  Trip copyWith({
    String? id,
    String? countryName,
    String? countryCode,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    String? notes,
    int? rating,
    String? status,
  }) =>
      Trip(
        id: id ?? this.id,
        countryName: countryName ?? this.countryName,
        countryCode: countryCode ?? this.countryCode,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        budget: budget ?? this.budget,
        notes: notes ?? this.notes,
        rating: rating ?? this.rating,
        status: status ?? this.status,
      );

  int get durationDays => endDate.difference(startDate).inDays + 1;
}
