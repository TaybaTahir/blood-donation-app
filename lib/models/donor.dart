class Donor {
  final int id;
  final String name;
  final String bloodGroup;
  final String address;
  final String city;
  final String contactNo;
  final String distance;
  final double latitude;
  final double longitude;
  bool isSelected;

  Donor({
    required this.id,
    required this.name,
    required this.bloodGroup,
    required this.address,
    required this.city,
    required this.contactNo,
    required this.distance,
    required this.latitude,
    required this.longitude,
    this.isSelected = false,
  });

  factory Donor.fromJson(Map<String, dynamic> json) {
    return Donor(
      id: json['id'] != null ? int.parse(json['id'].toString()) : throw Exception("Missing donor ID"),
      name: json['name'] ?? '',
      bloodGroup: json['blood_group'] ?? '',
      address: json['address'] ?? '',
      city: json['location']?['city'] ?? '',
      contactNo: json['contact_no'] ?? '',
      distance: '${double.tryParse(json['distance'].toString())?.toStringAsFixed(2) ?? '0.00'} km',
      latitude: double.tryParse(json['latitude'].toString()) ?? 0.0,
      longitude: double.tryParse(json['longitude'].toString()) ?? 0.0,
    );
  }
}
