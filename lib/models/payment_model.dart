class PaymentModel {
  final String id;
  final dynamic booking;
  final dynamic user;
  final double amount;
  final String? method;
  final String? proofOfPayment;
  final String status;
  final String? notes;
  final String? verifiedBy;
  final String? verifiedAt;
  final String? createdAt;
  final String? updatedAt;

  PaymentModel({
    required this.id,
    this.booking,
    this.user,
    required this.amount,
    this.method,
    this.proofOfPayment,
    required this.status,
    this.notes,
    this.verifiedBy,
    this.verifiedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['_id'] ?? json['id'] ?? '',
      booking: json['booking'],
      user: json['user'],
      amount: (json['amount'] ?? 0).toDouble(),
      method: json['method'],
      proofOfPayment: json['proofOfPayment'],
      status: json['status'] ?? 'pending',
      notes: json['notes'],
      verifiedBy: json['verifiedBy'],
      verifiedAt: json['verifiedAt'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'booking': booking is String
          ? booking
          : (booking is Map ? booking['_id'] ?? booking['id'] : ''),
      'amount': amount,
      if (method != null) 'method': method,
      if (proofOfPayment != null) 'proofOfPayment': proofOfPayment,
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
    };
  }

  String get bookingId {
    if (booking is Map<String, dynamic>) {
      return (booking as Map<String, dynamic>)['_id'] ??
          (booking as Map<String, dynamic>)['id'] ??
          '';
    }
    return booking?.toString() ?? '';
  }

  String get userName {
    if (user is Map<String, dynamic>) {
      return (user as Map<String, dynamic>)['name'] ?? 'Unknown';
    }
    return 'Unknown';
  }

  String get statusLabel {
    switch (status) {
      case 'pending':
        return 'Menunggu Verifikasi';
      case 'verified':
        return 'Terverifikasi';
      case 'rejected':
        return 'Ditolak';
      case 'refunded':
        return 'Dikembalikan';
      default:
        return status;
    }
  }

  String get methodLabel {
    switch (method) {
      case 'transfer':
        return 'Transfer Bank';
      case 'cash':
        return 'Tunai';
      case 'ewallet':
        return 'E-Wallet';
      default:
        return method ?? 'Transfer Bank';
    }
  }
}
