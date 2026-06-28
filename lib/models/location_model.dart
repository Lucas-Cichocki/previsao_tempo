class LocationModel {
  int? id;
  double latitude;
  double longitude;
  DateTime updatedAt;

  LocationModel({
    this.id,
    required this.latitude,
    required this.longitude,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'latitude': latitude,
      'longitude': longitude,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory LocationModel.fromMap(Map<String, dynamic> map) {
    return LocationModel(
      id: map['id'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }
}
