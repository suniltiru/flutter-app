class Booking {
  final String id;
  final String muaId;
  final String muaName;
  final String userId;
  final String service;
  final DateTime date;
  final String time;
  final String location;
  final double price;
  final String status; // 'confirmed', 'pending', 'cancelled'
  final String notes;
  final DateTime createdAt;

  Booking({
    required this.id,
    required this.muaId,
    required this.muaName,
    required this.userId,
    required this.service,
    required this.date,
    required this.time,
    required this.location,
    required this.price,
    required this.status,
    required this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'muaId': muaId,
      'muaName': muaName,
      'userId': userId,
      'service': service,
      'date': date.toIso8601String(),
      'time': time,
      'location': location,
      'price': price,
      'status': status,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'],
      muaId: json['muaId'],
      muaName: json['muaName'],
      userId: json['userId'],
      service: json['service'],
      date: DateTime.parse(json['date']),
      time: json['time'],
      location: json['location'],
      price: json['price'].toDouble(),
      status: json['status'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class BookingModel {
  final String id;
  final String muaId;
  final String muaName;
  final String userId;
  final String service;
  final DateTime date;
  final String time;
  final String? timezone;
  final String location;
  final double price;
  final String status;
  final String? pendingSubstatus; // 'waiting_for_mua' or 'awaiting_payment'
  final DateTime createdAt;

  BookingModel({
    required this.id,
    required this.muaId,
    required this.muaName,
    required this.userId,
    required this.service,
    required this.date,
    required this.time,
    this.timezone,
    required this.location,
    required this.price,
    required this.status,
    this.pendingSubstatus,
    required this.createdAt,
  });

  // Helper method to check if booking is waiting for MUA
  bool get isWaitingForMua => status == 'pending' && (pendingSubstatus == null || pendingSubstatus == 'waiting_for_mua');

  // Helper method to check if booking is awaiting payment
  bool get isAwaitingPayment => status == 'pending' && pendingSubstatus == 'awaiting_payment';
}
