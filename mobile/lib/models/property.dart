class Property {
  final String id;
  final String name;
  final String address;
  final String city;
  final String state;
  final String zipCode;
  final String propertyType;
  final int numberOfUnits;
  final double? squareFeet;
  final int? bedrooms;
  final int? bathrooms;
  final double? monthlyRent;
  final String? description;
  final List<String> images;
  final String ownerId;
  final bool isOccupied;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Property({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.propertyType,
    required this.numberOfUnits,
    this.squareFeet,
    this.bedrooms,
    this.bathrooms,
    this.monthlyRent,
    this.description,
    this.images = const [],
    required this.ownerId,
    this.isOccupied = false,
    required this.createdAt,
    this.updatedAt,
  });

  String get fullAddress => '$address, $city, $state $zipCode';

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: json['id'] as String,
      name: json['name'] as String,
      address: json['address'] as String,
      city: json['city'] as String,
      state: json['state'] as String,
      zipCode: json['zipCode'] as String,
      propertyType: json['propertyType'] as String,
      numberOfUnits: json['numberOfUnits'] as int,
      squareFeet: json['squareFeet']?.toDouble(),
      bedrooms: json['bedrooms'] as int?,
      bathrooms: json['bathrooms'] as int?,
      monthlyRent: json['monthlyRent']?.toDouble(),
      description: json['description'] as String?,
      images: (json['images'] as List<dynamic>?)?.cast<String>() ?? [],
      ownerId: json['ownerId'] as String,
      isOccupied: json['isOccupied'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null 
          ? DateTime.parse(json['updatedAt'] as String) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'city': city,
      'state': state,
      'zipCode': zipCode,
      'propertyType': propertyType,
      'numberOfUnits': numberOfUnits,
      'squareFeet': squareFeet,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'monthlyRent': monthlyRent,
      'description': description,
      'images': images,
      'ownerId': ownerId,
      'isOccupied': isOccupied,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
