class CarModel {
  final String id;
  final String name;
  final String brand;
  final String? model;
  final String? type;        // WAJIB diisi API saat create/update
  final int? year;
  final String? color;
  final String? licensePlate;
  final String? transmission;
  final String? fuel;
  final int? seats;
  final double pricePerDay;
  final bool isAvailable;
  final String? description;
  final String? images;
  final String? location;
  final String? features;
  final int? mileage;
  final double? rating;
  final int? totalReviews;
  final String? createdAt;
  final String? updatedAt;

  CarModel({
    required this.id,
    required this.name,
    required this.brand,
    this.model,
    this.type,
    this.year,
    this.color,
    this.licensePlate,
    this.transmission,
    this.fuel,
    this.seats,
    required this.pricePerDay,
    this.isAvailable = true,
    this.description,
    this.images,
    this.location,
    this.features,
    this.mileage,
    this.rating,
    this.totalReviews,
    this.createdAt,
    this.updatedAt,
  });

  factory CarModel.fromJson(Map<String, dynamic> json) {
    return CarModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      brand: json['brand'] ?? '',
      model: json['model'],
      type: json['type'],
      year: json['year'] is int ? json['year'] : null,
      color: json['color'],
      licensePlate: json['licensePlate'],
      transmission: json['transmission'],
      fuel: json['fuel'] ?? json['fuelType'],
      seats: json['seats'] is int ? json['seats'] : null,
      pricePerDay: (json['pricePerDay'] ?? 0).toDouble(),
      isAvailable: json['isAvailable'] ?? json['available'] ?? true,
      description: json['description'],
      images: json['images']?.toString() ?? json['image']?.toString(),
      location: json['location'],
      features: json['features']?.toString(),
      mileage: json['mileage'] is int ? json['mileage'] : null,
      rating: json['rating'] != null ? (json['rating']).toDouble() : null,
      totalReviews: json['totalReviews'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'name': name,
      'brand': brand,
      'pricePerDay': pricePerDay,
      'available': isAvailable,
      'isAvailable': isAvailable,
    };
    // type WAJIB diisi API
    if (type != null && type!.isNotEmpty) map['type'] = type;
    if (model != null) map['model'] = model;
    if (year != null) map['year'] = year;
    if (color != null) map['color'] = color;
    if (licensePlate != null) map['licensePlate'] = licensePlate;
    if (transmission != null) map['transmission'] = transmission;
    if (fuel != null) {
      map['fuel'] = fuel;
      map['fuelType'] = fuel;
    }
    if (seats != null) map['seats'] = seats;
    if (description != null && description!.isNotEmpty) map['description'] = description;
    if (images != null && images!.isNotEmpty) {
      map['images'] = images;
      map['image'] = images;
    }
    if (location != null) map['location'] = location;
    if (features != null) map['features'] = features;
    if (mileage != null) map['mileage'] = mileage;
    return map;
  }

  String get displayName => '$brand $name';
  String get transmissionLabel => transmission == 'automatic' ? 'Otomatis' : 'Manual';
  String get fuelLabel {
    switch (fuel) {
      case 'diesel': return 'Diesel';
      case 'electric': return 'Listrik';
      case 'hybrid': return 'Hybrid';
      default: return 'Bensin';
    }
  }
}
