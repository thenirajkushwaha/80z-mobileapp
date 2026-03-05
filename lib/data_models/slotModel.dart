class ChargeSheet {
  final int id;
  final int canteenId;
  final double maxOrderLimit;
  final String name;
  final String startTime;
  final String endTime;
  final String duration;
  final bool isActive;
  final int locationId;
  final double charge;
  final String deliveryTime;
  final double lowerLimit;
  final double upperLimit;

  ChargeSheet({
    required this.id,
    required this.canteenId,
    required this.maxOrderLimit,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.isActive,
    required this.locationId,
    required this.charge,
    required this.deliveryTime,
    required this.lowerLimit,
    required this.upperLimit,
  });

  /// Factory constructor for parsing from JSON (from Django REST Framework)
  factory ChargeSheet.fromJson(Map<String, dynamic> json) {
    return ChargeSheet(
      id: json['id'] as int,
      canteenId: json['canteen'] is Map
          ? json['canteen']['id']
          : json['canteen'] as int,
      maxOrderLimit: _parseDouble(json['maxOrderLimit']),
      name: json['name'] as String,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      duration: json['duration'] as String,
      isActive: json['isActive'] as bool? ?? false,
      locationId: json['location'] is Map
          ? json['location']['id']
          : json['location'] as int,
      charge: _parseDouble(json['charge']),
      deliveryTime: json['deliveryTime'] as String,
      lowerLimit: _parseDouble(json['lowerLimit']),
      upperLimit: _parseDouble(json['upperLimit']),
    );
  }

  /// Convert back to JSON (for sending data to backend)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'canteen': canteenId,
      'maxOrderLimit': maxOrderLimit.toString(),
      'name': name,
      'start_time': startTime,
      'end_time': endTime,
      'duration': duration,
      'isActive': isActive,
      'location': locationId,
      'charge': charge.toString(),
      'deliveryTime': deliveryTime,
      'lowerLimit': lowerLimit.toString(),
      'upperLimit': upperLimit.toString(),
    };
  }

  /// Helper to parse prices, same style as your Food model
  static double _parseDouble(dynamic value) {
    if (value is double) {
      return value;
    } else if (value is int) {
      return value.toDouble();
    } else if (value is String) {
      return double.tryParse(value) ?? 0.0;
    } else {
      return double.tryParse(value.toString()) ?? 0.0;
    }
  }

  /// Optional copyWith for updating fields immutably
  ChargeSheet copyWith({
    int? id,
    int? canteenId,
    double? maxOrderLimit,
    String? name,
    String? startTime,
    String? endTime,
    String? duration,
    bool? isActive,
    int? locationId,
    double? charge,
    String? deliveryTime,
    double? lowerLimit,
    double? upperLimit,
  }) {
    return ChargeSheet(
      id: id ?? this.id,
      canteenId: canteenId ?? this.canteenId,
      maxOrderLimit: maxOrderLimit ?? this.maxOrderLimit,
      name: name ?? this.name,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      duration: duration ?? this.duration,
      isActive: isActive ?? this.isActive,
      locationId: locationId ?? this.locationId,
      charge: charge ?? this.charge,
      deliveryTime: deliveryTime ?? this.deliveryTime,
      lowerLimit: lowerLimit ?? this.lowerLimit,
      upperLimit: upperLimit ?? this.upperLimit,
    );
  }
}
