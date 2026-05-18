import 'car_model.dart';

class BookingModel {
  final String id;
  final dynamic user;
  final dynamic car;
  final String startDate;
  final String endDate;
  final int? totalDays;
  final double totalPrice;
  final String status;
  final String paymentStatus;
  final String? notes;
  final String? createdAt;
  final String? updatedAt;

  BookingModel({
    required this.id,
    this.user,
    this.car,
    required this.startDate,
    required this.endDate,
    this.totalDays,
    required this.totalPrice,
    required this.status,
    this.paymentStatus = 'unpaid',
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['_id'] ?? json['id'] ?? '',
      user: json['user'],
      car: json['car'],
      startDate: json['startDate'] ?? '',
      endDate: json['endDate'] ?? '',
      totalDays: json['duration'] ?? json['totalDays'], // Perbaikan mapping durasi
      totalPrice: (json['totalPrice'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
      paymentStatus: json['paymentStatus'] ?? 'unpaid', // Menangkap status pembayaran
      notes: json['notes'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'car': car is String ? car : (car is Map ? car['_id'] ?? car['id'] : ''),
      'startDate': startDate,
      'endDate': endDate,
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
    };
  }

  CarModel? get carModel {
    if (car is Map<String, dynamic>) {
      return CarModel.fromJson(car as Map<String, dynamic>);
    }
    return null;
  }

  String get userName {
    if (user is Map<String, dynamic>) {
      return (user as Map<String, dynamic>)['name'] ?? 'Unknown';
    }
    return 'Unknown';
  }

  String get userEmail {
    if (user is Map<String, dynamic>) {
      return (user as Map<String, dynamic>)['email'] ?? '';
    }
    return '';
  }

  String get carName {
    if (car is Map<String, dynamic>) {
      final carMap = car as Map<String, dynamic>;
      return '${carMap['brand'] ?? ''} ${carMap['name'] ?? ''}'.trim();
    }
    return 'Mobil';
  }

  String get statusLabel {
    switch (status) {
      case 'pending':
        return 'Menunggu';
      case 'confirmed':
        return 'Dikonfirmasi';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }
}
